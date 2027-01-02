//! The two .NET cultures that AL code sets for itself, by call.
//!
//! - `CultureInfo.CurrentCulture :=` (or the one of a thread) counts in the call that runs it and in everything that call runs: a
//!   procedure, a trigger, a subscriber, a page, `Codeunit.Run`. It ends with the call, or with the error that leaves an
//!   `asserterror` block (corpus-pr2908:"DOT CuScope Tests"/CultureScope_EndsWithTheCall, _InheritedByCalls). The triggers of a report and its shown
//!   request page do not see one set before the run (_ReportInACultureSetByAlCode): `reports/dotnet_culture.rs` has theirs.
//! - An operation that writes in the region of AL's own texts puts the culture of that region back for the rest of the call
//!   ([`writes_in_al_region`], _AfterOperation).
//! - `CultureInfo.CurrentUICulture` follows `GlobalLanguage(n)` the same way: in the call that sets the language, not in its
//!   caller, although `GlobalLanguage()` keeps the value (_UiCultureOfLanguage). `CurrReport.Language` does not change it (_InAReport).
//!
//! The host keeps each culture object that AL code made current under a number, and is told before a call which one counts
//! (`Session::dotnet_ready`). All of it rests on the assumptions `dotnet-culture-set-by-al-code` and `dotnet-ui-culture-of-language`, marked
//! when an answer differs from the one in the culture that AL code set last (`AlCulture.cs`).

use crate::Session;
use crate::blob_transfer::ref_record;
use al_builtins::assumptions::{Assumption, assume};
use al_builtins::builtin_id::{BuiltinId, ids};
use al_builtins::value::{LibraryValue, RtType, Value};
use al_host::dotnet::{DotNetFailure, UiCulture};

/// Which call (`CallFrame::serial`) set what. Only entries of running calls count.
#[derive(Debug, Default)]
pub(crate) struct AlCultures {
    /// `None`: an operation of AL put the culture of its own region back.
    culture: Vec<(u64, Option<u32>)>,
    ui: Vec<(u64, UiCulture)>,
    /// The calls that started the reports running now: a culture that one of them or an older call set is hidden.
    reports: Vec<u64>,
}

/// What one call has set ([`Session::cultures_of_call`]).
#[derive(Clone, Copy)]
pub(crate) struct CulturesOfCall {
    culture: Option<Option<u32>>,
    ui: Option<UiCulture>,
}

fn of<T: Copy>(entries: &[(u64, T)], call: u64) -> Option<T> {
    entries.iter().find(|(c, _)| *c == call).map(|(_, v)| *v)
}

fn put<T>(entries: &mut Vec<(u64, T)>, running: impl Fn(u64) -> bool, call: u64, value: Option<T>) {
    entries.retain(|(c, _)| *c != call && running(*c));
    entries.extend(value.map(|v| (call, v)));
}

impl AlCultures {
    pub(crate) fn is_empty(&self) -> bool {
        self.culture.is_empty() && self.ui.is_empty() && self.reports.is_empty()
    }
}

/// The languages whose UI culture is measured (_UiCultureOfLanguage), with English (United States) left out: that is the session's.
const UI_LANGUAGES: [i32; 29] = [
    1031, 2057, 1036, 1041, 1025, 3079, 2055, 4108, 1030, 1053, 1034, 3082, 1046, 2070, 2052, 1028, 1038, 1029, 1045,
    1049, 1055, 3081, 4105, 5129, 1040, 1043, 2067, 1044, 1035,
];

impl Session {
    fn running_call(&self) -> Option<u64> {
        self.call_stack.last().map(|f| f.serial)
    }

    fn put_culture(&mut self, call: u64, value: Option<Option<u32>>) {
        let stack = &self.call_stack;
        put(
            &mut self.dotnet.cultures.culture,
            |s| stack.iter().any(|f| f.serial == s),
            call,
            value,
        );
    }

    fn put_ui(&mut self, call: u64, value: Option<UiCulture>) {
        let stack = &self.call_stack;
        put(
            &mut self.dotnet.cultures.ui,
            |s| stack.iter().any(|f| f.serial == s),
            call,
            value,
        );
    }

    /// The number of the culture object of AL code that counts now.
    pub(crate) fn al_culture(&self) -> Option<u32> {
        let c = &self.dotnet.cultures;
        if c.culture.is_empty() {
            return None;
        }
        let hidden = c.reports.last().copied().unwrap_or_default();
        let mut calls = self.call_stack.iter().rev().take_while(|f| f.serial > hidden);
        calls.find_map(|f| of(&c.culture, f.serial)).flatten()
    }

    /// The UI culture that counts now. `None`: the session's. A language that is not measured gives that one too, and so does any in a
    /// session or page background task that AL code started.
    fn ui_culture(&self) -> Option<UiCulture> {
        let c = &self.dotnet.cultures;
        let languages = !self.in_started_session();
        let set = self.call_stack.iter().rev().find_map(|f| {
            let language = || self.language_set_by(f.serial).map(UiCulture::Language);
            of(&c.ui, f.serial).or_else(language)
        })?;
        match set {
            UiCulture::Language(l) => (languages && UI_LANGUAGES.contains(&l)).then_some(set),
            UiCulture::Object(_) => Some(set),
        }
    }

    /// Tells the host which cultures count in the code running now.
    pub(super) fn tell_cultures(&mut self) -> Result<(), DotNetFailure> {
        let region = self.dotnet_region();
        let (culture, ui) = (self.al_culture(), self.ui_culture());
        let session = self.dotnet.session.as_mut().expect("opened by dotnet_ready");
        if region != self.dotnet.host_region {
            session.set_region_culture(region)?;
            self.dotnet.host_region = region;
        }
        session.set_al_cultures(culture, ui)
    }

    /// `f`, code of a report with a culture of its own: one that the code around the report set does not count in it.
    pub(crate) fn behind_al_culture<T>(&mut self, f: impl FnOnce(&mut Self) -> T) -> T {
        let here = self.running_call().unwrap_or_default();
        self.dotnet.cultures.reports.push(here);
        let done = f(self);
        self.dotnet.cultures.reports.pop();
        done
    }

    /// `f`, the OnInit of a page: on the request page of a report (`of_report`) it still has the culture of the code that runs the
    /// report (_ReportInACultureSetByAlCode).
    pub(crate) fn in_report_callers_culture<T>(&mut self, of_report: bool, f: impl FnOnce(&mut Self) -> T) -> T {
        let here = of_report.then(|| self.dotnet.cultures.reports.pop()).flatten();
        let done = f(self);
        self.dotnet.cultures.reports.extend(here);
        done
    }

    /// `CurrReport.FormatRegion := region` ran in the running call: it counts, not the culture that the call set before
    /// (_FormatRegionAndAlCode).
    pub(crate) fn al_culture_ends_by_region(&mut self) {
        if let (Some(call), true) = (self.running_call(), self.al_culture().is_some()) {
            assume(Assumption::DotnetCultureSetByAlCode);
            self.put_culture(call, Some(None));
        }
    }

    /// `GlobalLanguage(n)` ran: it counts, not what the call set before.
    pub(crate) fn ui_culture_of_global_language(&mut self) {
        if let (Some(call), false) = (self.running_call(), self.dotnet.cultures.ui.is_empty()) {
            self.put_ui(call, None);
        }
    }

    /// What the running call has set, for [`Self::restore_cultures_of_call`].
    pub(crate) fn cultures_of_call(&self) -> CulturesOfCall {
        let call = self.running_call().unwrap_or_default();
        let c = &self.dotnet.cultures;
        CulturesOfCall {
            culture: of(&c.culture, call),
            ui: of(&c.ui, call),
        }
    }

    /// An error left an `asserterror` block of the running call: what the block set ends with it.
    pub(crate) fn restore_cultures_of_call(&mut self, before: CulturesOfCall) {
        if let (Some(call), false) = (self.running_call(), self.dotnet.cultures.is_empty()) {
            self.put_culture(call, before.culture);
            self.put_ui(call, before.ui);
        }
    }

    /// Takes over what the last .NET call said about the cultures: an object it made current, and whether its answer rests on an assumption.
    pub(super) fn note_culture_reply(&mut self) {
        let Some(session) = self.dotnet.session.as_mut() else {
            return;
        };
        let reply = session.take_culture_reply();
        let call = self.running_call().unwrap_or_default();
        if let Some(n) = reply.set {
            self.put_culture(call, Some(Some(n)));
        }
        if let Some(n) = reply.set_ui {
            self.put_ui(call, Some(UiCulture::Object(n)));
        }
        if reply.ended {
            assume(Assumption::DotnetCultureSetByAlCode);
        }
        if reply.ui {
            assume(Assumption::DotnetUiCultureOfLanguage);
        }
    }

    /// A builtin runs while a culture of AL code counts.
    #[inline]
    pub(crate) fn al_culture_after_builtin(&mut self, id: BuiltinId, recv: Option<&Value>, values: &[Value]) {
        if !self.dotnet.cultures.culture.is_empty() {
            self.al_culture_after_operation(id, recv, values);
        }
    }

    #[cold]
    fn al_culture_after_operation(&mut self, id: BuiltinId, recv: Option<&Value>, values: &[Value]) {
        // In a report with a region that is not measured the region of AL's texts is not known here.
        if self.al_culture().is_some()
            && !self.report.dotnet_culture_unmeasured
            && (writes_in_al_region(id, values) || self.writes_filter_in_al_region(id, recv, values).unwrap_or(false))
        {
            let call = self.running_call().unwrap_or_default();
            self.put_culture(call, Some(None));
        }
    }

    /// The same for the text of a filter or a position, which depends on the type of the field: an Integer or a Date in a filter, a
    /// Date in a view, an Integer in a position (_AfterOperation_FilterAndPosition; a Text, a Code and no filter:
    /// _AfterOperation_Other).
    fn writes_filter_in_al_region(&self, id: BuiltinId, recv: Option<&Value>, values: &[Value]) -> Option<bool> {
        let (record, field) = match (recv?, values) {
            (Value::Record(r), [Value::Integer(n)]) => (r.clone(), usize::try_from(*n).ok()),
            (Value::Record(r), _) => (r.clone(), None),
            (v, _) => (ref_record(v)?, ref_field(v)),
        };
        let record = record.borrow();
        let table = self.engine.tables[record.table as usize].as_ref()?;
        let day = |f: usize| matches!(table.fields.get(f).map(|f| &f.ty), Some(RtType::Date));
        let number = |f: usize| matches!(table.fields.get(f).map(|f| &f.ty), Some(RtType::Integer));
        let mut filters = record
            .filters
            .iter()
            .filter(|f| f.group == record.filter_group)
            .map(|f| f.field);
        Some(match id.written_base() {
            ids::RECORD_GETFILTER_1 | ids::FIELDREF_GETFILTER_1 => {
                filters.any(|f| Some(f) == field && (number(f) || day(f)))
            }
            ids::RECORD_GETFILTERS_1 | ids::RECORDREF_GETFILTERS_1 => filters.any(|f| number(f) || day(f)),
            ids::RECORD_GETVIEW_1 => filters.any(day),
            ids::RECORD_GETPOSITION_1 | ids::RECORDREF_GETPOSITION_1 => {
                values.is_empty() && matches!(table.keys.first().map(Vec::as_slice), Some([f]) if number(*f))
            }
            _ => false,
        })
    }
}

/// The field of a FieldRef.
fn ref_field(v: &Value) -> Option<usize> {
    match v {
        Value::Library(_, lib) => match &*lib.borrow() {
            LibraryValue::FieldRef(_, field) | LibraryValue::KeyFieldRef(_, field) => Some(*field),
            _ => None,
        },
        _ => None,
    }
}

/// Whether the builtin writes or reads a value in the region of AL's own texts, in a shape that
/// corpus-pr2908:"DOT CuScope Tests"/CultureScope_AfterOperation_Texts, _Evaluate and _Other measure. Any other shape leaves the culture, as most of the operations there do.
fn writes_in_al_region(id: BuiltinId, values: &[Value]) -> bool {
    match id {
        ids::SYSTEM_FORMATXMLNODE_1 => false,
        ids::INTEGER_TOTEXT_1
        | ids::DECIMAL_TOTEXT_1
        | ids::DATE_TOTEXT_1
        | ids::TIME_TOTEXT_1
        | ids::DATETIME_TOTEXT_1
        | ids::BOOLEAN_TOTEXT_1
        | ids::GUID_TOTEXT_1 => values.is_empty(),
        ids::SYSTEM_CALCDATE_1 | ids::SYSTEM_CALCDATE_2 => true,
        // The target, the text and the format. A text that is empty is not read.
        ids::SYSTEM_EVALUATE_1 | ids::SYSTEM_EVALUATEDATEVARIABLE_1 | ids::SYSTEM_EVALUATEBOOLEANVARIABLE_1 => {
            match values {
                [Value::Date(..), Value::Text(t), Value::Integer(1)] => !t.as_str().is_empty(),
                [
                    Value::Date(..) | Value::DateTime(_) | Value::Time(_) | Value::Boolean(_) | Value::Duration(_),
                    Value::Text(t),
                ] => !t.as_str().is_empty(),
                _ => false,
            }
        }
        ids::DIALOG_UPDATE_1 => matches!(values, [_, Value::Decimal(_)]),
        ids::TEXT_STRSUBSTNO_1 | ids::DIALOG_MESSAGE_1 => match values {
            [Value::Text(text), rest @ ..] => (1..).zip(rest).any(|(n, v)| {
                let placeholder = |mark: char| text.as_str().contains(&format!("{mark}{n}"));
                is_formatted(v) && placeholder('%')
            }),
            _ => false,
        },
        ids::XMLPORT_EXPORT_1 | ids::XMLPORT_EXPORT_2 => true,
        // A text as the content (_AfterOperation_XmlContent).
        ids::XMLELEMENT_ADD_1 => matches!(values, [Value::Text(_)]),
        ids::XMLELEMENT_CREATE_1 | ids::XMLELEMENT_CREATE_2 | ids::XMLELEMENT_CREATE_3 | ids::XMLELEMENT_CREATE_4 => {
            matches!(values, [_, _, Value::Text(_)])
        }
        _ => matches!(id.written_base(), ids::SYSTEM_FORMAT_1 | ids::SYSTEM_FORMAT_2),
    }
}

/// A value that a placeholder writes in AL's region: each kind the probe has there but Text, Code and Char.
fn is_formatted(v: &Value) -> bool {
    matches!(
        v,
        Value::Integer(_)
            | Value::Decimal(_)
            | Value::Boolean(_)
            | Value::Date(..)
            | Value::Guid(_)
            | Value::Option(..)
            | Value::Enum(..)
    )
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn an_operation_puts_the_region_back_only_in_a_measured_shape() {
        let text = |t: &str| Value::Text(t.into());
        for (id, values, back) in [
            (ids::SYSTEM_FORMAT_1, vec![text("a")], true),
            (ids::DATE_TOTEXT_1, vec![], true),
            (ids::DATE_TOTEXT_1, vec![Value::Boolean(true)], false),
            (ids::TEXT_STRSUBSTNO_1, vec![text("%1"), Value::Integer(1)], true),
            (
                ids::TEXT_STRSUBSTNO_1,
                vec![text("%1 %2"), Value::Integer(1), text("a")],
                true,
            ),
            (ids::TEXT_STRSUBSTNO_1, vec![text("a"), Value::Integer(1)], false),
            (ids::TEXT_STRSUBSTNO_1, vec![text("%1"), text("a")], false),
            (ids::SYSTEM_EVALUATE_1, vec![Value::Boolean(true), text("x")], true),
            (ids::SYSTEM_EVALUATE_1, vec![Value::Integer(1), text("5")], false),
            (
                ids::SYSTEM_EVALUATEDATEVARIABLE_1,
                vec![Value::Date(0, false), text("")],
                false,
            ),
            (
                ids::SYSTEM_EVALUATEDATEVARIABLE_1,
                vec![Value::Date(0, false), text("a"), Value::Integer(9)],
                false,
            ),
            (ids::RECORD_COUNT_1, vec![], false),
        ] {
            assert_eq!(writes_in_al_region(id, &values), back, "{id} {values:?}");
        }
    }

    #[test]
    fn an_entry_counts_for_its_call_and_goes_with_it() {
        let mut entries = vec![(3, 'a'), (5, 'b')];
        put(&mut entries, |call| call < 7, 7, Some('c'));
        assert_eq!(entries, [(3, 'a'), (5, 'b'), (7, 'c')]);
        put(&mut entries, |call| call == 3, 3, Some('d'));
        assert_eq!(entries, [(3, 'd')]);
        assert_eq!((of(&entries, 3), of(&entries, 5)), (Some('d'), None));
    }
}
