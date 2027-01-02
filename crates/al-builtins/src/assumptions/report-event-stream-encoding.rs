ReportEventStreamEncoding => {
    id: "report-event-stream-encoding",
    assumed: "The OutStream a report event hands to its subscriber, DocumentStream of ReportManagement.OnCustomDocumentMergerEx and TargetStream of \"Reporting Triggers\".OnDocumentReady, is a stream of the default encoding for OutStream.Write, OutStream.WriteText(Text) and BigText.Write (al-builtins `stream` `text_out_buf`): U+00E9 is the byte 82, the euro sign B1 and U+0416 a question mark, a Char is one byte, and a Length cuts a text at its UTF-16 units. The entry is read only where the answer is not the one of a UTF-8 stream: a character outside ASCII that is written, a Char with a Length, a DateTime and a Duration. Refused: WriteText of a character the code page lacks and BC may write as another one (Greek). Not served, kept as it was: WriteText(Text, Length) and the writers that take no encoding from the stream (CopyStream, WriteTo of JSON and XML), which the probe does not have.",
    tests: "No Microsoft test.",
    probe: "Corpus PR 2832 (merged, not in this corpus pin): tests/al-language/datatypes/outstream/write/LTP89StreamEvents.Codeunit.al, codeunit \"LT P89 Stream Events\": Write, WriteText, BigText.Write and a Char of characters outside ASCII, a text with a Length of 2, 3 and 9 and a surrogate pair cut between its halves, on both streams.",
    awaiting: Awaiting {
        issues: &[11954],
        cases: &[r#"corpus-pr2832:"LT P89 Stream Events"/OutStream_WriteTextLength_MergerStream_NonAscii_DefaultEncoding"#, r#"corpus-pr2832:"LT P89 Stream Events"/OutStream_WriteTextLength_DocumentReadyStream_NonAscii_DefaultEncoding"#],
        since: "2027-01-02",
    },
}
