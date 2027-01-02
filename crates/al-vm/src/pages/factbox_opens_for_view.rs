//! A ListPart in the FactBoxes area of a host the test opened for edit (al-runner issue 7392).
//!
//! BC gives such a part no new line: it opens like a part of a host opened for view. A part that shows no row stamps its link values
//! without validating them and runs OnNewRecord and OnAfterGetCurrRecord once, so an OnValidate of the link field that fails does not
//! fail there, and Last and Next of a part with rows do not pass a blank line (the `*_Factbox_*` tests of
//! `Assumption::PartLinkErrorSwallowed`; corpus:"PLACEHOLDER").
//! Entry points: `settle_factbox_mode` (`parts.rs`, before a part is filled), `factbox_call` and `factbox_control_call` (test calls).

use super::*;
use crate::pages::state::FactboxView;
use al_builtins::assumptions::{Assumption, assume};
use al_builtins::page_op::{PageMethod, PageOp, PageRecv};

impl Session {
    /// Sets the mode part `child` (control `control` of `host`) is filled in: for view where the module header says so, else the one it
    /// has from its host.
    pub(super) fn settle_factbox_mode(&mut self, host: &St, control: usize, child: &St) -> Result<(), Signal> {
        if self.factbox_opens_for_view(host, control, child) {
            let mut c = child.borrow_mut();
            c.factbox_view = FactboxView::Rows;
            c.mode = PageMode::View;
            c.new_line = false;
        } else if std::mem::take(&mut child.borrow_mut().factbox_view) != FactboxView::No {
            let mode = host.borrow().mode;
            child.borrow_mut().mode = mode;
            let offers = self.offers_new_line(child)?;
            child.borrow_mut().new_line = offers;
        }
        Ok(())
    }

    /// Whether the tests measure part `child` of `host`: see the module header for the rule, the facts below for its limits.
    fn factbox_opens_for_view(&self, host: &St, control: usize, child: &St) -> bool {
        let on_stored_row = {
            let h = host.borrow();
            h.host.is_none() && h.test_open_edit() && !h.lookup && h.cursor == Cursor::Row && !h.draft
        };
        if !on_stored_row || child.borrow().lookup || !self.has_source(child) {
            return false;
        }
        let engine = self.engine();
        let object = |st: &St| st.borrow().object as usize;
        let part = &page_of(&engine, host).controls[control];
        let linked = part
            .part_link
            .as_ref()
            .is_some_and(|l| l.provider.is_none() && !l.entries.is_empty());
        part.factbox
            && linked
            && !self.part_in_provider_chain(host, control)
            && matches!(
                engine.object_facts[object(host)].page_type,
                Some(
                    ir::PageType::Card
                        | ir::PageType::Document
                        | ir::PageType::ListPlus
                        | ir::PageType::List
                        | ir::PageType::Worksheet
                )
            )
            && engine.object_facts[object(child)].page_type_lower() == "listpart"
            && self.has_repeater(child)
            && !self.page_rec(child).borrow().temporary
            && !self.declares(child, "onfindrecord")
            && !self.declares(child, "onnextrecord")
    }
}
