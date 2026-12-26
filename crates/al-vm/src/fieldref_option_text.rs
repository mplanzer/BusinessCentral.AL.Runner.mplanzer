//! A text given to `FieldRef.Validate` or `FieldRef.Value :=` of an Option or Enum field, in the cells corpus PR 2879 measured
//! (OptionEnumTextConversion.al, the `EveryText` tests). A text never names a member there: the member's name or caption, a
//! word, blanks and a member name behind a blank all raise the Evaluate error of an Option, in English and in German
//! (GlobalLanguage 1031, Validate only). `-1` is that ordinal. The cells [`pinned`]
//! names are clean, the others rest on assumption `fieldref-option-text`. Every other text and language keeps main's path.
//!
//! Entry point: `fieldref_option_text`.

use crate::Session;
use al_builtins::assumptions::{Assumption, assume};
use al_builtins::native::Signal;
use al_builtins::value::{RtType, Value};
use al_data::TableDef;

/// The characters of the measured texts that are no number.
pub(crate) fn letters_and_blanks(s: &str) -> bool {
    !s.is_empty() && s.bytes().all(|b| b.is_ascii_alphabetic() || b == b' ')
}

impl Session {
    /// What the text `s` gives in the field at `pos` (`validate`: `FieldRef.Validate`, else `FieldRef.Value :=`); `None` for
    /// a shape the probe does not measure. A text that is no number keeps its pinned path in `FieldRef.Value :=` of an Option
    /// field (`fieldref_value_into`). `text`: the argument is written as a Text, as in the probe; a Variant, a Code and
    /// `Record.Validate` of a Variant keep the cells main serves (English: a member's name or caption, `-1` through Validate
    /// into an Option field).
    pub(crate) fn fieldref_option_text(
        &self,
        t: &TableDef,
        pos: usize,
        s: &str,
        validate: bool,
        text: bool,
    ) -> Result<Option<Result<Value, Signal>>, Signal> {
        let ty = &t.fields[pos].ty;
        let option = matches!(ty, RtType::Option(_));
        let german = match al_builtins::format::FormatCtx::language(self) {
            1033 => false,
            // Measured through Validate on an Enum field and on an Option field with captions and a blank first member.
            1031 if text && validate && (!option || self.captioned_with_blank_member(t, pos)) => true,
            _ => return Ok(None),
        };
        if s == "-1" && (text || (option && validate)) {
            // corpus:"LT OT Validate Tests"/ValidateText_OptionField `negative`: a field with captions and a blank first member.
            if german || !validate || !self.captioned_with_blank_member(t, pos) {
                assume(Assumption::FieldrefOptionText);
            }
            return Ok(match ty {
                RtType::Option(m) => Some(Ok(Value::Option(-1, m.clone()))),
                RtType::Enum(id) => Some(Ok(Value::Enum(*id, -1))),
                _ => None,
            });
        }
        if !letters_and_blanks(s) || (option && !validate) {
            return Ok(None);
        }
        let member = self.text_names_member(t, pos, s)? == Some(true);
        // German: any single word (`Nonsense`).
        let other = text && ((german && !s.contains(' ')) || self.measured_non_member(t, pos, s)?);
        if !member && !other {
            return Ok(None);
        }
        if german || !member || !self.pinned(t, pos, s)? {
            assume(Assumption::FieldrefOptionText);
        }
        let from28 = al_builtins::assumptions::inherited_in(
            self.engine.target.as_ref(),
            al_version::member_text_into_option_evaluate_error(self.engine.target.as_ref()),
        );
        if german {
            return Ok(Some(al_builtins::fieldref_variant_cells::german_option_text_error(
                s, from28,
            )));
        }
        Ok(al_builtins::fieldref_variant_cells::text_evaluate_error(s, ty, from28).map(Err))
    }

    /// Whether `s`, which names no member, is one of the measured texts with a blank: one or two blanks, and a member name
    /// behind one blank (` Open`).
    fn measured_non_member(&self, t: &TableDef, pos: usize, s: &str) -> Result<bool, Signal> {
        if matches!(s, " " | "  ") {
            return Ok(true);
        }
        let Some(name) = s.strip_prefix(' ').filter(|n| *n == n.trim()) else {
            return Ok(false);
        };
        Ok(self
            .members_of_field(t, pos)?
            .is_some_and(|(_, members)| members.iter().any(|(_, n, _)| n == name)))
    }

    /// Whether the corpus pins the error of `s`, a text that names a member: on an Option field with captions and a blank first
    /// member in any case and also blank (corpus:"LT OT Validate Tests"/ValidateText_OptionField), on an Option field without captions and an Enum field
    /// the name or caption as written, not blank (corpus:"LT OT Validate Tests"/ValidateText_OptionFieldNoCaption, corpus:"LT OT Validate Tests"/ValidateText_EnumField,
    /// corpus:"LT OT Validate Tests"/AssignText_OptionAndEnumField).
    fn pinned(&self, t: &TableDef, pos: usize, s: &str) -> Result<bool, Signal> {
        if matches!(t.fields[pos].ty, RtType::Option(_)) && !self.option_without_captions(t, pos) {
            return Ok(self.captioned_with_blank_member(t, pos));
        }
        let as_written = self
            .members_of_field(t, pos)?
            .is_some_and(|(_, members)| members.iter().any(|(_, name, caption)| name == s || caption == s));
        Ok(as_written && !s.trim().is_empty())
    }

    /// Whether the field is the captioned one of the tests: an OptionCaption that differs from the members, and a blank first member.
    fn captioned_with_blank_member(&self, t: &TableDef, pos: usize) -> bool {
        matches!(self.measured_option_captions(t, pos), Some((_, true)))
    }

    /// Whether the text `s` names a member of the Option or Enum field at `pos` by its name or caption, in any case; `None` when
    /// the field's members are not known.
    pub(crate) fn text_names_member(&self, t: &TableDef, pos: usize, s: &str) -> Result<Option<bool>, Signal> {
        Ok(self.members_of_field(t, pos)?.map(|(_, members)| {
            members
                .iter()
                .any(|(_, name, caption)| name.eq_ignore_ascii_case(s) || caption.eq_ignore_ascii_case(s))
        }))
    }
}
