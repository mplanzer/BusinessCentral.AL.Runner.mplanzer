//! `Format` of a value of type Action with a format string, and the error of a standard format number the type lacks. Pinned
//! by corpus "DTY Action Values Tests" (assumption `action-option-values`):
//! - five codes are served: `<Standard Format,N>` writes the text of `Format(Value, 0, N)`; `<Filler Character,c>`,
//!   `<Precision,a:b>`, `<Comma,c>` and `<1000Character,c>` write nothing (FormatString_ServedStrings). A name is read in any
//!   case and may be cut short anywhere, the first of the five that it begins counts: `<S,0>`, `<F,*>`, `<,0>`
//!   (FormatString_SpellingsOfTheServedCodes, FormatString_ShortNamesOfTheServedCodes);
//! - every other code, one of the five without its argument or with one it does not read, and a `<` without `>` raise the
//!   invalid-format error, also beside a standard format that does not exist (FormatString_Codes_Raise, FormatString_CodesBesideOthers_Raise, FormatString_IncompleteCodes_Raise);
//! - the text is padded on the right to a positive length and cut to it, a negative length only cuts (FormatString_Lengths).
//!
//! An Option an app declares has its own rules (`option_number`, `filler`).

use super::INVALID_FORMAT_MARK;
use crate::assumptions::{Assumption, assume};
use crate::error_texts::Texts;
use crate::format::{FormatCtx, FormatFail, option_text};
use std::sync::Arc;

enum Code {
    /// `<Standard Format,N>`.
    Standard(i32),
    /// A code that writes nothing.
    Silent,
}

enum Unread {
    /// The argument or the name is not one the platform reads.
    Invalid,
    /// The number of `<Standard Format,N>` is no character code, which the platform reads it as.
    Overflow,
}

/// The codes served, in the order a short name is looked up.
const NAMES: [&str; 5] = [
    "Standard Format",
    "Filler Character",
    "Precision",
    "Comma",
    "1000Character",
];

use Unread::{Invalid, Overflow};

fn read_code(text: &str) -> Result<Code, Unread> {
    let (name, argument) = text.split_once(',').ok_or(Invalid)?;
    let served = NAMES
        .iter()
        .position(|n| {
            n.get(..name.len())
                .is_some_and(|start| start.eq_ignore_ascii_case(name))
        })
        .ok_or(Invalid)?;
    match served {
        0 => {
            let n: i64 = argument.trim_matches(' ').parse().map_err(|_| Invalid)?;
            match i32::try_from(n).map_err(|_| Invalid)? {
                n if u16::try_from(n).is_ok() => Ok(Code::Standard(n)),
                _ => Err(Overflow),
            }
        }
        2 => precision(argument).map(|()| Code::Silent),
        _ if argument.chars().count() == 1 => Ok(Code::Silent),
        _ => Err(Invalid),
    }
}

/// `a:b`, `a`, `:b`, `a:` and `:` are read; a third part, a letter and a blank argument are not.
fn precision(argument: &str) -> Result<(), Unread> {
    let parts: Vec<&str> = argument.split(':').map(|p| p.trim_matches(' ')).collect();
    let read = |p: &&str| p.bytes().all(|b| b.is_ascii_digit());
    if parts == [""] || parts.len() > 2 || !parts.iter().all(read) {
        return Err(Invalid);
    }
    Ok(())
}

/// `Format(Value, length, template)` of the Action with number `o`.
pub(super) fn format(
    o: i32,
    members: &Arc<[String]>,
    length: i32,
    template: &str,
    ctx: &dyn FormatCtx,
) -> Result<String, String> {
    let mut literals = Vec::new();
    let mut codes = Vec::new();
    let mut unread = None;
    let mut rest = template;
    while let Some((literal, after)) = rest.split_once('<') {
        literals.push(literal);
        let Some((code, next)) = after.split_once('>') else {
            unread = unread.or(Some(Invalid));
            break;
        };
        match read_code(code) {
            Ok(code) => codes.push(code),
            Err(e) => unread = unread.or(Some(e)),
        }
        rest = next;
    }
    assume(Assumption::ActionOptionValues);
    // The first code that is not read decides, and only then a standard format that does not exist. The platform names no type here: 'None' (corpus "DTY Action Values Tests"/
    // FormatString_StandardFormatThatDoesNotExist_NamesNoType, FormatString_EdgeArguments).
    match unread {
        Some(Invalid) => return Err(invalid_format(template, ctx)),
        Some(Overflow) => return Err(super::fail(overflow(ctx.language()))),
        None => {}
    }
    for code in &codes {
        match code {
            Code::Standard(n) if !exists(*n) => {
                return Err(super::fail(no_standard_format(*n, "None", ctx.language())));
            }
            _ => {}
        }
    }
    let mut out = String::new();
    for (literal, code) in literals.iter().zip(&codes) {
        out.push_str(literal);
        if let Code::Standard(n) = code {
            let text = option_text(&o, members, *n, 0).map_err(super::fail)?;
            out.push_str(&text);
        }
    }
    out.push_str(rest);
    Ok(in_length(out, length))
}

/// The invalid-format error in the languages Format_ErrorsInOtherLanguages measures. In English, German and a report document it
/// is the error of every type (`format_string_out`).
fn invalid_format(template: &str, ctx: &dyn FormatCtx) -> String {
    let texts = Texts {
        en: format!("An invalid field or attribute has been specified for the 'Format' property.\\\\{template}"),
        de: format!("Ein ungültiges Feld oder Attribut wurde für die Eigenschaft 'Format' angegeben.\\\\{template}"),
        fr: format!(
            "Un champ ou un attribut non valide a été spécifié pour la propriété «\u{a0}Format\u{a0}».\\\\{template}"
        ),
        nl: format!("Er is een ongeldig veld of kenmerk opgegeven voor de eigenschap Format.\\\\{template}"),
        da: format!(
            "Der er blevet angivet et ugyldigt felt eller en ugyldig attribut for egenskaben 'Format'.\\\\{template}"
        ),
    };
    match texts.of(ctx.language()) {
        Some(message) if !matches!(ctx.language(), 1031 | 1033) && !ctx.region_of_document() => {
            super::fail(FormatFail::Error {
                message,
                code: "InvalidFormatString".into(),
            })
        }
        _ => format!("{INVALID_FORMAT_MARK}{template}"),
    }
}

/// `text` cut to the length, and padded on the right to a positive one.
pub(crate) fn in_length(text: String, length: i32) -> String {
    if length == 0 {
        return text;
    }
    let width = length.unsigned_abs() as usize;
    let mut out: String = text.chars().take(width).collect();
    if length > 0 {
        out.push_str(&" ".repeat(width - out.chars().count()));
    }
    out
}

/// Whether an Action has the standard format `n`.
pub(crate) fn exists(n: i32) -> bool {
    matches!(n, 0 | 1 | 2 | 9)
}

/// The error of a standard format number an Action lacks; `ty` is the type the platform names (corpus "DTY Action Values Tests"/
/// Format_StandardNumbersThatDoNotExist_Raise, Format_StandardNumberThatDoesNotExist_German, Format_ErrorsInOtherLanguages).
pub(crate) fn no_standard_format(n: i32, ty: &str, language: i32) -> FormatFail {
    assume(Assumption::ActionOptionValues);
    let code = "InvalidStandardFormat";
    let message = Texts {
        en: format!("Standard format number {n} does not exist for the type '{ty}'."),
        de: format!("Die Standardformatnummer {n} ist für den Typ '{ty}' nicht vorhanden."),
        fr: format!("Le format standard numéro {n} n'existe pas pour le type «\u{a0}{ty}\u{a0}»."),
        nl: format!("Het standaardformaatnummer {n} is niet toegestaan voor type {ty}."),
        da: format!("Standardformatnummeret {n} findes ikke for typen '{ty}'."),
    }
    .or_unpinned(
        language,
        code,
        "the error of a standard format number an Action lacks in this language",
    );
    FormatFail::Error {
        message,
        code: code.into(),
    }
}

/// The error of a standard format number that is no character code; the text is .NET's, measured in English only.
fn overflow(language: i32) -> FormatFail {
    let code = "AL:Overflow";
    let message = match language {
        1033 => "Value was either too large or too small for a character.".to_string(),
        _ => {
            crate::native::unpinned_text_error(code, "the overflow error of a standard format number in this language")
                .message
        }
    };
    FormatFail::Error {
        message,
        code: code.into(),
    }
}
