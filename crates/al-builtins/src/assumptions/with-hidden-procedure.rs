WithHiddenProcedure => {
    id: "with-hidden-procedure",
    assumed: "In with R do, where R is a record, a procedure of R that the code could not call as R.Name() is no member: the name means what it means next in order, a name of the record of an outer with, then the calling object's own procedure, variable or field (which reads and writes the current record, not R), then a built-in method of R or a system function of that name. Hidden is every local procedure of the table and its extensions, also the one the calling table or extension declares itself and also where R is a record of that same table; a protected procedure, in the code of an object other than the table and its extensions; and an internal procedure of another app without internalsVisibleTo for the calling app. The same holds for a call with and without parentheses, as a statement, condition or argument, for a temporary record, an array element and a function result as the subject, in tables, table extensions, codeunits, pages and reports. with Rec do in the table or extension that declares the procedure gives the same result either way and is no assumed step. A name that is then a procedure of both the implicit record of a page or OnRun and the object: see implicit-record-first; refused in an app whose manifest is not read (a dependency package). Not served, the answer stays as it was: a hidden overload beside one the code can access, and beside a built-in method unless the call has no arguments, neither needs any, and the subject is a record variable; an outer with on something that is no record; page extensions, report extensions, XmlPorts, queries and request pages; a name that is also a procedure or field of the current record of a page, OnRun or data item; a name that only a hidden procedure has (AL0161 on BC); a with on an object that is no record (a local procedure is refused, a protected or internal one runs).",
    tests: "None.",
    probe: "Corpus PR 3316: tests/al-language/language/statements/control-statements/WithStatementAmbiguous.al (plain procedures) and tests/al-language/errors/tryfunction/TryFunctionInExtension.al (TryFunctions). The other shapes: corpus PR 3358, WithStatementHiddenProcedure.al; the same cells are in tests/neighbors/13050-with-hidden-procedure.",
    awaiting: Awaiting {
        issues: &[13050],
        cases: &[
            r#"corpus-pr3316:"LT WithAmb"/With_LocalProcedureOfCallingTable_RunsOnCurrentRecord"#,
            r#"corpus-pr3316:"LT WithAmb"/With_LocalProcedureOfCallingTableExtension_RunsOnCurrentRecord"#,
            r#"corpus-pr3316:"LT WithAmb"/With_HiddenProcedureOfOtherTable_CallsTheCallersProcedure"#,
            r#"corpus-pr3316:"ERR TryExt Tests"/TableExt_LocalTry_AssignedInWith_UsesTheCurrentRecord"#,
        ],
        since: "2027-01-02",
    },
}
