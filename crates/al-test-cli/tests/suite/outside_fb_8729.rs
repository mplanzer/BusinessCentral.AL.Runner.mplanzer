//! Al-runner issue 8729, through the neighbor app 8729-handler-caught-error-close of runner PR 8736 (a copy of corpus PR
//! 1524, tests/al-language/pages/close-errors/CemHandlerCaughtErrors.al, its CEM fixtures, and the shapes next to it):
//! a page handler that caught an error closes the page as one that caught none (`al-vm` pages/page_run_close.rs
//! `page_run_cell`, pages/document_handler_error.rs `close_document_after_handler_error`).

use al_builtins::assumptions::Assumption::{self, PageHandlerCaughtErrorClose};
use al_test_cli::report::Outcome;
use al_testrun::isolation::TestIsolation;

fn outcomes(codeunit: &str) -> Vec<(String, Outcome, Vec<Assumption>)> {
    let src = [
        include_str!("../fixtures/8729-handler-caught-error-close/Probe.al"),
        include_str!("../fixtures/8729-handler-caught-error-close/CemFixtures.al"),
        include_str!("../fixtures/8729-handler-caught-error-close/Neighbors.al"),
        include_str!("../fixtures/8729-handler-caught-error-close/Assert.al"),
        include_str!("../fixtures/8729-handler-caught-error-close/ProbeObserver.al"),
        include_str!("../fixtures/8729-handler-caught-error-close/ProbePageHandlerCaught.al"),
        include_str!("../fixtures/8729-handler-caught-error-close/ProbeDocumentCaught.al"),
        include_str!("../fixtures/8729-handler-caught-error-close/ProbeRunCaughtWays.al"),
    ]
    .join("\n");
    let l = al_testkit::compile_apps(vec![al_testkit::app(&src)]);
    let engine = al_vm::Engine::new(l.program.clone(), al_testkit::blocked(&l));
    let oi = l
        .program
        .objects
        .iter()
        .position(|o| o.name == codeunit)
        .expect("the codeunit");
    let mut hits = Vec::new();
    let outcomes = al_testrun::runtime::run_codeunit_full(
        &engine,
        &l,
        oi,
        None,
        TestIsolation::Codeunit,
        None,
        &mut Vec::new(),
        &mut Vec::new(),
        &mut hits,
        None,
        al_testrun::host::RunClock::begin(),
    );
    assert!(!outcomes.is_empty());
    outcomes
        .into_iter()
        .map(|(n, o)| {
            let marks = hits
                .iter()
                .find(|(h, _)| *h == n)
                .map(|(_, m)| m.clone())
                .unwrap_or_default();
            (n, o, marks)
        })
        .collect()
}

/// The cells of Page.Run: a handler that caught an error closes the card and the list as the pinned cell of a handler that
/// caught none, a clean pass.
#[test]
fn issue_8729_page_run_cells() {
    let o = outcomes("CEM Caught Run Tests");
    assert_eq!(o.len(), 13);
    for (name, r, marks) in &o {
        assert_eq!(*r, Outcome::Pass, "{name}");
        assert!(marks.is_empty(), "{name}: {marks:?}");
    }
}

/// The cells of Page.RunModal of the document: the handler that caught an error raises, and the document closes as after a
/// handler error with nothing caught.
#[test]
fn issue_8729_document_run_modal_cells() {
    let o = outcomes("CEM Caught RunModal Tests");
    for (name, r, marks) in o.iter().filter(|(n, ..)| n.starts_with("DocumentStaticRunModal_")) {
        assert_eq!(*r, Outcome::Pass, "{name}");
        assert!(marks.is_empty(), "{name}: {marks:?}");
    }
}

/// The wizard, the card from a Page variable and the list after the six other ways of catching (corpus PR 1531,
/// CemRunCaughtWaysTests.al): each close of the pinned matrix gives its pinned answer.
#[test]
fn issue_8729_wizard_page_variable_and_list_after_each_way_of_catching() {
    let o = outcomes("CEM Caught Ways Run Tests");
    assert_eq!(o.len(), 36);
    for (name, r, marks) in &o {
        assert_eq!(*r, Outcome::Pass, "{name}");
        assert!(marks.is_empty(), "{name}: {marks:?}");
    }
}

/// The shapes next to the cells keep the answer they had: the card from a Page variable and the list at OK after a caught
/// error pass clean (a return or OK with no error is no cell of the matrix).
#[test]
fn issue_8729_neighbors() {
    let run = outcomes("CHN Run Tests");
    assert_eq!(run.len(), 2);
    for (name, r, marks) in &run {
        assert_eq!(*r, Outcome::Pass, "{name}");
        assert!(marks.is_empty(), "{name}: {marks:?}");
    }
}

/// Every pinned close test again with a handler that first caught an error gives the pinned answer (corpus PR 1531), also the
/// save OnModifyRecord refuses at OK (CardStaticRun_HandlerCaughtEditOk_PageModifyRecordError, al-runner issue 10306).
#[test]
fn issue_8729_pinned_matrix_after_a_caught_error() {
    for codeunit in ["CEM Caught Page Handler Tests", "CEM Caught Document Tests"] {
        for (name, r, marks) in outcomes(codeunit) {
            assert_eq!(r, Outcome::Pass, "{name}");
            assert!(marks.is_empty(), "{name}: {marks:?}");
        }
    }
}

/// An error caught in a way that is not pinned before the same closes: the pinned answer through the assumption (al-runner
/// issue 10306).
#[test]
fn issue_10306_other_catches_run_through_the_assumption() {
    for codeunit in [
        "CHN Page Run TestField",
        "CHN Document TestField",
        "CHN Card Modal Try",
        "CHN Document Line Try",
    ] {
        for (name, r, marks) in outcomes(codeunit) {
            assert_eq!(r, Outcome::Pass, "{codeunit} {name}");
            assert_eq!(marks, [PageHandlerCaughtErrorClose], "{codeunit} {name}");
        }
    }
}
