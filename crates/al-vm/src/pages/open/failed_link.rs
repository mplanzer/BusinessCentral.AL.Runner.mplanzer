//! A part whose link value fails its validation as the host opens (al-runner issue 7392).
//!
//! BC swallows an `Error(...)` of the validation, puts the line back as stamped, runs OnNewRecord and OnAfterGetCurrRecord once and
//! goes on; from then on the host and all its parts take no new line and say Editable No, and a part that showed no row shows none
//! (`Assumption::PartLinkErrorSwallowed`). Entry points: `part_open_link_validate_failed` (part_links.rs, the validation of a blank
//! line), `blank_line_beside_failed_link` (the parts that open after it), `call_beside_failed_link` and
//! `control_call_beside_failed_link` (test calls), `read_part_after_failed_link` (every later read of a part). What the test typed
//! into the host is stored at the first call on a part as on every other page (`part_call_stores_pending.rs`):
//! `save_typed_host_beside_failed_link` says which calls reach that rule here.
//! No error of that save reaches the test, at the call or as the page closes: `failed_save_beside_failed_link` says which edit stays.
//!
//! Only parts of the content area. A host with a part in the FactBoxes area keeps main's answer: BC does not validate the link value of
//! such a part at the open, which is not modelled.
//!
//! On a Document whose open the merged tests pin (`FailedLink::open_pinned`) main went on after the error: a shape no cell measures
//! keeps main's answer there. On every other host main refused the open, and such a shape is still refused.

use super::*;
use crate::pages::state::{FailedLink, FailedLinkScope, LinkReopen, SaveAsked, SavedAtPartCall};
use al_builtins::assumptions::{Assumption, assume};
use al_builtins::filter::FilterExpr;
use al_builtins::native::{AlError, text_of};
use al_builtins::page_op::{PageMethod, PageOp, PageRecv};

/// What BC does with the error of a link value (`Session::failed_link_answer`).
enum Answer {
    /// The error is swallowed and the open goes on.
    Swallowed,
    /// The open raises it.
    Raised,
    /// The open raises it with the code of the client's abort.
    Aborted,
    /// BC does something else, or no cell measures it: the fact.
    Refused(&'static str),
}

impl Session {
    /// The first validation of a part's link value raised `e` as the host opened, or as the test typed another value into the host
    /// field the link reads. `Error(...)` is swallowed (corpus:"LT QJ Part Propagation Tests"/QT_ValPartSplit_Empty_Last_KeyValidateErrors
    /// `open = ok`, `log-open = T.Doc.V(H1 x= ln=0) V.NEW(H1 0 x= 0 below=Yes) V.AGCR(H1 0 a=0 x=H1 0)`;
    /// corpus:"LT QJ Part Propagation Tests"/QT_ValPartPlain_Empty_Last_KeyValidateErrors;
    /// corpus:"PGA LV Link Validate Hosts"/CardBoth_EmptyLines_LinkValidateFails and the CardSplit_, CardDelayed_ and
    /// ListPlusBoth_ tests beside it).
    ///
    /// The first two tests pin a Document host whose part sets both or neither of AutoSplitKey and DelayedInsert: such an open
    /// carries no mark. Everything else is a cell of the assumption, or is refused with the fact.
    pub(super) fn part_open_link_validate_failed(
        &mut self,
        st: &St,
        mut e: Box<AlError>,
        first: bool,
    ) -> Result<(), Signal> {
        let reopen = st.borrow().link_reopen;
        if !first || (!self.part_open_running && reopen == LinkReopen::No) {
            return Err(Signal::Error(e));
        }
        let Some((host, control)) = part_host(st) else {
            return Err(Signal::Error(e));
        };
        let answer = if reopen == LinkReopen::Done {
            Answer::Refused("after another value of the host field was accepted")
        } else {
            self.failed_link_answer(&host, control, st, &e)
        };
        match answer {
            Answer::Swallowed => {}
            Answer::Raised => {
                assume(Assumption::PartLinkErrorSwallowed);
                return Err(Signal::Error(e));
            }
            Answer::Aborted => {
                assume(Assumption::PartLinkErrorSwallowed);
                e.code = "ClientPageAbort:FormAbort".into();
                return Err(Signal::Error(e));
            }
            Answer::Refused(fact) => {
                return unsupported(format!(
                    "a part's link value failed its validation as the host opened, {fact} (not pinned)"
                ));
            }
        }
        let open_pinned = self.failed_open_pinned(&host, st);
        // The merged tests measure Error(...), not a TableRelation that finds nothing in a part after the failed one.
        let after_failed = host.borrow().failed_link.is_some();
        if reopen != LinkReopen::No || !open_pinned || (after_failed && e.raised_by.relation.is_some()) {
            assume(Assumption::PartLinkErrorSwallowed);
        }
        // What an earlier link value's OnValidate assigned is gone too: only the stamp is left.
        let rec = self.page_rec(st);
        let table = rec.borrow().table as usize;
        let failed = std::mem::replace(&mut rec.borrow_mut().fields, self.initial_fields(table));
        self.stamp_from_filters(st, false)?;
        if !Self::same_values(&failed, &rec.borrow().fields) {
            assume(Assumption::PartLinkErrorSwallowed);
        }
        let saves = SavesAsked::take(st);
        let went_on = self.part_trigger_and_event(st, "onnewrecord", "onnewrecordevent", Some(true), open_pinned)?;
        saves.refuse_new_ones(st, !open_pinned)?;
        if went_on {
            self.set_xrec(st);
            self.part_trigger_and_event(
                st,
                "onaftergetcurrrecord",
                "onaftergetcurrrecordevent",
                None,
                open_pinned,
            )?;
        }
        // What GetLastErrorText reads after the swallowed error is not pinned.
        self.replace_last_error(al_builtins::native::unpinned_error());
        let host_key = self.row_key(&self.page_rec(&host))?;
        let scope = if !self.is_card_or_document(&host) {
            FailedLinkScope::OpenOnly
        } else if shows_row(&host)
            && self.error_measured(&host, control, &e)
            && self.other_parts_measured(&host, control)
        {
            FailedLinkScope::Measured
        } else {
            FailedLinkScope::AsBefore
        };
        let rows = self.view_row_count(st)?;
        let mut h = host.borrow_mut();
        let link = h.failed_link.get_or_insert_with(|| FailedLink {
            host_key,
            scope,
            parts: Vec::new(),
            rows_at_open: Vec::new(),
            open_pinned,
            typing: None,
            typed: false,
            save_pending: false,
            swallowed: false,
            vetoed: Vec::new(),
            veto_rows: Vec::new(),
            lost_part_filters: Vec::new(),
            step_failed: false,
            filter_lost: false,
            tried_parts: Vec::new(),
            own_moves: Vec::new(),
            focus_moved: false,
            save_asked: None,
            read_again: false,
        });
        link.parts.push(control);
        link.rows_at_open.push((control, rows));
        Ok(())
    }

    /// Whether the merged tests pin the open of `host` with the failed part `st`: a Document, both or neither of AutoSplitKey and
    /// DelayedInsert.
    fn failed_open_pinned(&self, host: &St, st: &St) -> bool {
        let engine = self.engine();
        let object = st.borrow().object as usize;
        let on = |name: &str| {
            (engine.program.objects[object].properties.iter()).any(|(k, v)| k.eq_ignore_ascii_case(name) && is_true(v))
        };
        engine.object_facts[host.borrow().object as usize].page_type == Some(al_ir::PageType::Document)
            && on("AutoSplitKey") == on("DelayedInsert")
    }

    /// What BC does with the error `e` of the link value of part `control` of `host` (the cells of the assumption).
    fn failed_link_answer(&self, host: &St, control: usize, st: &St, e: &AlError) -> Answer {
        use al_ir::PageType::{Card, Document, List, ListPlus, StandardDialog, Worksheet};
        let engine = self.engine();
        let controls = &page_of(&engine, host).controls;
        let h = host.borrow();
        let page_type = engine.object_facts[h.object as usize].page_type.as_ref();
        let by_error = raised_by_error_statement(e);
        let measured = self.other_parts_measured(host, control);
        if self.failed_open_pinned(host, st)
            && !(measured && self.only_part(host) && e.code == "NCLCSRTS:TableErrorStr")
        {
            // The merged tests' form, or a neighbor of it that no cell contradicts.
            let on_row = h.cursor == Cursor::Row && !h.draft;
            return if h.lookup && on_row && by_error && measured && self.only_part(host) {
                Answer::Aborted
            } else {
                Answer::Swallowed
            };
        }
        if !matches!(
            page_type,
            Some(Card | Document | List | ListPlus | StandardDialog | Worksheet)
        ) {
            Answer::Refused("on a host of a page type whose sequence differs or is not measured")
        } else if controls[control].factbox {
            Answer::Refused("in the FactBoxes area")
        } else if h.cursor != Cursor::Row || h.draft {
            Answer::Refused("on a host that shows no stored row")
        } else if h.failed_link.is_some() && e.raised_by.relation.is_some() && self.one_plain_relation(host, control) {
            // After a part whose link value failed, BC swallows the error of a TableRelation too.
            Answer::Swallowed
        } else if !self.is_card_or_document(host)
            && (h.lookup || !by_error || (controls.iter().filter(|c| c.kind == ir::ControlKind::Part)).count() > 1)
        {
            Answer::Refused(
                "on a host that is no Card or Document, for lookup, beside another part or with an error other than Error(...)",
            )
        } else if !measured {
            // With a part linked through a Provider BC ends the test ("Page ... has to close.").
            Answer::Refused(
                "beside a part linked through a Provider or a part or link value of another unmeasured form",
            )
        } else if h.lookup && by_error && self.only_part(host) {
            Answer::Aborted
        } else if !h.lookup && e.code == "NCLCSRTS:TableErrorStr" && self.only_part(host) {
            // FieldError.
            Answer::Raised
        } else if h.lookup || !by_error {
            Answer::Refused("with an error other than Error(...), or than FieldError on the only part")
        } else {
            Answer::Swallowed
        }
    }

    /// Whether the cells have the error `e` of the link value of part `control` of `host`: an `Error(...)`, or a missing row of a plain
    /// TableRelation after another part's link value failed.
    fn error_measured(&self, host: &St, control: usize, e: &AlError) -> bool {
        raised_by_error_statement(e)
            || (host.borrow().failed_link.is_some()
                && e.raised_by.relation.is_some()
                && self.one_plain_relation(host, control))
    }

    /// Whether the parts of `host` have a form the cells have beside a failed link value of part `control`: it is the only part, or all
    /// have the form of `part_measured_beside`. None stands in the FactBoxes area, is linked through a Provider or asks its page trigger for
    /// rows.
    pub(super) fn other_parts_measured(&self, host: &St, control: usize) -> bool {
        let engine = self.engine();
        let page = page_of(&engine, host);
        if self.only_part(host) {
            let h = host.borrow();
            let own = h.parts.iter().find(|(i, _)| *i == control);
            return !page.controls[control].factbox
                && (page.controls[control].part_link.as_ref()).is_none_or(|l| l.provider.is_none())
                && self.link_values_keep_their_text(host, control)
                && own.is_none_or(|(_, p)| !self.declares(p, "onfindrecord") && !self.declares(p, "onnextrecord"));
        }
        (page.controls.iter().enumerate())
            .filter(|(_, c)| c.kind == ir::ControlKind::Part)
            .all(|(i, _)| self.part_measured_beside(host, i))
    }

    fn only_part(&self, host: &St) -> bool {
        let engine = self.engine();
        let controls = &page_of(&engine, host).controls;
        controls.iter().filter(|c| c.kind == ir::ControlKind::Part).count() == 1
    }

    /// Whether part `control` of `host` has the form of the parts of the cells: a visible ListPart of the content area, linked by one
    /// field or not at all, whose page and control set nothing else that can matter. AutoSplitKey changes no answer, DelayedInsert
    /// only the one of a failing save of the part's row (`edit_stays_after`).
    pub(super) fn part_measured_beside(&self, host: &St, control: usize) -> bool {
        // The properties the cells set, and those that only name, describe or place the page or the control.
        const PAGE: [&str; 13] = [
            "pagetype",
            "sourcetable",
            "autosplitkey",
            "delayedinsert",
            "caption",
            "captionml",
            "applicationarea",
            "usagecategory",
            "extensible",
            "permissions",
            "obsoletestate",
            "obsoletereason",
            "obsoletetag",
        ];
        const CONTROL: [&str; 9] = [
            "subpagelink",
            "updatepropagation",
            "visible",
            "applicationarea",
            "caption",
            "captionml",
            "tooltip",
            "tooltipml",
            "provider",
        ];
        let engine = self.engine();
        let at_host = &page_of(&engine, host).controls[control];
        let h = host.borrow();
        let Some((_, part)) = h.parts.iter().find(|(i, _)| *i == control) else {
            return false;
        };
        let object = part.borrow().object as usize;
        let properties = &engine.program.objects[object].properties;
        let only = |known: &[&str], name: &str| known.contains(&name.to_ascii_lowercase().as_str());
        !at_host.factbox
            && engine.object_facts[object].page_type_lower() == "listpart"
            && properties.iter().all(|(k, _)| only(&PAGE, k))
            && at_host.props.iter().all(|(k, _)| only(&CONTROL, k))
            && !self.declares(part, "onfindrecord")
            && !self.declares(part, "onnextrecord")
            && at_host.part_link.as_ref().is_none_or(|l| {
                l.provider.is_none()
                    && l.view.is_none()
                    && matches!(l.entries.as_slice(), [] | [ir::LinkEntry::Field(..)])
            })
            && self.link_values_keep_their_text(host, control)
    }

    /// Whether every link value of part `control` of `host` reads the same in the host field and in the part's field. It does not when a
    /// Text holds lower-case letters and the part's field is a Code: BC then reads the part again at every step of the host (the
    /// `*_TextLink_*` cells of "PGF Typed Host Tests"), which is not modelled.
    pub(super) fn link_values_keep_their_text(&self, host: &St, control: usize) -> bool {
        let engine = self.engine();
        let h = host.borrow();
        let link = page_of(&engine, host).controls[control].part_link.as_ref();
        let part = h.parts.iter().find(|(i, _)| *i == control).map(|(_, part)| part);
        let (Some(link), Some(part)) = (link.filter(|l| l.provider.is_none()), part) else {
            return true;
        };
        let at_host = self.page_rec(host);
        let table = |rec: &Rec| engine.program.objects[rec.borrow().table as usize].table.as_ref();
        let (Some(from), Some(to)) = (table(&at_host), table(&self.page_rec(part))) else {
            return true;
        };
        link.entries.iter().all(|entry| {
            let ir::LinkEntry::Field(own, theirs) = entry else {
                return true;
            };
            let (from, to) = (&from.fields[*theirs].ty, &to.fields[*own].ty);
            let value = at_host.borrow().fields[*theirs].clone();
            from == to || ops::convert(value.clone(), to).is_ok_and(|v| text_of(&v) == text_of(&value))
        })
    }

    /// Whether part `control` of `host`, a Card or a Document, has one link field, with a TableRelation that names a table alone.
    fn one_plain_relation(&self, host: &St, control: usize) -> bool {
        let engine = self.engine();
        let part = host
            .borrow()
            .parts
            .iter()
            .find(|(i, _)| *i == control)
            .map(|(_, p)| p.clone());
        let link = page_of(&engine, host).controls[control].part_link.as_ref();
        let (Some(part), Some([ir::LinkEntry::Field(own, _)])) = (part, link.map(|l| l.entries.as_slice())) else {
            return false;
        };
        self.is_card_or_document(host)
            && (self.table(&self.page_rec(&part))).is_ok_and(|table| self.relation_is_plain(&table, *own))
    }

    /// Whether a TableRelation of a field link of part `control` stops the open of `host` before the validation (the cells of the
    /// assumption: a Card or Document that opens on a stored row).
    pub(super) fn opens_on_field_link(&self, host: &St, control: usize) -> bool {
        let h = host.borrow();
        self.part_open_running
            && self.one_plain_relation(host, control)
            && self.part_measured_beside(host, control)
            && self.other_parts_measured(host, control)
            && h.failed_link.is_none()
            && !h.lookup
            && h.cursor == Cursor::Row
            && !h.draft
    }

    /// Runs trigger `name` of a part whose link value failed and then its page event. `false`: one of them raised an `Error(...)`,
    /// which BC swallows too; nothing runs after it.
    /// Another error is raised, as on main, where the merged tests pin the open (`pinned`), else refused.
    fn part_trigger_and_event(
        &mut self,
        st: &St,
        name: &str,
        event: &str,
        below: Option<bool>,
        pinned: bool,
    ) -> Result<bool, Signal> {
        let args = below.map(Value::Boolean).into_iter().collect();
        let ran = self.page_trigger(st, name, args);
        if !Self::part_trigger_went_on(ran, pinned)? {
            return Ok(false);
        }
        let heard = self.page_event(st, event, None, below);
        Self::part_trigger_went_on(heard, pinned)
    }

    /// Whether a trigger or a page event subscriber of a part whose link value failed ran to its end.
    fn part_trigger_went_on<T>(ran: Result<T, Signal>, pinned: bool) -> Result<bool, Signal> {
        match ran {
            Ok(_) => Ok(true),
            Err(Signal::Error(e)) if raised_by_error_statement(&e) => {
                assume(Assumption::PartLinkErrorSwallowed);
                Ok(false)
            }
            Err(Signal::Error(e)) if pinned => Err(Signal::Error(e)),
            Err(Signal::Error(_)) => unsupported(
                "a trigger of a part failed with an error other than Error(...) after the part's link value failed its validation as the host opened (not pinned)",
            ),
            Err(other) => Err(other),
        }
    }

    /// The runs of the blank line of part `st`, `runs` for a part alone: one less for a part that opens after a part whose link value
    /// failed and for one that a filter leaves without a row.
    pub(super) fn blank_line_beside_failed_link(&mut self, st: &St, runs: usize) -> Result<usize, Signal> {
        let Some(failed) = beside_failed_link(st) else {
            return Ok(runs);
        };
        if failed || runs != 3 {
            if open_pinned(st) {
                return Ok(runs);
            }
            return unsupported(
                "a blank line of a part beside a link value that failed its validation as the host opened, other than the one it opens with or a filter leaves (not pinned)",
            );
        }
        Ok(2)
    }

    /// Marks the answer after part `st` ran its blank line fewer times than a part alone; one whose own link value failed runs it once
    /// either way.
    pub(super) fn assume_fewer_blank_lines(&self, st: &St) {
        if beside_failed_link(st) != Some(true) {
            self.assume_where_blank_line_seen(st);
        }
    }

    /// Whether GoToKey onto the row `host` stands on reads nothing in part `control`: a failed part of a host that is no Card or Document
    /// (corpus:"PGA LV Link Validate Hosts"/ListPlusBoth_EmptyLines_LinkValidateFails `log-open`), where every other read is refused.
    pub(in crate::pages) fn failed_part_stays(host: &St, control: usize) -> bool {
        let stays = (host.borrow().failed_link.as_ref())
            .is_some_and(|l| l.scope == FailedLinkScope::OpenOnly && l.parts.contains(&control));
        if stays {
            assume(Assumption::PartLinkErrorSwallowed);
        }
        stays
    }

    /// Whether part `control` of `host` is read as `read_part_after_failed_link` says.
    pub(in crate::pages) fn reads_after_failed_link(host: &St, control: usize) -> bool {
        (host.borrow().failed_link.as_ref())
            .is_some_and(|l| l.scope != FailedLinkScope::AsBefore || l.parts.contains(&control))
    }

    /// Marks the answer when AL code can see how often the blank line of part `st` runs.
    fn assume_where_blank_line_seen(&self, st: &St) {
        let engine = self.engine();
        let object = st.borrow().object as usize;
        let table = self.page_rec(st).borrow().table as usize;
        let validates = (engine.program.objects[table].table.as_ref())
            .is_some_and(|t| t.fields.iter().any(|f| f.on_validate.is_some()));
        if validates
            || ["onnewrecord", "onaftergetcurrrecord"]
                .iter()
                .any(|t| self.declares(st, t) || engine.events.is_subscribed(object, &format!("{t}event")))
        {
            assume(Assumption::PartLinkErrorSwallowed);
        }
    }

    /// The answer of the test call `name` on the host or the part `st` while a link value of the host failed; `None`: the call runs as
    /// usual. CurrPage calls share the caller and are not asked.
    pub(in crate::pages) fn call_beside_failed_link(
        &mut self,
        st: &St,
        recv: PageRecv,
        name: PageMethod,
    ) -> Result<Option<Value>, Signal> {
        match recv {
            PageRecv::TestPart => {
                Self::refuse_after_missed_read(st, name)?;
                self.save_typed_host_beside_failed_link(st, name, None, false)?;
                let answer = self.call_on_part_beside_failed_link(st, name);
                note_part_reached(st, &answer);
                answer
            }
            PageRecv::TestPage => refuse_unmeasured_beside_failed_link(st, name, false).map(|()| None),
            _ => Ok(None),
        }
    }

    /// Stores what the test typed into the host of part `st`, one with a failed link value whose parts all have a measured form, at the
    /// test call `name` on the part (`target`: on a control of it; `writes`: `.Value :=`). The first call on a part stores it, also
    /// after an earlier first call on another part that had nothing to store
    /// (`Document_TypedHost_LinkedAfter_LinesLast_Type_QuietLast` of "PGF Typed Host Tests"); Activate and SetValue on a field
    /// always do, no later call does. The save is main's own (`store_pending_at_first_part_call`, `save_at_part_call`), and so is the
    /// hold of a later edit in the same control (`held_until_close`); Activate and SetValue take the focus to the part and end it
    /// (`link.focus_moved`).
    fn save_typed_host_beside_failed_link(
        &mut self,
        st: &St,
        name: PageMethod,
        target: Option<&ControlTarget>,
        writes: bool,
    ) -> Result<(), Signal> {
        let Some((host, _)) = part_host(st) else {
            return Ok(());
        };
        if scope_of_host(st) != Some(FailedLinkScope::Measured) {
            return Ok(());
        }
        let pinned = open_pinned(&host);
        let writes = name == PageMethod::SetValue || (writes && name == PageMethod::Value);
        let moves_focus = writes || (target.is_some() && name == PageMethod::Activate);
        let by_main = pinned && writes && shows_row(st);
        let reached = st.borrow().part_accessed;
        if (moves_focus || !reached) && !by_main {
            // The first call on another part stores a typed row of its siblings on main too (`store_pending_at_first_part_call`).
            let as_main = pinned && !reached && !writes && beside_failed_link(st) == Some(false);
            let assumption = if as_main {
                Assumption::FirstPartCallStoresPendingRow
            } else {
                Assumption::PartLinkErrorSwallowed
            };
            let measured = as_main || call_measured_after_typing(name, target.is_some());
            self.save_siblings_as_focus_leaves(&host, st, measured, assumption)?;
        }
        if let (true, Some(link)) = (moves_focus, host.borrow_mut().failed_link.as_mut()) {
            link.focus_moved = true;
        }
        // After a given up edit nothing of the host is stored any more (`part_save_swallowed.rs`).
        if !host.borrow().dirty || host.borrow().part_save_swallowed.is_some() {
            return Ok(());
        }
        if !call_measured_after_typing(name, target.is_some()) || !self.typed_host_save_measured(&host)? {
            if pinned {
                // Main's rules (`first_part_access`).
                return Ok(());
            }
            return unsupported(format!(
                "TestPart.{name} after the test typed into a host with a failed link value (whether this call stores its row is not pinned)"
            ));
        }
        if by_main {
            // The write path of the part stores the host (`save_host_at_part_write`).
            return Ok(());
        }
        let field_read = target.is_some() && Self::field_read(name) && !writes;
        let held = host.borrow().saved_by_part_call.is_some();
        // Nothing to store: the field holds the value it had, or only Close stores the edit.
        if self.holds_stored_values(&host) || (held && (reached || moves_focus)) {
            return Ok(());
        }
        // Where main opens the host, only a save whose effect is seen before Close is a new answer: it is marked below.
        if !pinned {
            assume(Assumption::PartLinkErrorSwallowed);
        }
        let stored = self.write_mark();
        let calls = self.calls_made;
        let opened = !self.in_write_transaction().is_ok_and(|open| open);
        if !reached && !writes {
            if !self.store_pending_at_first_part_call(&host, st, name, target, field_read)? {
                return Ok(());
            }
        } else if moves_focus {
            self.save_at_part_call(&host, &host)?;
        } else {
            return Ok(());
        }
        // `first_part_access` has nothing left to store.
        st.borrow_mut().part_accessed = true;
        if held {
            return Ok(());
        }
        self.end_save_beside_failed_link(&host, moves_focus);
        // The calls whose first one stores the host on main too: not on the failed part, which main answers without a save.
        if pinned && !reached && !writes && beside_failed_link(st) == Some(false) {
            return Ok(());
        }
        if self.calls_made != calls {
            assume(Assumption::PartLinkErrorSwallowed);
        } else if self.write_mark() != stored {
            // Main stores the same row at Close: only what looks at it before can tell (`early_stored_host.rs`).
            self.note_early_stored(&host, Assumption::PartLinkErrorSwallowed, opened)?;
        }
        Ok(())
    }

    /// A call on part `st` stores the typed row of another part, by the rules of the host's row: BC asks at the first call and at each
    /// one that takes the focus, also after a failed save of the host (`*_Error_QuietTyped_LinesSetValue` of
    /// "PGF Host Save Error Tests"). `measured`: a cell makes this call;
    /// `assumption` marks the early save.
    fn save_siblings_as_focus_leaves(
        &mut self,
        host: &St,
        st: &St,
        measured: bool,
        assumption: Assumption,
    ) -> Result<(), Signal> {
        for sibling in Self::pending_siblings(host, st) {
            if self.holds_stored_values(&sibling) {
                continue;
            }
            if !measured || !self.typed_host_save_measured(&sibling)? {
                if open_pinned(host) {
                    continue;
                }
                return unsupported(
                    "a call on a part while another part holds a typed row, beside a link value that failed its validation as the host opened (not pinned)",
                );
            }
            // A part of the same table can show the row: its answers then rest on this save.
            let shown = self.same_table(st, &sibling)?;
            self.store_early_flagged(host, &sibling, assumption, shown)?;
        }
        Ok(())
    }

    /// What the save of the typed row of part `st` answers beside a failed link value, which ended with `saved`: as for the row of
    /// the host (`failed_save_beside_failed_link`), but a given up edit ends only the saves of this row
    /// (`*_LineError_*` and `*_LineTestField_*` of "PGF Host Save Error Tests").
    fn failed_part_save(&mut self, st: &St, saved: Result<(), Signal>, before: &[Value]) -> Result<(), Signal> {
        // With a typed row in the host and in the part no cell has the part fail at a step on the host.
        let by_host = part_host(st).and_then(|(h, _)| {
            let h = h.borrow();
            let asked = h.failed_link.as_ref().and_then(|l| l.save_asked);
            asked.filter(|a| !h.dirty || !matches!(a, SaveAsked::HostStep | SaveAsked::HostKey))
        });
        let mut asked = st.borrow().part_call_saving.is_some() || by_host.is_some();
        if let (false, Err(Signal::Error(_)), Some(typed_again)) = (asked, &saved, Self::own_move_of(st)) {
            if typed_again {
                return unsupported(
                    "an error in the save of a row that the test typed again after a move of its part kept it, beside a failed link value (not pinned)",
                );
            }
            // The test types into the host: BC asks once more and swallows that as well (`*_QuietNext_Type*`).
            asked = true;
            st.borrow_mut().saved_by_part_call = Some(SavedAtPartCall {
                control: None,
                inserted: false,
            });
        }
        if asked && self.save_form_measured(st) {
            self.refuse_swallow_beside_waiting_insert(&saved)?;
        }
        let measured = self.typed_host_save_measured(st)?;
        if saved.is_ok() && measured {
            // OnModifyRecord answered false: BC does not ask again, whatever asked.
            let vetoed = st.borrow().dirty;
            if vetoed {
                assume(Assumption::PartLinkErrorSwallowed);
                st.borrow_mut().dirty = false;
            }
            let stored = self.holds_stored_values(st);
            let key = self.row_key(&self.page_rec(st))?;
            if let Some((host, part)) = part_host(st) {
                Self::note_tried_part(&host, part, false, &[]);
                if let Some(link) = host.borrow_mut().failed_link.as_mut() {
                    link.note_veto(Some(part), vetoed);
                    if vetoed {
                        link.veto_rows.push((part, key));
                    } else if stored {
                        link.veto_rows
                            .retain(|(p, k)| *p != part || !Self::same_values(k, &key));
                    }
                }
            }
            return saved;
        }
        if !asked || !measured {
            if matches!(saved, Err(Signal::Error(_))) && !open_pinned(st) {
                return unsupported(
                    "an error in the save of a row of a part beside a failed link value that no call on a part and no Close asked for, or on a part of another form (not pinned)",
                );
            }
            return saved;
        }
        match saved {
            Err(Signal::Error(e)) => {
                assume(Assumption::PartLinkErrorSwallowed);
                self.page_rec(st).borrow_mut().fields = before.to_vec().into();
                let stays = self.edit_stays_after(st, &e);
                let mut s = st.borrow_mut();
                s.dirty = stays && by_host != Some(SaveAsked::Close);
                if !stays {
                    s.part_save_swallowed = Some(SwallowedSave::Error {
                        text: e.message.as_str().into(),
                        part: s.host.as_ref().map(|&(_, i)| i),
                        filter_set: false,
                    });
                }
                drop(s);
                self.replace_last_error((*e).clone());
                let Some((host, index)) = part_host(st) else {
                    return Ok(());
                };
                Self::note_tried_part(&host, index, stays, before);
                match by_host {
                    Some(asked @ (SaveAsked::HostStep | SaveAsked::HostKey)) => self.end_failed_step(&host, asked, *e),
                    _ => Ok(()),
                }
            }
            saved => saved,
        }
    }

    /// A save beside a failed link value `saved` raises an error, which BC swallows, while the error of a duplicate Insert waits: BC ends
    /// the test with that error after the page closed (measured where a kept edit runs code again that inserts the same row). Asked
    /// before any read of the table, which would raise the waiting error here.
    fn refuse_swallow_beside_waiting_insert(&self, saved: &Result<(), Signal>) -> Result<(), Signal> {
        let Err(Signal::Error(e)) = saved else {
            return Ok(());
        };
        if e.code == "DB:RecordExists" || self.tx.open.deferred_insert.is_some() {
            return unsupported(
                "a save that fails after a duplicate Insert, beside a link value that failed its validation as the host opened (BC raises the duplicate later, not implemented)",
            );
        }
        Ok(())
    }

    /// Whether the edit of `st`, whose save raised `e` beside a failed link value, stays and is stored again later: after TestField and
    /// `Error('')`, and on a page with DelayedInsert after every error (`Document_Delayed*`).
    fn edit_stays_after(&self, st: &St, e: &AlError) -> bool {
        e.code == "TestField" || e.message.is_empty() || self.page_property_true(st, "DelayedInsert")
    }

    /// The state after BC asked to store the typed row of `host` at a call on a part; `moves_focus`: the call took the focus to the part,
    /// so that the next edit of the host is stored by any later call.
    fn end_save_beside_failed_link(&mut self, host: &St, moves_focus: bool) {
        let mut h = host.borrow_mut();
        let pending = h.failed_link.as_ref().is_some_and(|l| l.save_pending);
        let focus = h.focus;
        if moves_focus || pending {
            h.saved_by_part_call = focus.map(|idx| SavedAtPartCall {
                control: Some(idx),
                inserted: false,
            });
        }
        if let Some(link) = h.failed_link.as_mut() {
            link.focus_moved |= moves_focus;
        }
    }

    /// The save of `host` that a write to a row of a part asks for (`save_host_before_part_edit`). `true`: it went as on a host without
    /// a failed link value.
    pub(in crate::pages) fn save_host_at_part_write(&mut self, host: &St) -> Result<bool, Signal> {
        let measured = (host.borrow().failed_link.as_ref()).is_some_and(|l| l.scope == FailedLinkScope::Measured)
            && self.typed_host_save_measured(host)?;
        if !measured {
            return self.save_row(host).map(|()| true);
        }
        let saved = self.save_row_asked_by(host, SaveAsked::PartWrite);
        saved?;
        let stored = !host.borrow().dirty && host.borrow().part_save_swallowed.is_none();
        self.end_save_beside_failed_link(host, true);
        Ok(stored)
    }

    /// `save_row` of `st`, which `asked` wants.
    pub(in crate::pages) fn save_row_asked_by(&mut self, st: &St, asked: SaveAsked) -> Result<(), Signal> {
        self.saves_asked_by(st, asked, |session| session.save_row(st))
    }

    /// `saves` on page `st` and its parts, which `asked` wants.
    pub(in crate::pages) fn saves_asked_by<T>(
        &mut self,
        st: &St,
        asked: SaveAsked,
        saves: impl FnOnce(&mut Self) -> T,
    ) -> T {
        let note = |asked| {
            if let Some(link) = st.borrow_mut().failed_link.as_mut() {
                std::mem::replace(&mut link.save_asked, asked)
            } else {
                None
            }
        };
        let outer = note(Some(asked));
        let saved = saves(self);
        note(outer);
        saved
    }

    /// What the save of `st` answers, which ended with `saved`; `before`: the fields of its record before the save. On a host with a
    /// failed link value whose parts all have a measured form, no error of a save that a call on a part or Close asks for reaches the
    /// test; what the triggers wrote before it stays. After a TestField error or `Error('')` the edit stays and is stored at Close or
    /// with a later edit; after any other error it is given up, and nothing of the host is stored any more. A Close whose save fails
    /// stores no typed row of a part either (codeunit "PGF Host Save Error Tests"). Any other save raises as on main where the merged tests pin the open, else is refused.
    pub(in crate::pages) fn failed_save_beside_failed_link(
        &mut self,
        st: &St,
        saved: Result<(), Signal>,
        before: Option<Vec<Value>>,
    ) -> Result<(), Signal> {
        let Some(before) = before else {
            return saved;
        };
        if st.borrow().failed_link.is_none() {
            return self.failed_part_save(st, saved, &before);
        }
        let by = st.borrow().failed_link.as_ref().and_then(|l| l.save_asked);
        let asked = by.is_some() || st.borrow().part_call_saving.is_some();
        let closing = by == Some(SaveAsked::Close);
        if saved.is_ok() {
            let vetoed = st.borrow().dirty && self.typed_host_save_measured(st)?;
            if vetoed {
                // OnModifyRecord answered false: nothing is stored and BC does not ask again, whatever asked (`TypedHost_Coded_Veto_*`,
                // `*_Veto_HostPrevious`).
                assume(Assumption::PartLinkErrorSwallowed);
                st.borrow_mut().dirty = false;
            }
            if let Some(link) = st.borrow_mut().failed_link.as_mut() {
                link.save_pending = false;
                link.note_veto(None, vetoed);
            }
        }
        let Err(Signal::Error(e)) = &saved else {
            return saved;
        };
        if asked && self.save_form_measured(st) {
            self.refuse_swallow_beside_waiting_insert(&saved)?;
        }
        if asked && self.typed_host_save_measured(st)? {
            assume(Assumption::PartLinkErrorSwallowed);
            let stays = self.edit_stays_after(st, e);
            self.swallow_part_call_save(st, st, (**e).clone(), &before);
            let parts: Vec<St> = st.borrow().parts.iter().map(|(_, part)| part.clone()).collect();
            let mut s = st.borrow_mut();
            s.dirty = stays && !closing;
            if stays || closing {
                s.part_save_swallowed = None;
            }
            if let Some(link) = s.failed_link.as_mut() {
                link.save_pending = stays && !closing;
                link.swallowed = true;
            }
            if closing {
                for part in parts {
                    part.borrow_mut().dirty = false;
                }
            }
            drop(s);
            return match by {
                Some(step @ (SaveAsked::HostStep | SaveAsked::HostKey)) => {
                    self.end_failed_step(st, step, (**e).clone())
                }
                _ => Ok(()),
            };
        }
        if Self::failed_save_pending(st) {
            return unsupported(
                "a call on a host with a failed link value that stores its row again after a swallowed error (BC swallows the error again, not implemented)",
            );
        }
        if open_pinned(st) || asked && st.borrow().part_call_saving.is_some() {
            return saved;
        }
        unsupported(
            "an error in the save of a host with a failed link value that no call on a part and no Close asked for, or on a host of another form (not pinned)",
        )
    }

    /// The fields of the record of `st` before a save whose error `failed_save_beside_failed_link` answers; `None`: another page.
    pub(in crate::pages) fn fields_before_save_beside_failed_link(&self, st: &St) -> Option<Vec<Value>> {
        let host = st.borrow().failed_link.as_ref().map(|l| l.scope);
        let measured =
            host.or_else(|| scope_of_host(st).filter(|_| !st.borrow().draft)) == Some(FailedLinkScope::Measured);
        measured.then(|| self.page_rec(st).borrow().fields.to_vec())
    }

    /// A SetValue ended on `st`, a host or a part of it, and changed nothing: after OnModifyRecord answered false for the value there is no new edit
    /// (`*_Veto_SameValue_QuietLast` of "PGF Host Save Error Tests").
    pub(in crate::pages) fn same_value_after_veto(&self, st: &St) {
        let vetoed = match part_host(st) {
            Some((host, part)) => (host.borrow().failed_link.as_ref()).is_some_and(|l| l.vetoed.contains(&Some(part))),
            None => (st.borrow().failed_link.as_ref()).is_some_and(|l| l.vetoed.contains(&None)),
        };
        if vetoed && !self.holds_stored_values(st) {
            st.borrow_mut().dirty = false;
        }
    }

    /// Whether a save of the row of `st` failed beside a failed link value and left the edit for Close.
    pub(in crate::pages) fn failed_save_pending(st: &St) -> bool {
        let s = st.borrow();
        s.dirty && s.failed_link.as_ref().is_some_and(|l| l.save_pending)
    }

    /// Whether the typed row of part `st` is stored as the focus leaves it although the save of its host failed: beside a failed link
    /// value (`save_siblings_as_focus_leaves`); Close stores no such row (`drop_part_rows_at_close`).
    pub(in crate::pages) fn part_row_stored_after_failed_save(st: &St) -> bool {
        let given_up = |h: &St| {
            matches!(
                h.borrow().part_save_swallowed,
                Some(SwallowedSave::Error { part: None, .. })
            )
        };
        part_host(st).is_some_and(|(h, _)| Self::swallowed_beside_failed_link(&h) && given_up(&h))
    }

    /// What call `m` on host `st` answers after its edit was given up beside a failed link value, where the other hosts of
    /// `answer_after_swallowed_part_save` answer something else: Last() stays and answers true, and OK stores the typed row of a part
    /// and leaves the page open (`*_Error_HostLast` and `*_Error_QuietTyped_OK` of "PGF Host Save Error Tests").
    pub(in crate::pages) fn host_answers_beside_failed_link(
        &mut self,
        st: &St,
        m: PageMethod,
        target: Option<&ControlTarget>,
    ) -> Result<Option<Value>, Signal> {
        if !Self::swallowed_beside_failed_link(st) {
            return Ok(None);
        }
        let answer = match (m, target) {
            (PageMethod::Last, None) => Value::Boolean(true),
            (PageMethod::Invoke, Some(ControlTarget::BuiltIn(name))) if name == "OK" => {
                let parts: Vec<St> = st.borrow().parts.iter().map(|(_, part)| part.clone()).collect();
                for part in &parts {
                    self.save_row(part)?;
                }
                Value::Null
            }
            _ => return Ok(None),
        };
        assume(Assumption::PartLinkErrorSwallowed);
        Ok(Some(answer))
    }

    /// Close of `st` after its edit was given up stores no typed row of a part (`*_Error_QuietSetValue` of "PGF Host Save Error Tests").
    pub(in crate::pages) fn drop_part_rows_at_close(st: &St) {
        let s = st.borrow();
        if s.part_save_swallowed.is_some() && Self::swallowed_beside_failed_link(st) {
            for (_, part) in &s.parts {
                part.borrow_mut().dirty = false;
            }
        }
    }

    /// Whether the save of the row of `host` has the form of the `TypedHost_*` cells: a stored row, on a page that allows it, without a
    /// table extension or a subscriber of the page.
    pub(super) fn typed_host_save_measured(&mut self, host: &St) -> Result<bool, Signal> {
        Ok(self.save_form_measured(host) && self.stored_row(&self.page_rec(host))?.is_some())
    }

    /// `typed_host_save_measured` without a read of the table.
    pub(super) fn save_form_measured(&self, host: &St) -> bool {
        let engine = self.engine();
        let page = host.borrow().object as usize;
        let rec = self.page_rec(host);
        let table = rec.borrow().table as usize;
        // `first_part_access` saves nothing for the two either.
        shows_row(host)
            && !rec.borrow().temporary
            && !matches!(flag_denied(&engine, page, "ModifyAllowed"), Ok(true) | Err(_))
            && !engine.events.any_subscriber_of(page)
            && (engine.program.objects[table].table.as_ref()).is_some_and(|t| t.extensions.is_empty())
    }

    /// The answer of the test call `name` on part `st` while a link value of its host failed; `None`: the call runs as usual.
    /// Last on the failed part answers No and runs nothing
    /// (corpus:"LT QJ Part Propagation Tests"/QT_ValPartSplit_Empty_Last_KeyValidateErrors
    /// `last = ok No`, `log-last` empty), the other answers are cells of the assumption.
    fn call_on_part_beside_failed_link(&mut self, st: &St, name: PageMethod) -> Result<Option<Value>, Signal> {
        let Some(failed) = beside_failed_link(st) else {
            return Ok(None);
        };
        if name != PageMethod::Last && scope_of_host(st) != Some(FailedLinkScope::Measured) {
            return unsupported(format!(
                "TestPart.{name} after a link value failed its validation as a host opened that is no Card or Document or has another part of an unmeasured form (not pinned)"
            ));
        }
        if name == PageMethod::New {
            if self.declares_caption(st) {
                if !failed && open_pinned(st) {
                    return Ok(None);
                }
                // The error names the caption (`new_denied_caption.rs`), but no cell has a part with one here.
                return unsupported(
                    "TestPart.New on a part with a Caption beside a link value that failed its validation as the host opened (not pinned)",
                );
            }
            assume(Assumption::PartLinkErrorSwallowed);
            return Err(self.new_denied_error(st)?);
        }
        let moves = matches!(
            name,
            PageMethod::Last | PageMethod::First | PageMethod::Next | PageMethod::Previous
        );
        if !moves && (failed || !open_pinned(st)) {
            return unsupported(format!(
                "TestPart.{name} beside a link value that failed its validation as the host opened (not pinned)"
            ));
        }
        if failed {
            if (name != PageMethod::Last || !open_pinned(st))
                && typed_beside_failed_link(st)
                && self.page_view_has_rows(st)
            {
                // BC shows a row that was stored for the part.
                return unsupported(format!(
                    "TestPart.{name} on a part whose link value failed its validation as the host opened, after the test typed into the host (not pinned)"
                ));
            }
            if name != PageMethod::Last {
                assume(Assumption::PartLinkErrorSwallowed);
            }
            return Ok(Some(Value::Boolean(false)));
        }
        if !matches!(name, PageMethod::Last | PageMethod::Next) {
            return Ok(None);
        }
        if !shows_row(st) {
            if name == PageMethod::Last {
                self.assume_where_blank_line_seen(st);
            }
            return Ok(Some(Value::Boolean(false)));
        }
        let rec = self.page_rec(st);
        // A typed change stays on the row, not stored, as Next answers No.
        if self.on_last_row_of_view(&rec)? {
            // On the last row both stay and read nothing: Last answers Yes, Next answers No, for there is no new-row line.
            assume(Assumption::PartLinkErrorSwallowed);
            return Ok(Some(Value::Boolean(name == PageMethod::Last)));
        }
        if name == PageMethod::Next || !st.borrow().new_line {
            return Ok(None);
        }
        // Last reads the last row and no new-row line.
        if !st.borrow().dirty && self.part_view_held(st) {
            self.assume_where_blank_line_seen(st);
        }
        st.borrow_mut().new_line = false;
        let answer = self.test_page_op(PageOp::TestPartLast, st, &mut []);
        st.borrow_mut().new_line = true;
        answer.map(Some)
    }

    /// The answer of the test call `name` on a control of `page`, a host with a failed link value or one of its parts; `None`: the call
    /// runs as usual. A write to a part without a row raises TestRowNotFound
    /// (corpus:"LT QJ Part Propagation Tests"/QT_ValPartSplit_Empty_Last_KeyValidateErrors
    /// `type|text = The row does not exist on the TestPage.`, `type|code =
    /// TestRowNotFound`, nothing logged or stored); Editable answers No for every field of the host and its parts.
    pub(in crate::pages) fn control_call_beside_failed_link(
        &mut self,
        c: &ControlRef,
        name: PageMethod,
        writes: bool,
    ) -> Result<Option<Value>, Signal> {
        let page = &c.page;
        Self::refuse_after_missed_read(page, name)?;
        self.save_typed_host_beside_failed_link(page, name, Some(&c.target), writes)?;
        let answer = self.answer_control_beside_failed_link(c, name, writes);
        note_part_reached(page, &answer);
        if matches!(&answer, Err(Signal::Error(_))) && !open_pinned(page) && self.control_validates(c) {
            return unsupported(
                "TestField.SetValue on a field with an OnValidate of a part that shows no row beside a link value that failed its validation as the host opened (BC runs the trigger before its error, not implemented)",
            );
        }
        answer
    }

    /// Whether the field control `c` or the table field it shows has an OnValidate.
    fn control_validates(&self, c: &ControlRef) -> bool {
        let ControlTarget::Control(idx) = c.target else {
            return false;
        };
        let engine = self.engine();
        let control = &page_of(&engine, &c.page).controls[idx];
        let table = self.page_rec(&c.page).borrow().table as usize;
        let table = engine.program.objects[table].table.as_ref();
        control.trigger("onvalidate").is_some()
            || matches!(control.binding, ir::Binding::Field(pos)
                if table.is_some_and(|t| t.fields[pos].on_validate.is_some()))
    }

    /// Whether control `idx` of `page` is an action of the page itself with an OnAction and without a RunObject, as in the
    /// `HostCode_Failed_*Action*` cells.
    fn own_action_with_code(&self, page: &St, idx: usize) -> bool {
        let engine = self.engine();
        let control = &page_of(&engine, page).controls[idx];
        control.trigger("onaction").is_some()
            && control.run_object.is_none()
            && control.action_ref.is_none()
            && control.owner.is_none()
            && control.ext_modifies.is_empty()
            && control.ext_triggers.is_empty()
    }

    fn answer_control_beside_failed_link(
        &mut self,
        c: &ControlRef,
        name: PageMethod,
        writes: bool,
    ) -> Result<Option<Value>, Signal> {
        let page = &c.page;
        let failed = beside_failed_link(page);
        let own = page.borrow().failed_link.as_ref().map(|l| l.scope);
        if failed.is_none() && own.is_none_or(|s| s == FailedLinkScope::AsBefore) {
            return Ok(None);
        }
        if let Some(link) = page.borrow_mut().failed_link.as_mut() {
            link.typing = None;
        }
        let scope = own.or_else(|| scope_of_host(page));
        if !(name == PageMethod::SetValue && failed == Some(true)) && scope != Some(FailedLinkScope::Measured) {
            return unsupported(format!(
                "TestField.{name} after a link value failed its validation as a host opened that is no Card or Document or has another part of an unmeasured form (not pinned)"
            ));
        }
        if let (PageMethod::Invoke, true, ControlTarget::Control(idx)) = (name, own.is_some(), &c.target) {
            if !self.own_action_with_code(page, *idx) {
                if open_pinned(page) {
                    // Main's answer for the action and for every step after it, a second read of the part included.
                    if let Some(link) = page.borrow_mut().failed_link.as_mut() {
                        link.scope = FailedLinkScope::AsBefore;
                    }
                    return Ok(None);
                }
                return unsupported(
                    "an action with a RunObject, of a page extension or an actionref, on a host with a failed link value (whether it runs is not pinned)",
                );
            }
            // BC runs no action the host page declares: Invoke answers, and only what the test typed into a row of a part is stored
            // (the `HostCode_Failed_*Action*` cells of "PGF Typed Host Tests", `*_Rows_TypeRefresh` of "PGF Failed Link Beside Tests").
            assume(Assumption::PartLinkErrorSwallowed);
            let parts: Vec<St> = page.borrow().parts.iter().map(|(_, part)| part.clone()).collect();
            for part in &parts {
                self.save_row(part)?;
            }
            return Ok(Some(Value::Null));
        }
        if name == PageMethod::Editable {
            assume(Assumption::PartLinkErrorSwallowed);
            return Ok(Some(Value::Boolean(false)));
        }
        if !(open_pinned(page)
            || matches!(name, PageMethod::Value | PageMethod::SetValue)
            // No cell runs an action of a part.
            || (matches!(name, PageMethod::SetFilter | PageMethod::Invoke) && own.is_some())
            || failed == Some(true))
        {
            return unsupported(format!(
                "TestField.{name} beside a link value that failed its validation as the host opened (not pinned)"
            ));
        }
        // A failed part shows no row, also when its own OnNewRecord stored the line (the *_OnNewRecord_* cells).
        let Some(failed) = failed.filter(|failed| *failed || !shows_row(page)) else {
            return Ok(None);
        };
        match name {
            PageMethod::SetValue => {
                if !failed {
                    assume(Assumption::PartLinkErrorSwallowed);
                }
                Err(row_not_found())
            }
            _ if !failed => Ok(None),
            // BC shows a row that was stored for the part once the test typed into the host.
            PageMethod::Value if !writes && !(typed_beside_failed_link(page) && self.page_view_has_rows(page)) => {
                assume(Assumption::PartLinkErrorSwallowed);
                Ok(Some(Value::Text("".into())))
            }
            _ => unsupported(format!(
                "TestField.{name} on a part without a row after a link value of its host failed its validation (not pinned)"
            )),
        }
    }

    fn declares_caption(&self, st: &St) -> bool {
        let properties = &self.engine().program.objects[st.borrow().object as usize].properties;
        (properties.iter()).any(|(k, _)| k.eq_ignore_ascii_case("Caption") || k.eq_ignore_ascii_case("CaptionML"))
    }

    /// Notes that the test types into field control `control` of `st`: the only measured way to another
    /// link value on a host with a failed one.
    pub(in crate::pages) fn note_typing_beside_failed_link(&mut self, st: &St, control: usize) {
        if st.borrow().failed_link.is_none() {
            return;
        }
        let typing = match page_of(&self.engine(), st).controls[control].binding {
            ir::Binding::Field(pos) => Some((pos, self.page_rec(st).borrow().fields.to_vec())),
            _ => None,
        };
        let mut s = st.borrow_mut();
        if let Some(link) = s.failed_link.as_mut() {
            link.typing = typing;
            link.typed = true;
            if std::mem::take(&mut link.focus_moved) {
                s.saved_by_part_call = None;
            }
        }
    }

    /// Whether the row of `host` changed in the field the test types into and in no other, outside the field's OnValidate.
    fn only_typed_field_changed(&self, host: &St) -> bool {
        let now = self.page_rec(host).borrow().fields.clone();
        let h = host.borrow();
        let Some((typed, before)) = h.failed_link.as_ref().and_then(|l| l.typing.as_ref()) else {
            return false;
        };
        h.control_onvalidate.is_none()
            && (before.iter().zip(now.iter()).enumerate())
                .all(|(i, (x, y))| i == *typed || Self::same_values(std::slice::from_ref(x), std::slice::from_ref(y)))
    }

    /// Reads part `child` of `host` again while a link value of the host is a failed one. BC runs and reads nothing while the host
    /// stays on its row and the link values stay the same, also for an update of the part itself. CurrPage.Update and SaveRecord of
    /// the host are refused (`refuse_save_beside_failed_link`). Another link value the test types opens the part's blank line again, as the host's open did.
    pub(in crate::pages) fn read_part_after_failed_link(
        &mut self,
        host: &St,
        control: usize,
        child: &St,
    ) -> Result<(), Signal> {
        let key = self.row_key(&self.page_rec(host))?;
        let typed = self.only_typed_field_changed(host);
        let (same_row, failed) = {
            let h = host.borrow();
            let link = h.failed_link.as_ref();
            (
                h.cursor == Cursor::Row && !h.draft && link.is_some_and(|l| Self::same_values(&l.host_key, &key)),
                link.is_some_and(|l| l.parts.contains(&control)),
            )
        };
        if !same_row {
            return unsupported(
                "a part read again on another row of the host after a link value failed its validation as the host opened (not pinned)",
            );
        }
        if (host.borrow().failed_link.as_ref()).is_some_and(|l| l.scope != FailedLinkScope::Measured) {
            return unsupported(
                "a part read again after its link value failed its validation as the host opened, on a host that is no Card or Document, beside a part of an unmeasured form or with an error other than Error(...) (not pinned)",
            );
        }
        assume(Assumption::PartLinkErrorSwallowed);
        // What the test typed into a row of the part is stored.
        self.save_row(child)?;
        let engine = self.engine();
        let Some(link) = page_of(&engine, host).controls[control].part_link.as_ref() else {
            return Ok(());
        };
        if !self.link_values_keep_their_text(host, control) {
            return unsupported(
                "a link value that has another text in the part's field, after a link value failed its validation as the host opened (BC reads the part again at every step of the host, not implemented)",
            );
        }
        let (fresh, fields) = self.link_filters(host, control, child, link)?;
        if self.same_link_filters(child, link, &fresh, &fields, true)? {
            return Ok(());
        }
        let rec = self.page_rec(child);
        let table = self.table(&rec)?;
        let blank = fresh.iter().any(|f| match &f.expr {
            FilterExpr::Range(Some(v), _) => Self::same_values(
                std::slice::from_ref(v),
                &[Value::default_for(&table.fields[f.field].ty)],
            ),
            _ => false,
        });
        if !typed
            || blank
            || !failed
            || !self.is_card_or_document(host)
            || Self::open_parts_with_hidden(host).len() != 1
        {
            return unsupported(
                "another link value of a part after its link value failed its validation as the host opened, blank, set by code, beside another part or on a host that is no Card or Document (not pinned)",
            );
        }
        host.borrow_mut().failed_link = None;
        child.borrow_mut().link_reopen = LinkReopen::Running;
        let read = self.sync_part(host, control, child);
        child.borrow_mut().link_reopen = LinkReopen::Done;
        read?;
        if host.borrow().failed_link.is_some() {
            // The typed value is refused too: BC stores the host's row at once, not at Close as an accepted one
            // (`*_LinkField_RefusedAgain_HostStored`, `*_LinkField_AcceptedValue_HostStored`).
            self.save_row(host)?;
        }
        if shows_row(child) {
            return unsupported(
                "another link value of a part that has rows for it, after its link value failed its validation as the host opened (not pinned)",
            );
        }
        Ok(())
    }

    /// A host move (`stayed`: GoToKey or GoToRecord onto the row it stands on) after a row was stored for part `control` that shows none,
    /// because its link value failed its validation as the host opened. Some versions read the part again first
    /// (`failed_link_part_reread_at_stay`), which is refused; on the others only another link value reads it.
    pub(in crate::pages) fn refuse_early_read_of_stored_row(
        &mut self,
        host: &St,
        control: usize,
        child: &St,
        stayed: bool,
    ) -> Result<(), Signal> {
        let failed = (host.borrow().failed_link.as_ref()).is_some_and(|l| l.parts.contains(&control));
        // A line the part stored in its own OnNewRecord as the host opened is not read again (local run on 29.0).
        let at_open = (host.borrow().failed_link.as_ref())
            .and_then(|l| l.rows_at_open.iter().find(|(c, _)| *c == control))
            .map_or(0, |(_, rows)| *rows);
        if failed
            && stayed
            && al_version::failed_link_part_reread_at_stay(self.engine.target.as_ref())
            && self.view_row_count(child)? > at_open
        {
            if open_pinned(host) {
                // Main's answer stays for the step itself, and for Last and SetValue after it (`refuse_after_missed_read`).
                if let Some(link) = host.borrow_mut().failed_link.as_mut() {
                    link.read_again = true;
                }
                return Ok(());
            }
            return unsupported(
                "a host move after a line was added to a part whose link value failed its validation as the host opened (measured on one line, not implemented)",
            );
        }
        Ok(())
    }

    /// Refuses the test call `name` on part `st`, whose link value failed, after a step at which BC read the part again and the runner did not
    /// (`refuse_early_read_of_stored_row`). Last and SetValue keep main's answer.
    fn refuse_after_missed_read(st: &St, name: PageMethod) -> Result<(), Signal> {
        let missed = beside_failed_link(st) == Some(true)
            && part_host(st).is_some_and(|(host, _)| host.borrow().failed_link.as_ref().is_some_and(|l| l.read_again));
        if missed && !matches!(name, PageMethod::Last | PageMethod::SetValue) {
            return unsupported(format!(
                "{name} on a part whose link value failed its validation as the host opened, after a line was added and the host went to its own row (BC reads the part there, not implemented)"
            ));
        }
        Ok(())
    }

    /// CurrPage.Update or CurrPage.SaveRecord on a host with a failed link value (from an OnValidate: BC runs no action there) validates the
    /// link value once more, which is refused. So is the refresh after another link value
    /// was accepted. On a Document the merged tests pin, SaveRecord (`save_record`) keeps main's answer.
    pub(in crate::pages) fn refuse_save_beside_failed_link(st: &St, save_record: bool) -> Result<(), Signal> {
        if save_record && open_pinned(st) {
            return Ok(());
        }
        let reopened = |(_, part): &(usize, St)| part.borrow().link_reopen == LinkReopen::Done;
        let s = st.borrow();
        if s.failed_link.is_some() {
            return unsupported(
                "CurrPage.Update or CurrPage.SaveRecord on a host with a failed link value (BC validates the value once more, not implemented)",
            );
        }
        if s.parts.iter().any(reopened) {
            return unsupported(
                "a refresh of a host after another link value of its part was accepted, the first one having failed its validation (not pinned)",
            );
        }
        Ok(())
    }
}

/// The saves page code had asked for before a part's OnNewRecord ran on a line of this module.
pub(super) struct SavesAsked {
    update: bool,
    save_record: bool,
}

impl SavesAsked {
    pub(super) fn take(st: &St) -> Self {
        let mut s = st.borrow_mut();
        Self {
            update: std::mem::take(&mut s.saving_update_asked),
            save_record: std::mem::take(&mut s.save_record_called),
        }
    }

    /// Refuses, with `refuse`, a CurrPage.Update(true) or CurrPage.SaveRecord of the part itself since `take`: BC stores the line and
    /// the part still shows no row (the `*_OnNewRecord_*` cells of "PGF Failed Link Beside Tests"), the runner's part would show it.
    pub(super) fn refuse_new_ones(self, st: &St, refuse: bool) -> Result<(), Signal> {
        let mut s = st.borrow_mut();
        let new = s.saving_update_asked || s.save_record_called;
        s.saving_update_asked |= self.update;
        s.save_record_called |= self.save_record;
        if new && refuse {
            return unsupported(
                "a part that saves its line in its own OnNewRecord, beside a link value that failed its validation as the host opened",
            );
        }
        Ok(())
    }
}

/// The host of part `st` and the part's control on it.
pub(super) fn part_host(st: &St) -> Option<(St, usize)> {
    let s = st.borrow();
    let (host, control) = s.host.as_ref()?;
    Some((host.upgrade()?, *control))
}

fn shows_row(st: &St) -> bool {
    let s = st.borrow();
    s.cursor == Cursor::Row && !s.draft
}

/// Whether part `st` runs the triggers of its blank line as only this module does: beside a failed link value on a host the
/// merged tests do not pin.
pub(super) fn line_beside_failed_link(st: &St) -> bool {
    beside_failed_link(st).is_some() && !open_pinned(st)
}

/// `Some` for a part of a host with a failed link value that answers in another way for it: whether the value of this part failed.
fn beside_failed_link(st: &St) -> Option<bool> {
    let (host, control) = part_host(st)?;
    let h = host.borrow();
    let link = h.failed_link.as_ref()?;
    let failed = link.parts.contains(&control);
    (failed || link.scope != FailedLinkScope::AsBefore).then_some(failed)
}

/// Whether the test typed into a field of the host of part `st` since a link value failed.
fn typed_beside_failed_link(st: &St) -> bool {
    part_host(st).is_some_and(|(host, _)| host.borrow().failed_link.as_ref().is_some_and(|l| l.typed))
}

/// The scope of the failed link value on the host of part `st`.
fn scope_of_host(st: &St) -> Option<FailedLinkScope> {
    let (host, _) = part_host(st)?;
    let h = host.borrow();
    h.failed_link.as_ref().map(|l| l.scope)
}

/// Whether the merged tests pin the open of `st`, a host with a failed link value or a part of one.
pub(super) fn open_pinned(st: &St) -> bool {
    let of = |h: &St| h.borrow().failed_link.as_ref().is_some_and(|l| l.open_pinned);
    of(st) || part_host(st).is_some_and(|(h, _)| of(&h))
}

/// Whether `e` was raised by an `Error(...)` statement, in any of its forms and at any depth.
fn raised_by_error_statement(e: &AlError) -> bool {
    e.raised_by.call.is_some_and(|id| id.name().starts_with("Dialog.Error"))
}

/// Refuses a call no cell has on a host whose open the merged tests do not pin: `name` on the host page `st`, or (`on_filter`) on the
/// TestFilter of its part `st`.
pub(in crate::pages) fn refuse_unmeasured_beside_failed_link(
    st: &St,
    name: PageMethod,
    on_filter: bool,
) -> Result<(), Signal> {
    use PageMethod::{
        Caption, Close, Editable, Filter, First, GoToKey, GoToRecord, Last, New, Next, OK, Previous, SetFilter,
    };
    let open_only = |h: &St| (h.borrow().failed_link.as_ref()).is_some_and(|l| l.scope == FailedLinkScope::OpenOnly);
    let measured = match (on_filter, name) {
        // On a host that is no Card or Document the cells only close the page or go to the row it stands on
        // (corpus:"PGA LV Link Validate Hosts"/ListPlusBoth_EmptyLines_LinkValidateFails).
        (false, _) if open_only(st) => matches!(name, Close | GoToKey),
        (true, _) if open_only(st) => false,
        (true, SetFilter) => beside_failed_link(st) != Some(true),
        (true, _) => beside_failed_link(st).is_none(),
        (
            false,
            Caption | Close | Editable | Filter | First | GoToKey | GoToRecord | Last | New | Next | OK | Previous,
        ) => true,
        (false, _) => st.borrow().failed_link.is_none(),
    };
    if measured || open_pinned(st) {
        return Ok(());
    }
    let on = if on_filter { "TestFilter" } else { "TestPage" };
    unsupported(format!(
        "{on}.{name} after a link value of a part failed its validation as the host opened (not pinned)"
    ))
}

/// Refuses a filter that left part `st` with rows on such a host: the cells have only one that leaves none.
pub(in crate::pages) fn refuse_rows_after_filter_beside_failed_link(st: &St) -> Result<(), Signal> {
    if beside_failed_link(st).is_none() || open_pinned(st) || !shows_row(st) {
        return Ok(());
    }
    unsupported(
        "a filter that leaves rows in a part beside a link value that failed its validation as the host opened (not pinned)",
    )
}

/// Notes that a test call this module answered reached part `st`, as `first_part_access` does for the others.
fn note_part_reached(st: &St, answer: &Result<Option<Value>, Signal>) {
    if !matches!(answer, Ok(None)) && scope_of_host(st) == Some(FailedLinkScope::Measured) {
        st.borrow_mut().part_accessed = true;
    }
}

/// Whether the `TypedHost_*` cells make the test call `name` on a part (`on_field`: on a field of it) after typing into the host.
fn call_measured_after_typing(name: PageMethod, on_field: bool) -> bool {
    use PageMethod as M;
    if matches!(name, M::Visible | M::Enabled | M::Caption | M::Editable) {
        return true;
    }
    if on_field {
        matches!(
            name,
            M::Value
                | M::SetValue
                | M::Activate
                | M::AssertEquals
                | M::DrillDown
                | M::AsBoolean
                | M::AsDate
                | M::AsDecimal
                | M::AsInteger
                | M::AsTime
        )
    } else {
        matches!(
            name,
            M::First | M::Last | M::Next | M::Previous | M::New | M::GoToKey | M::FindFirstField | M::Filter
        )
    }
}
