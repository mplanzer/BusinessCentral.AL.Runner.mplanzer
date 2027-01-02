//! The implicit `with Rec do` of a page, OnRun and a report data item (al-runner issue 13069,
//! corpus-pr3358:"LT ImplWith Tests"). The measured cells are in tests/neighbors/13069-implicit-record-first; here are the ones no
//! BC test holds: an app whose manifest is not read, and the shapes that keep their answer without an assumed step.

use al_builtins::assumptions::Assumption;
use al_sema::workspace::AppSource;
use al_test_cli::report::Outcome;

const KEPT: &str = "
    table 63170 \"IR Row\" { fields { field(1; K; Integer) { } field(2; Got; Text[50]) { } } keys { key(PK; K) { } }
        procedure Both(): Text begin exit('table'); end;
        procedure OnlyTable(): Text begin exit('table'); end;
        procedure Short(): Text begin exit('table'); end; }
    page 63170 \"IR Page\" { SourceTable = \"IR Row\";
        procedure Ask(): Text begin exit(Both()); end;
        procedure AskOnlyTable(): Text begin exit(OnlyTable()); end;
        local procedure Both(): Text begin exit('own'); end; }
    report 63170 \"IR Report\" { ProcessingOnly = true; UseRequestPage = false;
        dataset { dataitem(Item; \"IR Row\") {
            trigger OnAfterGetRecord() begin
                Item.Got := Both(); Item.Modify();
            end; } }
        local procedure Both(): Text begin exit('own'); end; }
    report 63172 \"IR Arguments\" { ProcessingOnly = true; UseRequestPage = false;
        dataset { dataitem(Item; \"IR Row\") { trigger OnAfterGetRecord() begin Error(Short('x')); end; } }
        local procedure Short(T: Text): Text begin exit('own'); end; }
    codeunit 63171 T { Subtype = Test;
        [Test] procedure PageOfAnAppWhoseManifestIsNotRead() var P: Page \"IR Page\"; begin
            if P.Ask() <> 'own' then Error(P.Ask());
        end;
        [Test] procedure PageWithoutAProcedureOfTheName() var P: Page \"IR Page\"; begin
            if P.AskOnlyTable() <> 'table' then Error(P.AskOnlyTable());
        end;
        [Test] procedure DataItemPinnedShape() var R: Record \"IR Row\"; begin
            R.Insert(); Commit();
            Report.Run(Report::\"IR Report\", false);
            R.Get(0);
            if R.Got <> 'table' then Error(R.Got);
        end;
    }";

#[test]
fn shapes_without_an_assumed_step_keep_their_answer() {
    let found = al_testkit::outcomes_and_marks_alone_in(KEPT, "T");
    assert_eq!(found.len(), 3);
    for (name, outcome, marks) in found {
        assert_eq!(outcome, Outcome::Pass, "{name}");
        assert!(!marks.contains(&Assumption::ImplicitRecordFirst), "{name}: {marks:?}");
    }
}

/// A number of arguments that only the report's procedure takes does not compile on BC (AL0126): refused, as before.
#[test]
fn a_data_item_call_that_only_the_report_takes_is_refused() {
    let source = KEPT.replace(
        "codeunit 63171 T { Subtype = Test;",
        "codeunit 63171 T { Subtype = Test;
        [Test] procedure Arguments() var R: Record \"IR Row\"; begin
            R.Insert(); asserterror Report.Run(Report::\"IR Arguments\", false);
        end;",
    );
    let found = al_testkit::outcomes_alone_in(&source, "T");
    let (_, outcome) = found.iter().find(|(name, _)| name == "Arguments").unwrap();
    assert!(
        matches!(outcome, Outcome::NotRun(why) if why.contains("another number of parameters")),
        "{outcome:?}"
    );
}

/// The base app and the app that extends its table as two apps of one run (corpus-pr3358:"LT ImplApp Tests"): a procedure
/// of a table extension in an app the caller's app does not know does not count. With the base app as a dependency, as in
/// the neighbor app, its code is compiled without the extension.
#[test]
fn a_table_extension_of_an_app_the_caller_does_not_know_does_not_count() {
    let folder = concat!(
        env!("CARGO_MANIFEST_DIR"),
        "/../../tests/neighbors/13069-implicit-record-first"
    );
    let app = |id: &str, dependencies: &[&str], files: &[&str]| AppSource {
        id: id.into(),
        name: id.into(),
        dependencies: dependencies.iter().map(|d| d.to_string()).collect(),
        files: files
            .iter()
            .map(|f| (f.to_string(), std::fs::read_to_string(format!("{folder}/{f}")).unwrap()))
            .collect(),
    };
    let apps = vec![
        app("base", &[], &["deps/base/Base.al"]),
        app("other", &["base"], &["src/ImplicitWithUnknownApp.al", "src/Assert.al"]),
    ];
    let mut ws = al_sema::Workspace::load(apps, &Default::default());
    ws.set_no_implicit_with(vec![("base".into(), false), ("other".into(), false)]);
    let catalog = al_builtins::catalog::Catalog::load();
    let (_, lowered) = al_sema::lower::compile_loaded(ws, Default::default(), &catalog, Default::default());
    let engine = al_testkit::engine(&lowered);
    let tests = lowered
        .program
        .objects
        .iter()
        .position(|o| o.name == "LT ImplApp Tests")
        .unwrap();
    let found = al_testrun::runtime::run_codeunit(&engine, &lowered, tests);
    assert_eq!(found.len(), 9);
    for (name, outcome) in found {
        assert_eq!(outcome, Outcome::Pass, "{name}");
    }
}
