//! A call of the test on a host beside a part whose link value failed its validation (`failed_link.rs`), which asks for a save
//! that fails: BC swallows the error and the host stays on its row. Entry point: `host_step_beside_failed_link`.
//!
//! A GoToKey or GoToRecord to the shown row answers Yes, to another row No (TestRowNotFound as a statement); a filter, a key and an
//! order return as usual. OK leaves the page open. The edit stays or is given up as at a call on a part. A miss and OK try the save
//! of an edit that stays twice (`*_HostKey*`, `*_HostFilter*` and `*_Ok*` of "PGF Host Save Error Tests"). First, Last, Next and
//! Previous stay refused where their save fails (`save_row_before_move`).

use super::failed_link::open_pinned;
use super::*;
use crate::pages::state::{FailedLinkScope, SaveAsked};
use al_builtins::assumptions::{Assumption, assume};
use al_builtins::page_op::PageMethod;

/// What a host call answers once its save failed.
#[derive(Clone, Copy, PartialEq, Eq)]
enum Step {
    Key,
    Filter,
    Ok,
}

fn step_of(m: PageMethod, target: Option<&ControlTarget>, with_args: bool) -> Option<Step> {
    use PageMethod::{Ascending, GoToKey, GoToRecord, Invoke, SetCurrentKey, SetFilter};
    match (target, m) {
        (None, GoToKey | GoToRecord) => Some(Step::Key),
        (Some(ControlTarget::Filter), SetFilter | SetCurrentKey) => Some(Step::Filter),
        (Some(ControlTarget::Filter), Ascending) if with_args => Some(Step::Filter),
        (Some(ControlTarget::BuiltIn(name)), Invoke) if name == "OK" => Some(Step::Ok),
        _ => None,
    }
}

/// A call outside the cells: main's own way where the merged tests pin the open, else refused.
fn unmeasured_step(st: &St, m: PageMethod) -> Result<(), Signal> {
    if open_pinned(st) {
        return Ok(());
    }
    unsupported(format!(
        "TestPage.{m} on a host with a failed link value and a typed row in a part, in a combination no test has (not pinned)"
    ))
}

impl Session {
    /// Runs `call`, the test call `m` (on `target`) on page `st`, and answers it where a save of the host failed in it.
    pub(in crate::pages) fn host_step_beside_failed_link(
        &mut self,
        st: &St,
        m: PageMethod,
        target: Option<&ControlTarget>,
        with_args: bool,
        call: impl FnOnce(&mut Self) -> Result<Value, Signal>,
    ) -> Result<Value, Signal> {
        let running = (st.borrow().failed_link.as_ref()).is_some_and(|l| l.save_asked.is_some());
        if !Self::failed_link_measured(st) || running || !self.closed_by_test(st) {
            // No cell has a page of a handler or one that code opened.
            return call(self);
        }
        Self::refuse_after_lost_filter(st, m, target)?;
        if st.borrow().part_save_swallowed.is_some() {
            return call(self);
        }
        let step = step_of(m, target, with_args);
        let parts: Vec<St> = st.borrow().parts.iter().map(|(_, part)| part.clone()).collect();
        let typed: Vec<&St> = parts.iter().filter(|p| p.borrow().dirty).collect();
        let host_typed = st.borrow().dirty;
        let given_up = parts.iter().any(|p| p.borrow().part_save_swallowed.is_some());
        if given_up && !host_typed && typed.is_empty() {
            // The edit of a part was given up (`*_LineError_LinesLast_Ok`, `_HostLast`).
            let answer = match (step, m) {
                (Some(Step::Ok), _) => Value::Null,
                (None, PageMethod::Last) if target.is_none() => Value::Boolean(true),
                _ => return call(self),
            };
            assume(Assumption::PartLinkErrorSwallowed);
            return Ok(answer);
        }
        let Some(step) = step else {
            return call(self);
        };
        let part_tries = match (step, typed.as_slice()) {
            (Step::Ok, _) if given_up => None,
            (Step::Ok, [part]) if !host_typed => self.tries_of_part_save(st, part),
            (Step::Ok, []) => Some(0),
            (Step::Ok, [_]) => Some(1),
            (Step::Ok, _) => None,
            _ => Some(0),
        };
        let Some(part_tries) = part_tries else {
            unmeasured_step(st, m)?;
            return call(self);
        };
        let served = if host_typed {
            self.typed_host_save_measured(st)?
        } else {
            step == Step::Ok && !typed.is_empty()
        };
        if !served {
            if step == Step::Filter && !typed.is_empty() {
                return Self::refuse_filter_with_typed_part();
            }
            return call(self);
        }
        let asked = if step == Step::Key {
            SaveAsked::HostKey
        } else {
            SaveAsked::HostStep
        };
        let answer = self.saves_asked_by(st, asked, call);
        if !Self::take_failed_step(st) {
            if step == Step::Filter && !typed.is_empty() {
                return Self::refuse_filter_with_typed_part();
            }
            return answer;
        }
        if step == Step::Key || !matches!(answer, Ok(_) | Err(Signal::Error(_))) {
            return answer;
        }
        if step == Step::Ok {
            let again = if host_typed { Some(st) } else { typed.first().copied() };
            if let Some(page) = again.filter(|_| host_typed || part_tries == 2) {
                self.save_again(st, page)?;
            }
        }
        if step == Step::Filter {
            Self::note_lost_filter(st);
        }
        Ok(Value::Null)
    }

    /// Refuses a key search that finds no row on host `st` with a failed link value, when no failed save keeps the page in place: after a
    /// stored edit BC ends the test with an exception, untyped no cell measures it. Where the merged tests pin the open main answers.
    pub(in crate::pages) fn refuse_key_miss_beside_failed_link(st: &St) -> Result<(), Signal> {
        if st.borrow().failed_link.as_ref().is_some_and(|l| !l.open_pinned) {
            return unsupported(
                "GoToKey or GoToRecord that finds no row, on a host with a link value that failed its validation as the host opened (not pinned)",
            );
        }
        Ok(())
    }

    /// Whether `st` is a host with a failed link value whose parts all have a measured form.
    pub(in crate::pages) fn failed_link_measured(st: &St) -> bool {
        (st.borrow().failed_link.as_ref()).is_some_and(|l| l.scope == FailedLinkScope::Measured)
    }

    /// How often OK tries the failing save of the typed row of `part`: twice, once after a call on a part tried it
    /// (`*_LineTestField_LinesLast_Ok`). `None`: typed again since.
    fn tries_of_part_save(&self, host: &St, part: &St) -> Option<u8> {
        let index = part.borrow().host.as_ref().map(|&(_, i)| i)?;
        let host = host.borrow();
        let tried = (host.failed_link.as_ref()?.tried_parts.iter()).find(|(i, _)| *i == index);
        match tried {
            None => Some(2),
            Some((_, fields)) => Self::same_values(&self.page_rec(part).borrow().fields, fields).then_some(1),
        }
    }

    /// The second save of `page`, the host `st` or a part of it, whose edit stayed after the first.
    fn save_again(&mut self, st: &St, page: &St) -> Result<(), Signal> {
        if !page.borrow().dirty {
            return Ok(());
        }
        match self.saves_asked_by(st, SaveAsked::HostStep, |s| s.save_row(page)) {
            Err(Signal::Error(_)) if Self::take_failed_step(st) => Ok(()),
            other => other,
        }
    }

    /// Whether the step `GoToKey` or `GoToRecord` that runs on `st` had its save fail: it looks only at the shown row.
    pub(in crate::pages) fn step_save_failed(st: &St) -> bool {
        st.borrow().failed_link.as_ref().is_some_and(|l| l.step_failed)
    }

    /// The search of `GoToKey` or `GoToRecord` on `st` after its save failed found no row: an edit that stayed is tried again.
    pub(in crate::pages) fn save_again_at_key_miss(&mut self, st: &St) -> Result<(), Signal> {
        if !Self::step_save_failed(st) || !st.borrow().dirty {
            return Ok(());
        }
        self.save_row(st)
    }

    fn take_failed_step(st: &St) -> bool {
        (st.borrow_mut().failed_link.as_mut()).is_some_and(|l| std::mem::take(&mut l.step_failed))
    }

    /// Notes the failed save that the step on host `st` asked for. `Err(e)` leaves the call, which `host_step_beside_failed_link`
    /// answers; a key search goes on.
    pub(super) fn end_failed_step(&mut self, st: &St, asked: SaveAsked, e: AlError) -> Result<(), Signal> {
        if let Some(link) = st.borrow_mut().failed_link.as_mut() {
            link.step_failed = true;
        }
        match asked {
            SaveAsked::HostStep => Err(Signal::Error(Box::new(e))),
            _ => Ok(()),
        }
    }

    /// Notes that the save of the typed row of part `index` of `host` failed at a call and its edit `stays` or not;
    /// `fields`: what the test typed.
    pub(super) fn note_tried_part(host: &St, index: usize, stays: bool, fields: &[Value]) {
        if let Some(link) = host.borrow_mut().failed_link.as_mut() {
            link.tried_parts.retain(|(i, _)| *i != index);
            if stays {
                link.tried_parts.push((index, fields.to_vec()));
            }
        }
    }

    /// Whether the host's row goes after the typed rows of its parts although a call on a part tried it before: at OK after its
    /// save failed (`*_TestField_LinesLast_QuietTyped_Ok`).
    pub(in crate::pages) fn failed_host_row_goes_last(st: &St) -> bool {
        let s = st.borrow();
        let link = s.failed_link.as_ref();
        link.is_some_and(|l| l.save_asked == Some(SaveAsked::HostStep) && l.save_pending)
    }

    /// The test set a filter, key or order in a step that the page did not take.
    pub(in crate::pages) fn note_lost_filter(st: &St) {
        if let Some(link) = st.borrow_mut().failed_link.as_mut() {
            link.filter_lost = true;
        }
    }

    /// The runner does not keep the filter, key or order of a step whose save failed, BC may.
    fn refuse_after_lost_filter(st: &St, m: PageMethod, target: Option<&ControlTarget>) -> Result<(), Signal> {
        let lost = (st.borrow().failed_link.as_ref()).is_some_and(|l| l.filter_lost);
        let given_up = st.borrow().part_save_swallowed.is_some();
        let on_filter = matches!(target, Some(ControlTarget::Filter));
        let moves = target.is_none()
            && matches!(
                m,
                PageMethod::First
                    | PageMethod::Last
                    | PageMethod::Next
                    | PageMethod::Previous
                    | PageMethod::GoToKey
                    | PageMethod::GoToRecord
                    | PageMethod::FindFirstField
                    | PageMethod::FindNextField
                    | PageMethod::FindPreviousField
            );
        if !lost || !(on_filter || moves && !given_up) {
            return Ok(());
        }
        unsupported(format!(
            "TestPage.{m} after a filter, key or order that the test set while the save of the host failed beside a failed link value (not pinned)"
        ))
    }

    /// BC keeps the typed row for Close here (measured on 28.5 and 29.0, in no test), the runner stores it.
    fn refuse_filter_with_typed_part() -> Result<Value, Signal> {
        unsupported(
            "a filter, key or order of a host with a failed link value while a part holds a typed row (BC stores it at Close, not implemented)",
        )
    }
}
