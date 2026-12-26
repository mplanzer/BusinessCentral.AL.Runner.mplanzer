PageHandlerCaughtErrorClose => {
    id: "page-handler-caught-error-close",
    assumed: "A page that its handler closes, or leaves open, closes as with nothing caught when something else than the pinned catches caught an error while the page was open. Pinned are the handler's own catches of an Error with a text, by asserterror, a TryFunction, Codeunit.Run or JsonObject.ReadFrom of a Text, with no write before them (al-vm pages/handler_statements.rs `handler_catch`). Assumed is every other catch: another error (TestField, FieldError, Evaluate, Get, a division), another builtin with its result used, a handler inside the handler, a ConfirmHandler, a MessageHandler, an event subscriber, a page trigger; a write of the handler beside a caught error (Page.RunModal); for Page.RunModal of the pinned card or list and for OK over a refused line of the pinned document, every catch but asserterror. Served for the closes that are pinned with nothing caught (al-vm pages/page_run_close.rs `page_run_cell`, pages/document_handler_error.rs `close_document_after_handler_error` and `line_refused_at_ok_pinned`, pages/modal_handler_error.rs `close_plain_modal_after_handler_error`). Not served: a close trigger catches an error after the handler raised one. BC then raises the caught error; refused.",
    tests: "No Microsoft test. A local Business Central 28.5 W1 container: the 299 cells of the probe, 138 of them served here, each with BC's answer.",
    probe: "Corpus PR 2911, tests/al-language/pages/close-errors/CemCaughtElsewhereTests.al: 25 ways of catching (kinds of errors, builtins, code the handler starts, writes) crossed with ten closes of Page.Run and Page.RunModal, and the triggers of a card and a document that catch.",
    awaiting: Awaiting {
        issues: &[10306],
        cases: &[r#"corpus-pr2911:"CEM Caught Elsewhere Tests""#],
        since: "2026-12-26",
    },
}
