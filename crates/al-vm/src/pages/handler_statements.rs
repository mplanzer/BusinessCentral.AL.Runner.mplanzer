//! What a page handler's run did besides the calls on its TestPage, for a close measured only for a handler (and the
//! triggers it fires) that does nothing else (`document_handler_error.rs` `line_refused_at_ok_pinned`, `page_run_close.rs`
//! `page_run_save_error_at_action`), and how it caught an error before the close (`handler_catch`, by `caught_errors.rs`).
//!
//! The watch gates on what runs, not on source text: every builtin call that AL code makes while the handler runs passes
//! `exec/run.rs` `builtin_prologue` or, for those the VM runs itself (`BindSubscription`, `ApplicationArea`), `run_special`, and one the cells do not make (a dialog, a record method, IsolatedStorage, a lock, a
//! Codeunit.Run) marks the run. Assignments and calls of AL procedures do
//! not: what they do beside builtin calls touches only variables, and the cells make both (`Cfg.Mode()`, `Cfg.Add`). Two facts no call shows are read from the bodies: that nothing follows the handler's running
//! statement (`last_statement_of`), and that the test method names the record it gave `Page.RunModal` nowhere after the run
//! (`record_unread_after_run`). Entry points: `Session::watch_handler`, `Session::note_handler_call`,
//! `Session::handler_did_only_page_calls`, `Session::handler_in_its_last_statement`, `Session::handler_catch`.
use super::page_run_close::error_with_text;
use super::*;
use crate::capture::root_local;
use crate::caught_errors::{CaughtCounts, CaughtSince, HandlerCatch, TrappedBy};
use al_builtins::builtin_id::{BuiltinId, ids};
use al_builtins::native::AlError;
use al_ir::Stmt;

/// What a close after a page handler that ended needs to know of it (`Session::watch_handler`).
#[derive(Clone, Copy)]
pub(super) struct HandlerTrace {
    /// The counts of caught errors when it started.
    pub(super) caught: CaughtCounts,
    /// It caught an error, and something was written or committed besides the one row a call on its page saves: no pinned
    /// cell has both.
    pub(super) caught_and_wrote: bool,
}

/// The handler that runs now (`PageClients::handler_run`).
pub(crate) struct HandlerRun {
    /// The write mark and the count of commits when it started (`Session::store_moment`).
    store: ((i64, u64), u64),
    /// The counts of caught errors when it started.
    caught: CaughtCounts,
    /// How many calls on TestPages wrote exactly one row (`Session::page_call_of_handler`).
    page_saves: i64,
    /// The frame of the handler itself.
    frame: usize,
    /// It runs inside another handler.
    nested: bool,
    /// The builtin called last.
    last_call: Option<BuiltinId>,
    /// No write call and no lock ran in the open transaction before it.
    idle_transaction: bool,
    /// A call ran that `measured_call` does not name.
    other_call: bool,
}

/// The calls of the cells: those of mode 12 of corpus:"CEM Document Tests"/CemDocModal, and those of the line table's OnModify
/// (corpus:table:"CEM Line"/OnModify: `Format` into a log, `Error` with a literal text). `Error` is also the one an
/// `asserterror` of the handler catches first (corpus:"CEM Caught Document Tests"/CemDocModal).
fn measured_call(id: BuiltinId) -> bool {
    matches!(
        id,
        ids::TESTPART_FIRST_1
            | ids::TESTFIELD_SETVALUE_1
            | ids::TESTPAGE_OK_1
            | ids::TESTACTION_INVOKE_1
            | ids::SYSTEM_FORMAT_1
            | ids::SYSTEM_FORMATDECIMALFIELD_1
            | ids::DIALOG_ERROR_2
    )
}

impl Session {
    /// Runs `handler` watched. A handler inside it is watched for itself; the call that ran it marks the outer one.
    pub(super) fn watch_handler<V>(&mut self, handler: impl FnOnce(&mut Self) -> V) -> (V, HandlerTrace) {
        let run = HandlerRun {
            store: self.store_moment(),
            caught: self.caught_counts(),
            page_saves: 0,
            frame: self.call_stack.len(),
            nested: self.pages.handler_run.is_some(),
            last_call: None,
            idle_transaction: self.tx.phase != crate::transactions::TxPhase::Write && !self.tx.open.locks.any(),
            other_call: false,
        };
        let outer = self.pages.handler_run.replace(run);
        let out = handler(self);
        let run = std::mem::replace(&mut self.pages.handler_run, outer).expect("the watch set above");
        let ((writes, deletes), commits) = run.store;
        let only_saves = self.store_moment() == ((writes + run.page_saves, deletes), commits);
        let trace = HandlerTrace {
            caught: run.caught,
            caught_and_wrote: !only_saves && self.caught_since(run.caught) != CaughtSince::Nothing,
        };
        (out, trace)
    }

    /// Runs `call`, a method of a TestPage or of a control on it. When it wrote one row and nothing else, that is the page's
    /// save, no write of the running handler (corpus:"CEM Caught Document Tests"/DocumentStaticRunModal_HandlerCaughtEditOk_QueryCloseError).
    pub(super) fn page_call_of_handler<V>(&mut self, call: impl FnOnce(&mut Self) -> V) -> V {
        let Some(saves) = self.pages.handler_run.as_ref().map(|r| r.page_saves) else {
            return call(self);
        };
        let ((writes, deletes), commits) = self.store_moment();
        let out = call(self);
        let one_row = self.store_moment() == ((writes + 1, deletes), commits);
        if let Some(run) = &mut self.pages.handler_run {
            run.page_saves = saves + i64::from(one_row);
        }
        out
    }

    /// AL code calls builtin `id` (`None`: a DotNet member).
    #[inline]
    pub(crate) fn note_handler_call(&mut self, id: Option<BuiltinId>) {
        if let Some(run) = &mut self.pages.handler_run {
            run.other_call |= !id.is_some_and(measured_call);
            run.last_call = id;
        }
    }

    /// The running handler and the code it ran made only the cells' calls, wrote and committed nothing, and started in a
    /// transaction without a write call or a lock. Errors caught on the way are `caught_since`'s.
    pub(super) fn handler_did_only_page_calls(&self) -> bool {
        self.pages
            .handler_run
            .as_ref()
            .is_some_and(|run| run.idle_transaction && !run.other_call && run.store == self.store_moment())
    }

    /// What caught the errors AL code caught since the running handler started.
    pub(super) fn caught_since_handler_started(&self) -> Option<CaughtSince> {
        self.pages.handler_run.as_ref().map(|run| self.caught_since(run.caught))
    }

    /// The code running now is the handler's own last statement: no procedure it calls, and nothing of it follows.
    pub(super) fn handler_in_its_last_statement(&self) -> bool {
        let Some(run) = self.pages.handler_run.as_ref().filter(|r| !r.nested) else {
            return false;
        };
        let (Some(call), true) = (self.call_stack.last(), run.frame + 1 == self.call_stack.len()) else {
            return false;
        };
        let routine = &self.engine.program.objects[self.frames[run.frame]].routines[call.routine];
        last_statement_of(routine.body.stmts(), call.pos)
    }

    /// How the running page handler caught `e`, when a cell measured that way before the page closes; `None` for every
    /// other catch. `by`: what trapped it, `None` for a builtin with its result used. The ways, each measured before a handler
    /// error or a return: `asserterror` (corpus:"CEM Caught Run Tests"/CardStaticRun_HandlerCaughtWithAssertError_HandlerError),
    /// also in a procedure of the handler (corpus:"CEM Caught Run Tests"/CardStaticRun_HandlerCaughtInAProcedure_HandlerError);
    /// a TryFunction (corpus:"CEM Caught Run Tests"/CardStaticRun_HandlerCaughtWithTryFunction_HandlerError), `Codeunit.Run`
    /// (corpus:"CEM Caught Run Tests"/CardStaticRun_HandlerCaughtByCodeunitRun_HandlerError) and `JsonObject.ReadFrom` of a Text
    /// (corpus:"CEM Caught Run Tests"/CardStaticRun_HandlerCaughtByJsonReadFrom_HandlerError) with their result used. Every
    /// error but ReadFrom's is an `Error` with a text. Not pinned: a catch by a trigger, by a handler or an event subscriber
    /// that runs inside the handler, or after a write or a commit of the handler.
    pub(crate) fn handler_catch(&self, e: &AlError, by: Option<TrappedBy>) -> Option<HandlerCatch> {
        let run = self.pages.handler_run.as_ref().filter(|r| !r.nested)?;
        if run.store != self.store_moment() || !self.only_the_handlers_code_since(run.frame) {
            return None;
        }
        match by {
            Some(TrappedBy::AssertError) if error_with_text(e) => Some(HandlerCatch::AssertError),
            Some(TrappedBy::TryFunction | TrappedBy::GuardedRun) if error_with_text(e) => {
                Some(HandlerCatch::ResultUsed)
            }
            None if run.last_call == Some(ids::JSONOBJECT_READFROM_2) => Some(HandlerCatch::ResultUsed),
            _ => None,
        }
    }

    /// Every frame from the handler's own (`handler`) on is codeunit code that AL code called: no trigger of another object, no
    /// other handler, no event subscriber.
    fn only_the_handlers_code_since(&self, handler: usize) -> bool {
        let objects = &self.engine.program.objects;
        let (Some(frames), Some(calls)) = (self.frames.get(handler..), self.call_stack.get(handler..)) else {
            return false;
        };
        let called_by_al = |routine: &al_ir::Routine| {
            let subscribes = |a: &al_ir::Attribute| a.name.eq_ignore_ascii_case("EventSubscriber");
            !crate::ui::is_handler_routine(routine) && !routine.attributes.iter().any(subscribes)
        };
        !frames.is_empty()
            && frames.len() == calls.len()
            && frames.iter().all(|o| objects[*o].kind == al_ir::ObjKind::Codeunit)
            && frames
                .iter()
                .zip(calls)
                .skip(1)
                .all(|(o, call)| called_by_al(&objects[*o].routines[call.routine]))
    }

    /// The write mark and the count of commits: equal at two points when nothing was written or committed between them.
    fn store_moment(&self) -> ((i64, u64), u64) {
        (self.write_mark(), self.commits)
    }
}

/// The statement at position `pos` is the last one the body runs: no statement follows it, in no block around it.
pub(super) fn last_statement_of(body: &[Stmt], pos: u32) -> bool {
    match body {
        [.., Stmt::Pos(p), Stmt::Expr(_)] if *p == pos => true,
        [.., Stmt::If(_, yes, no)] => last_statement_of(yes, pos) || last_statement_of(no, pos),
        [
            ..,
            Stmt::Case {
                branches, otherwise, ..
            },
        ] => branches.iter().any(|(_, b)| last_statement_of(b, pos)) || last_statement_of(otherwise, pos),
        _ => false,
    }
}

/// Every static `Page.RunModal(Id, Rec)` of the body gets a local record that no later statement names. A body with a loop
/// has no such order, and a record assigned to or handed to another builtin is not followed.
pub(super) fn record_unread_after_run(body: &[Stmt]) -> bool {
    if has_loop(body) {
        return false;
    }
    // The locals the body names, in the order it runs them; `true`: as the record of a run.
    let mut named: Vec<(usize, bool)> = Vec::new();
    let mut followed = true;
    ir::types::stmt_assigns(body, &mut |place, _| {
        named.extend(root_local(place).map(|l| (l, false)));
    });
    // Assigned whole or in a field, or given to a builtin that may keep it (`RecordRef.GetTable`).
    let mut unfollowed: Vec<usize> = named.drain(..).map(|(l, _)| l).collect();
    ir::types::for_each_expr_post(body, &mut |e| match e {
        ir::Expr::Load(p) => named.extend(root_local(p).map(|l| (l, false))),
        ir::Expr::Builtin {
            id:
                ids::PAGE_RUNMODAL_1
                | ids::PAGE_RUNMODAL_2
                | ids::PAGE_RUNMODAL_3
                | ids::PAGE_RUNMODAL_4
                | ids::PAGE_RUNMODAL_5
                | ids::PAGE_RUNMODAL_6
                | ids::PAGE_RUNMODAL_7,
            args,
            ..
        } if args.len() > 1 => match args.get(1).and_then(local_arg) {
            Some(l) => {
                // The argument itself, when it is a value, was named just before the call.
                if matches!(args[1], ir::Arg::Value(_)) {
                    named.pop();
                }
                named.push((l, true));
            }
            None => followed = false,
        },
        e => {
            if let ir::Expr::Builtin { args, .. } = e {
                unfollowed.extend(args.iter().filter_map(local_arg));
            }
            ir::types::expr_refs(e, &mut |p| named.extend(root_local(p).map(|l| (l, false))));
        }
    });
    followed
        && named
            .iter()
            .enumerate()
            .filter(|(_, (_, run))| *run)
            .all(|(i, (l, _))| named[i + 1..].iter().all(|(other, _)| other != l) && !unfollowed.contains(l))
}

/// The local an argument is, whole.
fn local_arg(a: &ir::Arg) -> Option<usize> {
    match a {
        ir::Arg::Ref(ir::Place::Local(l)) | ir::Arg::Value(ir::Expr::Load(ir::Place::Local(l))) => Some(*l),
        _ => None,
    }
}

fn has_loop(body: &[Stmt]) -> bool {
    body.iter().any(|s| match s {
        Stmt::While(..) | Stmt::Repeat(..) | Stmt::For { .. } | Stmt::Foreach { .. } => true,
        Stmt::If(_, a, b) => has_loop(a) || has_loop(b),
        Stmt::AssertError(b) => has_loop(b),
        Stmt::Case {
            branches, otherwise, ..
        } => branches.iter().any(|(_, b)| has_loop(b)) || has_loop(otherwise),
        _ => false,
    })
}
