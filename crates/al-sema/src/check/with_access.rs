//! Which procedures of the record of a `with` statement the code inside it can name.
//!
//! In `with R do`, a procedure of `R` that the code could not call as `R.Name()` is no member: the name means what it
//! means next in order, the record of a `with` around it, then the calling object's own procedure or variable, or a
//! built-in. Hidden is every `local` procedure, also where the calling object itself declares it, a `protected` one
//! outside the table and its extensions, and an `internal` one of an app that does not let the caller's app see it
//! (corpus-pr3316:"LT WithAmb"/With_LocalProcedureOfCallingTable_RunsOnCurrentRecord,
//! corpus-pr3316:"LT WithAmb"/With_LocalProcedureOfCallingTableExtension_RunsOnCurrentRecord,
//! corpus-pr3316:"LT WithAmb"/With_HiddenProcedureOfOtherTable_CallsTheCallersProcedure; the neighbors are in
//! tests/neighbors/13050-with-hidden-procedure). Assumption `with-hidden-procedure` until they are in the pin.
//!
//! Entry points: `Checker::accessible_in_with`, `Checker::implicit_record_or_own`, `Checker::hidden_with_member`.
use super::with_region::With;
use super::*;
use al_builtins::assumptions::Assumption;

/// The names that mean something else than without the access rules of `with`, by file and start offset.
#[derive(Default)]
pub(crate) struct PassedOver {
    /// The assumptions each one rests on.
    names: HashMap<(usize, usize), Vec<Assumption>>,
}

impl PassedOver {
    /// The names at `origins` (offset there, offset in file `file`) stand for the ones passed over in the file.
    pub(super) fn copy_to(&mut self, file: usize, origins: &[(usize, usize)]) {
        for (there, at) in origins {
            if let Some(why) = self.names.get(&(file, *at)).cloned() {
                self.names.insert((file, *there), why);
            }
        }
    }

    fn at(&self, file: usize, node: &SyntaxNode) -> &[Assumption] {
        if self.names.is_empty() {
            return &[];
        }
        let at = (file, node.text_range().start().into());
        self.names.get(&at).map_or(&[], Vec::as_slice)
    }

    /// What the name at `node` means rests on `why`.
    pub(super) fn note(&mut self, file: usize, node: &SyntaxNode, why: Assumption) {
        let at = (file, node.text_range().start().into());
        let all = self.names.entry(at).or_default();
        if !all.contains(&why) {
            all.push(why);
        }
    }

    /// `r`, what the code at `node` resolved to, on the assumptions noted for the name.
    pub(super) fn mark(&self, file: usize, node: &SyntaxNode, r: Res) -> Res {
        if matches!(r, Res::AssignCall(_) | Res::WithRegion(_)) {
            return r;
        }
        self.at(file, node).iter().fold(r, |r, &assumption| {
            if r.assumptions().any(|a| a == assumption) {
                return r;
            }
            let inner = Box::new(r);
            Res::Assumed { assumption, inner }
        })
    }
}

impl Checker<'_> {
    /// `cs`, what the record of `with` has under the name at `node`, without the procedures hidden from the code;
    /// `None` when that leaves nothing.
    pub(super) fn accessible_in_with(
        &mut self,
        sc: &Scope,
        with: &With,
        node: &SyntaxNode,
        cs: Vec<Cand>,
    ) -> Option<Vec<Cand>> {
        let Ty::Record { table, .. } = with.subject_type() else {
            return Some(cs);
        };
        let Some(ti) = self.resolve(sc, ObjKind::Table, table) else {
            return Some(cs);
        };
        let (hidden, left): (Vec<Cand>, Vec<Cand>) = cs.iter().cloned().partition(|c| self.hidden_from(sc, ti, c));
        let served = !hidden.is_empty()
            && self.measured_caller(sc, node)
            && !self.names_the_same(sc, with, &name_of(node), &hidden)
            && (left.is_empty() || self.only_built_in_beside(node, &hidden, &left));
        if !served {
            return Some(cs);
        }
        self.passed_over.note(sc.file, node, Assumption::WithHiddenProcedure);
        (!left.is_empty()).then_some(left)
    }

    /// Whether BC was measured with a name passed over at this place: the code of a table, table extension, codeunit, page
    /// or report, every `with` around it on a record, and no current record of a page, OnRun or data item that has a
    /// field or procedure of the name too. Everything else keeps the answer it had.
    fn measured_caller(&mut self, sc: &Scope, node: &SyntaxNode) -> bool {
        let kind = self.ws.objects[sc.oi].kind;
        let in_kind = matches!(
            kind,
            ObjKind::Table | ObjKind::TableExtension | ObjKind::Codeunit | ObjKind::Page | ObjKind::Report
        );
        let on_records = (sc.withs.iter()).all(|w| matches!(w.subject_type(), Ty::Record { .. }));
        if !in_kind || !on_records || super::infer::in_request_page(node) {
            return false;
        }
        if !sc.rec_unqualified || matches!(kind, ObjKind::Table | ObjKind::TableExtension) {
            return true;
        }
        let Some(Ty::Record { table, .. }) = &sc.rec else {
            return true;
        };
        let Some(ti) = self.resolve(sc, ObjKind::Table, table) else {
            return false;
        };
        let name = name_of(node);
        if self.members[ti].field(&name).is_some() {
            return false;
        }
        // Of the current record's and the object's: `implicit_record.rs` decides.
        self.members[ti].procedures_named(&name).is_empty() || self.implicit_record_and_own(sc, &name)
    }

    /// Whether `left`, what the code can access beside the `hidden` procedures, is a built-in method that takes the call at
    /// `node`, one without arguments, as the hidden procedure does. Other overloads were not measured where the choice changes, and a
    /// region (`X.Name`) would have the hidden procedure back.
    fn only_built_in_beside(&self, node: &SyntaxNode, hidden: &[Cand], left: &[Cand]) -> bool {
        let arguments = node.kind() == SyntaxKind::CallExpr
            && node
                .children()
                .nth(1)
                .is_some_and(|args| args.children().next().is_some());
        !arguments
            && self.with_draft.is_none()
            && hidden.iter().all(|c| c.max == 0)
            && left.iter().all(|c| !matches!(c.target, Res::Proc { .. }))
            && left.iter().any(|c| c.min == 0 && c.hidden.is_none())
    }

    /// Whether candidate `c`, a member of a record of table `ti`, is a procedure that the code cannot call on a record.
    pub(super) fn hidden_from(&self, sc: &Scope, ti: usize, c: &Cand) -> bool {
        let Res::Proc { object, offset } = c.target else {
            return false;
        };
        let declared_in = self.ws.object_ast(object);
        let Some(routine) = declared_in
            .routines()
            .find(|r| usize::from(r.syntax().text_range().start()) == offset)
        else {
            return false;
        };
        let (from, to) = (self.ws.objects[object].app, self.ws.objects[sc.oi].app);
        routine.is_local()
            || routine.is_protected() && ti != sc.oi && ti != sc.self_obj
            || routine.is_internal() && from != to && !self.ws.internals_grant_between(&self.ws.apps[from].id, to)
    }

    /// Whether the name means the `hidden` procedures also without the statement: `with Rec do Name()` in the table or
    /// table extension that declares them. Nothing changes there, so it is no assumed step.
    fn names_the_same(&self, sc: &Scope, with: &With, name: &str, hidden: &[Cand]) -> bool {
        let key = name.to_lowercase();
        with.is_current_record()
            && sc.withs.len() == 1
            && !sc.globals.contains_key(&key)
            && !sc.vars.iter().any(|frame| frame.contains_key(&key))
            && hidden
                .iter()
                .all(|c| matches!(c.target, Res::Proc { object, .. } if object == sc.oi))
    }

    /// AR1006, and the lowering refuses the call: a name that a `with` statement passed over, in a page or in the OnRun of
    /// a codeunit with TableNo, where both the implicit record and the object have a procedure of it and the app's manifest
    /// was not read, so that it is not known which one runs (`implicit_record.rs`).
    pub(super) fn implicit_record_or_own(&mut self, sc: &Scope, node: &SyntaxNode, name: &str) {
        if !self.passed_over.at(sc.file, node).is_empty() && self.implicit_with_decides(sc, name) {
            self.diag(
                sc,
                node,
                "AR1006",
                format!(
                    "`{name}` in a with statement is a procedure of the implicit record and of the object: which one runs depends on NoImplicitWith, which is not read for a dependency package"
                ),
            );
        }
    }

    /// Whether the code stands in a page or in the OnRun of a codeunit with TableNo, and both the object and its implicit
    /// record have a procedure `name`, the record's one that the code can access.
    fn implicit_record_and_own(&mut self, sc: &Scope, name: &str) -> bool {
        if !(sc.rec_unqualified && (self.ws.objects[sc.oi].kind == ObjKind::Page || sc.codeunit_on_run)) {
            return false;
        }
        let Some(Ty::Record { table, .. }) = &sc.rec else {
            return false;
        };
        let Some(ti) = self.resolve(sc, ObjKind::Table, table) else {
            return false;
        };
        let of_record: Vec<Cand> = (self.members[ti].procedures_named(name).iter())
            .map(|p| proc_cand(p))
            .collect();
        !self.members[sc.oi].procedures_named(name).is_empty() && of_record.iter().any(|c| !self.hidden_from(sc, ti, c))
    }

    /// The hidden procedure `name` of a `with` statement around `node`, for a name that means nothing else. BC reports
    /// AL0161 (must-not-compile 6405-tryfunction-not-visible-in-extension, corpus PR 3316); the runner does not yet.
    pub(super) fn hidden_with_member(&mut self, sc: &Scope, node: &SyntaxNode, name: &str) -> Option<E> {
        for w in sc.withs.clone().iter().rev() {
            if matches!(w.subject_type(), Ty::Record { .. })
                && let Some(E::Callable(mut cs)) = self.member(sc, w.subject_type(), name)
            {
                self.passed_over
                    .names
                    .remove(&(sc.file, node.text_range().start().into()));
                self.supplied_by(w, node, &mut cs);
                return self.without_local_procedures(sc, w, name, cs).map(E::Callable);
            }
        }
        None
    }
}
