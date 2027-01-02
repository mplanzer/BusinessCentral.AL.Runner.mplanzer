//! Previous and First on the first row of a list whose edit is not saved yet: BC saves nothing, runs no trigger and leaves the
//! row as it is shown; the edit waits for the next move off the row, a page action or Close. Entry point:
//! `stays_on_edited_first_row` (by `page_move`).

use super::*;
use al_builtins::assumptions::{Assumption, assume};
use al_builtins::page_op::PageMethod;

impl Session {
    /// The answer of `how` when it does not leave the edited row the cursor stands on: Previous answers No and First Yes.
    /// The client holds the rows of the view from its first row on and the cursor stands on that row.
    pub(super) fn stays_on_edited_first_row(&mut self, st: &St, how: PageMethod) -> Result<Option<bool>, Signal> {
        let first = match how {
            PageMethod::First => true,
            PageMethod::Previous => false,
            _ => return Ok(None),
        };
        let edited = {
            let s = st.borrow();
            s.open
                && s.cursor == Cursor::Row
                && s.dirty
                && !s.draft
                && s.after_new.is_none()
                && s.window.from_start
                && s.window_held_above.is_none()
                && s.errors.is_empty()
                && s.trigger_errors.is_empty()
        };
        if !edited || !self.is_list(st) || Self::shows_marked_view(st) || self.tree_indentation(st).is_some() {
            return Ok(None);
        }
        // In another key the row may have another place since its last save.
        if st.borrow().window.order_read_again && self.page_rec(st).borrow().key != 0 {
            return Ok(None);
        }
        let key = self.row_key(&self.page_rec(st))?;
        if st.borrow().window.at(&key) != Some(0) {
            return Ok(None);
        }
        assume(Assumption::ListFirstRowKeepsEdit);
        st.borrow_mut().window.edit_kept = Some(key);
        Ok(Some(first))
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
    pub(super) fn save_kept_edit_before_action(&mut self, st: &St) -> Result<(), Signal> {
        if st.borrow().window.edit_kept.is_none() {
            return Ok(());
        }
        self.save_row(st)
    }
}
