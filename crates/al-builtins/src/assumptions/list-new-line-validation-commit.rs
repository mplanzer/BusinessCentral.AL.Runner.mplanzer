ListNewLineValidationCommit => {
    id: "list-new-line-validation-commit",
    assumed: "Code around CurrPage.SaveRecord or CurrPage.Update(true) on the new line that its table field's OnValidate inserted (corpus:\"LT NE Tests\", corpus:\"LT NK Tests\", corpus:\"LT NK More Tests\") gives the same result when the table field or the control also calls Commit after the insert, before or after the save (alone or for a guarded Codeunit.Run), and when Rec holds the calculated value of a FlowField at the save or at the Update.",
    tests: "No Microsoft test. Found by a generated grid of 216 cases on a local BC (Commit, Codeunit.Run, caught errors, dialogs, CalcFields).",
    probe: "corpus:\"LT NC Tests\"",
    awaiting: Awaiting {
        issues: &[],
        cases: &[r#"no-open-probe:TestNewLineValidationCommit"#],
        since: "2026-12-26",
    },
}
