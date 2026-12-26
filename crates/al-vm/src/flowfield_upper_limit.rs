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
use al_builtins::filter_ranges::{Joined, join, list_text};
use al_builtins::native::{Signal, unsupported};
use al_builtins::record_op::RecordOp;
use al_builtins::value::{RtType, Value};
use al_data::CodeStorage;

/// How the FlowField is read, as far as the errors are measured.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum Read {
    /// `CalcFields`, `Get` and `Find` under `SetAutoCalcFields`, and every read of a temporary record: the error names the list.
    OneRow,
    /// The database reads rows and the FlowField with them: an error of its own.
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
        let read = self.upper_limit_read(stack);
        let ty = self.own_type(rec, own);
        let up_to = |hi: Value| Ok(FilterExpr::Range(None, Some(hi)));
        if wildcard(&expr) && matches!(ty, RtType::Code(_)) && by_calc_fields(stack) {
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
            e @ (FilterExpr::Range(Some(_), None) | FilterExpr::Lt(_) | FilterExpr::Gt(_) | FilterExpr::Ne(_)) => vec![e],
            // So is `>=`, measured on a Decimal FlowFilter (corpus:"FFM MinMax Tests"/FlowFieldMin_WhereUpperLimit_UnsetAndSet
            // `Min_uldec`) and on an Integer one.
            e @ FilterExpr::Ge(_) if ty == RtType::Decimal && by_calc_fields(stack) => vec![e],
            e @ FilterExpr::Ge(_) if ty == RtType::Integer && read != Read::NotMeasured => {
                assume(Assumption::UpperLimitListJoined);
                vec![e]
            }
            list @ FilterExpr::Or(_) => match self.joined_flow_filter(rec, own, &list) {
                Some(Joined::One(range)) => {
                    assume(Assumption::UpperLimitListJoined);
                    match range {
                        FilterExpr::Eq(hi) | FilterExpr::Le(hi) | FilterExpr::Range(_, Some(hi)) => return up_to(hi),
                        no_upper_end => vec![no_upper_end],
                    }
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

    /// The joined list on the FlowFilter at `own`. `None` where the join is not measured, a Code field the database stores as a
    /// number among it.
    fn joined_flow_filter(&self, rec: &Rec, own: usize, list: &FilterExpr) -> Option<Joined> {
        let table = rec.borrow().table as usize;
        let field = &self.engine.tables[table].as_ref().expect("table").fields[own];
        (field.code_storage == CodeStorage::Text)
            .then(|| join(list))
            .flatten()
    }

    fn ranges_text(&self, ranges: &[FilterExpr]) -> Result<String, Signal> {
        let texts: Result<Vec<_>, _> = ranges.iter().map(|r| self.filter_text(r)).collect();
        Ok(list_text(&texts?))
    }

    fn upper_limit_read(&self, stack: &[CalcFrame]) -> Read {
        use RecordOp as Op;
        let [frame] = stack else { return Read::NotMeasured };
        if self.in_worker() {
            return Read::NotMeasured;
        }
        let call = self.al_record_call.map(|(_, op)| op);
        match (frame.asked, call) {
            (Asked::CalcFields | Asked::CalcFieldsWider | Asked::AutoGet, _) => Read::OneRow,
            (Asked::Other, Some(Op::FindFirst)) | (Asked::RecordFilter, Some(Op::Count)) if frame.temporary => Read::OneRow,
            _ if frame.temporary => Read::NotMeasured,
            (Asked::Other, Some(Op::Find)) => Read::OneRow,
            (Asked::Other, Some(Op::FindFirst | Op::FindLast | Op::FindSet))
            | (Asked::Key, Some(Op::FindFirst | Op::FindSet))
            | (Asked::RecordFilter, Some(Op::Count | Op::IsEmpty | Op::FindFirst | Op::FindSet))
            | (Asked::Query, _) => Read::ManyRows,
            _ => Read::NotMeasured,
        }
    }
}

/// Whether AL called `Record.CalcFields` on a database record for the FlowField itself.
fn by_calc_fields(stack: &[CalcFrame]) -> bool {
    matches!(stack, [f] if !f.temporary && matches!(f.asked, Asked::CalcFields | Asked::CalcFieldsWider))
}

/// A wildcard or `@` pattern, alone or as a part of a list.
fn wildcard(e: &FilterExpr) -> bool {
    match e {
        FilterExpr::Like(..) | FilterExpr::NotLike(..) => true,
        FilterExpr::Or(parts) => parts.iter().any(|p| matches!(p, FilterExpr::Like(..) | FilterExpr::NotLike(..))),
        _ => false,
    }
}
