ListViewReadsCursorRowFirst => {
    id: "list-view-reads-cursor-row-first",
    assumed: "The built-in View on a List the test opened for edit, and Edit after it, first reads the row the test client stands on (OnAfterGetRecord) when the page's OnAfterGetRecord ran for another row last: after an open whose step back read the rows above, and after Next or Previous over rows the client holds. Then comes the read of testpage-row-reread, so an OnFindRecord that answers `=` from the row read last finds the row the client stands on, and the list stays there (al-vm pages/list_view_switch.rs `read_cursor_row_first`). After that read First and Previous on the top row held read the rows the client holds only where they are not the row read last (held_above.rs `step_up_from_the_rows_held`). TestPage.Close() after such a switch reads the cursor row by the same rule. A list run modally, a page extension's OnAfterGetRecord and a row that changed in the table are measured on a local BC too (neighbor app 12428-view-reads-cursor-row). Not covered, as before: a lookup, a part, a row with a typed value, a row that is gone, and a page with Editable = false, where BC ends the test.",
    tests: "No Microsoft test.",
    probe: "Corpus pull request 3359 (open), tests/al-language/testpage/lifecycle/TestPageViewKeepsRow.al, codeunit \"TP View Keeps Row\": four forms of OnFindRecord (from the row read last, from Rec, passed on to Rec, none), opened on rows 1, 10 and 30 of 60, with View and Edit before and after Next, Previous, First and Close.",
    awaiting: Awaiting {
        issues: &[12428],
        cases: &[r#"corpus-pr3359:"TP View Keeps Row""#],
        since: "2027-01-02",
    },
}
