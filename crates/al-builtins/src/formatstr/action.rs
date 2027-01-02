//! `Format` of a value of type Action with a format string, and the error of a standard format number the type lacks. Pinned
//! by corpus "DTY Action Values Tests" (assumption `action-option-values`):
//! - five codes are served: `<Standard Format,N>` writes the text of `Format(Value, 0, N)`; `<Filler Character,c>`,
//!   `<Precision,a:b>`, `<Comma,c>` and `<1000Character,c>` write nothing (FormatString_ServedStrings). A name is read in any
//!   case and may be cut short anywhere, the first of the five that it begins counts: `<S,0>`, `<F,*>`, `<,0>`
//!   (FormatString_SpellingsOfTheServedCodes, FormatString_ShortNamesOfTheServedCodes);
//! - every other code, one of the five without its argument or with one it does not read, and a `<` without `>` raise the
//!   invalid-format error (FormatString_Codes_Raise, FormatString_CodesBesideOthers_Raise, FormatString_IncompleteCodes_Raise);
//! - the text is padded on the right to a positive length and cut to it, a negative length only cuts (FormatString_Lengths).
//!
//! An Option an app declares has its own rules (`option_number`, `filler`).

use super::INVALID_FORMAT_MARK;
use crate::assumptions::{Assumption, assume};
use crate::format::{FormatCtx, FormatFail, no_such_format, option_text};
use std::sync::Arc;

enum Code {
    /// `<Standard Format,N>`.
    Standard(i32),
    /// A code that writes nothing.
    Silent,
}

enum Unread {
    Invalid,
    Unmeasured,
}

/// The codes served, in the order a short name is looked up.
const NAMES: [&str; 5] = [
    "Standard Format",
    "Filler Character",
    "Precision",
    "Comma",
    "1000Character",
];

fn read_code(text: &str) -> Result<Code, Unread> {
    let (name, argument) = text.split_once(',').ok_or(Unread::Invalid)?;
    let served = NAMES
        .iter()
        .position(|n| {
            n.get(..name.len())
                .is_some_and(|start| start.eq_ignore_ascii_case(name))
        })
        .ok_or(Unread::Invalid)?;
    match served {
        0 => {
            use std::num::IntErrorKind::{NegOverflow, PosOverflow};
            match argument.trim_matches(' ').parse::<i32>() {
                Ok(n @ 0..=10) => Ok(Code::Standard(n)),
                // A negative number raises an overflow error of the platform, which no test pins.
                Ok(_) => Err(Unread::Unmeasured),
                Err(e) if matches!(e.kind(), PosOverflow | NegOverflow) => Err(Unread::Unmeasured),
                Err(_) => Err(Unread::Invalid),
            }
        }
        2 => precision(argument).map(|()| Code::Silent),
        _ if argument.chars().count() == 1 => Ok(Code::Silent),
        _ => Err(Unread::Invalid),
    }
}

/// `a:b`, `a`, `:b` and `a:` are read; a third part, a letter and the empty argument are not.
fn precision(argument: &str) -> Result<(), Unread> {
    let parts: Vec<&str> = argument.split(':').map(|p| p.trim_matches(' ')).collect();
    if parts.iter().all(|p| p.is_empty()) && parts.len() == 2 {
        return Err(Unread::Unmeasured);
    }
    let read = |p: &&str| p.bytes().all(|b| b.is_ascii_digit());
    if argument.is_empty() || parts.len() > 2 || !parts.iter().all(read) {
        return Err(Unread::Invalid);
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
            unread = Some(Unread::Invalid);
            break;
        };
        match read_code(code) {
            Ok(code) => codes.push(code),
            Err(Unread::Invalid) => unread = Some(Unread::Invalid),
            Err(Unread::Unmeasured) => unread = unread.or(Some(Unread::Unmeasured)),
        }
        rest = next;
    }
    let missing = codes.iter().find_map(|c| match c {
        Code::Standard(n) if !exists(*n) => Some(*n),
        _ => None,
    });
    match (unread, missing) {
        (Some(Unread::Invalid), None) => {
            assume(Assumption::ActionOptionValues);
            return Err(format!("{INVALID_FORMAT_MARK}{template}"));
        }
        // The platform names no type here: 'None' (corpus "DTY Action Values Tests"/FormatString_StandardFormatThatDoesNotExist_NamesNoType).
        (None, Some(n)) if codes.len() == 1 && literals == [""] && rest.is_empty() => {
            return Err(super::fail(no_standard_format(n, "None", ctx.language())));
        }
        (None, None) => {}
        _ => return Err(format!("Format of an Action with '{template}' (not pinned)")),
    }
    assume(Assumption::ActionOptionValues);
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

/// `text` cut to the length, and padded on the right to a positive one.
pub(crate) fn in_length(text: String, length: i32) -> String {
    let width = length.unsigned_abs() as usize;
    match length {
        0 => text,
        1.. => format!("{:<width$}", text.chars().take(width).collect::<String>()),
        _ => text.chars().take(width).collect(),
    }
}

/// Whether an Action has the standard format `n`.
pub(crate) fn exists(n: i32) -> bool {
    matches!(n, 0 | 1 | 2 | 9)
}

/// The error of a standard format number an Action lacks; `ty` is the type the platform names (corpus "DTY Action Values Tests"/
/// Format_StandardNumbersThatDoNotExist_Raise, Format_StandardNumberThatDoesNotExist_German).
pub(crate) fn no_standard_format(n: i32, ty: &str, language: i32) -> FormatFail {
    assume(Assumption::ActionOptionValues);
    let code = "InvalidStandardFormat";
    let message = match language {
        1033 => return no_such_format(n, ty),
        1031 => format!("Die Standardformatnummer {n} ist für den Typ '{ty}' nicht vorhanden."),
        _ => {
            crate::native::unpinned_text_error(
                code,
                "the error of a standard format number an Action lacks in a language other than English and German",
            )
            .message
        }
    };
    FormatFail::Error {
        message,
        code: code.into(),
    }
}
