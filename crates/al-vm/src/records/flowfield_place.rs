//! Where `Next` goes on from under a key that starts with a `lookup` FlowField of a Decimal, with or without a sign, when
//! the rows change inside the loop. BC keeps the rows a loop has read while its set of rows is open. `Next` back walks
//! through them and shows each as it was read, `Next` forward walks them again and then goes on from the values the last
//! one was read with, also after `CalcFields` changed the buffer. Before the first row of a set that `FindSet`, `Find('-')`
//! or `Find('+')` opened there is none. `FindFirst` and `FindLast` open no set: the first `Next` does, and before its row BC
//! reads the other side of the place that `Next` began at.
//! A stored write of the record's own table in the company it reads (also one that a rollback takes back), the measured
//! refusals of a write, the first `LockTable` of a transaction on the table, a new filter, key or sort order, a value
//! assigned to the FlowField, `SetAutoCalcFields`, `SetPermissionFilter` and `SelectLatestVersion` close the set, and then the
//! FlowField's value in the buffer counts (assumptions `flowfield-key-place-of-read` and `flowfield-key-rows-read`).
//! A write that ends in any other error, and a `ModifyAll` or `DeleteAll` that writes no row, are not measured and keep
//! main's answer (`note_write_end`). A loop that changes nothing is pinned:
//! corpus:"FFM Ops Tests"/FlowFieldSort_SetCurrentKeyFlowField_RowOrder,
//! corpus:"FFM Ops Tests"/FlowFieldSort_FlowFieldFirstThenStoredField_RowOrder. Entry points: `step_of_read`, `note_key_read`.

use super::*;
use al_builtins::assumptions::{Assumption, assume};
use al_builtins::flow_key_read::{FlowKeyRead, KeyOrder, ReadRow, ReadRows, Start};

const PLACE_NOT_MEASURED: &str = "Next in the order of a -lookup FlowField from a place that is not measured";

/// Where a read in the order of the FlowField finds its row.
pub(super) enum Step {
    /// The row at this index of the set, as it was read.
    Again(usize),
    /// No row, without a query.
    End,
    /// The next row behind the last one of the open set, which was read at this place. `carried`: in a variable that took the
    /// set over from another one.
    Onward { place: Vec<Value>, carried: bool },
    /// The nearest row of the table beyond this place, or at it when it is inclusive: BC opens a new set.
    Query(Start),
}

impl Step {
    pub(super) fn beyond(place: &[Value]) -> Step {
        Step::Query(Start {
            place: place.to_vec(),
            inclusive: false,
        })
    }

    /// Whether the step reads beyond the place `after` of the buffer, as it does when no set of rows is open.
    pub(super) fn is_from_buffer(&self, after: &[Value]) -> bool {
        self.query()
            .is_some_and(|(place, inclusive)| !inclusive && same_values(place, after))
    }

    /// The assumption an answer rests on when this step gives another row than the buffer's place.
    pub(super) fn rests_on(&self) -> Assumption {
        match self {
            Step::Onward { carried: false, .. } => Assumption::FlowfieldKeyPlaceOfRead,
            _ => Assumption::FlowfieldKeyRowsRead,
        }
    }

    /// The place the step queries the table from, and whether a row at it counts. `None` when it asks no query.
    pub(super) fn query(&self) -> Option<(&[Value], bool)> {
        match self {
            Step::Again(_) | Step::End => None,
            Step::Onward { place, .. } => Some((place, false)),
            Step::Query(start) => Some((&start.place, start.inclusive)),
        }
    }
}

/// What the running `Next` does in the open set of rows, if one is open.
fn step_in_set(read: &FlowKeyRead, forward: bool) -> Option<Step> {
    if read.edge == Some(forward) {
        return Some(Step::End);
    }
    let set = read.set.as_ref()?;
    Some(if forward == set.forward {
        match set.at + 1 < set.rows.len() {
            true => Step::Again(set.at + 1),
            false if set.ended => Step::End,
            false => Step::Onward {
                place: set.rows[set.at].place.clone(),
                carried: read.carried,
            },
        }
    } else if set.at > 0 {
        Step::Again(set.at - 1)
    } else {
        match &set.start {
            None => Step::End,
            Some(start) => Step::Query(Start {
                place: start.place.clone(),
                inclusive: !start.inclusive,
            }),
        }
    })
}

impl Session {
    /// The step of a read in the direction `forward`; `after` are the key values of the buffer.
    pub(super) fn step_of_read(
        &mut self,
        rec: &Rec,
        t: &TableDef,
        ff: usize,
        forward: bool,
        after: &[Value],
    ) -> Result<Step, Signal> {
        // The buffer never holds the value a `-lookup` orders by; a plain `lookup` that is not measured keeps the buffer's place.
        let signed = self.signed_decimal_lookup(t.object as usize, ff);
        let not_measured = || match signed {
            true => unsupported(PLACE_NOT_MEASURED),
            false => Ok(Step::beyond(after)),
        };
        let (read, filters, order) = {
            let r = rec.borrow();
            (r.flow_key_read.clone(), r.filter_generation.get(), KeyOrder::of(&r))
        };
        let Some(read) = read.filter(|r| r.field == ff && r.order == order && r.place.len() == after.len()) else {
            return not_measured();
        };
        // A write asked of the table, or a lock, in another company than the one the record reads does not close the set.
        let cx = self.cx_for(rec, t)?;
        let own = self.store.asked_since(&cx, t, read.moment);
        let unmeasured_write = self.store.asked_unmeasured_since(&cx, t, read.moment);
        // The looked up table in any company: it only decides whether an answer is marked, or not measured.
        let source = self.schema_calc_table(t, ff);
        let of_source = self.store.tables_changed_since(read.moment).contains(&source);
        // A turn of the direction is measured for a Record variable of AL code.
        let walks = read.by_variable && !read.by_search && self.is_al_record_call(RecordOp::Next, rec);
        // Not measured: any other turn of the direction, another key or sort order (above), another row in the buffer, a table that looks into itself,
        // `SelectLatestVersion(Table)`, a write refused for its value.
        if unmeasured_write
            || (read.forward != forward && !walks)
            || read.selects.1 != self.latest_selects.1
            || source == t.object && (own || of_source)
            || !same_values(&read.place[1..], &after[1..])
        {
            return not_measured();
        }
        let held = &after[0];
        let untouched = match signed {
            true => held.unknown().is_some(),
            false => same_values(&read.place[..1], &after[..1]),
        };
        let same_view = !own && read.filters == filters && read.selects == self.latest_selects;
        if !read.by_variable {
            return match untouched && same_view && !of_source {
                true => Ok(Step::beyond(&read.place)),
                false => not_measured(),
            };
        }
        let calculated = read
            .shown
            .as_ref()
            .is_some_and(|v| same_values(std::slice::from_ref(v), &after[..1]));
        let open = same_view && !read.closed && (untouched || calculated);
        // A loop that only went forward in the variable that opened it rests on the first entry, every other on the second.
        let rests_on = match read.forward != forward || read.closed || read.carried {
            true => Assumption::FlowfieldKeyRowsRead,
            false => Assumption::FlowfieldKeyPlaceOfRead,
        };
        if open
            && walks
            && let Some(step) = step_in_set(&read, forward)
        {
            // Without a sign the caller marks a row that differs from the one next to the buffer's place. That is all that is
            // marked after a turn of the direction; a loop that goes on in one direction is marked as soon as `CalcFields`
            // has changed the buffer.
            let onward = matches!(step, Step::Onward { .. });
            let as_pinned = match signed {
                true => {
                    onward
                        && !read.carried
                        && read.forward == forward
                        && untouched
                        && !of_source
                        && read.rollbacks == self.rollbacks
                }
                false => untouched || !read.in_set || read.forward != forward,
            };
            if !as_pinned {
                assume(if onward {
                    rests_on
                } else {
                    Assumption::FlowfieldKeyRowsRead
                });
            }
            return Ok(step);
        }
        let from_read = untouched || (read.in_set && open);
        let as_pinned = match signed {
            true => untouched && same_view && !of_source && read.forward == forward && read.rollbacks == self.rollbacks,
            // The buffer's place is the plain answer. That a method has closed the set of a loop going forward is measured only.
            false => untouched || read.forward != forward || !(read.in_set && same_view && calculated),
        };
        if !as_pinned {
            assume(rests_on);
        }
        Ok(Step::beyond(if from_read { &read.place } else { after }))
    }

    /// Notes the row `row` of the key values `place` that the running record method reads in the order of the FlowField `ff`,
    /// with the step that found it: `None` for a read from the end of the table.
    pub(super) fn note_key_read(
        &mut self,
        rec: &Rec,
        t: &TableDef,
        (ff, forward): (usize, bool),
        step: Option<Step>,
        (place, row): (&[Value], &[Value]),
    ) {
        if !self.decimal_lookup(t.object as usize, ff) {
            return;
        }
        let by = |m: RecordOp| self.is_al_record_call(m, rec);
        let in_set = by(RecordOp::FindSet) || by(RecordOp::Next);
        let one_row = by(RecordOp::FindFirst) || by(RecordOp::FindLast);
        let found = one_row || by(RecordOp::Find);
        let mut r = rec.borrow_mut();
        let by_variable = (in_set || found) && !r.temporary;
        let by_search = by(RecordOp::Find) && step.is_some();
        let before = r.flow_key_read.take();
        let before_carried = before.as_ref().is_some_and(|b| b.carried);
        let set = (by_variable && !one_row && !by_search)
            .then(|| rows_after(before.and_then(|b| b.set), step, forward, place, row));
        r.flow_key_read = Some(FlowKeyRead {
            field: ff,
            place: place.to_vec(),
            forward,
            by_variable,
            in_set,
            set,
            edge: (by_variable && one_row).then_some(!forward),
            by_search,
            closed: false,
            carried: before_carried,
            shown: None,
            filters: r.filter_generation.get(),
            order: KeyOrder::of(&r),
            moment: self.store.moment(),
            selects: self.latest_selects,
            rollbacks: self.rollbacks,
        });
    }

    /// The key values and the fields of the row at the index `at` of the open set, as they were read.
    pub(super) fn read_row(rec: &Rec, at: usize) -> Option<(Vec<Value>, Vec<Value>)> {
        let r = rec.borrow();
        let row = r.flow_key_read.as_ref()?.set.as_ref()?.rows.get(at)?;
        Some((row.place.clone(), row.fields.clone()))
    }

    /// Notes that the step `step` of a `Next` found no row.
    pub(super) fn note_no_row(rec: &Rec, step: &Step) {
        let mut r = rec.borrow_mut();
        let Some(read) = &mut r.flow_key_read else { return };
        match (step, &mut read.set) {
            (Step::Onward { .. }, Some(set)) => set.ended = true,
            (Step::Query(_), _) => read.edge = None,
            _ => {}
        }
    }

    /// Before the record method `method`: one that can load a row by anything but the scan of the FlowField's key ends what
    /// the variable remembers of that scan, so a loop that goes on afterwards keeps the buffer's place, or refuses.
    pub(super) fn drop_key_read(method: RecordOp, rec: &Rec) {
        use RecordOp::{ChangeCompany, Find, FindFirst, FindLast, FindSet, Get, GetBySystemId, Init, Next};
        let mut r = rec.borrow_mut();
        if r.flow_key_read.is_none() {
            return;
        }
        let order = KeyOrder::of(&r);
        let r = &mut *r;
        let Some(read) = &mut r.flow_key_read else { return };
        read.closed |= read.was_assigned(&r.fields) || method == RecordOp::SetAutoCalcFields || read.order != order;
        let drop = match method {
            // `Init` leaves the set open and puts 0 into the FlowField.
            Init if read.by_variable => {
                read.shown = Some(Value::Decimal(Default::default()));
                false
            }
            Init | Get | GetBySystemId | Find | FindFirst | FindLast | FindSet | ChangeCompany => true,
            Next => read.order != order,
            _ => false,
        };
        if drop {
            r.flow_key_read = None;
        }
    }

    /// What a record takes over from `src` when `:=`, `Copy` or `RecordRef.SetTable` has copied the row: a copy of the set of
    /// its own, which goes on where that of `src` stands. `None` under other filters. Under another key or sort order it
    /// serves no `Next` of `dst` (`drop_key_read`), but a record of the first order takes it over from `dst` again.
    pub(crate) fn carried_key_read(src: &RecordState, dst: &RecordState) -> Option<FlowKeyRead> {
        let mut read = src.flow_key_read.clone()?;
        let same = !src.temporary
            && !dst.temporary
            && src.table == dst.table
            && src.company == dst.company
            && read.filters == src.filter_generation.get()
            && same_filters(&src.filters, &dst.filters);
        read.filters = dst.filter_generation.get();
        read.carried = true;
        same.then_some(read)
    }

    /// `SetRange` of a field without a filter, called without a value, changes no filter and leaves the set of rows open.
    /// `before` is the write counter of the filters before the call.
    pub(super) fn keep_read_without_filter(r: &mut RecordState, before: u32, method: RecordOp, args: &[Value]) {
        let keeps = method == RecordOp::SetRange
            && args.len() == 1
            && arg_pos(args, 0).is_ok_and(|p| !r.filters.iter().any(|f| f.field == p));
        let now = r.filter_generation.get();
        if let Some(read) = r.flow_key_read.as_mut().filter(|read| keeps && read.filters == before) {
            read.filters = now;
        }
    }

    /// Notes that a write of `rec`'s table is asked of the database: its triggers have run, and whether the write finds a row
    /// and may be stored is not decided yet. A write noted here closes the set of rows of a loop, stored or not; how a write
    /// that fails after it counts is decided by [`Self::note_write_end`].
    pub(crate) fn note_write_asked(&mut self, rec: &Rec, t: &TableDef) {
        if !rec.borrow().temporary
            && let Ok(cx) = self.cx_for(rec, t)
        {
            self.store.note_asked(&cx, t);
        }
    }

    /// Called once, with the result `r` of the writing record method `method` that began at the store moment `since`: what
    /// its end does to the set of rows of a loop beyond the rows it stored, so an error, or a bulk write that may have found
    /// no row. Only measured causes close the set or keep it open. Every other end leaves the loop unmeasured, which keeps
    /// main's answer.
    pub(super) fn note_write_end(
        &mut self,
        method: RecordOp,
        rec: &Rec,
        args: &[Value],
        r: &Result<Value, Signal>,
        since: u64,
    ) {
        let Ok(t) = self.table(rec) else { return };
        let asked = match r {
            // AL code of a trigger or subscriber raised it. Measured: an `Error` of the table's own OnModify trigger leaves
            // the set open (corpus PR 2876 `FlowFieldSort_LoopOverSharedTable_TriggerRaisesBeforeTheWrite_KeepsTheReadPlace`).
            Err(Signal::Error(e)) if !e.frames().is_empty() => {
                let own_on_modify = method == RecordOp::Modify
                    && e.code == "Dialog"
                    && e.frames().last().is_some_and(|f| {
                        f.object == t.object && self.table_trigger(&t, "OnModify") == Some(f.routine as usize)
                    });
                if own_on_modify {
                    return;
                }
                false
            }
            // `ModifyAll` of a primary key field leaves the set open (corpus PR 2876).
            Err(Signal::Error(e))
                if method == RecordOp::ModifyAll
                    && e.code == "DB:Ok"
                    && arg_pos(args, 0).is_ok_and(|p| t.keys[0].contains(&p)) =>
            {
                return;
            }
            // The measured refusals of the write itself close the set.
            Err(Signal::Error(e)) => [
                "DB:RecordExists",
                "DB:RecordNotFound",
                "DB:RecordChanged",
                changed_system_id::CHANGED_SYSTEM_ID_CODE,
            ]
            .contains(&e.code.as_str()),
            // A `ModifyAll` or `DeleteAll` that wrote a row has closed the set with that write. Over no row it is not measured.
            Ok(_) if matches!(method, RecordOp::ModifyAll | RecordOp::DeleteAll) => match self.cx_for(rec, &t) {
                Ok(cx) if self.store.asked_since(&cx, &t, since) => return,
                _ => false,
            },
            // `Truncate` is not measured, with or without rows.
            Ok(_) if method == RecordOp::Truncate => false,
            // An Insert of a date out of range raises only at the next access.
            Ok(_)
                if method == RecordOp::Insert
                    && self.tx.open.deferred_insert.as_ref().is_some_and(|d| {
                        d.table == t.object as usize && matches!(d.kind, insert_buffer::DeferredKind::SqlRange(_))
                    }) =>
            {
                false
            }
            _ => return,
        };
        if asked {
            self.note_write_asked(rec, &t);
        } else if !rec.borrow().temporary
            && let Ok(cx) = self.cx_for(rec, &t)
        {
            self.store.note_asked_unmeasured(&cx, &t);
        }
    }

    fn schema_calc_table(&self, t: &TableDef, ff: usize) -> u32 {
        let schema = self.engine.program.objects[t.object as usize]
            .table
            .as_ref()
            .expect("table");
        schema.fields[ff].calc.as_ref().expect("a FlowField").table as u32
    }
}

/// The set of rows after the step `step` in the direction `forward` found the row `row` at `place`.
fn rows_after(before: Option<ReadRows>, step: Option<Step>, forward: bool, place: &[Value], row: &[Value]) -> ReadRows {
    let read = || ReadRow {
        place: place.to_vec(),
        fields: row.to_vec(),
        calculated: None,
    };
    let start = match (step, before) {
        (Some(Step::Again(at)), Some(set)) => {
            return ReadRows {
                at,
                loading: true,
                ..set
            };
        }
        (Some(Step::Onward { .. }), Some(mut set)) => {
            Rc::make_mut(&mut set.rows).push(read());
            return ReadRows {
                at: set.at + 1,
                loading: true,
                ..set
            };
        }
        (Some(Step::Query(start)), _) => Some(start),
        _ => None,
    };
    ReadRows {
        rows: Rc::new(vec![read()]),
        at: 0,
        forward,
        start,
        ended: false,
        loading: true,
    }
}

pub(super) fn same_values(a: &[Value], b: &[Value]) -> bool {
    a.iter()
        .zip(b)
        .all(|(x, y)| ops::compare(x, y).is_ok_and(|o| o == std::cmp::Ordering::Equal))
}
