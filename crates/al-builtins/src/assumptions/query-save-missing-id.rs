QuerySaveMissingId => {
    id: "query-save-missing-id",
    assumed: "The static Query.SaveAsXml, SaveAsJson and SaveAsCsv with a number no query has write nothing and look at no other argument (al-vm queries.rs `query_save_missing`): not at the format and the format argument of SaveAsCsv, and not at an OutStream nothing created. With the answer used (an assignment, a condition, an argument, a return value) each answers No, raises nothing and sets the last error: code `MetadataNotFound`, no call stack, and the text of al-builtins `metadata_not_found::metadata_not_found_text` for the query, one below the number 2000000000 and another from there. Only a reader of the last error marks the run, and a SaveAsJson always. `GetLastErrorText(true)` and `GetLastErrorObject` are not measured and refuse. With the answer dropped each raises the missing-object error (al-vm missing_object.rs `missing_query_of_save`), SaveAsCsv and SaveAsJson from every caller, because the caller decides only the object the text names. Where no cell measures the caller, a read of the text refuses; SaveAsXml refuses the call there. Which object the text names: assumption `missing-object-caller`. Pinned, not assumed: with the answer used SaveAsXml and SaveAsCsv answer No (corpus:\"LT P105 XmlQry Tests\"/P105_SaveAsCsv_Stream_UnknownId), with the answer dropped the three with two arguments raise in a try function of the test codeunit (corpus:\"LT CG Query Leads\"/SaveAs_UnknownQueryId_Errors).",
    tests: "No Microsoft test.",
    probe: "queries/read-lifecycle/QueryStaticSaveMissingId.al, \"QRY MissingId Tests\": every number of arguments and CSV format with seven numbers, each way to use the answer, and the callers; all pass on a local Business Central of the major 28.",
    awaiting: Awaiting {
        issues: &[10765],
        cases: &["no-open-probe:QueryStaticSaveMissingId"],
        since: "2027-01-02",
    },
}
