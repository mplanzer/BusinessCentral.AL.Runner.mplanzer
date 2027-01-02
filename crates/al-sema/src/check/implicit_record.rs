//! The implicit `with Rec do`: where the current record supplies a bare call before the object's own procedure.
//!
//! It stands around the code of a page and a page extension, the OnRun trigger of a codeunit with TableNo and the triggers
//! of a report data item. A procedure of the record that the code can access and a built-in record method then come before
//! a procedure of the object, of its base page, a page method and a system function of that name
//! (corpus-pr3358:"LT ImplWith Tests"). In a page, page extension and codeunit the app feature NoImplicitWith or
//! `#pragma implicitwith disable` switches it off, and the object's own procedure runs; a data item keeps it
//! (corpus-pr3358:"LT ImplOff Tests"). Assumption `implicit-record-first` until they are in the pin.
//!
//! An app whose manifest was not read (a dependency package) keeps the order it had: the object's own procedure first.
//!
//! Entry points: `Checker::implicit_record_call`, `Checker::own_before_record`.
use super::*;
use al_builtins::assumptions::Assumption;

/// The built-in methods of which a bare call without arguments in OnRun is pinned beside the codeunit's own procedure
/// (corpus:"LT PX TableNo Names Tests"/PX_TableNo_BareNamesInOnRun).
const PINNED_IN_ON_RUN: [&str; 4] = ["Count", "IsEmpty", "GetFilters", "Reset"];

/// Whether an implicit `with Rec do` stands around the code.
#[derive(Clone, Copy, PartialEq)]
enum ImplicitWith {
    On,
    /// Switched off by the app or the pragma.
    Off,
    /// The app's manifest was not read.
    NotKnown,
    /// The code of any other object or trigger. In a table the bare name is the object's own member anyway.
    Nowhere,
}

impl Checker<'_> {
    fn implicit_with(&self, sc: &Scope) -> ImplicitWith {
        if !sc.rec_unqualified || !matches!(sc.rec, Some(Ty::Record { .. })) {
            return ImplicitWith::Nowhere;
        }
        if sc.report_item {
            return ImplicitWith::On;
        }
        let on_page = matches!(self.ws.objects[sc.oi].kind, ObjKind::Page | ObjKind::PageExtension);
        if !on_page && !sc.codeunit_on_run {
            return ImplicitWith::Nowhere;
        }
        match self.ws.implicit_with(sc.oi) {
            Some(true) => ImplicitWith::On,
            Some(false) => ImplicitWith::Off,
            None => ImplicitWith::NotKnown,
        }
    }

    /// Whether both the current record and the object have a procedure `n`, in code of which it is not known whether it
    /// stands in an implicit `with`.
    pub(super) fn implicit_with_decides(&mut self, sc: &Scope, n: &str) -> bool {
        self.implicit_with(sc) == ImplicitWith::NotKnown
            && self.own_procedure(sc, n)
            && self
                .of_current_record(sc, n)
                .is_some_and(|(_, left)| left.iter().any(is_procedure))
    }

    /// What the current record supplies for the bare call `n` at `node` where the object, its base page or the platform has
    /// that name too; `None` when that one runs.
    pub(super) fn implicit_record_call(&mut self, sc: &Scope, node: &SyntaxNode, n: &str) -> Option<Vec<Cand>> {
        // What BC does with the other names where the manifest was not read is not known; IsDirty is pinned (below).
        let is_dirty = sc.codeunit_on_run && n.eq_ignore_ascii_case("isdirty");
        match self.implicit_with(sc) {
            ImplicitWith::On => {}
            ImplicitWith::NotKnown if is_dirty => {}
            _ => return None,
        }
        let own = self.own_procedure(sc, n);
        // Only a page's `Run` and `RunModal` come before the record's procedure below; the other page methods come after it.
        let on_page = self.ws.objects[sc.oi].kind == ObjKind::Page;
        let platform = on_page && ["run", "runmodal"].iter().any(|m| n.eq_ignore_ascii_case(m));
        if !own && !platform && self.global_cands(n).is_empty() {
            return None;
        }
        let (hidden, left) = self.of_current_record(sc, n)?;
        // A number of arguments that only the object's procedure takes does not compile on BC (AL0126): the object's stays.
        let arguments = crate::own_named_page_methods::call_args(node).unwrap_or(0);
        let takes_it = |c: &Cand| c.hidden.is_none() && c.min <= arguments && arguments <= c.max;
        if !left.iter().any(takes_it) {
            if sc.report_item && own && left.iter().any(is_procedure) {
                self.only_the_report_takes(sc, node, n);
            } else if sc.report_item && own && hidden.iter().any(is_procedure) {
                self.passed_over.note(sc.file, node, Assumption::ImplicitRecordFirst);
            }
            return None;
        }
        if !own && !left.iter().any(is_procedure) {
            return None;
        }
        // IsDirty in OnRun is pinned (corpus:"LT WithAmb"/BN_With_ImplicitWithInTableNoCodeunit, codeunit 82156 at
        // corpus:"LT BN Implicit IsDirty"; on runtime 16.1 and 17.1 BC refuses the call, must-not-compile case 1407).
        // Outside OnRun the codeunit's own runs (corpus:"LT PX TableNo Names Tests"/PX_TableNo_BareNamesOutsideOnRun).
        let built_in_in_on_run = sc.codeunit_on_run
            && arguments == 0
            && !left.iter().any(is_procedure)
            && PINNED_IN_ON_RUN.iter().any(|m| n.eq_ignore_ascii_case(m));
        let pinned = built_in_in_on_run || is_dirty || hidden.is_empty() && self.pinned_in_data_item(sc, n, &left);
        if !pinned {
            self.passed_over.note(sc.file, node, Assumption::ImplicitRecordFirst);
        }
        Some(left)
    }

    /// AR1006, and the lowering refuses the call: in a data item, a number of arguments that the report's procedure takes and
    /// the record's does not. The AL compiler rejects it (AL0126).
    fn only_the_report_takes(&mut self, sc: &Scope, node: &SyntaxNode, n: &str) {
        self.diag(
            sc,
            node,
            "AR1006",
            format!("`{n}` is declared by the report and by the data item's table with another number of parameters: which one runs is not pinned"),
        );
    }

    /// The one shape with a pin: a data item of a report with one procedure on each side, declared by the table itself, with
    /// the same parameters (corpus:"LT CJ Dataset Tests"/SameNameProcedure_ExtensionField_SaveAsXml: `FooCol = table 1,..`,
    /// `row 1 foo=table 1`, `prereport foo=report`).
    fn pinned_in_data_item(&self, sc: &Scope, n: &str, left: &[Cand]) -> bool {
        let (Some(Ty::Record { table, .. }), [theirs]) = (&sc.rec, left) else {
            return false;
        };
        let [mine] = self.members[sc.self_obj].procedures_named(n)[..] else {
            return false;
        };
        let of_table = matches!(theirs.target, Res::Proc { object, .. }
            if Some(object) == self.resolve_quiet(sc.file, ObjKind::Table, table));
        sc.report_item && of_table && proc_cand(mine).param_tys == theirs.param_tys
    }

    /// Whether the name `n` at `node`, written without parentheses, is the object's own procedure although the current
    /// record has one of it too: where the code cannot access the record's, and where the implicit `with` is switched off.
    pub(super) fn own_before_record(&mut self, sc: &Scope, node: &SyntaxNode, n: &str) -> bool {
        let with = self.implicit_with(sc);
        if !matches!(with, ImplicitWith::On | ImplicitWith::Off) || !self.own_procedure(sc, n) {
            return false;
        }
        let Some((hidden, left)) = self.of_current_record(sc, n) else {
            return false;
        };
        let own = with == ImplicitWith::Off || left.is_empty() && !hidden.is_empty();
        if own {
            self.passed_over.note(sc.file, node, Assumption::ImplicitRecordFirst);
        }
        own
    }

    /// Whether the object, or the base page of a page extension, declares a procedure `n` that its code can call.
    fn own_procedure(&self, sc: &Scope, n: &str) -> bool {
        !self.members[sc.oi].procedures_named(n).is_empty()
            || !self.members[sc.self_obj].procedures_named(n).is_empty()
            || !self.base_proc_cands(sc, n).is_empty()
    }

    /// The procedures and built-in methods `n` of the current record: the ones the code cannot access, and the others. It
    /// cannot access a procedure of a table extension in an app its own app does not know: that app was compiled without it
    /// (corpus-pr3358:"LT ImplApp Tests").
    fn of_current_record(&mut self, sc: &Scope, n: &str) -> Option<(Vec<Cand>, Vec<Cand>)> {
        let rec = sc.rec.clone()?;
        let Ty::Record { table, .. } = &rec else { return None };
        let ti = self.resolve_quiet(sc.file, ObjKind::Table, table)?;
        let Some(E::Callable(cs)) = self.member(sc, &rec, n) else {
            return None;
        };
        let caller = self.ws.objects[sc.oi].app;
        let unknown = |c: &Cand| matches!(c.target, Res::Proc { object, .. } if !self.ws.app_sees(caller, self.ws.objects[object].app));
        Some(cs.into_iter().partition(|c| unknown(c) || self.hidden_from(sc, ti, c)))
    }
}

fn is_procedure(c: &Cand) -> bool {
    matches!(c.target, Res::Proc { .. })
}
