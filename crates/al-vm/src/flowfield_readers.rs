//! Who reads a FlowField, for the formulas whose answer is measured for some readers only: a `-min`, a `-max` and a
//! `-lookup`, and the upper limit of the filter on a FlowFilter (`field(upperlimit(filter(F)))`; `field(upperlimit(F))` has a
//! module of its own, `flowfield_upper_limit`).
//!
//! A `-lookup` of a Decimal is the reason the reader counts: `CalcFields`, and `SetAutoCalcFields` on a `Get`, show the
//! looked-up value without the sign, and a filter or a key on the same FlowField compares it with the sign
//! (corpus:"FFM Ops Tests"/FlowFieldFilter_SetRangeSetFilter_Group3: a header whose `NLkDecF` shows 10.5 passes `<-10`).
//! A reader no test measures refuses. Entry points: `Session::reader_of`, `Session::signed_value`,
//! `Session::upper_limit_of_filter`, `Session::dates_over_integer`, `Session::asked_by_rows`.

use crate::Session;
use crate::flowfields::{Asked, CalcFrame};
use crate::records::Rec;
use al_builtins::assumptions::{Assumption, assume};
use al_builtins::filter::FilterExpr;
use al_builtins::library_kind::LibraryKind;
use al_builtins::native::{Signal, unsupported};
use al_builtins::record_op::RecordOp;
use al_builtins::value::{RtType, Value};
use al_ir as ir;
use rust_decimal::Decimal;

/// Who reads the value of a FlowField, as far as the formulas of this module are measured.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(crate) enum Reader {
    /// `Record.CalcFields` of a database record.
    Shown,
    /// `Record.Get` of a database record under `SetAutoCalcFields`. No test measures a signed
    /// formula on the other reads (`FindSet`, `Next`, ...), and the sign depends on the reader, so they are [`Reader::Other`].
    Got,
    /// A filter or the key of a database record compares the value: `Record.Count`, `FindSet` or `Next`.
    Compared,
    /// Any other reader, a temporary record, or a page background task (its query cache is not measured for these formulas).
    Other,
}

/// What the buffer holds for a `-lookup` FlowField that orders the rows, until `CalcFields` sets it.
const KEY_VALUE_NOT_MEASURED: &str =
    "the value of a -lookup FlowField in a row read in its order, before CalcFields (not pinned)";

impl Session {
    /// The reader of the FlowField on top of `stack`.
    pub(crate) fn reader_of(&self, stack: &[CalcFrame]) -> Reader {
        match stack.last() {
            Some(f) if f.temporary || self.in_worker() => Reader::Other,
            Some(f) => match f.asked {
                Asked::CalcFields | Asked::CalcFieldsWider => Reader::Shown,
                Asked::AutoGet => Reader::Got,
                Asked::RowRead => Reader::Compared,
                Asked::SourceRow
                | Asked::RecordFilter
                | Asked::Key
                | Asked::TemporaryRow
                | Asked::FieldRef
                | Asked::Query
                | Asked::Other => Reader::Other,
            },
            None => Reader::Other,
        }
    }

    /// Whether `pos` is a `lookup` of a Decimal, with or without a sign.
    pub(crate) fn decimal_lookup(&self, table: usize, pos: usize) -> bool {
        let f = &self.engine.program.objects[table].table.as_ref().expect("table").fields[pos];
        f.ty == RtType::Decimal && f.calc.as_ref().is_some_and(|c| c.method == ir::CalcMethod::Lookup)
    }

    /// Whether `pos` is a `-lookup` of a Decimal, whose value a row read compares with the sign.
    pub(crate) fn signed_decimal_lookup(&self, table: usize, pos: usize) -> bool {
        let f = &self.engine.program.objects[table].table.as_ref().expect("table").fields[pos];
        self.decimal_lookup(table, pos) && f.calc.as_ref().is_some_and(|c| c.negate)
    }

    /// Who asks for the FlowFields of a row read into `rec` under `SetAutoCalcFields`: [`Asked::AutoGet`] for an AL `Record.Get`.
    pub(crate) fn asked_by_auto_calc(&self, rec: &Rec) -> Asked {
        if self.is_al_record_call(RecordOp::Get, rec) {
            Asked::AutoGet
        } else {
            Asked::Other
        }
    }

    /// Who asks for the FlowField `pos` of a row of `rec` that a filter or the key compares: [`Asked::RowRead`] for a `-lookup`
    /// of a Decimal under `Count`, `FindSet` or `Next` of a database record, [`Asked::TemporaryRow`] for a temporary record, `plain`
    /// for everything else.
    pub(crate) fn asked_by_rows(&self, rec: &Rec, pos: usize, plain: Asked) -> Asked {
        let (table, temporary) = {
            let r = rec.borrow();
            (r.table as usize, r.temporary)
        };
        let measured = self.signed_decimal_lookup(table, pos)
            && [RecordOp::Count, RecordOp::FindSet, RecordOp::Next]
                .into_iter()
                .any(|m| self.is_al_record_call(m, rec));
        match temporary {
            true => Asked::TemporaryRow,
            false if measured => Asked::RowRead,
            false => plain,
        }
    }

    /// The value a `-min`, `-max` or `-lookup` formula of FlowField `f` gives `reader`, from the value `v` its rows gave.
    pub(crate) fn signed_value(
        &self,
        f: &ir::Field,
        method: ir::CalcMethod,
        v: Value,
        reader: Reader,
    ) -> Result<Value, Signal> {
        use ir::CalcMethod as M;
        let turned = |v: Value| match v {
            Value::Decimal(d) if d.is_zero() => Value::Decimal(Decimal::ZERO),
            Value::Decimal(d) => Value::Decimal(-d),
            other => other,
        };
        match (method, &f.ty, reader) {
            // The stored RecordId, unchanged (corpus:"REC Signed RecordId Tests"/CalcFormula_SignedRecordIdLookup_ReturnsStoredTarget,
            // al-runner issue 7266).
            (M::Lookup, RtType::Library(LibraryKind::RecordId), _) => Ok(v),
            // The smallest or largest value with the sign turned, 0 over no row (corpus:"FFM MinMax Tests"/FlowFieldNegatedMin_WhereConstFieldFilter_Values,
            // corpus:"FFM MinMax Tests"/FlowFieldNegatedMax_WhereConstFieldFilter_Values, corpus:"LT PnA CF Odd Tests"/Negated_MinMaxLookup).
            (M::Min | M::Max, RtType::Decimal, Reader::Shown) => Ok(turned(v)),
            // The looked-up value without the sign (corpus:"FFM Lookup Tests"/FlowFieldNegatedLookupDecimal_WhereConstFieldFilter_Values,
            // corpus:"LT PnA CF Odd Tests"/Negated_MinMaxLookup; SetAutoCalcFields and Get: corpus:"FFM Ops Tests"/SetAutoCalcFields_EveryKind_GetFindSetNext `get.more`).
            (M::Lookup, RtType::Decimal, Reader::Shown | Reader::Got) => Ok(v),
            // With the sign (filter: corpus:"FFM Ops Tests"/FlowFieldFilter_SetRangeSetFilter_Group3; key:
            // corpus:"FFM Ops Tests"/FlowFieldSort_SetCurrentKeyFlowField_RowOrder, corpus:"FFM Ops Tests"/FlowFieldSort_FlowFieldFirstThenStoredField_RowOrder).
            (M::Lookup, RtType::Decimal, Reader::Compared) => Ok(turned(v)),
            _ => unsupported("a sign on min, max or lookup"),
        }
    }

    /// The filter `field(upperlimit(filter(F)))` puts on a field of the source table, where `field(upperlimit(F))` is
    /// `flowfield_upper_limit`: measured for a Date FlowFilter over a Date field, not set or set to a range
    /// of two dates, where it reads as `field(upperlimit(F))` (corpus:"FFM SumAvg Tests"/FlowFieldSum_WhereUpperLimit_UnsetAndSet `ulfdate`,
    /// and the same cell of every other method). `None`: no condition.
    pub(crate) fn upper_limit_of_filter(
        &self,
        rec: &Rec,
        (source_table, at): (usize, usize),
        own: usize,
        expr: Option<FilterExpr>,
        reader: Reader,
    ) -> Result<Option<FilterExpr>, Signal> {
        let table = rec.borrow().table as usize;
        let field = |t: usize, p: usize| &self.engine.program.objects[t].table.as_ref().expect("table").fields[p];
        let (f, s) = (field(table, own), field(source_table, at));
        let dates = f.flow_filter && s.stored && f.ty == RtType::Date && s.ty == RtType::Date;
        match expr {
            _ if !dates || reader != Reader::Shown => {}
            None => return Ok(None),
            Some(e) if two_dates(&e) => {
                let FilterExpr::Range(_, hi) = e else {
                    unreachable!("two_dates")
                };
                return Ok(Some(FilterExpr::Range(None, hi)));
            }
            Some(_) => {}
        }
        unsupported(
            "field(upperlimit(filter())) other than over a Date FlowFilter that is not set or holds a range of two dates, read by CalcFields (not pinned)",
        )
    }

    /// The filter `field(filter(F))` puts on an Integer source field when F is a Date FlowFilter that holds `expr`: BC compares
    /// the field with the number of each date (assumption `date-flow-filter-over-integer`). `None`: not this shape. The pinned
    /// cell, one range over rows that hold 1 to 7 (corpus:"FFM SumAvg Tests"/FlowFieldSum_WhereMixed_UnsetAndSet `ffmismatch.set`),
    /// gives no row by the same rule and is marked with it.
    pub(crate) fn dates_over_integer(
        &self,
        rec: &Rec,
        (source_table, at): (usize, usize),
        own: usize,
        expr: &FilterExpr,
        reader: Reader,
    ) -> Option<FilterExpr> {
        let source = self.engine.tables[source_table].as_ref().expect("table");
        let integer = source.fields[at].ty == RtType::Integer && source.fields[at].stored;
        if reader != Reader::Shown || !integer || self.own_type(rec, own) != RtType::Date {
            return None;
        }
        let numbers = in_date_numbers(expr)?;
        assume(Assumption::DateFlowFilterOverInteger);
        Some(numbers)
    }

    pub(crate) fn own_type(&self, rec: &Rec, pos: usize) -> RtType {
        let table = rec.borrow().table as usize;
        self.engine.program.objects[table].table.as_ref().expect("table").fields[pos]
            .ty
            .clone()
    }
}

/// 0001-01-03: BC raises an error for a filter on an earlier date.
const FIRST_DAY: i32 = 3;

/// `expr` with every date replaced by the number BC compares: two for each day since a day before the calendar, one more for a
/// closing date, 0 for the blank date.
fn in_date_numbers(expr: &FilterExpr) -> Option<FilterExpr> {
    use FilterExpr as F;
    let n = |v: &Value| match v {
        Value::Date(0, _) => Some(Value::Integer(0)),
        Value::Date(day, closing) if *day >= FIRST_DAY => Some(Value::Integer(2 * day + 731 + i32::from(*closing))),
        _ => None,
    };
    let end = |v: &Option<Value>| match v {
        Some(v) => n(v).map(Some),
        None => Some(None),
    };
    Some(match expr {
        F::Range(lo, hi) => F::Range(end(lo)?, end(hi)?),
        F::Eq(v) => F::Eq(n(v)?),
        F::Ne(v) => F::Ne(n(v)?),
        F::Lt(v) => F::Lt(n(v)?),
        F::Gt(v) => F::Gt(n(v)?),
        F::Or(parts) => F::Or(parts.iter().map(in_date_numbers).collect::<Option<_>>()?),
        _ => return None,
    })
}

/// A range from one date to a later one, neither blank nor a closing date.
fn two_dates(e: &FilterExpr) -> bool {
    matches!(e, FilterExpr::Range(Some(Value::Date(lo, false)), Some(Value::Date(hi, false))) if 0 < *lo && lo < hi)
}

/// What a row read in the order of a `-lookup` FlowField holds for it: no test reads it before `CalcFields`.
pub(crate) fn value_in_key_order() -> Value {
    Value::Unknown(KEY_VALUE_NOT_MEASURED.into())
}
