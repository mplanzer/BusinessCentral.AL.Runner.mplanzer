//! What the client shows for a list row that a move saved, when a later move comes back to it.
//!
//! On a page with a repeater and without OnAfterGetCurrRecord the client keeps the rows it holds and runs no trigger when the
//! cursor moves onto one. A row the test edited and left is held as the save stored it, with the values OnModifyRecord and
//! OnModify gave it and its FlowFields calculated after the save, not as it was read before the edit
//! (`RowBlock::hold_saved`). Page code then sees that row in Rec and xRec. A read of the row ends it (`RowBlock::set_rows`,
//! `row_read`). Entry points: `note_row_saved_on_leave` (by `page_move` and GoToKey), `saved_row_shown` (by the ways that show a
//! held row without a read), `arrive_on_saved_row` (by `arrive`) and `saved_rows_after_action`.

use super::*;
use al_builtins::assumptions::{Assumption, assume};
use al_builtins::page_op::PageMethod;

impl Session {
    /// Whether the cursor stands on a stored row the test edited: a move off it saves it.
    pub(super) fn leaves_edited_row(&self, st: &St) -> bool {
        let edited = {
            let s = st.borrow();
            s.cursor == Cursor::Row && s.dirty && !s.draft
        };
        edited && !Self::same_values(&self.page_rec(st).borrow().fields, &self.page_xrec_fields(st))
    }

    /// Whether the row was the new line `New()` started, and the cursor has not left it since. What the client shows when a move
    /// comes back to that row is not measured: it keeps the earlier answer.
    pub(super) fn on_line_new_started(st: &St) -> bool {
        st.borrow().new_line_writes.is_some()
    }

    /// The move `how` that is running saved the edited row Rec stands on: the client holds the saved row from here on. A row
    /// that OnModifyRecord answered false for without storing it stays as it was read.
    pub(super) fn note_row_saved_on_leave(&mut self, st: &St, how: PageMethod) -> Result<(), Signal> {
        // A view of marked rows has its own rule (`marked_row_saved`). BC gives the saved row of a tree another place.
        if !self.is_list(st) || Self::shows_marked_view(st) || self.tree_indentation(st).is_some() {
            return Ok(());
        }
        let rec = self.page_rec(st);
        let Some(at) = self.place_in_order_read(st)? else {
            return Ok(());
        };
        // First on the first row does not leave it: BC saves nothing (`first_row_keeps_edit.rs`). In the shapes that module does
        // not serve the save is still made, and the row keeps what it showed.
        if how == PageMethod::First && at == 0 && st.borrow().window.from_start {
            return Ok(());
        }
        let Some(stored) = self.stored_row(&rec)? else {
            return Ok(());
        };
        if !self.same_stored_fields(&rec, &stored, &rec.borrow().fields)? {
            return Ok(());
        }
        let before = st.borrow().window[at].stored.clone();
        self.note_order_kept(st, at, &before, &stored)?;
        if self.declares_or_ext_declares(st, "onaftergetcurrrecord") {
            return Ok(());
        }
        let saved = rec.borrow().fields.to_vec();
        let shown = self.with_flowfields(st, saved)?;
        st.borrow_mut().window.hold_saved(at, stored, shown);
        Ok(())
    }

    /// The cursor moves onto row `at` and shows it as the client holds it. Flagged when a move saved the row and the client
    /// held it with other values before.
    pub(super) fn saved_row_shown(&self, st: &St, at: usize) {
        let differs = {
            let s = st.borrow();
            (s.window.saved_at(at)).is_some_and(|row| !Self::same_values(&row.shown, &s.window[at].shown))
        };
        if differs {
            self.assume_saved_row(st);
        }
    }

    /// The cursor stands on a row that shows other values than it did before this rule. On a page of the test without parts
    /// the assumption waits for the first call that can see the row (`saved_row_read_by`): a test that comes back to the row
    /// and closes the page does not rest on it.
    fn assume_saved_row(&self, st: &St) {
        let waits = {
            let s = st.borrow();
            s.opened_by_test && s.host.is_none() && s.parts.is_empty()
        };
        if waits {
            st.borrow_mut().window.saved_row_unread = true;
        } else {
            assume(Assumption::ListRowSavedOnLeaveShown);
        }
    }

    /// The test calls `method` on the page or on one of its controls: every call on the open page can see the row it stands on.
    /// Of Close only the code that runs at the close can (`page_code_sees_saved_row`).
    pub(super) fn saved_row_read_by(st: &St, method: PageMethod) {
        let open = st.borrow().open;
        if open && method == PageMethod::Close {
            return;
        }
        if std::mem::take(&mut st.borrow_mut().window.saved_row_unread) && open {
            assume(Assumption::ListRowSavedOnLeaveShown);
        }
    }

    /// A routine of the page or of an extension runs: it can see the row.
    pub(in crate::pages) fn page_code_sees_saved_row(st: &St) {
        if std::mem::take(&mut st.borrow_mut().window.saved_row_unread) {
            assume(Assumption::ListRowSavedOnLeaveShown);
        }
    }

    /// A page event is raised: a subscriber can see the row, unless every one is a manual one that is not bound now.
    pub(in crate::pages) fn subscribers_see_saved_row(&self, st: &St) {
        let object = st.borrow().object as usize;
        if st.borrow().window.saved_row_unread && !self.no_active_subscriber(object) {
            Self::page_code_sees_saved_row(st);
        }
    }

    /// The cursor arrives on the row `key` by the way that reads the stored row (`arrive`): a row a move saved shows what the
    /// client holds instead, also after other code changed the stored row. False for any other row. Flagged when the read
    /// row differs; a row a GoToKey passes on its way is not shown.
    pub(super) fn arrive_on_saved_row(&mut self, st: &St, key: &[Value]) -> Result<bool, Signal> {
        let held = {
            let s = st.borrow();
            let at = s.window.at(key).filter(|&at| s.window.saved_at(at).is_some());
            at.map(|at| s.window[at].shown.clone())
        };
        let Some(held) = held else {
            return Ok(false);
        };
        let rec = self.page_rec(st);
        let passed = (st.borrow().window.goes_to.as_ref()).is_some_and(|want| !Self::same_key(want, key));
        if !passed && !Self::same_values(&held, &rec.borrow().fields) {
            self.assume_saved_row(st);
        }
        rec.borrow_mut().fields = held.into();
        self.set_xrec(st);
        Ok(true)
    }

    /// A page action ran, after which BC reads the rows again: a row a move saved and other code changed since shows the
    /// stored row. The row the page stands on is read with OnAfterGetRecord unless the action's refresh read it, and its FlowFields
    /// are calculated. Another row of a page with OnAfterGetRecord is held as the refresh read it
    /// (`saved_row_read_again`); one the refresh did not read, or in a view in another key, where the save may have moved it, goes back to what
    /// the client held before the save.
    pub(super) fn saved_rows_after_action(&mut self, st: &St) -> Result<(), Signal> {
        let keeps_rows = st.borrow().window.action_saved_rec;
        let rows = st.borrow().window.saved_rows();
        if rows.is_empty() || !st.borrow().open {
            return Ok(());
        }
        let rec = self.page_rec(st);
        let moved = st.borrow().window.order_kept;
        let current = {
            let s = st.borrow();
            let on_row = s.cursor == Cursor::Row && !s.draft && !s.dirty;
            on_row.then(|| self.row_key(&rec)).transpose()?
        };
        for at in rows {
            let row = st.borrow().window[at].clone();
            let probe = Rc::new(RefCell::new(rec.borrow().working_copy()));
            probe.borrow_mut().fields = row.stored.clone().into();
            let Some(stored) = self.stored_row(&probe)? else {
                continue;
            };
            let is_current = current.as_ref().is_some_and(|key| Self::same_key(key, &row.key));
            let read_again = (st.borrow().window.saved_at(at)).is_some_and(|saved| saved.read_again);
            if !is_current && (read_again || !moved || keeps_rows) && Self::same_values(&stored, &row.stored) {
                continue;
            }
            let shown = if is_current {
                if !self.same_stored_fields(&rec, &stored, &rec.borrow().fields)? {
                    assume(Assumption::ListRowSavedOnLeaveShown);
                    rec.borrow_mut().fields = stored.clone().into();
                    self.populate_current(st)?;
                }
                self.calc_current_flowfields(st)?;
                rec.borrow().fields.to_vec()
            } else if self.declares(st, "onaftergetrecord") || moved {
                st.borrow_mut().window.forget_save(at);
                continue;
            } else {
                self.with_flowfields(st, stored.clone())?
            };
            st.borrow_mut().window.hold_saved(at, stored, shown);
        }
        if current.is_some() {
            self.calc_current_flowfields(st)?;
        }
        Ok(())
    }

    /// The refresh after an action read `row` with its row trigger: when a move saved it, the client holds it as read now, with
    /// its FlowFields.
    pub(super) fn saved_row_read_again(&mut self, st: &St, row: &WindowRow) -> Result<(), Signal> {
        let at = {
            let s = st.borrow();
            s.window.at(&row.key).filter(|&at| s.window.saved_at(at).is_some())
        };
        let Some(at) = at else {
            return Ok(());
        };
        let shown = self.with_flowfields(st, row.shown.clone())?;
        st.borrow_mut()
            .window
            .saved_row_read_again(at, row.stored.clone(), shown);
        Ok(())
    }

    /// Calculates the FlowFields of Rec, which the refresh after an action leaves at 0 for a row that changed since the client
    /// read it (corpus-pr3294:"SRS Again Tests"/SavedRow_List_Action_RecAndXRec `after the action`).
    fn calc_current_flowfields(&mut self, st: &St) -> Result<(), Signal> {
        let unedited = Self::same_values(&self.page_rec(st).borrow().fields, &self.page_xrec_fields(st));
        let before = self.page_rec(st).borrow().fields.to_vec();
        self.calc_row_flowfields(st)?;
        if !Self::same_values(&before, &self.page_rec(st).borrow().fields) {
            assume(Assumption::ListRowSavedOnLeaveShown);
        }
        if unedited {
            self.set_xrec(st);
        }
        Ok(())
    }

    /// `fields` with the FlowFields the page shows calculated.
    pub(super) fn with_flowfields(&mut self, st: &St, fields: Vec<Value>) -> Result<Vec<Value>, Signal> {
        let rec = self.page_rec(st);
        let before = std::mem::replace(&mut rec.borrow_mut().fields, fields.into());
        let calculated = self.calc_row_flowfields(st);
        let fields = std::mem::replace(&mut rec.borrow_mut().fields, before);
        calculated.map(|()| fields.into_vec())
    }
}
