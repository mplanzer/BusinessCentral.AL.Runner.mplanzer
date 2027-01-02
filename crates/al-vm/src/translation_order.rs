//! Which translation file gives a text: the one owner of the order in which BC asks the files of an app, and of the question
//! whether a unit counts (assumption `xliff-file-order`).
//!
//! The file of the language's culture, then the file of its primary language (de-DE under 3079), then the en-US file, in every
//! language, also in 1033; else the source text. A file for another region never gives a text. The file of a neutral language
//! (`de`, `en`) is a second file of the family's primary culture and is asked before it, for a caption only. A file whose `original`
//! is not the app's name is asked before both ([`steps`]). A unit that does not count
//! ([`Step::counts`]) is passed over, and the next file is asked. A unit that repeats the source counts and ends the search.
//! Entry points: [`Session::app_translation`] asks the files of the language in force, `Session::enu_without_unit`
//! (`caption_in_force.rs`) the en-US file after it, [`Session::text_in_force`] both.
//!
//! `Session::culture_unit` is the same question for one culture, for a query column, whose order has CaptionML entries in between.

use super::*;
use crate::translations::{consulted_file, dropped_of_language, family, unit_text};
use al_builtins::assumptions::{Assumption, assume};

/// What reads a text: a Label passes over the file of a neutral language ([`steps`]).
#[derive(Clone, Copy, PartialEq, Eq)]
pub(crate) enum TextKind {
    Caption,
    Label,
}

/// A text of an app that its translation files may translate.
#[derive(Clone, Copy)]
pub(crate) struct AppText<'a> {
    /// The app whose files are asked.
    pub(crate) app: usize,
    /// The XLIFF id of its unit.
    pub(crate) xliff: &'a str,
    /// The text the source declares; `None` where it declares none (the caption of a field without `Caption`), or where the
    /// caller does not know it. Every `<source>` counts then.
    pub(crate) declared: Option<&'a str>,
    pub(crate) kind: TextKind,
}

impl<'a> AppText<'a> {
    /// A caption (or an OptionCaption) declared as `declared`.
    pub(crate) fn caption(app: usize, xliff: &'a str, declared: Option<&'a str>) -> Self {
        AppText {
            app,
            xliff,
            declared,
            kind: TextKind::Caption,
        }
    }
}

/// The culture whose file is pinned to give the units of another culture of its language that has no file of its own: the
/// nl-NL file under nl-BE (corpus:"LT TA Xliff Tests"/TA_Enum_Format_And_Evaluate, corpus:"LT TA Xliff Tests"/TA_Label_Text).
/// Every other primary language carries the assumption.
const PINNED_PRIMARY: &str = "nl-NL";

/// Which of the files of one culture a step of the order asks.
#[derive(Clone, Copy, PartialEq, Eq)]
enum FileOf {
    /// The file whose `original` is not the name of the app that ships it: every unit with a text counts.
    AnotherApp,
    /// The file of the neutral language, whatever its `original`.
    Neutral,
    /// The file whose `original` is the name of the app.
    OwnApp,
}

/// One step of the order: the files of one culture that it asks.
pub(crate) struct Step {
    culture: String,
    of: FileOf,
}

impl Step {
    /// Whether the step asks files of `culture`: what the head of a file tells without its body.
    pub(crate) fn is_for(&self, culture: &str) -> bool {
        culture.eq_ignore_ascii_case(&self.culture)
    }

    /// Whether the step asks file `f` of app `a`.
    pub(crate) fn asks(&self, a: &al_ir::AppInfo, f: &al_ir::TranslationFile) -> bool {
        self.is_for(&f.target_language)
            && (self.of == FileOf::Neutral || (self.of == FileOf::OwnApp) == f.written_for(&a.name))
    }

    /// Whether the unit of `t` in file `f`, which the step asks, counts: it [`is_current`], or the file was written for another
    /// app. `Err`: a unit that is not current in an irregular file, where a later unit with the same id may count (not pinned).
    pub(crate) fn counts(
        &self,
        a: &al_ir::AppInfo,
        f: &al_ir::TranslationFile,
        t: &AppText<'_>,
    ) -> Result<bool, String> {
        if f.any_target(&a.name, t.xliff).is_none() {
            return Ok(false);
        }
        if is_current(f, t) {
            return Ok(true);
        }
        if f.irregular && (self.of == FileOf::AnotherApp || f.has_translate(t.xliff)) {
            return Err(format!(
                "the outdated unit {} of translation file {}, whose body is irregular (not pinned)",
                t.xliff, f.name
            ));
        }
        Ok(self.of == FileOf::AnotherApp)
    }
}

/// Whether file `f` has a unit for `t` with `translate="yes"`, a target, and the text the app declares as its `<source>`.
fn is_current(f: &al_ir::TranslationFile, t: &AppText<'_>) -> bool {
    let source = |d: &str| d.is_empty() || f.has_source(t.xliff, d);
    f.unit(t.xliff).is_some() && f.has_translate(t.xliff) && t.declared.is_none_or(source)
}

/// The text of `t` in file `f`, in which its unit counts.
pub(crate) fn text_of(
    a: &al_ir::AppInfo,
    f: &al_ir::TranslationFile,
    t: &AppText<'_>,
) -> Result<Option<String>, String> {
    match f.unit(t.xliff) {
        None => Ok(f.any_target(&a.name, t.xliff).map(str::to_string)),
        unit => unit_text(unit),
    }
}

/// The text that the files of a language give, and whether the corpus pins this way to find it.
struct OfLanguage {
    text: Option<String>,
    pinned: bool,
}

/// The neutral language whose file is a second file of `culture`: `nl` for nl-NL, `pt` for pt-BR, `en` for en-US. Only the
/// culture of a primary language has one.
fn neutral_of(culture: &str) -> Option<String> {
    crate::platform::is_primary_culture(culture).then(|| family(culture))
}

/// The steps that ask the files of `culture`, each before the next: the file written for another app, the neutral language's (for
/// a caption only), the app's own.
pub(crate) fn steps(culture: &str, kind: TextKind) -> impl Iterator<Item = Step> {
    let neutral = neutral_of(culture).filter(|_| kind == TextKind::Caption);
    let step = |culture: &str, of| Step {
        culture: culture.to_string(),
        of,
    };
    [
        Some(step(culture, FileOf::AnotherApp)),
        neutral.map(|n| step(&n, FileOf::Neutral)),
        Some(step(culture, FileOf::OwnApp)),
    ]
    .into_iter()
    .flatten()
}

/// Whether `head` is a file of Chinese without a region. BC places these by another rule than the other neutral files (`zh` is
/// read under 2052, `zh-Hant` under 3076, neither under 1028), so a caption they may give is refused.
fn unplaced_neutral(head: &al_ir::TranslationFile) -> bool {
    ["zh", "zh-Hans", "zh-Hant", "zh-CHS", "zh-CHT"]
        .iter()
        .any(|n| n.eq_ignore_ascii_case(&head.target_language))
}

/// The text that the files of app `a` for `culture`, and then for its primary language `primary`, give. `Err` says why the read is
/// refused: a file that could not be read, two files for one culture (AL's compiler rejects them, AL1084), or a file the
/// order does not place.
fn of_language(
    a: &al_ir::AppInfo,
    culture: &str,
    primary: Option<&str>,
    t: &AppText<'_>,
) -> Result<OfLanguage, String> {
    let of_the_language = |l: &str| family(l) == family(culture) || primary.is_some_and(|p| family(l) == family(p));
    let mut files = Vec::new();
    let (mut lost, mut own_dropped) = (false, false);
    for (i, head) in a.translation_heads().iter().enumerate() {
        if dropped_of_language(a, i, culture) {
            lost |= a.translation_file(i).lost(t.xliff).is_some();
            own_dropped |= head.target_language.eq_ignore_ascii_case(culture);
        } else if head.error.is_some() || of_the_language(&head.target_language) {
            let file = consulted_file(a, i, t.xliff);
            if let Some(why) = &file.error {
                return Err(format!("the translation file {} could not be read: {why}", file.name));
            }
            if t.kind == TextKind::Caption && unplaced_neutral(head) && file.any_target(&a.name, t.xliff).is_some() {
                return Err(format!("the file for {} (not pinned)", head.target_language));
            }
            files.push(file);
        }
    }
    let own_file = (files.iter()).any(|f| f.target_language.eq_ignore_ascii_case(culture));
    let units = files
        .iter()
        .filter(|f| f.any_target(&a.name, t.xliff).is_some())
        .count();
    let cultures = [Some(culture), primary.filter(|p| !p.eq_ignore_ascii_case(culture))];
    for step in cultures.into_iter().flatten().flat_map(|c| steps(c, t.kind)) {
        let mut found = None;
        for f in files.iter().filter(|f| step.asks(a, f)) {
            if step.counts(a, f, t)? && found.replace(f).is_some() {
                return Err(format!(
                    "the unit in two translation files for {} (not pinned)",
                    step.culture
                ));
            }
        }
        if let Some(f) = found {
            let pinned = step.culture == culture || !own_file && step.culture.eq_ignore_ascii_case(PINNED_PRIMARY);
            return Ok(OfLanguage {
                text: text_of(a, f, t)?,
                pinned: pinned && is_current(f, t) && units == 1 && !lost && !own_dropped,
            });
        }
    }
    // A unit that is passed over and repeats the source changes nothing.
    let same = |f: &al_ir::TranslationFile| f.target(t.xliff).is_none_or(|text| Some(text) == t.declared);
    Ok(OfLanguage {
        text: None,
        pinned: !lost && files.iter().all(|f| same(f)),
    })
}

impl Session {
    /// The entry that an answer of the files of app `a` rests on where the corpus does not pin it: a file BC drops among them, or
    /// the order of regular files.
    pub(crate) fn file_order_assumption(&self, a: &al_ir::AppInfo) -> Assumption {
        let language = al_builtins::format::FormatCtx::language(self);
        let culture = crate::platform::culture_name(language).unwrap_or_default();
        match (0..a.translation_heads().len()).any(|i| dropped_of_language(a, i, culture)) {
            true => Assumption::XliffIrregularBody,
            false => Assumption::XliffFileOrder,
        }
    }

    /// The text that the files of the language in force give for `t`: `Ok(None)` when none of them does (the en-US file is
    /// asked next, `Session::enu_without_unit`), `Err` the reason the read is refused. In 1033 and for an app without a
    /// translation file there is no such file. corpus:"LT TA Xliff Tests": TA_Enum_Format_And_Evaluate, TA_Label_Text and
    /// TA_Captions_And_Options under 1043, TA_Captions_Language_Without_File under 1031; al-runner issue 5772. The files come
    /// from an app folder or, read on the first ask, from a package (`al_ir::AppInfo::translation_heads`). Refused: an app
    /// whose files cannot be listed (a wrapper package), and what [`of_language`] refuses. A unit's state is read by [`unit_text`].
    pub(crate) fn app_translation(&self, t: &AppText<'_>, what: &dyn Fn() -> String) -> Result<Option<String>, String> {
        if al_builtins::format::FormatCtx::language(self) == 1033 {
            return Ok(None);
        }
        self.app_unit(t, what)
    }

    /// [`Self::app_translation`] that reads the file of 1033 too.
    pub(crate) fn app_unit(&self, t: &AppText<'_>, what: &dyn Fn() -> String) -> Result<Option<String>, String> {
        let language = al_builtins::format::FormatCtx::language(self);
        let Some(a) = self.engine.program.apps.get(t.app).filter(|a| a.translations) else {
            return Ok(None);
        };
        let refuse = |why: &str| {
            format!(
                "translations are not supported: {} under GlobalLanguage {language} ({why})",
                what()
            )
        };
        if a.translation_heads().is_empty() {
            return Err(refuse("the app ships a translation file"));
        }
        let [own, primary] = crate::platform::language_names(language).map(|n| n.map(|(_, culture)| culture));
        let Some(culture) = own else {
            return Err(refuse("the language's culture is not known"));
        };
        let found = of_language(a, culture, primary, t).map_err(|why| refuse(&why))?;
        if !found.pinned {
            assume(self.file_order_assumption(a));
        }
        Ok(found.text)
    }

    /// The text `t` in the language in force: the files of the language, then the en-US file. `Ok(None)` for the source.
    pub(crate) fn text_in_force(&self, t: &AppText<'_>, what: &dyn Fn() -> String) -> Result<Option<String>, String> {
        let text = self.app_translation(t, what)?;
        Ok(text.or_else(|| self.enu_without_unit(t)))
    }

    /// A Label of app `app` whose XLIFF unit is `xliff` and whose source text is `source`, in the language in force
    /// (`System.TranslatedText#1` with an id).
    pub(crate) fn translated_label(
        &self,
        app: &str,
        what: &str,
        xliff: &str,
        source: &str,
    ) -> Result<Option<String>, Signal> {
        let apps = &self.engine.program.apps;
        let Some(app) = apps.iter().position(|a| a.id.eq_ignore_ascii_case(app)) else {
            return Ok(None);
        };
        let label = AppText {
            app,
            xliff,
            declared: Some(source),
            kind: TextKind::Label,
        };
        self.text_in_force(&label, &|| what.to_string())
            .map_err(Signal::unsupported)
    }
}
