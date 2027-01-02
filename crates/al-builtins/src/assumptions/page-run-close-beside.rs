PageRunCloseBeside => {
    id: "page-run-close-beside",
    assumed: "How the page of a Page.Run closes when its PageHandler does more than end the page, or when the test binds further handlers (al-vm pages/page_run_close.rs). Pages and runs are those of corpus:\"CEM Page Handler Tests\": a plain Card by its id or from a Page variable, a plain List by its id, a NavigatePage from a variable. (1) The close is the same as with nothing beside it: an insert, modify or delete in another table, in the page's table or of the page's own row, a Commit, a lock, a write pending before the run (also of the page's own row), another page, report, message, menu, notification, recall, hyperlink, filter page or session settings call in the handler, and a handler bound for them, called or not. (2) A bound ConfirmHandler answers the Confirm of OnClosePage. (3) A bound MessageHandler gets the error of OnQueryClosePage as a message; after OK the page then stays open, and the platform asks again when the handler returns. (4) After an error of the handler, or a Cancel the page does not have, the platform closes each of the four pages once, whatever its close triggers do: raise (Error, an empty text, TestField, an ErrorInfo), answer false, write, Commit, ask a Confirm, a Message or a StrMenu with no handler or with one that answers, writes or raises. OnClosePage runs when OnQueryClosePage answered true, and the caller gets an error. (5) A value typed on any of the four pages is saved before the close trigger fails, and the handler that returns gets no error, also when OnModifyRecord refuses the save. (6) Through a procedure GetLastErrorText and GetLastErrorCode give the handler's error. When Page.Run stands in the asserterror itself they give the error raised last: FormCloseNotAllowed of a refused close, the unhandled Message that shows an error of OnQueryClosePage (the error itself when a handler takes it), the closing error of OnClosePage, or the error a close trigger caught. The other readers of the last error were not measured and give the handler's. Not served: a bound HttpClientHandler, a typed value whose row other code wrote or deleted before the handler returned, and the save error at OK, which keeps its old path.",
    tests: "None: no Microsoft test run on BC for these closes here.",
    probe: "Corpus PR 3353 (open), tests/al-language/pages/close-errors/CemRunBesideTests.al and CemRunEndsTests.al: 1,390 tests, one per page run, handler, close trigger and what happens beside. They are a part of 3,850 combinations run on a local BC of the 28 series.",
    awaiting: Awaiting {
        issues: &[10306],
        cases: &[
            r#"corpus-pr3353:"CEM Run Beside Tests""#,
            r#"corpus-pr3353:"CEM Run Beside Others Tests""#,
            r#"corpus-pr3353:"CEM Run Beside Own Row Tests""#,
            r#"corpus-pr3353:"CEM Run Ends Tests""#,
        ],
        since: "2027-01-02",
    },
}
