AllObjRemovedTables => {
    id: "allobj-removed-tables",
    assumed: "AllObj and AllObjWithCaption have neither a Table nor a TableData row for a table declared ObsoleteState = Removed, whichever app declares it, the platform's own tables included. Table Metadata, Field and Key keep their rows for it. A Get, a count or a scan that would have reached such a row is flagged; one whose filters leave it out is not. A table with ObsoleteState = Pending keeps its rows.",
    tests: "No Microsoft test.",
    probe: "Corpus PR 99999 (open): platform/system-tables/TestAllObjVirtualTable.al, the three tests on removed tables. Measured with a standalone app on a local BC of the 27, 28 and 29 series.",
    awaiting: Awaiting {
        issues: &[],
        cases: &[
            r#"corpus-pr99999:"Test AllObj Virtual Table"/AllObj_Get_RemovedTable_HasNoRow"#,
            r#"corpus-pr99999:"Test AllObj Virtual Table"/AllObj_Filter_RemovedTable_CountsNothing"#,
            r#"corpus-pr99999:"Test AllObj Virtual Table"/AllObj_EveryRemovedTable_HasNoRow"#,
        ],
        since: "2027-01-02",
    },
}
