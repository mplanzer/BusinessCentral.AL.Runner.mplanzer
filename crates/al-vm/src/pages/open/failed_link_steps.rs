//! A call of the test on a host beside a part whose link value failed its validation (`failed_link.rs`), which asks for a save
//! that fails: BC swallows the error and the host stays on its row. Entry point: `host_step_beside_failed_link`.
//!
//! A GoToKey or GoToRecord to the shown row answers Yes, to another row No (TestRowNotFound as a statement); a filter, a key and an
//! order return as usual. OK leaves the page open. The edit stays or is given up as at a call on a part. A miss and OK try the save
//! of an edit that stays twice (`*_HostKey*`, `*_HostFilter*` and `*_Ok*` of "PGF Host Save Error Tests"). First, Last, Next and
//! Previous stay refused where their save fails (`save_row_before_move`).
//!
//! Also here: the moves of the part beside it (`part_move_beside_failed_link`).

use super::failed_link::{open_pinned, part_host};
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
        if part_host(st).is_some() {
            return match target {
                None => self.part_move_beside_failed_link(st, m, call),
                Some(ControlTarget::Filter) => {
                    self.part_filter_beside_failed_link(st, step_of(m, target, with_args).is_some(), call)
                }
                Some(_) => call(self),
            };
        }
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
        let typed: Vec<&St> = (parts.iter())
            .filter(|p| p.borrow().dirty && p.borrow().part_save_swallowed.is_none())
            .collect();
        let host_typed = st.borrow().dirty;
        let given_up = parts.iter().any(|p| p.borrow().part_save_swallowed.is_some());
        if given_up && !host_typed && typed.is_empty() {
            // The edit of a part was given up, and what the test typed there since (`*_LineError_LinesLast_Ok`, `_HostLast`).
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

    /// The test call `m` on part `st` itself. It saves the typed row only when it would leave it. Where that save fails, and after an edit
    /// that was given up, BC keeps the part on its row: Last answers Yes, First Yes on the first row, every other move No, and a field
    /// search raises nothing as a statement (`*_TwoLines_*`, `*_OneLine_*`, `*_ThreeLines_*`). GoToKey and GoToRecord:
    /// `part_key_in_place_beside_failed_link`.
    fn part_move_beside_failed_link(
        &mut self,
        st: &St,
        m: PageMethod,
        call: impl FnOnce(&mut Self) -> Result<Value, Signal>,
    ) -> Result<Value, Signal> {
        use PageMethod::{FindFirstField, FindNextField, FindPreviousField};
        use PageMethod::{First, GoToKey, GoToRecord, Last, Next, Previous};
        let Some((host, index)) = part_host(st) else {
            return call(self);
        };
        let step = matches!(m, First | Last | Next | Previous | FindNextField | FindPreviousField);
        let moves = step || matches!(m, GoToKey | GoToRecord | FindFirstField);
        if !moves || !Self::failed_link_measured(&host) {
            return call(self);
        }
        let given_up = st.borrow().part_save_swallowed.is_some();
        if given_up && m == FindFirstField {
            return unsupported(
                "TestPart.FindFirstField after the edit of its row was given up beside a failed link value (not pinned)",
            );
        }
        // No row is above the first one, typed or not, and none below the last one.
        let search_ends = match m {
            FindPreviousField => Self::swallowed_beside_failed_link(&host),
            FindNextField => self.part_row_vetoed(st, &host, index)?,
            _ => false,
        };
        if step && (given_up || search_ends || self.part_edit_measured(st, &host)) {
            let (on_first, on_last) = self.part_row_at_ends(st)?;
            let leaves = match m {
                First | Previous | FindPreviousField => !on_first,
                _ => !on_last,
            };
            let typed = !given_up && st.borrow().dirty;
            if given_up || !leaves || typed && self.part_stays_after_save(st, &host)? {
                assume(Assumption::PartLinkErrorSwallowed);
                return Ok(Value::Boolean(m == Last || m == First && on_first));
            }
        }
        if !matches!(m, GoToKey | GoToRecord) {
            Self::refuse_after_lost_part_filter(st, &host)?;
        }
        let before = self.row_key(&self.page_rec(st))?;
        let answer = call(self)?;
        let key = self.row_key(&self.page_rec(st))?;
        if !open_pinned(&host) && st.borrow().cursor == Cursor::Row && !Self::same_values(&before, &key) {
            let back = self.part_row_vetoed(st, &host, index)?;
            if back {
                return unsupported(
                    "a move of a part back to a row that OnModifyRecord answered false for, beside a failed link value (BC still shows the typed value, not implemented)",
                );
            }
        }
        Ok(answer)
    }

    /// Whether GoToKey or GoToRecord of `key` on part `st` stays on the row of the part beside a failed link value, and that row is the
    /// one asked for. It asks for no save on the first row, for that row or where the part has no other; `None`: the call runs as usual.
    pub(in crate::pages) fn part_key_in_place_beside_failed_link(
        &mut self,
        st: &St,
        key: &[Value],
    ) -> Result<Option<bool>, Signal> {
        let Some((host, _)) = part_host(st) else {
            return Ok(None);
        };
        let given_up = st.borrow().part_save_swallowed.is_some();
        if !Self::failed_link_measured(&host) || !given_up && !self.part_edit_measured(st, &host) {
            return Ok(None);
        }
        let own = Self::same_key(key, &self.row_key(&self.page_rec(st))?);
        if !given_up {
            let (on_first, on_last) = self.part_row_at_ends(st)?;
            let leaves = !on_first || !own && !on_last;
            if leaves && !self.part_stays_after_save(st, &host)? {
                Self::refuse_after_lost_part_filter(st, &host)?;
                return Ok(None);
            }
        }
        assume(Assumption::PartLinkErrorSwallowed);
        Ok(Some(own))
    }

    /// `call`, a test call on the filter of part `st`; `sets`: a filter, a key or an order. It asks for the save of the typed row, and where
    /// that fails or the edit was given up before, BC drops it (`*_QuietFilter*` and `*_QuietAscending*` of "PGF Host Save Error Tests").
    fn part_filter_beside_failed_link(
        &mut self,
        st: &St,
        sets: bool,
        call: impl FnOnce(&mut Self) -> Result<Value, Signal>,
    ) -> Result<Value, Signal> {
        let Some((host, index)) = part_host(st) else {
            return call(self);
        };
        if !Self::failed_link_measured(&host) {
            return call(self);
        }
        if sets {
            let given_up = st.borrow().part_save_swallowed.is_some();
            if given_up || self.part_edit_measured(st, &host) && self.part_stays_after_save(st, &host)? {
                assume(Assumption::PartLinkErrorSwallowed);
                if let Some(link) = host.borrow_mut().failed_link.as_mut() {
                    link.lost_part_filters.push(index);
                }
                return Ok(Value::Null);
            }
        }
        Self::refuse_after_lost_part_filter(st, &host)?;
        call(self)
    }

    /// Refuses what would show whether a filter that part `st` lost counts once its row is stored or left: no cell measures it.
    fn refuse_after_lost_part_filter(st: &St, host: &St) -> Result<(), Signal> {
        let index = part_host(st).map(|(_, i)| i);
        let lost =
            (host.borrow().failed_link.as_ref()).is_some_and(|l| l.lost_part_filters.iter().any(|&i| Some(i) == index));
        if lost {
            return unsupported(
                "a move or a filter of a part after a filter that its failed save dropped, beside a failed link value (not pinned)",
            );
        }
        Ok(())
    }

    /// Whether part `st`, control `index` of `host`, stands on a row that OnModifyRecord answered false for.
    fn part_row_vetoed(&self, st: &St, host: &St, index: usize) -> Result<bool, Signal> {
        if st.borrow().cursor != Cursor::Row {
            return Ok(false);
        }
        let key = self.row_key(&self.page_rec(st))?;
        Ok((host.borrow().failed_link.as_ref()).is_some_and(|l| {
            l.veto_rows
                .iter()
                .any(|(i, k)| *i == index && Self::same_values(k, &key))
        }))
    }

    /// Whether part `st` of `host` shows a typed row whose save has a measured form, beside a host without a typed row.
    fn part_edit_measured(&self, st: &St, host: &St) -> bool {
        let typed = {
            let s = st.borrow();
            s.dirty && s.cursor == Cursor::Row && !s.draft
        };
        typed && !host.borrow().dirty && self.save_form_measured(st)
    }

    /// Saves the typed row of part `st` before a move; whether the part stays on it because the save failed.
    fn part_stays_after_save(&mut self, st: &St, host: &St) -> Result<bool, Signal> {
        let held = st.borrow().saved_by_part_call;
        self.save_at_part_call(host, st)?;
        let mut s = st.borrow_mut();
        // The call is the part's own: the focus stays there, and the next edit is held for Close only if it was before.
        s.saved_by_part_call = held;
        let stays = s.dirty || s.part_save_swallowed.is_some();
        if let (true, None, Some((_, index))) = (s.dirty, held, s.host.as_ref()) {
            if let Some(link) = host.borrow_mut().failed_link.as_mut() {
                link.own_moves.push((*index, false));
            }
        }
        Ok(stays)
    }

    /// Whether the last save of the typed row of part `st` was asked for by its own move and failed; `true`: typed into again since.
    pub(super) fn own_move_of(st: &St) -> Option<bool> {
        let (host, index) = part_host(st)?;
        let host = host.borrow();
        let moves = &host.failed_link.as_ref()?.own_moves;
        moves.iter().find(|(i, _)| *i == index).map(|&(_, typed)| typed)
    }

    /// The test types into `st`, which can be a part that `own_move_of` tells about.
    pub(in crate::pages) fn note_typing_after_own_move(st: &St) {
        let Some((host, index)) = part_host(st) else {
            return;
        };
        if let Some(link) = host.borrow_mut().failed_link.as_mut() {
            for (_, typed) in link.own_moves.iter_mut().filter(|(i, _)| *i == index) {
                *typed = true;
            }
        }
    }

    /// Whether the row part `st` shows is the first and the last one of its view.
    fn part_row_at_ends(&mut self, st: &St) -> Result<(bool, bool), Signal> {
        let rec = self.page_rec(st);
        let key = self.row_key(&rec)?;
        let rows = self.row_keys(&rec)?;
        let shown = |row: Option<&Vec<Value>>| row.is_some_and(|row| Self::same_values(row, &key));
        Ok((shown(rows.first()), shown(rows.last())))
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

    /// Whether the rules of this module and of `failed_link.rs` swallowed an error of a save of host `st`.
    pub(in crate::pages) fn swallowed_beside_failed_link(st: &St) -> bool {
        st.borrow().failed_link.as_ref().is_some_and(|l| l.swallowed)
    }

    /// Whether `st` is a host with a failed link value whose parts all have a measured form.
    pub(in crate::pages) fn failed_link_measured(st: &St) -> bool {
        (st.borrow().failed_link.as_ref()).is_some_and(|l| l.scope == FailedLinkScope::Measured)
    }

    /// How often OK tries the failing save of the typed row of `part`: twice, once after a call on a part tried it
    /// (`*_LineTestField_LinesLast_Ok`). `None`: typed again since.
    fn tries_of_part_save(&self, host: &St, part: &St) -> Option<u8> {
        if Self::own_move_of(part) == Some(false) {
            return Some(2);
        }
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
            link.own_moves.retain(|(i, _)| *i != index);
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
