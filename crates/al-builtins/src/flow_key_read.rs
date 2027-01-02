//! What a record remembers of the row it read in the order of a `lookup` FlowField of a Decimal: the place `Next` goes on
//! from (al-vm `records/flowfield_place.rs`, the only writer and reader). Entry: [`FlowKeyRead`].

use crate::ops;
use crate::value::{RecordState, Value};
use std::rc::Rc;

/// The key and sort order of a record: `RecordState`'s `key`, `adhoc`, `ascending` and `field_descending`.
#[derive(Debug, Clone, PartialEq)]
pub struct KeyOrder(usize, Option<(usize, Vec<usize>)>, bool, u32);

impl KeyOrder {
    pub fn of(r: &RecordState) -> KeyOrder {
        KeyOrder(r.key, r.adhoc.clone(), r.ascending, r.field_descending)
    }
}

/// The rows a loop has read, which BC keeps while the set of rows is open: `Next` back shows them again as they were read.
#[derive(Debug, Clone)]
pub struct ReadRows {
    /// In the order of the reads. Shared with the copies of the record until one of them reads on.
    pub rows: Rc<Vec<ReadRow>>,
    /// The row the variable holds.
    pub at: usize,
    /// The direction the set was opened in, in key order.
    pub forward: bool,
    /// Where the query of the set began; `None` is the end of the table.
    pub start: Option<Start>,
    /// A `Next` in the direction of the set found no row: it finds none later either.
    pub ended: bool,
    /// The row was found and is not loaded yet: the load that comes next is the one of this row.
    pub loading: bool,
}

/// One row of [`ReadRows`].
#[derive(Debug, Clone)]
pub struct ReadRow {
    /// As [`FlowKeyRead::place`].
    pub place: Vec<Value>,
    /// The fields, the FlowField of the key as the variable got it.
    pub fields: Vec<Value>,
    /// The values `SetAutoCalcFields` calculated at the read, by position. `None` until the row is loaded.
    pub calculated: Option<Vec<(usize, Value)>>,
}

/// The place a query begins at.
#[derive(Debug, Clone)]
pub struct Start {
    pub place: Vec<Value>,
    /// Whether a row at `place` itself is part of the query.
    pub inclusive: bool,
}

/// The read of one row in the order of a FlowField.
#[derive(Debug, Clone)]
pub struct FlowKeyRead {
    /// The FlowField's position in the table's fields.
    pub field: usize,
    /// The key values the row was read with: the FlowField's (with the sign for a `-lookup`), the rest of the key, the
    /// primary key.
    pub place: Vec<Value>,
    /// The direction of the read in key order.
    pub forward: bool,
    /// The AL record variable of a real table read the row itself: the reader whose loops are measured.
    pub by_variable: bool,
    /// `FindSet` or `Next` read the row: BC then holds a set of rows open.
    pub in_set: bool,
    /// The open set of rows: from `FindSet`, `Find('-')`, `Find('+')` or the first `Next` that found a row.
    pub set: Option<ReadRows>,
    /// After `FindFirst` or `FindLast`: the direction in which `Next` answers 0 without a query.
    pub edge: Option<bool>,
    /// Another `Find` than `-` and `+` read the row: a turn of the direction after it is not measured.
    pub by_search: bool,
    /// A method that closes the set and leaves neither a filter nor a write behind has run.
    pub closed: bool,
    /// The set came from another record with `:=`, `Copy` or `RecordRef.SetTable`.
    pub carried: bool,
    /// What `CalcFields` put into the FlowField of the buffer since the read, or the 0 of `Init`.
    pub shown: Option<Value>,
    /// `RecordState::filter_generation` at the read.
    pub filters: u32,
    /// The key and the sort order of the read.
    pub order: KeyOrder,
    /// The store's `moment` of the read (al-data `MemStore::moment`).
    pub moment: u64,
    /// How often the session had called `SelectLatestVersion` at the read, without and with a table.
    pub selects: (u64, u64),
    /// How many rollbacks the session had at the read.
    pub rollbacks: u64,
}

impl FlowKeyRead {
    /// Whether AL code assigned the FlowField since the read: `fields` holds neither the value of the read nor the one
    /// `CalcFields` showed. Of a `-lookup` the buffer has no value until `CalcFields`.
    pub fn was_assigned(&self, fields: &[Value]) -> bool {
        let held = &fields[self.field];
        let equal = |v: &Value| ops::compare(v, held).is_ok_and(|o| o == std::cmp::Ordering::Equal);
        held.unknown().is_none() && !equal(&self.place[0]) && !self.shown.as_ref().is_some_and(equal)
    }

    /// After the row is loaded and its `SetAutoCalcFields` fields `auto` are calculated: a row read for the first time keeps
    /// the values, and one shown again shows those of its read.
    pub fn keep_calculated(r: &mut RecordState, auto: &[usize]) {
        let Some(read) = &mut r.flow_key_read else { return };
        let Some(set) = &mut read.set else { return };
        if !std::mem::take(&mut set.loading) {
            return;
        }
        let at = set.at;
        match &set.rows[at].calculated {
            None => {
                let values = auto.iter().map(|&p| (p, r.fields[p].clone())).collect();
                Rc::make_mut(&mut set.rows)[at].calculated = Some(values);
            }
            Some(values) => {
                for (p, v) in values {
                    if *p == read.field {
                        read.shown = Some(v.clone());
                    }
                    r.fields[*p] = v.clone();
                }
            }
        }
    }
}

/// `SetPermissionFilter` of the record `rec` closes its set of rows.
pub fn close_set(rec: Option<&Value>) {
    if let Some(Value::Record(r)) = rec
        && let Some(read) = &mut r.borrow_mut().flow_key_read
    {
        read.closed = true;
    }
}
