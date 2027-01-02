PageRunCloseBeside => {
    id: "page-run-close-beside",
    assumed: "How the page of a Page.Run closes when its PageHandler does more than end the page, or when the test binds further handlers (al-vm pages/page_run_close.rs). Pages and runs are those of corpus:\"CEM Page Handler Tests\": a plain Card by its id or from a Page variable, a plain List by its id, a NavigatePage from a variable. (1) The close is the same as with nothing beside it: an insert, modify or delete in another table, in the page's table or of the page's own row, a Commit, a lock, a write pending before the run (also of the page's own row), another page, report, message, menu, notification, recall, hyperlink, filter page or session settings call in the handler, and a handler bound for them, called or not. (2) A bound ConfirmHandler answers the Confirm of OnClosePage. (3) A bound MessageHandler gets the error of OnQueryClosePage as a message; after OK the page then stays open, and the platform asks again when the handler returns. (4) After an error of the handler, or a Cancel the page does not have, the platform closes each of the four pages, and drops an error of OnQueryClosePage or OnClosePage and an unhandled Confirm; Page.Run raises the handler's error. (5) A value typed on the Card is saved before OnClosePage fails, and the handler that returns gets no error. (6) When Page.Run stands in the asserterror itself, GetLastErrorText and GetLastErrorCode then give the error raised last: the one the close dropped or a close trigger caught. Through a procedure they give the handler's error. The other readers of the last error were not measured and give the handler's. Not served: a bound HttpClientHandler, and a typed value whose row other code wrote or deleted before the handler returned.",
    tests: "None: no Microsoft test run on BC for these closes here.",
    probe: "Corpus PR 3353 (open), tests/al-language/pages/close-errors/CemRunBesideTests.al: 738 tests, one per page run, handler, failing trigger and what happens beside. They are a part of 2,948 combinations run on a local BC of the 28 series.",
    awaiting: Awaiting {
        issues: &[10306],
        cases: &[
            r#"corpus-pr3353:"CEM Run Beside Tests""#,
            r#"corpus-pr3353:"CEM Run Beside Others Tests""#,
        ],
        since: "2027-01-02",
    },
}
