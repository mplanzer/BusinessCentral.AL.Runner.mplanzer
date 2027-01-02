//! A part without SubPageLink and Provider under a Card, Document or ListPlus host that shows no row, because its table is empty
//! or a filter of the test takes its row: it reads and shows its own rows, as on a host with a row (al-runner issue 11450).
//!
//! Measured by corpus-pr3361:"TP Lone Part Tests" and corpus-pr3361:"TP Lone Part2 Tests" for a ListPart and a CardPart, with and
//! without OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord and OnNewRecord, in the content area and in the FactBoxes, with a
//! SubPageView, over a table of its own, the table of the host and a temporary source its OnOpenPage fills. Entry point:
//! `lone_part_reads` (by `page_first_row_from`) and `lone_part_opens_on_moved_rec` (by `part_rec_row.rs`). The parts with OnFindRecord or OnNextRecord are `unlinked_part.rs`, those with
//! any SubPageLink show no row (`landing.rs`).

use super::*;
use al_builtins::assumptions::{Assumption, assume};

impl Session {
    /// Whether part `st`, on a host opened for view that shows no row, reads its rows as on a host with one.
    pub(super) fn lone_part_reads(&self, st: &St) -> bool {
        let Some((host, control)) = st
            .borrow()
            .host
            .as_ref()
            .and_then(|(h, c)| h.upgrade().map(|h| (h, *c)))
        else {
            return false;
        };
        let linked = page_of(&self.engine(), &host).controls[control]
            .part_link
            .as_ref()
            .is_some_and(|l| !l.entries.is_empty() || l.provider.is_some());
        !linked
            && !["onfindrecord", "onnextrecord"]
                .iter()
                .any(|t| self.declares_or_extended(st, t))
    }

    /// Whether the ListPart `st` over a temporary source opens on the row its OnOpenPage left Rec on though its host `host` shows no
    /// row, opened for view or for edit (`Card_TempLines_NoRow_OpenView_Value`, `Card_TempLines_NoRow_OpenEdit_Value` `B3`).
    pub(super) fn lone_part_opens_on_moved_rec(&self, st: &St, host: &PageState) -> bool {
        host.cursor == Cursor::None
            && !matches!(
                self.engine.object_facts[host.object as usize].page_type,
                Some(al_ir::PageType::Worksheet)
            )
            && self.is_list(st)
            && self.lone_part_reads(st)
    }

    /// Marks the read of a part without a link under a host that shows no row.
    pub(super) fn note_lone_part_read(&self, st: &St) {
        let on_no_row = st
            .borrow()
            .host
            .as_ref()
            .and_then(|(h, _)| h.upgrade())
            .is_some_and(|h| h.borrow().cursor == Cursor::None);
        if on_no_row {
            assume(Assumption::NoRowHostLonePartReads);
        }
    }
}
