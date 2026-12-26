//! The landing of a linked part that shows no row while its top-level Card or Document host stands on a stored row: which of
//! the part's triggers run, how often, and what Rec holds after.
//!
//! BC reads a blank line for such a part whatever its page type and whatever mode the host was opened in, with the single
//! values of the part's filters on its key fields: OnNewRecord, then OnAfterGetCurrRecord (corpus:"PG NRP List Temp Tests"
//! `view open`, `edit open`, `goto H2`, `view host action`, `edit host action`; corpus:"PG NRP Card Part Tests" the same for a
//! CardPart). Rec keeps those values and what OnNewRecord wrote, for an action of the part or of the host that reads it
//! (corpus:"PG EPV Tests", corpus:"PG EPR Tests"), and the part's controls stay blank.
//!
//! That corpus file logs each entry once, however often it ran. How often it runs and whether the link value is validated is
//! Assumption::EmptyPartLandingRuns:
//! - once, the value not validated: a host opened for view, a part page that says `Editable = false`, a part in
//!   `area(FactBoxes)`;
//! - else once, the second of the two runs below: a link value the table relation of its field does not find;
//! - else twice, the value validated before the first run, as the first two of the three runs of a part that has a new line
//!   (`land_on_part_open_line`). `Editable = false` on the part control does not count, nor does `CurrPage.Editable(false)`.
//!
//! A ListPart of a host opened for view is not assumed: corpus:"LT DL Tests" pins its one run. Only its xRec is.
//!
//! xRec, under the same entry: the validation and the first OnNewRecord of two runs read the row the part stood on last, over
//! any number of host rows without part rows, else a blank record; the OnNewRecord of one run and of the second run reads a
//! blank record, OnAfterGetCurrRecord the line itself. A landing on a row after it reads the row the part stood on last in
//! OnAfterGetCurrRecord, as before (`PageState::no_row_held`).
//!
//! A move of the host from a stored row to a stored row reads a part again only when it changes a link value: under the same
//! entry for a part that landed on no row (`empty_part_keeps_link`), under Assumption::ConstLinkedPartKeepsRowsAtHostMove for
//! every part linked by `const(..)` and `filter(..)` terms only, whose link values never change (`keeps_rows_at_host_move`).
//! Another part on a row reads as before.
//!
//! Not here, each as before: a part without a SubPageLink, a part in a Provider chain, another host page type, a host on a new
//! row (`card_part_new_host.rs`) or on no row, and a ListPart that has a new line (`offers_new_line`).
//! Entry points: `Session::leave_empty_landing` and `Session::land_empty_part` (by `page_first_row_from`),
//! `Session::keeps_rows_at_host_move`, `Session::empty_part_keeps_link` and `Session::on_stored_row_of_top_host` (by
//! `parts.rs`).

use super::part_held_row::HeldXRec;
use super::*;
use al_builtins::assumptions::{Assumption, assume};
use al_builtins::page_op::PageMethod;
use al_builtins::value::BufferAssumption;

/// The runs of the blank line of the part.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum Runs {
    /// The one run of a part that takes no new line: the link value is not validated, an error of the triggers fails the open.
    Once,
    /// Two runs, the link value validated before the first.
    Twice,
    /// The second of two runs: the link value fails its table relation, which ends the first without an error to the caller.
    Second,
}

impl Session {
    /// Page `st` looks for a first row again: after an empty landing of this module, xRec is the row the part stood on last. A
    /// part that never stood on one reads the link values there, as at its first landing on a row; answers whether it is one.
    pub(super) fn leave_empty_landing(&mut self, st: &St) -> Result<bool, Signal> {
        let Some(mut held) = st.borrow_mut().no_row_held.take() else {
            return Ok(false);
        };
        let never_on_row = self.blank_held_xrec(st, &held.row).is_some();
        if never_on_row {
            for (pos, value) in self.filter_stamps(st)?.1 {
                held.row[pos] = value;
            }
        }
        self.held_into_xrec(st, &held);
        Ok(never_on_row)
    }

    /// Lands part `st`, which found no row, when it is a part this module owns; answers whether it did. `never_on_row`: what
    /// `leave_empty_landing` answered.
    pub(super) fn land_empty_part(&mut self, st: &St, never_on_row: bool) -> Result<bool, Signal> {
        let Some(runs) = self.empty_part_runs(st)? else {
            if never_on_row {
                // A landing on no row this module does not own, its host on no row for example: the part still never stood on one.
                let table = self.page_rec(st).borrow().table as usize;
                let blank = self.initial_fields(table).into_vec();
                st.borrow_mut().no_row_held = Some(HeldXRec::read(blank));
            }
            return Ok(false);
        };
        let pinned = runs == Runs::Once && st.borrow().mode == PageMode::View && self.has_repeater(st);
        if !pinned && self.observes_empty_landing(st, runs)? {
            assume(Assumption::EmptyPartLandingRuns);
        }
        if never_on_row {
            self.blank_xrec(st);
        }
        let held = self.held_row_on_blank_landing(st)?;
        let ran = match runs {
            Runs::Once | Runs::Second => self.blank_run_without_validation(st, pinned),
            Runs::Twice => self.two_blank_runs(st),
        };
        if runs == Runs::Once {
            ran?;
        } else {
            match ran {
                // BC swallows the error, runs the rest of the landing in part, and ends the test at the next action of the page.
                Err(Signal::Error(_)) => {
                    return unsupported(
                        "an error raised by OnValidate of the link field, OnNewRecord or OnAfterGetCurrRecord of an editable part that shows no row (what BC runs after it is not modelled)",
                    );
                }
                other => other?,
            }
        }
        st.borrow_mut().no_row_held = Some(held);
        Ok(true)
    }

    fn blank_xrec(&mut self, st: &St) {
        let table = self.page_rec(st).borrow().table as usize;
        let blank = self.initial_fields(table);
        self.set_xrec_fields(st, blank.into_vec());
    }

    /// Whether `host` is a top-level Card or Document that stands on a stored row.
    pub(super) fn on_stored_row_of_top_host(&self, host: &St) -> bool {
        let on_row = {
            let h = host.borrow();
            h.cursor == Cursor::Row && !h.draft
        };
        on_row && self.top_card_or_document(host) && self.has_source(host)
    }

    /// The host of part `child` moves from a stored row to a stored row. What was typed into a part is saved before it reads:
    /// not measured for a part that keeps its rows, so such a part reads.
    fn follows_between_stored_rows(&self, host: &St, child: &St) -> bool {
        let c = child.borrow();
        c.open && !c.dirty && c.read_on_host_row && self.on_stored_row_of_top_host(host)
    }

    /// Part `child` landed on no row (`land_empty_part`): a move of `host` that keeps its link values reads it no more
    /// (`sync_part` compares them and calls `empty_part_kept`).
    pub(super) fn empty_part_keeps_link(&self, host: &St, child: &St) -> bool {
        child.borrow().no_row_held.is_some() && self.follows_between_stored_rows(host, child)
    }

    /// Part `child` was left as it is because its link values are the same: assumed for a part that landed on no row.
    pub(super) fn empty_part_kept(&mut self, child: &St) -> Result<(), Signal> {
        if child.borrow().no_row_held.is_some() && self.observes_empty_landing(child, Runs::Once)? {
            assume(Assumption::EmptyPartLandingRuns);
        }
        Ok(())
    }

    /// Whether part `child` of `host`, linked through `link` by no field of the host, keeps what it shows while the host moves.
    /// A GoToKey of a host opened for view: corpus:"PG NRP List Temp Tests"/Rec_LT_L3_V0_A#'goto H2' (no row),
    /// corpus:"PG NRP List Table Tests"/Rec_LR_L7_V0_B#'goto H2' (a row). Every other move and mode is
    /// Assumption::ConstLinkedPartKeepsRowsAtHostMove.
    pub(super) fn keeps_rows_at_host_move(&mut self, host: &St, child: &St, link: Option<&ir::PartLink>) -> bool {
        let reads_no_host_field = link.is_some_and(|l| {
            l.provider.is_none() && !l.entries.is_empty() && l.entries.iter().all(|e| e.host_field().is_none())
        });
        if !reads_no_host_field || !self.follows_between_stored_rows(host, child) {
            return false;
        }
        let go_to_key = (self.host_move_running).is_some_and(|m| m.method == PageMethod::GoToKey);
        if !go_to_key || host.borrow().mode != PageMode::View {
            assume(Assumption::ConstLinkedPartKeepsRowsAtHostMove);
        }
        true
    }

    /// How often the blank line of part `st` reads; `None` for a part this module does not own.
    fn empty_part_runs(&mut self, st: &St) -> Result<Option<Runs>, Signal> {
        let Some((host, control)) = (st.borrow().host.as_ref()).and_then(|(h, c)| h.upgrade().map(|h| (h, *c))) else {
            return Ok(None);
        };
        let host_on_row = {
            let h = host.borrow();
            h.cursor == Cursor::Row && !h.draft
        };
        let owned = host_on_row
            && self.top_card_or_document(&host)
            && self.has_source(st)
            && self.part_linked(st)
            && !self.part_in_provider_chain(&host, control);
        if !owned {
            return Ok(None);
        }
        let no_new_line = st.borrow().mode == PageMode::View
            || self.says_editable_false(st)
            || page_of(&self.engine(), &host).controls[control].factbox;
        Ok(Some(if no_new_line {
            Runs::Once
        } else if self.link_value_not_in_relation(st)?.is_some() {
            Runs::Second
        } else {
            Runs::Twice
        }))
    }

    /// Whether code can tell how often the blank line of part `st` read: a trigger or subscriber of the two events, or, when
    /// the link value is validated, code on a field it is put on.
    fn observes_empty_landing(&mut self, st: &St, runs: Runs) -> Result<bool, Signal> {
        let object = st.borrow().object as usize;
        let page_code = ["onnewrecord", "onaftergetcurrrecord"].iter().any(|t| {
            self.declares_or_ext_declares(st, t) || self.engine().events.is_subscribed(object, &format!("{t}event"))
        });
        if page_code || runs != Runs::Twice {
            return Ok(page_code);
        }
        let stamped = self.filter_stamps(st)?.1;
        let rec = self.page_rec(st);
        let table = self.table(&rec)?;
        for (pos, _) in stamped {
            if self.validate_code_on(&table, pos)? {
                return Ok(true);
            }
        }
        Ok(false)
    }

    /// Two runs. The second starts from a fresh record: it does not see what OnNewRecord wrote in the first. A link value that
    /// failed its OnValidate has had its one run already (`part_open_link_validate_failed`).
    fn two_blank_runs(&mut self, st: &St) -> Result<(), Signal> {
        self.blank_runs_of_part(st, 1)?;
        if st.borrow().link_validate_failed {
            return Ok(());
        }
        self.blank_run_without_validation(st, false)
    }

    /// One run of the blank line, the link value not validated. `pinned`: a ListPart of a host opened for view, of which only a
    /// read of xRec is assumed.
    fn blank_run_without_validation(&mut self, st: &St, pinned: bool) -> Result<(), Signal> {
        let rec = self.page_rec(st);
        let table = rec.borrow().table as usize;
        let fresh = self.initial_fields(table);
        rec.borrow_mut().fields = fresh;
        self.stamp_from_filters(st, false)?;
        let blank = self.initial_fields(table);
        self.xrec_of_landing(st, blank.into_vec(), pinned);
        self.page_trigger(st, "onnewrecord", vec![Value::Boolean(true)])?;
        self.page_event(st, "onnewrecordevent", None, Some(true))?;
        let line = rec.borrow().fields.clone();
        self.xrec_of_landing(st, line.into_vec(), pinned);
        self.populate_expressions(st)?;
        self.curr_record_trigger(st)
    }

    /// xRec holds `row`. `marked`: a read of a field this changes marks Assumption::EmptyPartLandingRuns (`xrec_measured` ends
    /// it).
    fn xrec_of_landing(&mut self, st: &St, row: Vec<Value>, marked: bool) {
        let changed = Self::differing_fields(&self.page_xrec_fields(st), &row);
        self.set_xrec_fields(st, row);
        if marked && let Some(x) = self.page_xrec_record(st) {
            BufferAssumption::mark(
                &mut x.borrow_mut().buffer_assumption,
                Assumption::EmptyPartLandingRuns,
                changed,
            );
        }
    }
}
