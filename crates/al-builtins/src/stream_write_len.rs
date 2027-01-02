//! `OutStream.Write(Value, Length)`, and `Write(Text)` without a Length: the bytes one write gives, per encoding
//! (al-runner issues 11695 and 11954).

use std::borrow::Cow;

use crate::assumptions::{Assumption, assume};
use crate::describe::Describe;
use crate::native::{CALL_STACK_MARK, Ctx, Signal, unsupported};
use crate::stream::{BlobRef, Encoding, invalid_stream_length, out_write, write_best_fit, write_bytes};
use crate::text::Txt;
use crate::value::Value;

/// The bytes a value of a fixed size takes, and so the only Length `Write` accepts for it (corpus:"LT Q Stream Len Int" and
/// corpus:"LT Q Stream Len Oth"; for the four types from Date on, assumption `outstream-write-fixed-length`). `None` for a Text, and for a
/// Char, which has its own writer ([`crate::stream_write_char`]).
pub(crate) fn width(v: &Value) -> Option<usize> {
    match v {
        Value::Integer(_) | Value::Boolean(_) | Value::Option(..) => Some(4),
        Value::BigInteger(_) => Some(8),
        Value::Byte(_) => Some(1),
        Value::Decimal(_) => Some(12),
        Value::Guid(_) => Some(16),
        Value::Date(..) | Value::Time(_) => Some(4),
        Value::DateTime(_) | Value::Duration(_) => Some(8),
        _ => None,
    }
}

/// `Write(Value, Length)` of a value that takes `width` bytes.
pub(crate) fn fixed(
    c: &mut dyn Ctx,
    r: Option<&mut Value>,
    enc: Encoding,
    a: &mut [Value],
    n: i32,
    width: usize,
) -> Result<Value, Signal> {
    let moment = matches!(
        a[0],
        Value::Date(..) | Value::Time(_) | Value::DateTime(_) | Value::Duration(_)
    );
    // The length of the type writes as without one (corpus:"LT Q Stream Len Int"/Integer_WriteReadLength_1
    // `w4_wret`, :BigInteger_WriteReadLength_1 `w8_wret`, corpus:"LT Q Stream Len Oth" `w12_wret`, `w16_wret`, `w1_wret`, `w4_wret`).
    let own = usize::try_from(n).ok() == Some(width);
    let mut assumed = moment || n < 0;
    if !c.ret_used() {
        // As a statement another length is pinned for an Integer on a default stream
        // (corpus:"LT PnA Stream WriteMisc"/Write_Types_A `op10`, corpus:"LT P89 Stream Numbers"/Integer_WriteWithLength), and none for
        // the four types from Date on.
        let pinned = own && !moment || matches!(a[0], Value::Integer(_)) && enc == Encoding::MsDos;
        if !pinned {
            return unsupported("OutStream.Write(Value, Length) with the result unused (not pinned)");
        }
        assumed = false;
    }
    if assumed {
        assume(Assumption::OutstreamWriteFixedLength);
    }
    if own {
        return out_write(c, r, &mut a[..1]);
    }
    // Any other length raises and writes nothing (corpus:"LT Q Stream Len Int"/Integer_WriteReadLength_2 `w1_w`, `w1_bytes` 0:).
    Err(invalid_stream_length(n, width))
}

/// The eight bytes of a DateTime, the milliseconds of a calendar that begins 366 days before 0001-01-01 and one more, and of a
/// Duration, its milliseconds (corpus:"LT PnA Stream WriteMisc"/Write_Types_B `op15`, `op16`, on a default stream; on another
/// one assumption `outstream-write-fixed-length`).
pub(crate) fn moment_bytes(v: &Value, enc: Encoding) -> Result<Vec<u8>, Signal> {
    const YEAR_ZERO: i64 = 366 * 86_400_000;
    let n = match v {
        // An undefined DateTime, pinned on a default stream only (corpus:"LT P102 Write DateGuid"/P102_DateTime `undef_bytes`).
        Value::DateTime(0) if enc == Encoding::MsDos => 0,
        Value::DateTime(ms) if *ms != 0 => ms + YEAR_ZERO,
        Value::Duration(ms) => *ms,
        _ => {
            return unsupported(format!(
                "OutStream.Write of {} (its binary form is not pinned)",
                v.describe()
            ));
        }
    };
    if enc != Encoding::MsDos {
        assume(Assumption::OutstreamWriteFixedLength);
    }
    Ok(n.to_le_bytes().to_vec())
}

/// `t` with each half of a surrogate pair as the character a stream writes for it: U+FFFD on UTF-8 and UTF-16, `?` elsewhere.
pub(crate) fn halves_written(t: &Txt, enc: Encoding) -> Cow<'_, str> {
    if !t.has_lone() || matches!(enc, Encoding::Utf8 | Encoding::Utf16) {
        return Cow::Borrowed(t.audited_str());
    }
    let mut at = 0;
    Cow::Owned(
        t.audited_str()
            .chars()
            .map(|c| {
                let half = t.lone_units().iter().any(|(i, _)| *i == at);
                at += c.len_utf16() as u32;
                if half { '?' } else { c }
            })
            .collect(),
    )
}

/// What `Write` writes of U+0301 on a code page stream: U+00B4, whose byte is B4 on Windows and D6 on MS-DOS.
fn accents_written(t: &str, enc: Encoding) -> Cow<'_, str> {
    if matches!(enc, Encoding::Utf8 | Encoding::Utf16) || !t.contains('\u{301}') {
        return Cow::Borrowed(t);
    }
    assume(Assumption::OutstreamWriteLength);
    Cow::Owned(t.replace('\u{301}', "\u{B4}"))
}

/// The bytes of `Write(Text)` without a Length: the whole text and its terminator. Cyrillic and Japanese text on every
/// encoding: `Encoding::write_text_pinned`. A zero character inside the text is written like any other (assumption
/// `outstream-write-length`); a zero put into a text by its index ends the text there, so it is none inside it
/// (corpus:"LT P89 Stream Text"/Text_BytesWritten `nul_char`, `nul_between`).
pub(crate) fn whole(t: &Txt, enc: Encoding, used: bool) -> Result<Vec<u8>, Signal> {
    let halves = halves_written(t, enc);
    let accents = accents_written(&halves, enc);
    let fit = write_best_fit(enc, &accents);
    // A call stack text is written on every encoding (corpus:"LT WD Call Stack Write Text"/RoundTrip, WD_*_Collected_Write).
    if !enc.write_text_pinned(&fit.replace(CALL_STACK_MARK, "")) {
        return unsupported(format!(
            "OutStream.Write of {} (its binary form is not pinned)",
            Value::Text(t.clone()).describe()
        ));
    }
    if used && crate::stream_call_stack::holds_mark(t.audited_str()) {
        crate::stream_call_stack::refuse_count("OutStream.Write")?;
    }
    if t.has_lone() || fit.contains('\0') {
        assume(Assumption::OutstreamWriteLength);
    }
    let mut bytes = enc.encode(&fit);
    bytes.extend(std::iter::repeat_n(0, enc.unit()));
    Ok(bytes)
}

/// `Write(Text, Length)` writes the first Length characters (all of a shorter text) and the zero byte
/// (corpus:"PA Stream Contracts"/WriteText_NonAscii_Char_Byte_Length, `write_text_len3`, `write_text_len5_over`).
/// A UTF-8 and a UTF-16 stream, and a character of two UTF-16 units elsewhere: [`first`].
pub(crate) fn text(b: &BlobRef, enc: Encoding, a: &[Value]) -> Result<Value, Signal> {
    let (Some(t), Value::Integer(n)) = (crate::native::text_of(&a[0]), &a[1]) else {
        return unsupported("OutStream.Write with a length of something else than a Text and an Integer (not pinned)");
    };
    let halves = halves_written(&t, enc);
    // A negative length writes the whole text (corpus:"LT P102 Write TextLike"/P102_Text `lenneg_ret`).
    // A Code ignores the length and writes the whole text (:P102_Code `len2_ret` is 5).
    let length = match usize::try_from(*n) {
        Ok(n) if !matches!(a[0], Value::Code(_)) => n,
        _ => usize::MAX,
    };
    let by_characters = first_characters(&halves, length);
    let cut = first(&halves, length, enc);
    // Non-ASCII characters are written as the text without a length writes them (corpus:"LT Q Stream Len Oth"
    // Text_WriteLength_NonAscii, corpus PR 1248: `¶` is 14, `é` 82, `€` B1, then the terminator; al-runner issue 7387).
    let accents = accents_written(cut.text, enc);
    let fit = write_best_fit(enc, &accents);
    if !cut.text.is_ascii() && !enc.write_text_pinned(&fit) {
        return unsupported("OutStream.Write(Text, Length) of non-ASCII characters (not pinned)");
    }
    let mut v = enc.encode(&fit);
    if cut.half {
        // Such a character is one `?` for each of its two units: the second one is behind the Length.
        v.pop();
    }
    v.extend(std::iter::repeat_n(0, enc.unit()));
    if cut != by_characters || t.has_lone() {
        assume(Assumption::OutstreamWriteLength);
    }
    write_bytes(b, &v);
    Ok(Value::Integer(v.len() as i32))
}

/// Whether `Write` or `WriteText` of `a` to the stream a report event hands out gives another answer as a stream of the default
/// encoding than as one of UTF-8 (assumption `report-event-stream-encoding`).
pub(crate) fn differs_on_event_stream(a: &[Value]) -> bool {
    let length = a.get(1).map(|n| match n {
        Value::Integer(n) => usize::try_from(*n).unwrap_or(usize::MAX),
        _ => usize::MAX,
    });
    match a.first() {
        Some(Value::Text(t) | Value::Code(t)) => {
            let written = t.audited_str().chars().take(length.unwrap_or(usize::MAX));
            !written.into_iter().all(|c| c.is_ascii())
        }
        Some(Value::Char(c)) => length.is_some() || *c > 0x7F,
        Some(Value::DateTime(_) | Value::Duration(_)) => true,
        _ => false,
    }
}

/// Refuses `WriteText` to a report event stream of a character whose byte there is not known: one the code page lacks, which BC
/// may write as another character (`Write` has those measured in [`write_best_fit`], `WriteText` writes them unmapped).
pub(crate) fn event_text_known(a: &[Value], enc: Encoding) -> Result<(), Signal> {
    let Some(t) = a.first().and_then(crate::native::text_of) else {
        return Ok(());
    };
    // `§`, U+0301 and half of a surrogate pair have their own rule in `WriteText`.
    let text = halves_written(&t, enc)
        .replace(['\u{A7}', '\u{301}'], "")
        .replace(CALL_STACK_MARK, "");
    let fit = write_best_fit(enc, &text);
    if enc.encode(&fit) == enc.encode(&text) && enc.write_text_pinned(&fit) {
        return Ok(());
    }
    unsupported("OutStream.WriteText to the stream of a report event of a character its code page lacks (not pinned)")
}

/// The part of a text a write takes.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
struct Cut<'t> {
    text: &'t str,
    /// The Length ends between the two UTF-16 units of the last character of `text`.
    half: bool,
}

/// The first `length` characters of `t`, a character of two UTF-16 units counted once.
fn first_characters(t: &str, length: usize) -> Cut<'_> {
    let end = t.char_indices().nth(length).map_or(t.len(), |(at, _)| at);
    Cut {
        text: &t[..end],
        half: false,
    }
}

/// What BC writes of `t` (assumption `outstream-write-length`): a UTF-8 and a UTF-16 stream take the whole text, and the other
/// encodings its first `length` UTF-16 units. The assumption is read only where that is not [`first_characters`].
fn first(t: &str, length: usize, enc: Encoding) -> Cut<'_> {
    if matches!(enc, Encoding::Utf8 | Encoding::Utf16) {
        return Cut { text: t, half: false };
    }
    let mut units = 0;
    let end = t
        .char_indices()
        .find(|(_, c)| {
            let past = units >= length;
            if !past {
                units += c.len_utf16();
            }
            past
        })
        .map_or(t.len(), |(at, _)| at);
    Cut {
        text: &t[..end],
        half: units > length,
    }
}
