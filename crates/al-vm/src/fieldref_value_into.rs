//! A value given to a field through a FieldRef or in a Variant (`FieldRef.Value`, `Validate`, `SetRange`, `SetFilter`, the Record
//! calls that take a Variant): [`Session::other_type_value`] asks the one table (al-builtins `fieldref_convert`) and holds the
//! scope a cell runs in; [`Session::fieldref_value_into`] is the value `FieldRef.Value := V` stores.

use crate::Session;
use al_builtins::assumptions::{Assumption, assume};
use al_builtins::fieldref_convert;
use al_builtins::fieldref_variant_cells::WrittenArg;
use al_builtins::native::Signal;
use al_builtins::ops;
use al_builtins::value::{RtType, Value};
use al_data::TableDef;
use std::cmp::Ordering;

/// The first number of the system fields (SystemId, SystemCreatedAt, ...): no pin has one.
const FIRST_SYSTEM_FIELD: u32 = 2_000_000_000;

/// SystemRowVersion, the last of the system fields a cell has.
const SYSTEM_ROW_VERSION: u32 = 2_000_000_005;

/// How a call gives its value to a field.
#[derive(Clone, Copy)]
pub(crate) struct Given {
    /// Whether the value is written as a Variant, `None` when the caller cannot tell; only a Guid field reads it.
    pub(crate) variant: Option<bool>,
    /// A pin measures this cell in this call and state ([`Session::write_is_pinned`], `Session::other_type_filter`).
    pub(crate) clean: bool,
    /// A call of a FieldRef, not one of a Record.
    pub(crate) on_field_ref: bool,
}

impl Session {
    /// What the value `v` gives in the field at `pos` of `t`: BC's conversion or its error. A cell or call without
    /// a pin (not `given.clean`) runs through the assumption `fieldref-other-type-value`, in the scope its probes measure
    /// ([`Session::other_type_scope`]). The record's state (temporary, filter group, key field,
    /// FlowField, FlowFilter, field of a table extension, stored row) changes no cell (the probe's `State_*` tests).
    /// `before`: the conversion the call had before the table. A cell with the same answer carries no mark: the table changed nothing.
    /// It gives `None` where the call was refused.
    /// `None`: a cell nobody measured, and the caller goes on as before.
    pub(crate) fn other_type_value(
        &self,
        t: &TableDef,
        pos: usize,
        v: &Value,
        given: Given,
        before: impl FnOnce() -> Option<Result<Value, Signal>>,
    ) -> Option<Result<Value, Signal>> {
        let f = t.fields.get(pos)?;
        let from28 = self.has(al_version::Gate::FieldRefTextNumberEvaluateErrorFrom28);
        let read = f.ty == RtType::Guid && (matches!(v, Value::Text(_) | Value::Code(_)) || !from28);
        let variant = match given.variant {
            None if read => return None,
            known => known.unwrap_or(true),
        };
        let converted = fieldref_convert::into_field(v, &f.ty, variant, from28, self)?;
        if !given.clean && !before().is_some_and(|b| same_answer(&converted, &b)) {
            if !self.other_type_scope(f.id, given.on_field_ref) {
                return None;
            }
            assume(Assumption::FieldRefOtherTypeValue);
        }
        Some(converted)
    }

    /// Whether the probes measure a value of another type given to the field `id`: under GlobalLanguage 1033 in every field and in
    /// the system fields (corpus-branch:"REC FRef Convert System Tests"), under 1031 through a FieldRef alone and in no
    /// system field (corpus-branch:"REC FRef Convert German Tests").
    pub(crate) fn other_type_scope(&self, id: u32, on_field_ref: bool) -> bool {
        match self.global_language() {
            1033 => id <= SYSTEM_ROW_VERSION,
            1031 => {
                on_field_ref && id < FIRST_SYSTEM_FIELD && al_builtins::format::global_language_in_force(self, 1031)
            }
            _ => false,
        }
    }

    /// The error a write of `v` into the SystemRowVersion field raises where the table `converted` raises another
    /// (`fieldref_convert::row_version_write_error`).
    pub(crate) fn row_version_error(&self, id: u32, v: &Value, converted: &Result<Value, Signal>) -> Option<Signal> {
        (id == SYSTEM_ROW_VERSION && converted.is_err())
            .then(|| fieldref_convert::row_version_write_error(v))
            .flatten()
    }

    /// Whether a pin measures the write of `v` into the field at `pos` of `rec`, `validate` for `FieldRef.Validate` and
    /// `Record.Validate`. The pins write through a FieldRef into a blank field the table itself declares, of a record that is
    /// not temporary, in filter group 0, under GlobalLanguage 1033 (corpus:"LT FRC Number Tests", corpus:"LT Y67 FV Tests").
    pub(crate) fn write_is_pinned(
        &self,
        rec: &crate::records::Rec,
        t: &TableDef,
        pos: usize,
        v: &Value,
        validate: bool,
        written: Option<WrittenArg>,
    ) -> bool {
        let ty = &t.fields[pos].ty;
        let variant = matches!(written, Some(WrittenArg::FieldRefVariant | WrittenArg::RecordVariant));
        let before28 = !self.has(al_version::Gate::FieldRefTextNumberEvaluateErrorFrom28);
        if *ty == RtType::Guid && !variant && before28 && !fieldref_convert::typed_into_guid_pinned_before_28(v) {
            return false;
        }
        let state = {
            let r = rec.borrow();
            let blank = crate::recmeta::is_blank(&r.fields[pos]).unwrap_or(false);
            (r.temporary, r.filter_group, blank)
        };
        let measured = match (v, ty) {
            // 0, 1 and 31 as a typed value of `FieldRef.Value` alone (corpus:"LT FVR Date Tests").
            (Value::Integer(0 | 1 | 31), RtType::Date) => !validate && !variant,
            // A text that is no Guid: `Validate` of a Variant alone (corpus:"LT Y67 FV Tests"/Validate_Into_G_B).
            (Value::Text(_) | Value::Code(_), RtType::Guid) => variant,
            _ => true,
        };
        measured
            && written != Some(WrittenArg::RecordVariant)
            && self.pinned_field(t, pos)
            && state == (false, 0, true)
            && self.global_language() == 1033
            && fieldref_convert::pinned(v, ty)
    }

    /// Whether the field at `pos` is one the pins have: a stored field (no FlowField, no FlowFilter) that the table itself declares,
    /// and no system field.
    pub(crate) fn pinned_field(&self, t: &TableDef, pos: usize) -> bool {
        let schema = self.engine.program.objects[t.object as usize].table.as_ref();
        let own = schema
            .and_then(|s| s.fields.get(pos))
            .is_some_and(|f| f.declared_in == Some(t.object));
        own && t.fields[pos].stored && t.fields[pos].id < FIRST_SYSTEM_FIELD
    }

    /// The value `v` for the field at `pos` of type `ty`: a value of another type converts or raises as
    /// `variant_into_field_cells` says; anything else converts as an assignment does.
    pub(crate) fn fieldref_value_into(
        &self,
        rec: &crate::records::Rec,
        t: &TableDef,
        pos: usize,
        fty: &RtType,
        v: &Value,
        written: Option<WrittenArg>,
    ) -> Result<Value, Signal> {
        if let Some(r) = self.typed_boolean_write(rec, t, pos, v, written) {
            return r;
        }
        match self.variant_into_field_cells(rec, t, pos, v, false, written)? {
            Some(r) => r,
            None => ops::convert(v.clone(), fty),
        }
    }
}

/// Whether two conversions give the same value or the same AL error.
fn same_answer(a: &Result<Value, Signal>, b: &Result<Value, Signal>) -> bool {
    match (a, b) {
        (Ok(Value::Text(a) | Value::Code(a)), Ok(Value::Text(b) | Value::Code(b))) => a.as_str() == b.as_str(),
        (Ok(a), Ok(b)) => {
            std::mem::discriminant(a) == std::mem::discriminant(b) && ops::compare(a, b).ok() == Some(Ordering::Equal)
        }
        (Err(Signal::Error(a)), Err(Signal::Error(b))) => (&a.message, &a.code) == (&b.message, &b.code),
        _ => false,
    }
}
