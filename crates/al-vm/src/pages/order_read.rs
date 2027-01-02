//! A list in a key other than the primary key, and a save that gives the edited row another place in the view: the client keeps
//! the rows in the order it read them. Next, Previous, First and Last walk that order, and rows past the last one held are
//! read from the view, so the saved row can stand there a second time. A page action or a RunObject reads the rows again in
//! the order of the view; an action that ends with CurrPage.SaveRecord does not (assumption list-keeps-order-read).
//! Before the move saves the row the client reads the rows the move needs: Last up to the end of the view, Next onto the last
//! row held a load. Entry points: `read_on_before_the_save` and `move_in_order_read` (by the moves), `note_order_kept` (by
//! `note_row_saved_on_leave`) and `read_order_again` (after an action).

use super::*;
use al_builtins::assumptions::{Assumption, assume};
use al_builtins::page_op::PageMethod;
use al_builtins::record_op::RecordOp;

impl Session {
    /// The fields that give a row its place in the view of `rec`: the fields of its key and the filtered ones.
    fn place_fields(&self, rec: &Rec) -> Result<Vec<usize>, Signal> {
        let table = self.table(rec)?;
        let r = rec.borrow();
        let mut fields = table.keys[r.key].clone();
        fields.extend(r.filters.iter().map(|f| f.field));
        Ok(fields)
    }

    fn place_differs(&self, rec: &Rec, a: &[Value], b: &[Value]) -> Result<bool, Signal> {
        Ok((self.place_fields(rec)?.into_iter())
            .any(|f| !Self::same_values(std::slice::from_ref(&a[f]), std::slice::from_ref(&b[f]))))
    }

    /// The move `how` is about to save the edited row. When the edit can move the row in the view, the client reads the rows the
    /// move needs first.
    pub(super) fn read_on_before_the_save(&mut self, st: &St, how: PageMethod) -> Result<(), Signal> {
        let rec = self.page_rec(st);
        if rec.borrow().key == 0
            || !self.is_list(st)
            || Self::shows_marked_view(st)
            || self.tree_indentation(st).is_some()
            || st.borrow().window.order_kept
        {
            return Ok(());
        }
        let edited = rec.borrow().fields.clone();
        let xrec = self.page_xrec_fields(st);
        if !self.place_differs(&rec, &edited, &xrec)? {
            return Ok(());
        }
        self.hold_rows_from_the_start(st)?;
        let known = !st.borrow().window.from_start || self.end_held(st);
        let Some(at) = self.place_in_order_read(st)?.filter(|_| !known) else {
            return Ok(());
        };
        let rows = match how {
            PageMethod::Last => LoadRows::ToEnd,
            PageMethod::Next if at + 2 >= st.borrow().window.len() => LoadRows::ALoad,
            _ => return Ok(()),
        };
        let loaded = self.load_after_last_held(st, rows);
        rec.borrow_mut().fields = edited;
        self.set_xrec_fields(st, xrec);
        st.borrow_mut().dirty = true;
        // The rows just read show the values before the save; a list with OnAfterGetCurrRecord reads the row it lands on again.
        let reads_again = self.declares_or_ext_declares(st, "onaftergetcurrrecord");
        st.borrow_mut().window.order_kept = reads_again;
        loaded.map(|_| ())
    }

    /// The rows held do not start at the first row of the view (a move went past the first load, or the page opened further
    /// down): the client holds the rows above them too. The list keeps its rows when it asks its own triggers for them.
    fn hold_rows_from_the_start(&mut self, st: &St) -> Result<(), Signal> {
        if st.borrow().window.from_start || self.declares(st, "onfindrecord") || self.declares(st, "onnextrecord") {
            return Ok(());
        }
        self.hold_rows_of_the_view(st, |_, _| true).map(|_| ())
    }

    /// Holds the rows of the view from its first row on, in whole loads past the row the cursor stands on. A row held already
    /// stays when `keep` says so (the row, and the one the view has); the others are filled in, and their row trigger runs when a
    /// move lands on one (`stand_on_held_row`). False when the view does not hold the row the cursor stands on.
    fn hold_rows_of_the_view(
        &mut self,
        st: &St,
        keep: impl Fn(&WindowRow, &[Value]) -> bool,
    ) -> Result<bool, Signal> {
        let rec = self.page_rec(st);
        let table = self.table(&rec)?;
        let current = self.row_key(&rec)?;
        let probe = Rc::new(RefCell::new(rec.borrow().working_copy()));
        self.ret_used = true;
        let mut more = matches!(
            self.record_op(RecordOp::Find, &probe, &mut [Value::Text("-".into())])?,
            Value::Boolean(true)
        );
        let held = st.borrow().window.to_vec();
        let (mut rows, mut found, mut filled) = (Vec::new(), None, Vec::new());
        // The client reads the next load when the cursor stands on the last row held.
        while more && !(rows.len() % load_size() == 0 && found.is_some_and(|at| at + 1 < rows.len())) {
            let row = probe.borrow().fields.to_vec();
            let key = table.primary_key(&row);
            if Self::same_key(&key, &current) {
                found = Some(rows.len());
            }
            let held = (held.iter().find(|h| Self::same_key(&h.key, &key))).filter(|h| keep(h, &row));
            let shown = match held {
                Some(held) => held.shown.clone(),
                None => {
                    filled.push(key.clone());
                    row.clone()
                }
            };
            rows.push(WindowRow {
                key,
                stored: held.map_or(row, |h| h.stored.clone()),
                shown: self.with_flowfields(st, shown)?,
            });
            self.ret_used = true;
            more = matches!(self.record_op(RecordOp::Next, &probe, &mut [Value::Integer(1)])?, Value::Integer(n) if n != 0);
        }
        if found.is_none() {
            return Ok(false);
        }
        let window = &mut st.borrow_mut().window;
        window.set_rows_around_held(rows);
        window.from_start = true;
        window.filled = filled;
        window.landed_at = None;
        window.forget_eof();
        window.note_later_load(more);
        if !more {
            window.mark_end_known();
        }
        Ok(true)
    }

    /// A move saved the row at `at`, which was held as `before` and is stored as `stored`: whether the save gave it another place
    /// in the view than it has among the rows held.
    pub(super) fn note_order_kept(
        &mut self,
        st: &St,
        at: usize,
        before: &[Value],
        stored: &[Value],
    ) -> Result<(), Signal> {
        let rec = self.page_rec(st);
        if rec.borrow().key == 0
            || st.borrow().window.order_kept
            || !st.borrow().window.from_start
            || !self.place_differs(&rec, before, stored)?
            || !self.holds_the_first_row(st, at, before)?
        {
            return Ok(());
        }
        let probe = Rc::new(RefCell::new(rec.borrow().working_copy()));
        probe.borrow_mut().fields = stored.to_vec().into();
        self.ret_used = true;
        let in_view = matches!(
            self.record_op(RecordOp::Find, &probe, &mut [Value::Text("=".into())])?,
            Value::Boolean(true)
        );
        let serves_rows = self.declares(st, "onfindrecord") || self.declares(st, "onnextrecord");
        let moved = if in_view {
            let above = self.key_beside(&probe, -1)?;
            let below = self.key_beside(&probe, 1)?;
            let end_held = self.end_held(st);
            let s = st.borrow();
            let held = |i: Option<usize>| i.and_then(|i| s.window.get(i)).map(|w| &w.key);
            let same = |a: Option<&Vec<Value>>, b: &Option<Vec<Value>>| match (a, b) {
                (Some(a), Some(b)) => Self::same_key(a, b),
                (None, None) => true,
                _ => false,
            };
            let last_open = at + 1 == s.window.len() && !end_held;
            !same(held(at.checked_sub(1)), &above) || !last_open && !same(held(Some(at + 1)), &below)
        } else {
            !serves_rows
        };
        st.borrow_mut().window.order_kept = moved;
        Ok(())
    }

    /// Whether no row of the view is above the rows held, where the row at `at` was `before` until a save changed it. Asked for a
    /// list with OnFindRecord only: its rows start at the row of its last read.
    fn holds_the_first_row(&mut self, st: &St, at: usize, before: &[Value]) -> Result<bool, Signal> {
        if !self.declares(st, "onfindrecord") {
            return Ok(true);
        }
        let probe = Rc::new(RefCell::new(self.page_rec(st).borrow().working_copy()));
        let first = match at {
            0 => before.to_vec(),
            _ => st.borrow().window[0].stored.clone(),
        };
        probe.borrow_mut().fields = first.into();
        let table = self.table(&probe)?;
        let saved = table.primary_key(before);
        let above = self.rows_from(&probe, -1, 3)?;
        Ok(!(above.iter().skip(1)).any(|row| !Self::same_key(&table.primary_key(row), &saved)))
    }

    /// Whether the last row held is the last of the view, as far as the client knows. The open of a list that serves its rows from
    /// OnNextRecord does not tell it for a view of exactly one load.
    fn end_held(&self, st: &St) -> bool {
        let s = st.borrow();
        s.window.end_known() && (s.window.eof || !s.window.holds_a_load() || !self.declares(st, "onnextrecord"))
    }

    /// The key of the row next to the one `rec` stands on, one step down or up the view.
    fn key_beside(&mut self, rec: &Rec, step: i32) -> Result<Option<Vec<Value>>, Signal> {
        let table = self.table(rec)?;
        Ok(self.rows_from(rec, step, 2)?.get(1).map(|row| table.primary_key(row)))
    }

    /// Where the cursor stands among the rows held. A row the save moved can be held twice: the move that landed on it noted
    /// which one it is.
    pub(super) fn place_in_order_read(&self, st: &St) -> Result<Option<usize>, Signal> {
        let key = self.row_key(&self.page_rec(st))?;
        let s = st.borrow();
        let landed = (s.window.landed_at).filter(|&at| s.window.get(at).is_some_and(|w| Self::same_key(&w.key, &key)));
        Ok(landed.or_else(|| s.window.at(&key)))
    }

    /// A move of a list that keeps the order it read the rows in after a save moved a row. `None` when the list does not stand
    /// in that order.
    pub(super) fn move_in_order_read(&mut self, st: &St, how: PageMethod) -> Result<Option<bool>, Signal> {
        let up_from_new_line = {
            let s = st.borrow();
            let up = how == PageMethod::Previous
                && s.cursor == Cursor::NewLine
                && s.window.landed_at == Some(s.window.len());
            let on_row = s.cursor == Cursor::Row && !s.draft && !s.stale;
            if !s.window.order_kept || s.window.is_empty() || !(up || on_row) {
                return Ok(None);
            }
            up
        };
        let at = if up_from_new_line {
            st.borrow().window.len()
        } else if let Some(at) = self.place_in_order_read(st)? {
            at
        } else {
            return Ok(None);
        };
        let target = match how {
            PageMethod::First => 0,
            PageMethod::Previous if at == 0 => return Ok(Some(false)),
            PageMethod::Previous => at - 1,
            PageMethod::Last => {
                self.read_on_in_order(st, LoadRows::ToEnd)?;
                st.borrow().window.len() - 1
            }
            PageMethod::Next => {
                if at + 2 >= st.borrow().window.len() {
                    self.read_on_in_order(st, LoadRows::ALoad)?;
                }
                if at + 1 == st.borrow().window.len() {
                    self.stand_on_held_row(st, at)?;
                    assume(Assumption::ListKeepsOrderRead);
                    let new_line = st.borrow().new_line;
                    let moved = new_line && self.walk_onto_new_line(st)?;
                    st.borrow_mut().window.landed_at = Some(at + usize::from(moved));
                    return Ok(Some(moved));
                }
                at + 1
            }
            _ => return Ok(None),
        };
        assume(Assumption::ListKeepsOrderRead);
        if self.declares_or_ext_declares(st, "onaftergetcurrrecord") {
            // The client reads the row it lands on again.
            self.read_client_row(st, target)?;
        } else {
            self.stand_on_held_row(st, target)?;
            self.set_xrec(st);
        }
        {
            let mut s = st.borrow_mut();
            s.cursor = Cursor::Row;
            s.draft = false;
            s.window.landed_at = Some(target);
        }
        Ok(Some(true))
    }

    /// Rec is the row at `at` as the client holds it. A row filled in without its row trigger is read now.
    fn stand_on_held_row(&mut self, st: &St, at: usize) -> Result<(), Signal> {
        let row = st.borrow().window[at].clone();
        let rec = self.page_rec(st);
        let filled = st.borrow().window.filled.iter().any(|k| Self::same_key(k, &row.key));
        if !filled || !self.declares_or_ext_declares(st, "onaftergetrecord") {
            rec.borrow_mut().fields = row.shown.into();
            return Ok(());
        }
        let read = self.read_refilled_row(st, &rec, &row.stored)?;
        let window = &mut st.borrow_mut().window;
        window.filled.retain(|k| !Self::same_key(k, &row.key));
        if let Some(held) = window.get_mut(at) {
            held.shown = read.shown;
        }
        Ok(())
    }

    fn read_on_in_order(&mut self, st: &St, rows: LoadRows) -> Result<(), Signal> {
        if !self.end_held(st) {
            self.load_after_last_held(st, rows)?;
        }
        Ok(())
    }

    /// An action ran: the client has read the rows again, and holds them in the order of the view now. Nothing for a list that
    /// kept no other order, and after an action that ended with CurrPage.SaveRecord, which leaves the rows as they are.
    pub(super) fn read_order_again(&mut self, st: &St) -> Result<(), Signal> {
        if !st.borrow().window.order_kept || st.borrow().window.action_saved_rec || st.borrow().cursor != Cursor::Row {
            return Ok(());
        }
        assume(Assumption::ListKeepsOrderRead);
        let held = !st.borrow().draft && self.hold_rows_of_the_view(st, |held, row| Self::same_values(&held.stored, row))?;
        if !held {
            // The next move reads the rows around the row it stands on.
            let mut s = st.borrow_mut();
            s.window.clear();
            s.window.from_start = false;
        }
        Ok(())
    }
}
