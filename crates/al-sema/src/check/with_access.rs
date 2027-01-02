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
    /// The hidden overloads of the ones of which the record has a visible overload too.
    overloads: HashMap<(usize, usize), Vec<Cand>>,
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

    /// The hidden overloads of the name at `node` beside its visible ones.
    pub(super) fn overloads_at(&self, file: usize, node: &SyntaxNode) -> &[Cand] {
        let at = (file, node.text_range().start().into());
        self.overloads.get(&at).map_or(&[], Vec::as_slice)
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
        let (hidden, left): (Vec<Cand>, Vec<Cand>) = cs.into_iter().partition(|c| self.hidden_from(sc, ti, c));
        if hidden.is_empty() {
            return Some(left);
        }
        if left.iter().any(|c| c.hidden.is_none()) {
            // Whether the call would have been a hidden overload is known once its arguments are (`Checker::pick`).
            let at = (sc.file, node.text_range().start().into());
            self.passed_over.overloads.insert(at, hidden);
            // `X.Name`, which a region writes, would have the hidden ones back.
            self.no_region();
            return Some(left);
        }
        if !self.names_the_same(sc, with, &name_of(node), &hidden) {
            self.passed_over.note(sc.file, node, Assumption::WithHiddenProcedure);
        }
        None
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
                self.no_region();
                return Some(E::Callable(cs));
            }
        }
        None
    }
}
