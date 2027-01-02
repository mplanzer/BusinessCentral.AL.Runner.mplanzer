ImplicitRecordFirst => {
    id: "implicit-record-first",
    assumed: "PLACEHOLDER",
    tests: "None.",
    probe: "P",
    awaiting: Awaiting {
        issues: &[13050],
        cases: &[
            r#"corpus-pr3316:"LT ImplWith Tests"/ImplicitWith_Page_Call_RunsTheTables"#,
        ],
        since: "2027-01-02",
    },
}
