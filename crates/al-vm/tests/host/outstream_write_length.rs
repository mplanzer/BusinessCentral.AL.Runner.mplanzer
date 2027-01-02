//! Where `OutStream.Write(Value, Length)` reads assumption `outstream-write-length` (al-runner issue 11695): a stream on a File
//! does, exactly where the encoding makes a difference. The bytes are in corpus codeunit "LT P110 File Streams".

use super::files::text;
use al_builtins::assumptions::{Assumption, clear_hits, take_hits};

#[test]
fn a_file_stream_follows_its_encoding_and_reads_the_assumption_only_for_the_whole_text() {
    // corpus PR 2832 File_OutStreamWriteTextLength_{Utf8,Utf16,Windows,MsDos}_*, the cells of Length 2.
    for (encoding, len, assumed) in [
        ("UTF8", 6, true),
        ("UTF16", 12, true),
        ("Windows", 3, false),
        ("MSDos", 3, false),
    ] {
        clear_hits();
        let body = format!(
            "F.Create('a.txt', TextEncoding::{encoding}); F.CreateOutStream(OutS); OutS.Write('abcde', 2); exit(Format(F.Len()));"
        );
        assert_eq!(text("F: File; OutS: OutStream;", &body), len.to_string(), "{encoding}");
        assert_eq!(
            take_hits().contains(&Assumption::OutstreamWriteLength),
            assumed,
            "{encoding}"
        );
    }
}
