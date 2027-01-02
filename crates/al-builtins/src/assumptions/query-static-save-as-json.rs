QueryStaticSaveAsJson => {
    id: "query-static-save-as-json",
    assumed: "The static Query.SaveAsJson of a query that exists writes the file SaveAsJson of a query variable without filters writes, and answers Yes (al-vm queries.rs `query_save_static`). Measured for a query of an own table with two Integer columns and a Boolean column, with two rows and with none, the answer used and dropped. The trigger OnBeforeOpen and a virtual table: assumptions `query-save-runs-before-open` and `query-over-virtual-table`, as for the other static saves. A query the permission set denies refuses.",
    tests: "No Microsoft test. corpus:\"Test Query Object\"/Query_SaveAsJson_StaticOutStream_ExportsDataset pins the answer, the number of rows and that the file has both texts, not the whole file.",
    probe: "Corpus PR 3372 (draft), tests/al-language/queries/read-lifecycle/QueryStaticSaveMissingId.al, \"QRY MissingId Tests\"/Query_StaticJson_Query_ResultUsed_FileOfTheVariable, _ResultDropped_FileOfTheVariable and _NoRows_FileOfTheVariable; all pass on a local Business Central of the major 28.",
    awaiting: Awaiting {
        issues: &[10765],
        cases: &[r#"corpus-pr3372:"QRY MissingId Tests"/Query_StaticJson_Query_ResultUsed_FileOfTheVariable"#, r#"corpus-pr3372:"QRY MissingId Tests"/Query_StaticJson_Query_ResultDropped_FileOfTheVariable"#, r#"corpus-pr3372:"QRY MissingId Tests"/Query_StaticJson_Query_NoRows_FileOfTheVariable"#],
        since: "2027-01-02",
    },
}
