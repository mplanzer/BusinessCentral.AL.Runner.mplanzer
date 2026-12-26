//! `field(upperlimit(F))` in a CalcFormula: the upper bound of the filter on the FlowFilter F, and the errors of a filter that
//! has none. A list (`4|2|3`) is joined first (`al_builtins::filter_ranges`), as `GetRangeMax` does.
//!
//! Entry point: `Session::upper_limit`. Pinned by corpus:"LT UL Upper Limit" and corpus:"LT AD UL Error Code"; lists and the
//! error of a read of many rows run on the assumption `upper-limit-list-joined`.

use crate::Session;
use crate::flowfields::{Asked, CalcFrame};
use crate::records::Rec;
use al_builtins::assumptions::{Assumption, assume};
use al_builtins::filter::FilterExpr;
use al_builtins::filter_ranges::{Joined, join, list_text, list_with_pattern};
use al_builtins::native::{Signal, unsupported};
use al_builtins::record_op::RecordOp;
use al_builtins::value::{RtType, Value};
use al_data::CodeStorage;
use al_ir as ir;

/// How the FlowField is read, as far as the errors are measured.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum Read {
    /// `CalcFields`, `FieldRef.CalcField`, `Get` and `Find()` under `SetAutoCalcFields`, and three reads of a temporary record: the error names the list.
    OneRow,
    /// The database reads rows and one FlowField with them: an error of its own.
    ManyRows,
    /// Any other reader: main's error, the list as it was set.
    NotMeasured,
}

impl Session {
    /// The filter `field(upperlimit(F))` puts on a field of the table `source`, from the filter `expr` on the FlowFilter F at
    /// `own`: everything up to the upper bound (corpus:"CFF Tests"/Record_CalcFields_FieldUpperLimit_AppliesOnlyTheUpperBoundOfTheFlowFilter).
    pub(crate) fn upper_limit(
        &mut self,
        rec: &Rec,
        source: usize,
        own: usize,
        expr: FilterExpr,
        stack: &[CalcFrame],
    ) -> Result<FilterExpr, Signal> {
        let read = self.upper_limit_read(rec, stack);
        let ty = self.own_type(rec, own);
        let up_to = |hi: Value| Ok(FilterExpr::Range(None, Some(hi)));
        let pattern = matches!(expr, FilterExpr::Like(..) | FilterExpr::NotLike(..)) || list_with_pattern(&expr);
        if pattern && matches!(ty, RtType::Code(_)) && self.by_calc_fields(stack) && self.stored_as_text(rec, own) {
            assume(Assumption::UpperLimitListJoined);
            return Err(crate::transactions::al_error_code(
                "WildcardFilterExpression",
                "CannotConvertFilterExpressionIntoRangeList",
            ));
        }
        let ranges = match expr {
            // A filter of one value is its own upper limit, and so is `<=` a value (corpus:"LT UL Upper Limit":
            // UpperLimit_OneValue `setfilter_format_d`, `setfilter_le_d`).
            FilterExpr::Range(_, Some(hi)) | FilterExpr::Eq(hi) | FilterExpr::Le(hi) => return up_to(hi),
            // `3..3` alone. Measured on an Integer FlowFilter.
            FilterExpr::RangeSame(hi @ Value::Integer(_)) => {
                assume(Assumption::UpperLimitListJoined);
                return up_to(hi);
            }
            // An open end, `<`, `>` and `<>` are more than one range (corpus:"LT UL Upper Limit": UpperLimit_OneValue
            // `setfilter_lt_d`, UpperLimit_OpenAndEmpty).
            e @ (FilterExpr::Range(Some(_), None) | FilterExpr::Lt(_) | FilterExpr::Gt(_) | FilterExpr::Ne(_)) => {
                vec![e]
            }
            // So is `>=`, measured on a Decimal FlowFilter (corpus:"FFM MinMax Tests"/FlowFieldMin_WhereUpperLimit_UnsetAndSet
            // `Min_uldec`) and on an Integer one.
            e @ FilterExpr::Ge(_) if ty == RtType::Decimal && self.by_calc_fields(stack) => vec![e],
            e @ FilterExpr::Ge(_) if ty == RtType::Integer && read != Read::NotMeasured => {
                assume(Assumption::UpperLimitListJoined);
                vec![e]
            }
            list @ FilterExpr::Or(_) => match self.stored_as_text(rec, own).then(|| join(&list)).flatten() {
                // The limit does not depend on the reader, only the error does.
                Some(Joined::One(FilterExpr::Eq(hi) | FilterExpr::Le(hi) | FilterExpr::Range(_, Some(hi)))) => {
                    assume(Assumption::UpperLimitListJoined);
                    return up_to(hi);
                }
                Some(Joined::One(no_upper_end)) if read != Read::NotMeasured => {
                    assume(Assumption::UpperLimitListJoined);
                    vec![no_upper_end]
                }
                Some(Joined::Several(ranges)) if read != Read::NotMeasured => {
                    if self.ranges_text(&ranges)? != self.filter_text(&list)? {
                        assume(Assumption::UpperLimitListJoined);
                    }
                    ranges
                }
                _ => vec![list],
            },
            _ => return unsupported("upperlimit() of a filter that is not a range"),
        };
        // The code is DB:NotIntervalFilter (corpus:"LT AD UL Error Code"/UpperLimit_MoreThanOneRange_ErrorCode,
        // corpus:"LT AD UL Error Code"/UpperLimit_ErrorCode_ThenClear).
        let message = if read == Read::ManyRows {
            assume(Assumption::UpperLimitListJoined);
            let table = self.engine.tables[source].clone().expect("table");
            format!(
                "Because the \"Use Only Max Limit\" setting is enabled for query column  in DataItem {}$0, any filters set on this column must only specify a single range.",
                table.name
            )
        } else {
            let t = self.table(rec)?;
            format!(
                "The filter expression \"{}\" applied to the field {} in the {} table results in more than one range.",
                self.ranges_text(&ranges)?,
                self.field_caption(&t, own),
                self.caption(&t)
            )
        };
        Err(crate::transactions::al_error_code(&message, "DB:NotIntervalFilter"))
    }

    /// Not a Code field that the database stores as a number: how such a field reads a list is not measured.
    fn stored_as_text(&self, rec: &Rec, own: usize) -> bool {
        let table = rec.borrow().table as usize;
        self.engine.tables[table].as_ref().expect("table").fields[own].code_storage == CodeStorage::Text
    }

    fn ranges_text(&self, ranges: &[FilterExpr]) -> Result<String, Signal> {
        let texts: Result<Vec<_>, _> = ranges.iter().map(|r| self.filter_text(r)).collect();
        Ok(list_text(&texts?))
    }

    fn upper_limit_read(&self, rec: &Rec, stack: &[CalcFrame]) -> Read {
        use RecordOp as Op;
        let [frame] = stack else { return Read::NotMeasured };
        if self.in_worker() {
            return Read::NotMeasured;
        }
        let call = self.al_record_call.map(|c| c.method);
        let same_row = self.al_record_call.is_some_and(|c| c.same_row);
        let read = match (frame.asked, call) {
            (Asked::CalcFields | Asked::CalcFieldsWider | Asked::AutoGet | Asked::FieldRef, _)
            | (Asked::TemporaryRow, Some(Op::Count)) => Read::OneRow,
            (Asked::Other, Some(Op::FindFirst)) if frame.temporary => Read::OneRow,
            _ if frame.temporary => Read::NotMeasured,
            (Asked::Other, Some(Op::Find)) if same_row => Read::OneRow,
            (Asked::Other, Some(Op::FindFirst | Op::FindLast | Op::FindSet))
            | (Asked::Key, Some(Op::FindFirst | Op::FindSet))
            | (Asked::RecordFilter, Some(Op::Count | Op::IsEmpty | Op::FindFirst | Op::FindSet))
            | (Asked::Query, _) => Read::ManyRows,
            _ => Read::NotMeasured,
        };
        match read {
            Read::ManyRows if frame.asked != Asked::Query && !self.reads_one_flow_field(rec) => Read::NotMeasured,
            _ => read,
        }
    }

    /// Whether the running AL read of `rec` calculates one FlowField, for `SetAutoCalcFields`, a filter or the key. The error of
    /// a read of many rows holds a number that is measured for one FlowField only.
    fn reads_one_flow_field(&self, rec: &Rec) -> bool {
        let Ok(t) = self.table(rec) else { return false };
        let schema = self.engine.program.objects[t.object as usize]
            .table
            .as_ref()
            .expect("table");
        let flow = |p: usize| schema.fields.get(p).is_some_and(|f| f.calc.is_some());
        let r = rec.borrow();
        let filters = r.filters.iter().filter(|f| flow(f.field)).count();
        let key = t.keys.get(r.key).map_or(0, |k| k.iter().filter(|&&p| flow(p)).count());
        self.al_record_call.map_or(0, |c| c.auto_calc) + filters + key == 1
    }

    /// Whether the query `def` has one data item and reads one FlowField, as a column; no column has a method.
    pub(crate) fn one_flow_field_query(&self, def: &ir::Query) -> bool {
        let [item] = def.items.as_slice() else { return false };
        let fields = &self.engine.program.objects[item.table]
            .table
            .as_ref()
            .expect("table")
            .fields;
        let mut flow = def
            .columns
            .iter()
            .filter(|c| c.field.is_some_and(|f| fields[f].calc.is_some()));
        let totals = def.columns.iter().any(|c| c.method.is_some());
        !totals && matches!((flow.next(), flow.next()), (Some(c), None) if !c.filter_element)
    }

    /// Whether AL called `Record.CalcFields` on a database record for the FlowField itself, outside a page background task.
    fn by_calc_fields(&self, stack: &[CalcFrame]) -> bool {
        let called =
            matches!(stack, [f] if !f.temporary && matches!(f.asked, Asked::CalcFields | Asked::CalcFieldsWider));
        called && !self.in_worker()
    }
}
