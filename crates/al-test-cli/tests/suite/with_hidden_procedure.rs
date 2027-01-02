//! al-runner issue 13050: `with R do` passes over a procedure of `R` that the code cannot access
//! (corpus-pr3316:"LT WithAmb"/With_LocalProcedureOfCallingTable_RunsOnCurrentRecord). The shapes are in
//! tests/neighbors/13050-with-hidden-procedure; here are the ones no BC test holds: which steps are assumed, and a name
//! that only a hidden procedure has.

use al_builtins::assumptions::Assumption;
use al_test_cli::report::Outcome;

const OBJECTS: &str = "
    table 63160 \"WH Row\" { fields { field(1; K; Integer) { } field(2; Input; Integer) { } } keys { key(PK; K) { } }
        procedure InOther(var Other: Record \"WH Row\") R: Integer begin with Other do R := Loc(); end;
        procedure InRec() R: Integer begin with Rec do R := Loc(); end;
        procedure Member(var Other: Record \"WH Row\") R: Integer begin with Other do R := Pub(); end;
        procedure Pub(): Integer begin exit(Input); end;
        local procedure Loc(): Integer begin exit(Input); end;
        local procedure OnlyHere(): Integer begin exit(Input); end; }
    codeunit 63161 T { Subtype = Test;
        [Test] procedure Assumed_OwnProcedure() var A: Record \"WH Row\"; B: Record \"WH Row\"; begin
            A.Input := 1; B.Input := 2;
            if A.InOther(B) <> 1 then Error('%1', A.InOther(B));
        end;
        [Test] procedure Clean_WithRec() var A: Record \"WH Row\"; begin
            A.Input := 1;
            if A.InRec() <> 1 then Error('x');
        end;
        [Test] procedure Clean_PublicMember() var A: Record \"WH Row\"; B: Record \"WH Row\"; begin
            A.Input := 1; B.Input := 2;
            if A.Member(B) <> 2 then Error('x');
        end;
        [Test] procedure Clean_NothingElseHasTheName() var B: Record \"WH Row\"; R: Integer; begin
            B.Input := 2;
            with B do R := OnlyHere();
            if R <> 2 then Error('x');
        end;
    }";

/// Only a name that means something else than on main is an assumed step. A name that nothing but the hidden procedure
/// has does not compile on BC (must-not-compile 6405, corpus PR 3316); it keeps main's answer here.
#[test]
fn a_hidden_procedure_is_passed_over_and_only_that_is_assumed() {
    let found = al_testkit::outcomes_and_marks_alone_in(OBJECTS, "T");
    assert_eq!(found.len(), 4);
    for (name, outcome, marks) in found {
        assert_eq!(outcome, Outcome::Pass, "{name}");
        let flagged = marks.contains(&Assumption::WithHiddenProcedure);
        assert_eq!(flagged, name.starts_with("Assumed"), "{name}: {marks:?}");
    }
}
