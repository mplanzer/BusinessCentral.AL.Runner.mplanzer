//! The en-US file of an app, which BC asks for a text in every language after the files of that language
//! (`translation_order.rs`; assumptions `xliff-file-order` and, for a caption under 1031, `xliff-caption-without-unit`).
//! Entry point: `enu_without_unit`. `Format(RecordId, 0, 1)` alone never reads the unit of the language in force
//! (`record_id_caption_text`).

use super::*;
use crate::translation_order::{AppText, TextKind, counts, step_cultures};
use crate::translations::{literal_caption_only, translates_into, unit_text};
use al_builtins::assumptions::{Assumption, add_hit_bits, assume, with_marks_apart};

/// The answer of `read`, whose marks stay only where it is another text than `plain`, the caller's answer without a
/// translation file: the same text rests on no assumption.
pub(crate) fn marked_where_it_differs(plain: &str, read: impl FnOnce() -> Option<String>) -> Option<String> {
    let (text, marks) = with_marks_apart(read);
    if text.as_deref().is_some_and(|t| t != plain) {
        add_hit_bits(marks);
    }
    text
}

/// Whether app `a` has a file BC may ask for English: en-US or neutral.
pub(crate) fn ships_english(a: &al_ir::AppInfo) -> bool {
    let english = |f: &al_ir::TranslationFile| {
        ["en-US", "en"]
            .iter()
            .any(|c| f.target_language.eq_ignore_ascii_case(c))
    };
    a.translations && a.translation_heads().iter().any(english)
}

impl Session {
    /// The unit of the en-US file for `t`, for a caller that knows that no file of the language in force gives it: BC reads that
    /// file in every language, also in 1033 and in one the app ships no file of. `None`: the source stands.
    pub(crate) fn enu_without_unit(&self, t: &AppText<'_>) -> Option<String> {
        let a = self.engine.program.apps.get(t.app).filter(|a| a.translations)?;
        let text = self.enu_unit(t)?;
        if Some(text.as_str()) == t.declared {
            return None;
        }
        let german = al_builtins::format::FormatCtx::language(self) == 1031 && translates_into(a, 1031);
        assume(match self.file_order_assumption(a) {
            Assumption::XliffFileOrder if german && t.kind == TextKind::Caption => Assumption::XliffCaptionWithoutUnit,
            order => order,
        });
        Some(text)
    }

    /// [`Self::enu_without_unit`] of the literal `Caption` of object `o` (a page or a table).
    pub(crate) fn object_caption_without_unit(&self, o: &al_ir::Object) -> Option<String> {
        let source = crate::pages::unquote(literal_caption_only(o)?);
        self.enu_without_unit(&AppText::caption(
            o.app as usize,
            &object_caption_unit(o)?,
            Some(&source),
        ))
    }

    /// The target of the unit for `t` in the en-US file of its app; `None` without exactly one readable file of that culture, or
    /// without a unit that counts (`translation_order::counts`; the source text then holds). A unit that repeats the source
    /// gives that text whatever its state says, so it carries no `xliff-unit-state`. An irregular body is an assumption
    /// (`xliff-irregular-body`) only of another text.
    pub(crate) fn enu_unit(&self, t: &AppText<'_>) -> Option<String> {
        let (xliff, source) = (t.xliff, t.declared);
        let a = self.engine.program.apps.get(t.app).filter(|a| a.translations)?;
        // The file of neutral English is asked before the en-US file, for a caption.
        let file = step_cultures("en-US", t.kind).find_map(|culture| self.english_file(a, &culture, t))?;
        let text = match file.unit(xliff) {
            Some((text, _)) if Some(text) == source => return Some(text.to_string()),
            unit => unit_text(unit).ok().flatten()?,
        };
        if file.irregular {
            assume(Assumption::XliffIrregularBody);
        }
        Some(text)
    }

    /// The one file of app `a` for `culture` that BC reads, where its unit for `t` counts.
    fn english_file<'a>(
        &self,
        a: &'a al_ir::AppInfo,
        culture: &str,
        t: &AppText<'_>,
    ) -> Option<&'a al_ir::TranslationFile> {
        let heads = a.translation_heads().iter().enumerate();
        let mut of_culture = heads
            .filter(|(_, f)| f.target_language.eq_ignore_ascii_case(culture))
            .map(|(i, _)| a.translation_file(i))
            .filter(|file| {
                if file.lost(t.xliff).is_some_and(|text| Some(text) != t.declared) {
                    assume(Assumption::XliffIrregularBody);
                }
                file.dropped.is_none()
            });
        let (Some(file), None) = (of_culture.next(), of_culture.next()) else {
            return None;
        };
        (file.error.is_none() && counts(file, t.xliff, t.declared) == Ok(Some(true))).then_some(file)
    }
}

/// The XLIFF id of the `Caption` of object `o`; `None` for a kind that has no XLIFF name.
pub(crate) fn object_caption_unit(o: &al_ir::Object) -> Option<String> {
    Some(format!(
        "{} - {}",
        al_ir::xliff_part(al_ir::xliff_object_kind(o.kind)?, &o.name),
        al_ir::xliff_part("Property", "Caption")
    ))
}
