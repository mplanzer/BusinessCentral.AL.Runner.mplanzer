//! The implicit `with Rec do` of a page, OnRun and a report data item (al-runner issue 13069,
//! corpus-pr3358:"LT ImplWith Tests"). The measured cells are in tests/neighbors/13069-implicit-record-first; here are the ones no
//! BC test holds: an app whose manifest is not read, and the shapes that keep their answer without an assumed step.

use al_builtins::assumptions::Assumption;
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
                Item.Got := Both() + ' ' + Short('x'); Item.Modify();
            end; } }
        local procedure Both(): Text begin exit('own'); end;
        local procedure Short(T: Text): Text begin exit('own'); end; }
    codeunit 63171 T { Subtype = Test;
        [Test] procedure PageOfAnAppWhoseManifestIsNotRead() var P: Page \"IR Page\"; begin
            if P.Ask() <> 'own' then Error(P.Ask());
        end;
        [Test] procedure PageWithoutAProcedureOfTheName() var P: Page \"IR Page\"; begin
            if P.AskOnlyTable() <> 'table' then Error(P.AskOnlyTable());
        end;
        [Test] procedure DataItemPinnedShapeAndArgumentsOnlyTheReportTakes() var R: Record \"IR Row\"; begin
            R.Insert(); Commit();
            Report.Run(Report::\"IR Report\", false);
            R.Get(0);
            if R.Got <> 'table own' then Error(R.Got);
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
