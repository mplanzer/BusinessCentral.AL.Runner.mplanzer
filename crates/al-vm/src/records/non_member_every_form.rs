//! `SetFilter` under GlobalLanguage 1033 with a value that is no member, in the cells corpus PR 2879 measured
//! (OptionEnumTextConversion.al, the `Filter_Unknown` tests; assumption `option-caption-filter`) and
//! `option_filter_error.rs` and `enum_filter_error.rs` do not answer: every field kind of the tests (an Option with and without
//! OptionCaption, with and without a blank first member, an Enum with any ordinals and an enumextension of the same app)
//! rejects the same texts with the same error, through Record.SetFilter and FieldRef.SetFilter.
//!
//! Entry point: `assumed_non_member_error` (by `non_member_filter.rs`).

use super::non_member_filter::{Form, NonMemberCall, plain, starts_a_member};
use super::*;
use al_builtins::assumptions::{Assumption, assume};
use al_builtins::filter::{ENUM_NOT_MEMBER, OPTION_NEGATIVE, OPTION_NOT_MEMBER, words_of_letters};

/// The members of a field of a measured kind.
struct Members {
    names: Vec<String>,
    /// What the error lists: the captions, or the names of members without one.
    shown: Vec<String>,
}

impl Session {
    /// BC's error for the filter text of `call` on field `pos`, whose parse gave `e` (`None`: the parser takes the text): a word
    /// or words of letters alone, after `<>`, after a member and `|`, and before `..` and a member; `-1` alone; and the quoted
    /// blank `' '` on a field without a blank member.
    pub(super) fn assumed_non_member_error(
        &self,
        call: &NonMemberCall,
        t: &TableDef,
        pos: usize,
        e: Option<&str>,
    ) -> Option<Signal> {
        if !((call.record || call.plain_fieldref) && self.global_language() == 1033 && t.fields[pos].stored) {
            return None;
        }
        let word = e.and_then(|e| {
            [OPTION_NOT_MEMBER, ENUM_NOT_MEMBER]
                .iter()
                .find_map(|prefix| e.strip_prefix(prefix))
                .filter(|word| words_of_letters(word))
        });
        let negative = call.text == "-1" && e.is_none_or(|e| e.starts_with(OPTION_NEGATIVE));
        let blank = call.text == "' '" && e.is_some();
        if word.is_none() && !negative && !blank {
            return None;
        }
        let Members { names, shown } = self.members_of_measured_kind(t, pos)?;
        let value = match word {
            Some(word) => {
                // The tests write the member as the field shows it.
                let member = |x: &str| shown.iter().any(|m| !m.trim().is_empty() && m == x);
                Form::of(call.text, word, &member)?;
                if starts_a_member(word, &names, &shown) {
                    return None;
                }
                word
            }
            None if negative => "-1",
            None if names.iter().all(|m| !m.trim().is_empty()) => " ",
            None => return None,
        };
        let error = self.not_an_option_error(t, pos, call.text, value, &shown)?;
        assume(Assumption::OptionCaptionFilter);
        Some(error)
    }

    /// The members of field `pos` when the field and its members are of a kind the tests have; `None` for every other field.
    fn members_of_measured_kind(&self, t: &TableDef, pos: usize) -> Option<Members> {
        if !self.measured_field(t, pos) {
            return None;
        }
        // A blank member stands first and shows a blank; every other text is plain.
        let measured = |texts: &[String], blank_first: bool| {
            texts
                .iter()
                .enumerate()
                .all(|(i, m)| plain(m) || (blank_first && i == 0 && m.trim().is_empty()))
        };
        match &t.fields[pos].ty {
            RtType::Option(names) => {
                let shown = if self.option_without_captions(t, pos) {
                    names.to_vec()
                } else {
                    self.measured_option_captions(t, pos)?.0.to_vec()
                };
                (measured(names, true) && measured(&shown, true)).then(|| Members {
                    names: names.to_vec(),
                    shown,
                })
            }
            RtType::Enum(id) => {
                let objects = &self.engine.program.objects;
                let (table, o) = (&objects[t.object as usize], &objects[*id as usize]);
                let own_extensions = objects
                    .heads()
                    .iter()
                    .filter(|x| x.kind == al_ir::ObjKind::EnumExtension && x.extends_id == o.id)
                    .all(|x| x.app == o.app);
                if table.app != o.app || !own_extensions || !self.enum_ml_captions(*id, None).ok()?.is_empty() {
                    return None;
                }
                let (_, mut members) = self.members_of_field(t, pos).ok()??;
                self.enum_list_order(*id, &mut members, |m| m.0, None);
                if members
                    .iter()
                    .any(|(_, name, _)| self.has_enum_value_translation(*id, name))
                {
                    return None;
                }
                let (names, shown): (Vec<_>, Vec<_>) = members.into_iter().map(|(_, n, c)| (n, c)).unzip();
                (measured(&names, false) && measured(&shown, false)).then_some(Members { names, shown })
            }
            _ => None,
        }
    }
}
