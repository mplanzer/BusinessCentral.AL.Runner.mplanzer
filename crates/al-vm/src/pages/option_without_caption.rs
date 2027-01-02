//! What a TestPage control bound to an Option or an Enum answers when its number has no caption to show: no member, a member
//! without a name, or an empty caption in the OptionCaption (al-runner issue 11458).
//!
//! Measured by corpus-pr3360:"TP Option Without Member" on table fields, page variables, a procedure, an extension control, a list and
//! a request page: Value shows the number, AsInteger and AsDecimal answer 0, AsBoolean false, AsDate and AsTime blank, AsDateTime
//! raises what no AL code catches, and AssertEquals passes for its text and for every number without a caption. A number with a caption answers AsDate by
//! the rule of any whole number (`control_as::date_of`). Entry points: `number_shown` (by `control_text_for`), `option_control_as`
//! (by `control_as`), `option_type_for_number` (by `control_assert_equals`). A control in a cuegroup shows its number by
//! its own rule and answers AsDate as one with a caption.

use super::*;
use al_builtins::assumptions::{Assumption, assume};
use al_builtins::pagefmt::ControlFormat;

impl Session {
    /// Whether the number of the Option or Enum `v` has a caption control `idx` can show; `None` for a control no cell measures.
    fn option_has_caption(&self, st: &St, idx: usize, v: &Value, f: &ControlFormat) -> Result<Option<bool>, Signal> {
        if self.in_cue_group(st, idx) {
            return Ok(None);
        }
        // The caption is the entry of the control's OptionCaption at the position of the value (`Card_EnumCtlCap_3_Reads`, `_999_Reads`).
        if let Value::Enum(id, n) = v
            && let Some((list, from_control)) = self.enum_option_list(st, idx, *id)?
        {
            let at = self.engine().program.objects[*id as usize]
                .enum_values
                .iter()
                .position(|(v, _)| v == n);
            return Ok(from_control.then(|| at.and_then(|p| list.get(p)).is_some_and(|c| !c.is_empty())));
        }
        let named = |list: &[String], n: i32| {
            usize::try_from(n)
                .ok()
                .and_then(|n| list.get(n))
                .is_some_and(|c| !c.is_empty())
        };
        Ok(match v {
            Value::Option(n, members) => {
                Some(named(members, *n) && f.option_captions.as_ref().is_none_or(|c| named(c, *n)))
            }
            Value::Enum(id, n) => {
                let engine = self.engine();
                let o = &engine.program.objects[*id as usize];
                let of = |list: &[(i32, String)]| list.iter().find(|(v, _)| v == n).map(|(_, c)| !c.is_empty());
                Some(of(&o.enum_captions).or_else(|| of(&o.enum_values)).unwrap_or(false))
            }
            _ => None,
        })
    }

    /// The text of control `idx`, `text`, or the number of `v` when it has no caption (`Card_OptField_3_Reads` `3`,
    /// `Card_OptCtlShort_2_Reads` `2`, `Card_EnumSpace_2_Reads` `2`).
    pub(super) fn number_shown(
        &self,
        st: &St,
        idx: usize,
        v: &Value,
        f: &ControlFormat,
        text: String,
    ) -> Result<String, Signal> {
        let (Value::Option(n, _) | Value::Enum(_, n)) = v else {
            return Ok(text);
        };
        let number = n.to_string();
        let has_caption = self.option_has_caption(st, idx, v, f)?;
        // BlankZero blanks the number 0 and every number without a caption (`Card_OptZero_0_Reads`, `_3_Reads`).
        let blank = f.blank_zero && has_caption.is_some() && (*n == 0 || has_caption == Some(false));
        let shown = match has_caption {
            _ if blank => String::new(),
            Some(false) => number,
            _ => return Ok(text),
        };
        if shown == text {
            return Ok(text);
        }
        assume(Assumption::TestPageOptionWithoutCaption);
        Ok(shown)
    }

    /// The number an Enum control shows for `ordinal` past the end of its OptionCaption (`Card_EnumCtlCap_5_Reads` `5`).
    pub(super) fn number_past_enum_list(ordinal: i32) -> String {
        assume(Assumption::TestPageOptionWithoutCaption);
        ordinal.to_string()
    }

    /// What the As* method of type `to` answers for the Option or Enum `v` of control `idx`; `None`: the answer of any whole number.
    pub(super) fn option_control_as(
        &mut self,
        st: &St,
        idx: usize,
        v: &Value,
        to: &RtType,
    ) -> Result<Option<Value>, Signal> {
        let (Value::Option(n, _) | Value::Enum(_, n)) = v else {
            return Ok(None);
        };
        let f = self.control_format_for(st, idx, super::auto_format_writer_cell::ControlRead::Other)?;
        // In a cuegroup every number answers AsDate as one with a caption does (`Card_OptCue_999_Reads`).
        let has_caption = self
            .option_has_caption(st, idx, v, &f)?
            .or(self.in_cue_group(st, idx).then_some(true));
        match (has_caption, to) {
            // `Card_OptField_999_AsDateTime`.
            (Some(false), RtType::DateTime) => Err(super::control_as::uncatchable("AsDateTime")),
            (Some(false), _) => {
                assume(Assumption::TestPageOptionWithoutCaption);
                Ok(Some(Value::default_for(to)))
            }
            // `Card_OptField_2_Reads` 0001-01-02, `_4_Reads` DateInvalid, `Card_EnumField_737_Reads`, `_1000_Reads`. The numbers
            // `control_value_as` answers itself stay there.
            (Some(true), RtType::Date) if !matches!((v, n), (_, 0) | (Value::Option(..), 1) | (Value::Enum(..), 5)) => {
                assume(Assumption::TestPageOptionWithoutCaption);
                super::control_as::date_of(i64::from(*n)).map(Some)
            }
            _ => Ok(None),
        }
    }

    /// The texts AssertEquals of `expected` compares on control `idx`, which holds `actual`, where they are not `texts`, the expected
    /// and the shown one:
    /// - in a cuegroup an Integer and a text are compared with the number (`Card_OptCue_0_Reads`, `Card_EnumCue_1_Reads`);
    /// - elsewhere an Integer without a caption equals every number without one (`Card_OptField_5_Reads`: 6 equals 5;
    ///   `Card_OptCtlNone_999_Reads`: 0 equals 999), but with BlankZero, where it is compared with the
    ///   blank the control shows (`Card_OptZero_5_Reads`).
    pub(super) fn option_texts_compared(
        &mut self,
        st: &St,
        idx: usize,
        actual: &Value,
        expected: &Value,
        texts: (String, String),
    ) -> Result<(String, String), Signal> {
        let (Value::Option(n, _) | Value::Enum(_, n)) = actual else {
            return Ok(texts);
        };
        // HideValue shows nothing and passes for every Integer (`Card_OptHide_4_Reads`), as before.
        if page_of(&self.engine(), st).controls[idx].prop("hidevalue").is_some() {
            return Ok(texts);
        }
        let compared = match (actual, expected) {
            (_, Value::Integer(e)) if self.in_cue_group(st, idx) => (e.to_string(), n.to_string()),
            (_, Value::Text(t)) if self.in_cue_group(st, idx) => (t.to_string(), n.to_string()),
            (_, Value::Integer(e)) => {
                let f = self.control_format_for(st, idx, super::auto_format_writer_cell::ControlRead::Other)?;
                let other = match actual {
                    Value::Enum(id, _) => Value::Enum(*id, *e),
                    Value::Option(_, members) => Value::Option(*e, members.clone()),
                    _ => return Ok(texts),
                };
                let none = Some(false);
                if self.option_has_caption(st, idx, &other, &f)? != none {
                    return Ok(texts);
                }
                match f.blank_zero {
                    true if *e != 0 => (e.to_string(), texts.1.clone()),
                    false if self.option_has_caption(st, idx, actual, &f)? == none => {
                        (texts.1.clone(), texts.1.clone())
                    }
                    _ => return Ok(texts),
                }
            }
            _ => return Ok(texts),
        };
        if compared != texts {
            assume(Assumption::TestPageOptionWithoutCaption);
        }
        Ok(compared)
    }

    /// The type AssertEquals converts the Integer `expected` to on a control bound to an expression that gives the Option or Enum
    /// `shown` (`Card_OptCall_1_Reads`: the number 1 equals, its text does not).
    pub(super) fn option_type_for_number(shown: &Value, expected: &Value) -> Option<RtType> {
        let ty = match (shown, expected) {
            (Value::Option(_, members), Value::Integer(_)) => RtType::Option(members.clone()),
            (Value::Enum(id, _), Value::Integer(_)) => RtType::Enum(*id),
            _ => return None,
        };
        assume(Assumption::TestPageOptionWithoutCaption);
        Some(ty)
    }
}
