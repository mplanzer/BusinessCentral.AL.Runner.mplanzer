PermissionSetObjectName => {
    id: "permission-set-object-name",
    assumed: "AllObj and AllObjWithCaption hold the name of a permission set in upper case in Object Name and, from the 29 series on, in Name. AllObjWithCaption holds the same text in Object Caption, also for a set that declares a Caption. Only a set whose name is ASCII is served so; another keeps its name as declared and its caption. A read of such a value from a returned row is flagged when it differs from the declared one, and a read of Name always. A filter or a sort is flagged only when the declared value answers it differently. A permission set extension keeps its name as declared.",
    tests: "No Microsoft test.",
    probe: "Corpus PR 99999 (open): platform/system-tables/TestAllObjVirtualTable.al, the three tests on permission sets. Measured with a standalone app on a local BC of the 27, 28 and 29 series.",
    awaiting: Awaiting {
        issues: &[],
        cases: &[
            r#"corpus-pr99999:"Test AllObj Virtual Table"/AllObj_PermissionSet_NameIsUpperCase"#,
            r#"corpus-pr99999:"Test AllObj Virtual Table"/AllObj_PermissionSet_FiltersCompareTheUpperCaseName"#,
            r#"corpus-pr99999:"Test AllObj Virtual Table"/AllObj_EveryPermissionSet_NameIsUpperCase"#,
        ],
        since: "2027-01-02",
    },
}
