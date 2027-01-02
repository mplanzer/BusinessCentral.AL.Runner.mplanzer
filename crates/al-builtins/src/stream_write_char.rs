//! `OutStream.Write` of a Char, with a Length and without one, and of a Variant that holds one (al-runner issue 11954).

use crate::assumptions::{Assumption, assume};
use crate::native::{AlError, Ctx, Signal, unsupported};
use crate::stream::{BlobRef, Encoding, invalid_stream_length, out_write, write_best_fit, write_bytes};
use crate::value::Value;

/// `Write(Char)` and `Write(Char, 1)` write one code unit and no terminator, and any other Length raises and writes nothing:
/// assumption `outstream-write-char`, except what the corpus pins already:
/// - without a Length the one byte on an MS-DOS (or default) stream (corpus:"PA Stream Contracts"/WriteText_NonAscii_Char_Byte_Length:
///   65 is 41, 228 is 84; corpus:"LT Q Stream Len Oth"/Char_WriteReadLength_High_1: 182 is 14, 128 is 3F, 255 is 98;
///   al-runner issue 7387), and main's answers on a Windows and a UTF-16 stream, which are the measured ones;
/// - with a Length on an MS-DOS stream the same byte, and the error of a used result for a Length from 0 on
///   (corpus:"LT Q Stream Len Oth"/Char_WriteReadLength_1).
pub(crate) fn char(b: &BlobRef, enc: Encoding, unit: u16, length: Option<&Value>, used: bool) -> Result<Value, Signal> {
    match length {
        None | Some(Value::Integer(1)) => {}
        Some(Value::Integer(n)) => {
            if !(enc == Encoding::MsDos && used && *n >= 0) {
                assume(Assumption::OutstreamWriteChar);
            }
            return Err(invalid_stream_length(*n, 1));
        }
        Some(_) => return unsupported("OutStream.Write of a Char with a Length that is no Integer (not pinned)"),
    }
    let bytes = match (enc, char::from_u32(u32::from(unit))) {
        (Encoding::Utf8 | Encoding::Utf16, _) => unit.to_le_bytes().to_vec(),
        // Half of a surrogate pair.
        (Encoding::MsDos | Encoding::Windows, None) => vec![b'?'],
        (Encoding::MsDos | Encoding::Windows, Some(c)) => {
            let text = c.to_string();
            let fit = write_best_fit(enc, &text);
            if !enc.write_text_pinned(&fit) {
                return unsupported(format!("OutStream.Write of Char '{c}' (its binary form is not pinned)"));
            }
            enc.encode(&fit)
        }
    };
    let half = (0xD800..0xE000).contains(&unit);
    let differs = match enc {
        // With the Length 1 an ASCII character and a terminator were the same two bytes.
        Encoding::Utf8 => length.is_none() || unit >= 0x80,
        Encoding::Utf16 | Encoding::Windows => half || length.is_some(),
        Encoding::MsDos => half,
    };
    if differs {
        assume(Assumption::OutstreamWriteChar);
    }
    if enc == Encoding::Utf16 && length.is_none() {
        b.borrow_mut().utf16_binary = true;
    }
    write_bytes(b, &bytes);
    Ok(Value::Integer(bytes.len() as i32))
}

/// `Write` of an argument written as a Variant (lowering picks `OutStream.WriteVariant#1`): a Char in it raises on every
/// encoding, with a Length and without one (assumption `outstream-write-char`), and any other value is written as itself
/// (corpus:"LT AJ Misc"/OutStream_Write_Variant).
pub(crate) fn variant(c: &mut dyn Ctx, r: Option<&mut Value>, a: &mut [Value]) -> Result<Value, Signal> {
    if !matches!(a.first(), Some(Value::Char(_))) {
        return out_write(c, r, a);
    }
    if let Some(answer) = crate::stream_cleared::write_uncreated(r.as_deref(), a, c.ret_used()) {
        return answer;
    }
    crate::stream::out_buf(r)?;
    assume(Assumption::OutstreamWriteChar);
    Err(Signal::Error(Box::new(AlError {
        message: "The type Char is not supported.".into(),
        code: "NotSupportedType".into(),
        ..Default::default()
    })))
}
