ImplicitRecordFirst => {
    id: "implicit-record-first",
    assumed: "The code of a page, a page extension, the OnRun trigger of a codeunit with TableNo, and the triggers and column source expressions of a report data item stands in an implicit with Rec do. A bare call Name() there runs what the record has under that name before the object's own procedure, a public procedure of the base page, a page method and a system function: a procedure of the table or its extensions that the code can access, or a built-in record method. A procedure it cannot access (local, protected, internal of another app, or of a table extension in an app the calling app does not depend on) is no member: the object's own runs, with and without parentheses. Of overloads the ones it can access count. It holds for a call, a statement, an argument, a condition and the assigned result of a TryFunction. The app feature NoImplicitWith, or #pragma implicitwith disable before the object, switches it off for a page, page extension and codeunit: the object's own procedure runs, with and without parentheses. A report data item keeps its record all the same. Not part of it, without a mark: one procedure on each side with the same parameters in a data item, and Count, IsEmpty, GetFilters, Reset and IsDirty without arguments in OnRun (both pinned). Not served, the answer stays as it was: an app whose manifest is not read (a dependency package: the object's own procedure runs), a number of arguments that only the object's own procedure takes (AL0126 on BC; refused in a data item), a report extension, the request page of a report, a global variable of the name, and, where the with is switched off, a name that the object does not declare itself. Arguments of a type that only the object's own procedure takes do not compile on BC (AL0133); the runner calls the record's there.",
    tests: "None.",
    probe: "Corpus tests of al-runner issue 13069: tests/al-language/language/statements/control-statements/ImplicitWithSameName.al, ImplicitWithSwitchedOff.al, ImplicitWithUnknownApp.al and ImplicitWithPragmaInIf.al, measured on a local BC. The same cells are in tests/neighbors/13069-implicit-record-first.",
    awaiting: Awaiting {
        issues: &[13069],
        cases: &[
            r#"corpus-pr3358:"LT ImplWith Tests"/ImplicitWith_OnRun_Call_RunsTheTables"#,
            r#"corpus-pr3358:"LT ImplWith Tests"/ImplicitWith_Page_Call_RunsTheTables"#,
            r#"corpus-pr3358:"LT ImplWith Tests"/ImplicitWith_PageExtension_Call_RunsTheTables"#,
            r#"corpus-pr3358:"LT ImplWith Tests"/ImplicitWith_Report_BuiltIn_RunsTheBuiltIn"#,
            r#"corpus-pr3358:"LT ImplOff Tests"/ImplicitWithOff_Page_NoParentheses_RunsTheOwn"#,
        ],
        since: "2027-01-02",
    },
}
