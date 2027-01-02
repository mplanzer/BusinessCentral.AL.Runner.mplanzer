OutstreamWriteFixedLength => {
    id: "outstream-write-fixed-length",
    assumed: "OutStream.Write(Value, Length) of a value of a fixed size, with the result used (al-builtins `stream_write_len` `fixed` and `moment_bytes`). (1) A Date and a Time accept the Length 4, a DateTime and a Duration the Length 8, and write what they write without a Length; every other Length raises `An invalid length N was specified in stream function. W was expected.` (InvalidStreamLength) and writes nothing. (2) A negative Length raises the same error for an Integer, a Boolean, an Option, a BigInteger, a Byte, a Decimal and a Guid; their other Lengths are pinned and do not read the entry. (3) The bytes of a DateTime and of a Duration on a UTF-8, a UTF-16 and a Windows stream are those pinned for a default stream. Not served: these calls as a statement, except an Integer on a default stream, which is pinned, and an undefined DateTime on another stream than a default one.",
    tests: "No Microsoft test.",
    probe: "Corpus PR 2817 and 2832 (both merged, not in this corpus pin): tests/al-language/datatypes/outstream/write/LTP89StreamText.Codeunit.al, codeunit \"LT P89 Stream Text\", the tests OutStream_WriteLength_FixedSize_*: twelve types on each encoding with the Lengths 1, 2, 3, 4, 8, 12 and 16, and with 0, -1 and 2147483647.",
    awaiting: Awaiting {
        issues: &[11954],
        cases: &[r#"corpus-pr2817:"LT P89 Stream Text"/OutStream_WriteLength_FixedSize_Utf8_OnlyOwnWidthWrites"#, r#"corpus-pr2817:"LT P89 Stream Text"/OutStream_WriteLength_FixedSize_Utf16_OnlyOwnWidthWrites"#, r#"corpus-pr2817:"LT P89 Stream Text"/OutStream_WriteLength_FixedSize_Windows_OnlyOwnWidthWrites"#, r#"corpus-pr2832:"LT P89 Stream Text"/OutStream_WriteLength_FixedSize_Utf8_LengthOutOfRange_Refused"#, r#"corpus-pr2832:"LT P89 Stream Text"/OutStream_WriteLength_FixedSize_Utf16_LengthOutOfRange_Refused"#, r#"corpus-pr2832:"LT P89 Stream Text"/OutStream_WriteLength_FixedSize_Windows_LengthOutOfRange_Refused"#, r#"corpus-pr2832:"LT P89 Stream Text"/OutStream_WriteLength_FixedSize_MsDos_LengthOutOfRange_Refused"#],
        since: "2027-01-02",
    },
}
