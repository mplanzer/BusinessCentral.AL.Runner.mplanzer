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

const KEPT: &str = "
    table 63162 \"WH Over\" { fields { field(1; K; Integer) { } } keys { key(PK; K) { } }
        procedure Describe(I: Integer): Text begin exit('integer'); end;
        protected procedure Describe(T: Text): Text begin exit('text'); end;
        protected procedure Delete(Why: Text) begin Error('the procedure'); end;
        protected procedure Validate() begin K := 9; end;
        protected procedure Noted(): Integer begin exit(1); end;
        protected procedure Same(): Text begin exit('hidden'); end;
        procedure Pick(D: Decimal): Text begin exit('decimal'); end;
        local procedure Pick(I: Integer): Text begin exit('integer'); end;
        local procedure Count(): Integer begin exit(77); end;
        procedure PickInRec() R: Text begin with Rec do R := Pick(5); end;
        procedure CountInRec() R: Integer begin with Rec do R := Count(); end; }
    table 63165 \"WH Current\" { fields { field(1; K; Integer) { } field(2; Noted; Integer) { } } keys { key(PK; K) { } } }
    codeunit 63164 \"WH OnRun\" { TableNo = \"WH Current\";
        trigger OnRun() var R: Record \"WH Over\"; begin with R do Rec.K := Noted; end; }
    codeunit 63166 \"WH Outer\" { procedure Other() begin end; }
    query 63167 \"WH Query\" { elements { dataitem(Item; \"WH Over\") { column(K; K) { } } }
        procedure Ask() A: Text var R: Record \"WH Over\"; begin with R do A := Same(); end;
        local procedure Same(): Text begin exit('own'); end; }
    codeunit 63163 T { Subtype = Test;
        [Test] procedure NamedLikeABuiltInThatNeedsArguments() var R: Record \"WH Over\"; begin
            with R do Validate();
            if R.K <> 9 then Error('%1', R.K);
        end;
        [Test] procedure FieldOfTheImplicitRecord() var Current: Record \"WH Current\"; begin
            Current.Noted := 5;
            Codeunit.Run(Codeunit::\"WH OnRun\", Current);
            if Current.K <> 1 then Error('%1', Current.K);
        end;
        [Test] procedure OuterWithOnACodeunit() var Outer: Codeunit \"WH Outer\"; R: Record \"WH Over\"; A: Text; begin
            with Outer do with R do A := Same();
            if A <> 'hidden' then Error(A);
        end;
        [Test] procedure CodeOfAQuery() var Q: Query \"WH Query\"; begin
            if Q.Ask() <> 'hidden' then Error(Q.Ask());
        end;
        local procedure Same(): Text begin exit('own'); end;
        [Test] procedure ProtectedOverloadOnAnElement() var Rows: array[2] of Record \"WH Over\"; R: Text; begin
            with Rows[1] do R := Describe(1);
            if R <> 'integer' then Error(R);
        end;
        [Test] procedure ProtectedNamedLikeABuiltInOnAnElement() var Rows: array[2] of Record \"WH Over\"; begin
            Rows[1].Insert();
            with Rows[1] do Delete(true);
            if not Rows[1].IsEmpty() then Error('not deleted');
        end;
        [Test] procedure LocalOverloadThatFitsInRec() var A: Record \"WH Over\"; begin
            if A.PickInRec() <> 'integer' then Error(A.PickInRec());
        end;
        [Test] procedure LocalNamedLikeABuiltInInRec() var A: Record \"WH Over\"; begin
            if A.CountInRec() <> 77 then Error('%1', A.CountInRec());
        end;
    }";

/// Shapes that were not measured: overloads of which the code cannot access some, a field of the implicit record, an outer
/// `with` on a codeunit, the code of a query. They keep the call of the hidden procedure, and no step is assumed.
#[test]
fn shapes_without_a_measurement_keep_their_answer() {
    let found = al_testkit::outcomes_and_marks_alone_in(KEPT, "T");
    assert_eq!(found.len(), 8);
    for (name, outcome, marks) in found {
        assert_eq!(outcome, Outcome::Pass, "{name}");
        assert!(!marks.contains(&Assumption::WithHiddenProcedure), "{name}: {marks:?}");
    }
}
