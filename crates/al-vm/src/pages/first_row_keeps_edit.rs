//! The first row of a list holds an edit of the test, and a move stays on it: Previous, First, GoToRecord and GoToKey of that row
//! save nothing, run no trigger and leave the row as it is shown; the next move off the row, a page action or Close saves it, also
//! when the stored value was typed again in between (corpus-pr2895:"SRS Tests"/EditedFirstRow_List_Previous_SavesNothing,
//! corpus-pr2895:"SRS Tests"/EditedFirstRow_List_First_SavesNothing, assumption list-first-row-keeps-edit). Entry points:
//! `stays_on_edited_first_row` (by `page_move`), `goes_to_edited_first_row` (by `page_go_to_key`), `takes_kept_edit` (by the save).

use super::*;
use al_builtins::assumptions::{Assumption, assume};
use al_builtins::page_op::PageMethod;

impl Session {
    /// The answer of `how` when it does not leave the edited row the cursor stands on: Previous answers No and First Yes.
    pub(super) fn stays_on_edited_first_row(&mut self, st: &St, how: PageMethod) -> Result<Option<bool>, Signal> {
        let first = match how {
            PageMethod::First => true,
            PageMethod::Previous => false,
            _ => return Ok(None),
        };
        Ok(self.keep_first_row_edit(st)?.then_some(first))
    }

    /// GoToKey and GoToRecord go to the first row and walk down from there, so onto the edited first row itself they do what First
    /// does. Onto any other row, also the edited one, they leave the row and save it.
    pub(super) fn goes_to_edited_first_row(&mut self, st: &St, key: &[Value]) -> Result<bool, Signal> {
        if !Self::holds_edited_row(st) {
            return Ok(false);
        }
        let rec = self.page_rec(st);
        let table = self.table(&rec)?;
        let current = self.row_key(&rec)?;
        let same = key.len() == current.len()
            && table.keys[0].iter().zip(key).zip(&current).all(|((&f, want), now)| {
                ops::convert(want.clone(), &table.fields[f].ty)
                    .is_ok_and(|want| Self::same_key(std::slice::from_ref(&want), std::slice::from_ref(now)))
            });
        Ok(same && self.keep_first_row_edit(st)?)
    }

    fn holds_edited_row(st: &St) -> bool {
        let s = st.borrow();
        s.open
            && s.cursor == Cursor::Row
            && s.dirty
            && !s.draft
            && s.after_new.is_none()
            && s.window_held_above.is_none()
            && s.errors.is_empty()
            && s.trigger_errors.is_empty()
    }

    /// A SetValue of the value shown on a control without OnValidate is no edit
    /// (corpus branch first-row-keeps-edit, FirstRow_List_StoredValueOnly_Previous_Close).
    fn edited_by_client(&self, st: &St) -> bool {
        let s = st.borrow();
        s.set_value_changed
            || s.set_value_validated
            || !Self::same_values(&self.page_rec(st).borrow().fields, &self.page_xrec_fields(st))
    }

    /// Whether the cursor stands on the first row of the view and the row holds an edit: the edit is kept from here on.
    fn keep_first_row_edit(&mut self, st: &St) -> Result<bool, Signal> {
        if !Self::holds_edited_row(st)
            || !self.edited_by_client(st)
            || !self.is_list(st)
            || Self::shows_marked_view(st)
            || self.tree_indentation(st).is_some()
        {
            return Ok(false);
        }
        // In another key the row may have another place since its last save.
        if st.borrow().window.order_read_again && self.page_rec(st).borrow().key != 0 {
            return Ok(false);
        }
        let rec = self.page_rec(st);
        let key = self.row_key(&rec)?;
        if st.borrow().window.at(&key) != Some(0) {
            return Ok(false);
        }
        if !self.window_starts_at_first_row(st, &key)? {
            return Ok(false);
        }
        assume(Assumption::ListFirstRowKeepsEdit);
        st.borrow_mut().window.edit_kept = Some(key);
        Ok(true)
    }

    /// Whether row `key`, the first one the client holds, is the first row of the list. A row that code inserted before it since
    /// the client read the list does not count. The window of a page opened on a later row can start below the first row, and so
    /// can the window of a list served by OnFindRecord, which starts at the row of its last read.
    fn window_starts_at_first_row(&mut self, st: &St, key: &[Value]) -> Result<bool, Signal> {
        let held = (st.borrow().window.edit_kept.as_deref()).is_some_and(|kept| Self::same_key(kept, key));
        if held || st.borrow().window.from_start && !self.declares(st, "onfindrecord") {
            return Ok(true);
        }
        let rec = self.page_rec(st);
        let table = self.table(&rec)?;
        let current = table.primary_key(&rec.borrow().fields);
        let first = self.view_rows(&rec, 1)?;
        Ok((first.first()).is_some_and(|row| Self::same_key(&table.primary_key(row), &current)))
    }

    /// Whether the save that runs now writes an edit Previous or First kept: BC writes it also when the test set the stored
    /// value again.
    pub(super) fn takes_kept_edit(&self, st: &St, rec: &Rec) -> Result<bool, Signal> {
        let Some(kept) = st.borrow_mut().window.edit_kept.take() else {
            return Ok(false);
        };
        Ok(Self::same_key(&kept, &self.row_key(rec)?))
    }

    /// An action saves the kept edit before anything else runs, on every page.
    pub(super) fn save_kept_edit_before_action(&mut self, st: &St, idx: usize) -> Result<(), Signal> {
        if st.borrow().window.edit_kept.is_none() {
            return Ok(());
        }
        self.save_row(st)?;
        if st.borrow().host.is_none() {
            st.borrow_mut().saved_before_run_object = self.run_object_kind(st, idx) == Some(ir::RunKind::Codeunit);
        }
        Ok(())
    }
}
