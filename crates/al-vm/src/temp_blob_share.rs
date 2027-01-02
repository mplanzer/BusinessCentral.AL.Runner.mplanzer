//! The Blob buffer a temporary row shares with the record variable that inserted it while the Blob was empty
//! (`records/op_inner.rs`, Insert: `BlobBuf::temp_inserted` stays false, the row holds the variable's own buffer). A write
//! after the Insert under the same key reaches the row (corpus:"Test Blob Uncomm Isolation"/TempBlob_UncommittedWrite_SameInstanceReGet_KeepsWrite). The one owner of
//! what a write through the variable does to such a row once the variable's key has moved on, checked before the builtin
//! runs ([`Session::temp_blob_share_guard`]):
//! - `Blob.CreateOutStream`, `Blob.Import` and `Clear` of the field, against the record's key at that call;
//! - every later call that takes an OutStream opened on such a field, against what the stream kept from its open
//!   ([`al_builtins::stream::OutOpen`]).

use al_builtins::assumptions::{Assumption, assume};
use al_builtins::builtin_id::{BuiltinId, ids};
use al_builtins::library_kind::LibraryKind;
use al_builtins::native::Signal;
use al_builtins::stream::{BlobCell, BlobRef, OutOpen, Replaced};
use al_builtins::value::{LibraryValue, RecordState, RtType, TempId, Value};
use al_data::TableDef;
use al_ir as ir;
use std::cell::RefCell;
use std::rc::Rc;
use std::sync::Arc;
use std::sync::atomic::{AtomicBool, Ordering};

use crate::exec::BuiltinSite;
use crate::{Frame, Session};

/// The stream `Blob.CreateOutStream` is about to open on a Blob field of a temporary record, and what it keeps from the open
/// once the builtin has run ([`Session::temp_blob_attach_open`]).
pub(crate) struct PendingOpen {
    stream: Rc<RefCell<LibraryValue>>,
    open: OutOpen,
}

/// Who holds a Blob buffer, against the record's current primary key, in the record's own table.
struct Holders {
    /// The row under the record's key holds it.
    at_key: bool,
    /// Rows under other keys that hold it, counted until every holder is accounted for.
    elsewhere: usize,
    /// The values the caller counted, the rows of the record's own table and one for each other record variable on the table
    /// are as many as the holders. That one is added without a look at the variable: holders outside them (a stream, a by-value
    /// copy, a Variant) leave it false only when they are more than the other variables that hold nothing.
    all_found: bool,
    /// How many holders those are.
    found: usize,
    /// How many record states share the record's table, the record's own included ([`TempId::sharers`]).
    sharers: usize,
}

/// A stream kept what [`Session::temp_blob_share_guard`] saw at its open ([`Session::temp_blob_attach_open`]) in this process.
/// Until then no OutStream a builtin takes carries an [`OutOpen`], and only the sites [`SiteCheck::Always`] marks need the guard.
static STREAMS_KEPT: AtomicBool = AtomicBool::new(false);

/// Whether a stream may carry an [`OutOpen`] (see [`STREAMS_KEPT`]).
pub(crate) fn streams_kept() -> bool {
    STREAMS_KEPT.load(Ordering::Relaxed)
}

/// When a builtin call site runs [`Session::temp_blob_share_guard`], decided when the site is built (`BuiltinSite::temp_blob`).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(crate) enum SiteCheck {
    /// No operand can hold an OutStream, and the builtin is none of those [`site_check`] names.
    Never,
    /// An operand may hold an OutStream: checked once a stream kept its open ([`streams_kept`]).
    StreamsKept,
    /// `Blob.CreateOutStream`, `Blob.Import` or `Clear`: checked on every call.
    Always,
}

/// [`SiteCheck`] of a call of builtin `id` on `operands` (the receiver and the arguments); `local_ty` is the declared type of
/// a local of the routine. An operand holds no OutStream when it is a constant, a field of a record, or a local whose declared
/// type cannot hold one; any other operand may.
pub(crate) fn site_check<'a>(
    id: BuiltinId,
    mut operands: impl Iterator<Item = &'a ir::Arg>,
    local_ty: impl Fn(usize) -> Option<&'a RtType>,
) -> SiteCheck {
    if matches!(
        id,
        ids::BLOB_CREATEOUTSTREAM_1 | ids::BLOB_IMPORT_1 | ids::SYSTEM_CLEAR_1
    ) {
        return SiteCheck::Always;
    }
    let no_stream_place = |p: &ir::Place| match p {
        ir::Place::Field(..) => true,
        ir::Place::Local(i) => local_ty(*i).is_some_and(holds_no_out_stream),
        _ => false,
    };
    let no_stream = |a: &ir::Arg| match a {
        ir::Arg::Value(ir::Expr::Const(_)) => true,
        ir::Arg::Value(ir::Expr::Load(p)) | ir::Arg::Ref(p) => no_stream_place(p),
        _ => false,
    };
    if operands.all(no_stream) {
        SiteCheck::Never
    } else {
        SiteCheck::StreamsKept
    }
}

/// A variable of type `ty` can never hold an OutStream.
fn holds_no_out_stream(ty: &RtType) -> bool {
    match ty {
        RtType::Library(k) => *k != LibraryKind::OutStream,
        RtType::Boolean
        | RtType::Integer
        | RtType::BigInteger
        | RtType::Decimal
        | RtType::Byte
        | RtType::Char
        | RtType::Text(_)
        | RtType::Code(_)
        | RtType::Date
        | RtType::Time
        | RtType::DateTime
        | RtType::Duration
        | RtType::Guid
        | RtType::DateFormula
        | RtType::Option(_)
        | RtType::Enum(_)
        | RtType::Record(..) => true,
        _ => false,
    }
}

/// Whether field `field` of `rc` holds a row's Blob that a Get read without CalcFields, and not `b`: its text is empty in BC and
/// not here (measured), so a write that main refuses stays refused.
fn got_unread(rc: &Rc<RefCell<RecordState>>, field: usize, b: &BlobRef) -> bool {
    use al_builtins::stream_live_view::{left_behind, left_unread};
    let Value::Blob(held) = rc.borrow().fields[field].clone() else {
        return false;
    };
    let unread = {
        let h = held.borrow();
        h.temp_row && !h.loaded && !h.bytes.is_empty()
    };
    !Arc::ptr_eq(&held, b) && ((unread && !left_unread(&held)) || left_behind(b).any(|left| Arc::ptr_eq(&left, &held)))
}

impl Session {
    /// Before a builtin runs, at the sites [`SiteCheck`] marks. Two checks:
    /// - a call that takes an OutStream opened on a Blob field of a temporary record ([`Session::check_temp_out_stream`]);
    /// - `Blob.CreateOutStream`, `Blob.Import` or `Clear` on a Blob field of a temporary record. A buffer that stored rows share
    ///   under another key than the variable's: `CreateOutStream` on it in the measured shape ([`measured_open`]) gives the
    ///   variable a buffer of its own first, so the write does not reach those rows (streams/TempBlobEmptyInsertShare.al);
    ///   every other write into it refuses. A record handed by value whose buffer a row of the
    ///   caller's table, or a holder found nowhere, shares refuses too ([`Session::by_value_holders_found`]): the write would
    ///   reach the caller's rows, which BC was not measured on.
    ///
    /// A `Clear` of an empty buffer changes nothing those rows show, and keeps main's path. `Ok(Some)`: the open of a stream
    /// on a temporary record's Blob field, for [`Session::temp_blob_attach_open`] once the builtin has run.
    #[inline(never)]
    pub(crate) fn temp_blob_share_guard(
        &mut self,
        site: &BuiltinSite,
        nl: u16,
        recv: &mut Option<Value>,
        values: &[Value],
        f: &mut Frame,
    ) -> Result<Option<Box<PendingOpen>>, Signal> {
        let id = site.id;
        self.check_temp_out_streams(id, recv.as_ref(), values)?;
        // The operand, and the register it came from when that register is a variable's slot, which keeps a copy (`take`).
        let (place, b, operand) = match id {
            ids::BLOB_CREATEOUTSTREAM_1 | ids::BLOB_IMPORT_1 => match (&site.receiver_arg, recv.as_ref()) {
                (Some(ir::Arg::Ref(p)), Some(Value::Blob(b))) => {
                    (p, b, 1 + usize::from(site.receiver.is_some_and(|r| r < nl)))
                }
                _ => return Ok(None),
            },
            ids::SYSTEM_CLEAR_1 => match (site.args.first(), values.first()) {
                (Some(ir::Arg::Ref(p)), Some(Value::Blob(b))) => {
                    (p, b, 1 + usize::from(site.arg_regs.first().is_some_and(|&r| r < nl)))
                }
                _ => return Ok(None),
            },
            _ => return Ok(None),
        };
        let opens = id == ids::BLOB_CREATEOUTSTREAM_1;
        if opens || id == ids::BLOB_IMPORT_1 {
            self.xrec_blob_write_check(place, b, operand, f)?;
        }
        if !opens && !b.borrow().bytes.is_empty() {
            self.note_clear_apart(place, b, f)?;
        }
        // A buffer only the variable's field and this operand hold has no row to share it with.
        if !opens && Arc::strong_count(b) <= 1 + operand {
            return Ok(None);
        }
        let b = b.clone();
        // A buffer an Insert stored while it held content is copied before a write and replaced by Clear
        // (`BlobBuf::temp_inserted`); a Clear that gives a new buffer leaves the rows alone, and a Clear of an empty one changes
        // nothing they show.
        if !opens
            && (b.borrow().temp_inserted
                || (id == ids::SYSTEM_CLEAR_1
                    && (!al_builtins::native::blob_clears_in_place(&*self, &b) || b.borrow().bytes.is_empty())))
        {
            return Ok(None);
        }
        let ir::Place::Field(base, pos) = place else {
            return Ok(None);
        };
        let Value::Record(rc) = self.read(base, f)? else {
            return Ok(None);
        };
        if !rc.borrow().temporary || rc.borrow().temp_id.is_none() {
            return Ok(None);
        }
        let t = self.table(&rc)?;
        let mut pending = match (opens, values.first()) {
            (true, Some(Value::Library(_, h))) => Some(Box::new(PendingOpen {
                stream: h.clone(),
                open: OutOpen {
                    record: Rc::downgrade(&rc),
                    field: *pos,
                    key: t.primary_key(&rc.borrow().fields),
                    detached: false,
                },
            })),
            _ => None,
        };
        // CreateOutStream copies a buffer an Insert stored while it held content; the stream keeps what it saw at the open.
        if b.borrow().temp_inserted {
            return Ok(pending);
        }
        // The record's own copies, the operand and `b`.
        let counted = operand + 1 + rc.borrow().blob_copies_of(*pos, &b);
        if Arc::strong_count(&b) <= counted {
            return Ok(pending);
        }
        let h = self.blob_holders(&rc, &t, *pos, &b, counted)?;
        if h.elsewhere == 0 {
            if !self.by_value_holders_found(&rc, *pos, &b, &h)? {
                return Err(refusal(&t, *pos));
            }
            return Ok(pending);
        }
        if let Some(p) = pending
            .as_mut()
            .filter(|_| measured_open(&b, &t, *pos, base, &h, self.xrec_holds_blob(&b), &rc))
        {
            // The row under the record's key holds the buffer too: the open changes nothing, and a write through the stream
            // refuses while a row under another key holds the buffer ([`Session::check_temp_out_stream`]).
            if h.at_key {
                return Ok(pending);
            }
            let mut copy = b.borrow().clone();
            copy.inserted = false;
            // One shared buffer would not show the writes that follow either: they are no difference to flag.
            copy.shared_before = None;
            *recv = Some(Value::Blob(al_builtins::stream::BlobRef::of(BlobCell::new(copy))));
            p.open.detached = true;
            return Ok(pending);
        }
        Err(refusal(&t, *pos))
    }

    /// Before a Clear of, or an Import into, the content `b` at `place`, where its record left the buffer of a row.
    fn note_clear_apart(&mut self, place: &ir::Place, b: &BlobRef, f: &mut Frame) -> Result<(), Signal> {
        let ir::Place::Field(base, pos) = place else {
            return Ok(());
        };
        if b.borrow().temp_inserted || al_builtins::stream_live_view::left_behind(b).next().is_none() {
            return Ok(());
        }
        let Value::Record(rc) = self.read(base, f)? else {
            return Ok(());
        };
        if !rc.borrow().temporary {
            return Ok(());
        }
        self.note_write_apart(b, &rc, *pos, true, true).map(drop)
    }

    /// Before a temporary table's Insert stores `stored`, the record's fields. The table holds the record's own Blob object
    /// (corpus:"Test Blob Uncomm Isolation"/TempBlob_UncommittedWrite_SameInstanceReGet_KeepsWrite); one that holds content now is copied by the next CreateOutStream on
    /// the record (`BlobBuf::temp_inserted`). Whether a Blob the row stores is empty, and the marks before, for an Insert that fails
    /// ([`Session::take_back_insert_marks`]). Any other record: false, nothing marked.
    pub(crate) fn temp_insert_blobs(
        &mut self,
        rec: &Rc<RefCell<RecordState>>,
        t: &TableDef,
        stored: &[Value],
    ) -> (bool, Vec<(usize, bool, Replaced)>) {
        let (mut empty, mut before) = (false, Vec::new());
        if rec.borrow().temporary {
            for (pos, v) in stored.iter().enumerate() {
                if let Value::Blob(b) = v {
                    // Two rows then hold it: which one a value assigned next is in is not served.
                    let second_row = b.borrow().bytes.is_empty() && self.last_row_holds(rec, t, pos, b);
                    let mut b = b.borrow_mut();
                    before.push((pos, b.temp_inserted, b.replaced.clone()));
                    b.temp_inserted = !b.bytes.is_empty();
                    b.replaced = match (second_row, b.temp_inserted) {
                        (true, _) => Replaced::Unserved,
                        (false, true) => Replaced::Saved,
                        (false, false) => Replaced::Shared,
                    };
                    empty |= !b.temp_inserted;
                }
            }
        }
        (empty, before)
    }

    /// Whether the row the temporary table's last Insert of an empty Blob stored holds buffer `b` in field `pos`.
    fn last_row_holds(&mut self, rec: &Rc<RefCell<RecordState>>, t: &TableDef, pos: usize, b: &BlobRef) -> bool {
        // The buffer went apart from a row before, or the record never inserted it.
        if matches!(b.borrow().replaced, Replaced::No | Replaced::Shared) {
            return false;
        }
        let (Ok(cx), Some(id)) = (self.cx_for(rec, t), rec.borrow().temp_id.clone()) else {
            return false;
        };
        let is_b = |v: &Value| matches!(v, Value::Blob(o) if Arc::ptr_eq(o, b));
        let Ok(store) = self.store_for(rec) else { return false };
        id.with_empty_blob_insert_key(|key| key.is_some_and(|key| store.row_field_holds(&cx, t, key, pos, is_b)))
    }

    /// The Insert of a temporary record failed: the marks [`Session::temp_insert_blobs`] set for the row go back to `before`. The
    /// row under the key keeps its content as a copy where the record's Modify or CalcFields went apart from it and the buffer
    /// stayed one; with such a row under another key the mark stays, which keeps the next CreateOutStream off it.
    pub(crate) fn take_back_insert_marks(
        &mut self,
        rec: &Rc<RefCell<RecordState>>,
        t: &TableDef,
        before: Vec<(usize, bool, Replaced)>,
    ) -> Result<(), Signal> {
        for (pos, temp_inserted, replaced) in before {
            let Value::Blob(b) = rec.borrow().fields[pos].clone() else {
                continue;
            };
            let counted = 1 + rec.borrow().blob_copies_of(pos, &b);
            let mut elsewhere = false;
            if b.borrow().temp_inserted && !matches!(replaced, Replaced::Shared) && Arc::strong_count(&b) > counted {
                let h = self.blob_holders(rec, t, pos, &b, counted)?;
                elsewhere = h.elsewhere > 0;
                if h.at_key {
                    let (cx, key) = (self.cx_for(rec, t)?, t.primary_key(&rec.borrow().fields));
                    let row = Value::Blob(al_builtins::stream::proven_own_content(&b));
                    self.store_for(rec)?.put_row_field(&cx, t, &key, pos, row);
                }
                if !temp_inserted && !elsewhere {
                    al_builtins::stream_live_view::kept_by_record(&b, true);
                }
            }
            let mut b = b.borrow_mut();
            b.temp_inserted = temp_inserted || elsewhere;
            b.replaced = replaced;
        }
        Ok(())
    }

    /// The temporary record leaves the row its Insert shares an empty Blob with: a failed Insert or another value in a primary key
    /// field (`by_key`; `blob_replaced::leave_row`). Nothing else ends the sharing with an empty buffer but the note that it did.
    pub(crate) fn leave_temp_row(r: &mut RecordState, by_key: bool) {
        if !r.temporary {
            return;
        }
        for pos in 0..r.fields.len() {
            let Value::Blob(b) = r.fields[pos].clone() else {
                continue;
            };
            match al_builtins::stream::leave_row(&b, by_key) {
                Some(own) => r.put_blob_for(pos, &b, &own),
                None => {
                    let copy = matches!(b.borrow().replaced, Replaced::Assigned { kept: Some(_), .. });
                    if al_builtins::stream_live_view::left_row_at_failed_call(&b)
                        || copy && Arc::strong_count(&b) > 1 + r.blob_copies_of(pos, &b)
                    {
                        al_builtins::stream_live_view::kept_by_record(&b, false);
                    }
                    b.borrow_mut().replaced.own();
                }
            }
        }
    }

    /// A failed guarded `Codeunit.Run` with the record, or its failed Rename: every Blob something else holds too (a stream, the
    /// row of a temporary record) is a new one from now on (`blob_replaced::new_after_failed_call`).
    /// `before` holds what a Blob at a position held before the call, where the call wrote to it.
    pub(crate) fn new_blobs_after_failed_call(r: &mut RecordState, mut before: Vec<(usize, BlobRef)>) {
        for pos in 0..r.fields.len() {
            let Value::Blob(b) = r.fields[pos].clone() else {
                continue;
            };
            let value = before
                .iter()
                .position(|(at, _)| *at == pos)
                .map(|i| before.swap_remove(i).1);
            if value.is_some() || Arc::strong_count(&b) > 1 + r.blob_copies_of(pos, &b) {
                let own = al_builtins::stream::new_after_failed_call(&b, value);
                r.put_blob_for(pos, &b, &own);
            } else {
                b.borrow_mut().replaced.own();
            }
        }
    }

    /// The fields of another record, `source`, went into `r`. In a database record each Blob is then a value nobody saved there
    /// (assumption `blob-calcfields-by-stored-row`), but for one the source's own Insert or Modify stored (`Replaced::Saved`).
    /// `Replaced::Assigned` stays: it is unsaved too, and a copy back into the temporary record still shares its row.
    /// A buffer the source still holds keeps its state: that is the source's, whose row it may share.
    pub(crate) fn blobs_of_other_record(r: &RecordState, source: &[Value]) {
        if !r.temporary {
            for (v, from) in r.fields.iter().zip(source) {
                if let Value::Blob(b) = v {
                    if matches!(from, Value::Blob(s) if std::sync::Arc::ptr_eq(b, s)) {
                        continue;
                    }
                    let mut b = b.borrow_mut();
                    if !matches!(b.replaced, Replaced::Saved | Replaced::Assigned { .. }) {
                        b.replaced = Replaced::Yes;
                    }
                }
            }
        }
    }

    /// [`Session::leave_temp_row`] before `new` goes into field `pos`, where that changes the primary key.
    pub(crate) fn leave_temp_row_by_key(&self, r: &mut RecordState, pos: usize, new: &Value) {
        if r.temporary && !matches!(new, Value::Blob(_)) && !new.identical(&r.fields[pos]) {
            let table = self.engine.program.objects[r.table as usize].table.as_ref();
            if table.is_some_and(|t| t.keys.first().is_some_and(|k| k.contains(&pos))) {
                Self::leave_temp_row(r, true);
            }
        }
    }

    /// `v`, the converted new value of a Validate, into field `pos`.
    pub(crate) fn write_validated(&self, rec: &Rc<RefCell<RecordState>>, pos: usize, v: Value) {
        self.leave_temp_row_by_key(&mut rec.borrow_mut(), pos, &v);
        crate::platform::assumed_value::al_write(&mut rec.borrow_mut().fields, pos, v);
    }

    /// After the Insert of [`Session::temp_insert_blobs`] stored the row: the table keeps the row's key while a Blob it stores
    /// is empty (`empty`), where [`Session::blob_holders`] looks first.
    pub(crate) fn note_empty_blob_insert(rec: &Rc<RefCell<RecordState>>, t: &TableDef, empty: bool) {
        let state = rec.borrow();
        if empty && let Some(id) = &state.temp_id {
            id.note_empty_blob_insert(rec, t.keys[0].iter().map(|&i| &state.fields[i]));
        }
    }

    /// After `Blob.CreateOutStream` ran: the stream keeps what [`Session::temp_blob_share_guard`] saw at its open.
    #[inline(never)]
    pub(crate) fn temp_blob_attach_open(&mut self, p: PendingOpen) {
        if let LibraryValue::OutStream(_, _, kept, ..) = &mut *p.stream.borrow_mut() {
            *kept = Some(Rc::new(p.open));
            STREAMS_KEPT.store(true, Ordering::Relaxed);
        }
    }

    /// Every OutStream a builtin takes that was opened on a Blob field of a temporary record ([`Session::check_temp_out_stream`]).
    /// A call that opens a stream into the variable or clears it writes nothing through the old one.
    #[inline(never)]
    pub(crate) fn check_temp_out_streams(
        &mut self,
        id: BuiltinId,
        recv: Option<&Value>,
        values: &[Value],
    ) -> Result<(), Signal> {
        if matches!(
            id,
            ids::BLOB_CREATEOUTSTREAM_1 | ids::FILE_CREATEOUTSTREAM_1 | ids::SYSTEM_CLEAR_1
        ) {
            return Ok(());
        }
        let measured_write = measured_detached_write(id, values);
        for (i, v) in recv.into_iter().chain(values).enumerate() {
            let Value::Library(LibraryKind::OutStream, h) = v else {
                continue;
            };
            // Every write through such a stream passes here: what main's path needs is read under the borrow, and the
            // stream's open (its key) is copied only for the checks past it.
            let (b, open, left, made) = match &*h.borrow() {
                LibraryValue::OutStream(b, _, Some(open), made, view) => {
                    // A stream a `Clear` of the Temp Blob detached writes to no row (`stream_live_view::writes_nowhere`).
                    if al_builtins::stream_live_view::writes_nowhere(b, view) {
                        continue;
                    }
                    let b = b.clone();
                    let left = al_builtins::stream_live_view::left_behind(&b).next().is_some();
                    if !left && own_holders_only(&b, open) {
                        continue;
                    }
                    (b, open.clone(), left, *made)
                }
                _ => continue,
            };
            // After a failed Insert nothing is left behind.
            if let Some(rc) = open
                .record
                .upgrade()
                .filter(|_| !left && al_builtins::stream_live_view::stored_apart(&b, made, false))
            {
                return Err(refusal(&*self.table(&rc)?, open.field));
            }
            if let Some(rc) = open.record.upgrade().filter(|_| left) {
                let same_key = same_key(&*self.table(&rc)?, &rc, &open);
                let known = al_builtins::stream_live_view::position_known(&b, made);
                let apart = self.note_write_apart(&b, &rc, open.field, same_key, false)?;
                // On the key of the open, with no row that holds the Blob it left, main serves the write.
                if !known && (apart || !same_key)
                    || apart
                        && (al_builtins::stream_live_view::stored_apart(&b, made, true)
                            || got_unread(&rc, open.field, &b))
                {
                    return Err(refusal(&*self.table(&rc)?, open.field));
                }
            }
            self.check_temp_out_stream(measured_write && recv.is_some() && i == 0, &b, &open)?;
        }
        Ok(())
    }

    /// A write into Blob field `field` of `rc`, a temporary record that left the buffers `left`, or a Clear of it: without
    /// `blob-new-after-failed-call` it would go into `left`, which is refused while a row under another key holds it
    /// ([`Session::check_temp_out_stream`], [`Session::temp_blob_share_guard`]). `same_key`: the record is on the key of the
    /// open. Whether there is such a row.
    #[inline(never)]
    fn note_write_apart(
        &mut self,
        b: &BlobRef,
        rc: &Rc<RefCell<RecordState>>,
        field: usize,
        same_key: bool,
        clears: bool,
    ) -> Result<bool, Signal> {
        let t = self.table(rc)?;
        for left in al_builtins::stream_live_view::left_behind(b) {
            // A Clear replaces a buffer an xRec holds as well, and does not clear it.
            if clears && self.xrec_holds_blob(&left) {
                continue;
            }
            // `left` itself is the one holder counted.
            let h = self.blob_holders(rc, &t, field, &left, 1)?;
            if h.elsewhere > 0 || (h.at_key && !same_key) {
                assume(Assumption::BlobNewAfterFailedCall);
                return Ok(true);
            }
        }
        Ok(false)
    }

    /// A call that takes an OutStream opened on Blob field `open.field` of a temporary record, writing to buffer `b`. Main's
    /// path runs while no value other than the record's field and the stream holds the buffer, or while the record is still on
    /// the key it had at the open and no row under another key holds the buffer (the pinned same-key write,
    /// corpus:"Test Blob Uncomm Isolation"/TempBlob_UncommittedWrite_SameInstanceReGet_KeepsWrite). A stream the measured detach opened takes only the measured writes, on
    /// it as the receiver (`measured_write`, [`measured_detached_write`]), while the record is on the key it had at the open.
    /// Everything else refuses: the record moved to another key, or a row under another key holds the buffer, since the open.
    fn check_temp_out_stream(&mut self, measured_write: bool, b: &BlobRef, open: &OutOpen) -> Result<(), Signal> {
        // Before the table lookup, with main's error order kept: `self.table(&rc)?` fails only on the record's table (no schema, or
        // an unsupported table) and the engine, both fixed for the life of the record (`Session::table`), and the open of this stream
        // already ran `self.table(&rc)?` for this same record before it kept an `OutOpen` ([`Session::temp_blob_share_guard`]). A
        // record whose lookup fails never has a stream here.
        if own_holders_only(b, open) {
            return Ok(());
        }
        let Some(rc) = open.record.upgrade() else {
            // `b` and the stream.
            if Arc::strong_count(b) <= 2 {
                return Ok(());
            }
            return Err(Signal::unsupported(
                "a write through an OutStream on a Blob of a temporary record that is gone while a row or another value still holds the buffer, in a form the corpus does not pin",
            ));
        };
        let t = self.table(&rc)?;
        if open.detached {
            // The cells write before the key moves again (corpus:"LT TBS Lib"/Write, the Excel Buffer cell corpus:"LT TBS Excel Read"/ReadSheet_LongCellAfterShortCells_EachCellKeepsItsText).
            if measured_write && same_key(&t, &rc, open) {
                return Ok(());
            }
            return Err(refusal(&t, open.field));
        }
        let counted = own_holders(b, open);
        let h = self.blob_holders(&rc, &t, open.field, b, counted)?;
        let same_key = same_key(&t, &rc, open);
        let rows = h.at_key || h.elsewhere > 0;
        if (!rows || (same_key && h.elsewhere == 0)) && self.by_value_holders_found(&rc, open.field, b, &h)? {
            return Ok(());
        }
        Err(refusal(&t, open.field))
    }

    /// Who holds buffer `b` of Blob field `pos` of temporary record `rc`, besides the `counted` holders the caller knows: the
    /// row under the record's key (one lookup), then the rows under other keys from the last one back, until the first one and
    /// until every holder is accounted for. Each other record variable that shares the table (`Copy(R, true)`) may hold the
    /// buffer once (corpus:"LT TBS Variants"/SharedCopy_ReadsRow1_AfterKeyChangeClearWriteInsert, corpus:"LT TBS Variants"/SharedCopy_ReadsRow1_AfterKeyChangeClearWrite_NoInsert: R2 shares the table before the Insert).
    fn blob_holders(
        &mut self,
        rc: &Rc<RefCell<RecordState>>,
        t: &TableDef,
        pos: usize,
        b: &Arc<al_builtins::stream::BlobCell>,
        counted: usize,
    ) -> Result<Holders, Signal> {
        let cx = self.cx_for(rc, t)?;
        let key = t.primary_key(&rc.borrow().fields);
        let sharers = rc.borrow().temp_id.as_ref().map_or(1, TempId::sharers);
        let total = Arc::strong_count(b);
        let is_b = |v: &Value| matches!(v, Value::Blob(o) if Arc::ptr_eq(o, b));
        let store = self.store_for(rc)?;
        let holders = |first: Option<&[Value]>| {
            if sharers == 1 {
                // Every other holder is a row: one walk that stops once they are all found tells the row under the key from
                // the others (an unvisited row under the key cannot hold the buffer then).
                store.field_holders_from_last(&cx, t, &key, first, pos, total.saturating_sub(counted), is_b)
            } else {
                // A sharer may or may not hold the buffer, so the count does not prove an unvisited row under the key empty.
                let at_key = store.row_field_holds(&cx, t, &key, pos, is_b);
                // Counted up to three rows at least, so the pinned counts (one row, two rows) are told from more (`measured_open`).
                let found = counted + usize::from(at_key);
                let enough = total
                    .saturating_sub(found + sharers - 1)
                    .max(total.saturating_sub(found).min(3));
                (
                    at_key,
                    store.count_field_holders_from_last(&cx, t, &key, first, pos, enough, is_b),
                )
            }
        };
        // The row the table's last Insert of an empty Blob stored is looked up first: the walk from the last row finds it at
        // once only while keys rise.
        let (at_key, elsewhere) = match &rc.borrow().temp_id {
            Some(id) => id.with_empty_blob_insert_key(holders),
            None => holders(None),
        };
        let found = counted + usize::from(at_key) + elsewhere + sharers - 1;
        Ok(Holders {
            at_key,
            elsewhere,
            all_found: found >= total,
            found,
            sharers,
        })
    }

    /// For a record handed by value (`TempId::is_by_value_copy`) whose own table left holders `h` of buffer `b` unaccounted
    /// for: whether the record it was copied from accounts for the rest (its fields and their snapshots, and the rows and other
    /// variables of its table), and, while holders stay unaccounted for and that record was handed by value too, the record
    /// it was copied from in turn (an event argument handed on to a subscriber), with no row of those tables holding the
    /// buffer. Then no row any write reaches holds the buffer, and main's path runs. A source that is gone, or a holder still
    /// unaccounted for, answers false. Any other record: true.
    fn by_value_holders_found(
        &mut self,
        rc: &Rc<RefCell<RecordState>>,
        pos: usize,
        b: &BlobRef,
        h: &Holders,
    ) -> Result<bool, Signal> {
        if h.all_found || !rc.borrow().temp_id.as_ref().is_some_and(TempId::is_by_value_copy) {
            return Ok(true);
        }
        let mut found = h.found;
        let mut copy = rc.clone();
        loop {
            let Some(src) = copy.borrow().temp_id.as_ref().and_then(TempId::by_value_source) else {
                return Ok(false);
            };
            found += src.borrow().blob_copies_of(pos, b);
            if Arc::strong_count(b) <= found {
                return Ok(true);
            }
            if !src.borrow().temporary || src.borrow().temp_id.is_none() {
                return Ok(false);
            }
            let t = self.table(&src)?;
            let hs = self.blob_holders(&src, &t, pos, b, found)?;
            if hs.at_key || hs.elsewhere > 0 {
                return Ok(false);
            }
            if hs.all_found {
                return Ok(true);
            }
            found = hs.found;
            copy = src;
        }
    }
}

/// The writes the cells of streams/TempBlobEmptyInsertShare.al make through a stream the measured detach opened: `WriteText`
/// of one Text without a length (`Lib.Write`, :66-72), and `Write` of one Text argument (Excel Buffer's ParseCellValue, the
/// cell at :527), each of a text that is not empty ('X', 'Y', a long cell text). A Text variable resolves to the first
/// overload of `Write` (`Value: Any`), so the argument's value says it is a Text; a text literal or Label arrives as the same
/// value and is not told apart.
fn measured_detached_write(id: BuiltinId, values: &[Value]) -> bool {
    let one_text = matches!(values, [Value::Text(t)] if !t.audited_str().is_empty());
    one_text && (id == ids::OUTSTREAM_WRITETEXT_1 || id == ids::OUTSTREAM_WRITE_1)
}

fn refusal(t: &TableDef, pos: usize) -> Signal {
    Signal::unsupported(format!(
        "a write into the Blob {} of a temporary record of {} whose buffer a row inserted under another primary key or another value still holds, in a form the corpus does not pin",
        t.fields[pos].name, t.name
    ))
}

/// The facts of the cells of tests/al-language/streams/TempBlobEmptyInsertShare.al, each required by equality. The number of
/// empty rows and who else holds the buffer are no facts: BC gives the variable a Blob of its own, while the rows and every
/// other holder keep the empty one. What the pinned cells do not have (more than two such rows, more than one other variable,
/// a holder that [`Holders::all_found`] misses, a Code key) runs under assumption `temp-blob-many-empty-rows`, which names
/// the measured holders. So does an open while the row under the record's key holds the buffer beside other rows.
/// - the buffer is empty: every cell writes after an empty Insert, with Clear (:142, :167, :206, :283, :366, :426, :447, :465)
///   or without (:188, :226, :484), and nothing was written into it since;
/// - the record is a local, a parameter or a global (`Lib.Write(var R)` :66-72, `Rec` in Excel Buffer's own procedures for
///   :527); the array element of corpus PR 2847 is written through that parameter, not in place;
/// - the table has one Blob field, the one written (tables 75230 and 75231; Excel Buffer in :527);
/// - the primary key is made of Integer fields (tables 75230 and 75231; Excel Buffer's Row No. and Column No. in :527), or is
///   one Code field (corpus PR 2847, table "ALT Blob");
/// - no live xRec holds the buffer (`xrec`);
/// - the record writing is the one whose Insert stored the empty row, and no `RecordRef.SetTable` wrote into a record of the
///   table since: every cell writes through the variable that inserted, after its key moved by := or Validate (:142-:484;
///   Excel Buffer's `Rec` in :527).
fn measured_open(
    b: &BlobRef,
    t: &TableDef,
    pos: usize,
    base: &ir::Place,
    h: &Holders,
    xrec: bool,
    rc: &Rc<RefCell<RecordState>>,
) -> bool {
    let is_blob = |ty: &RtType| matches!(ty, RtType::Library(LibraryKind::Blob));
    let inserter = rc
        .borrow()
        .temp_id
        .as_ref()
        .is_some_and(|id| id.empty_blob_inserted_by(rc));
    let integer_key = t.keys[0].iter().all(|&i| matches!(t.fields[i].ty, RtType::Integer));
    let code_key = matches!(t.keys[0][..], [i] if matches!(t.fields[i].ty, RtType::Code(_)));
    let measured = inserter
        && b.borrow().bytes.is_empty()
        && matches!(base, ir::Place::Local(_) | ir::Place::Global(_))
        && is_blob(&t.fields[pos].ty)
        && t.fields.iter().filter(|f| is_blob(&f.ty)).count() == 1
        && (integer_key || code_key)
        && !xrec;
    // A record that took its own copy of the buffer is a holder the pinned cells do not have, as one that shares it is.
    let all_found = h.found >= Arc::strong_count(b) + b.borrow().split_holders();
    let pinned = !h.at_key && all_found && integer_key && matches!((h.elsewhere, h.sharers), (1 | 2, 1 | 2));
    if measured && !pinned {
        assume(Assumption::TempBlobManyEmptyRows);
    }
    measured
}

/// Whether record `rc` is on the primary key it had when the stream `open` describes was opened.
fn same_key(t: &TableDef, rc: &Rc<RefCell<RecordState>>, open: &OutOpen) -> bool {
    let now = t.primary_key(&rc.borrow().fields);
    now.len() == open.key.len()
        && now
            .iter()
            .zip(&open.key)
            .enumerate()
            .all(|(i, (a, k))| t.cmp_key_field(t.keys[0][i], a, k).is_eq())
}

/// The holders of buffer `b` the stream's open accounts for without a look at the rows: `b` and the stream, and the record's own
/// copies of the field while the record lives (`RecordState::blob_copies_of`).
fn own_holders(b: &BlobRef, open: &OutOpen) -> usize {
    2 + open
        .record
        .upgrade()
        .map_or(0, |rc| rc.borrow().blob_copies_of(open.field, b))
}

/// Main's path for a write through a stream the measured detach did not open: no value besides [`own_holders`] holds the
/// buffer, so no row can share it. Checked on every write through such a stream ([`Session::check_temp_out_streams`]).
fn own_holders_only(b: &BlobRef, open: &OutOpen) -> bool {
    !open.detached && Arc::strong_count(b) <= own_holders(b, open)
}

#[cfg(test)]
mod tests {
    use super::*;

    fn check(id: BuiltinId, operands: &[ir::Arg], locals: &[RtType]) -> SiteCheck {
        site_check(id, operands.iter(), |i| locals.get(i))
    }

    #[test]
    fn a_site_is_left_unchecked_only_when_no_operand_can_hold_an_out_stream() {
        let locals = [
            RtType::Integer,
            RtType::Library(LibraryKind::OutStream),
            RtType::Variant,
            RtType::Library(LibraryKind::RecordRef),
        ];
        let local = |i| ir::Arg::Ref(ir::Place::Local(i));
        let one = ir::Arg::Value(ir::Expr::Const(ir::Const::Integer(1)));
        let id = ids::SYSTEM_COPYSTREAM_1;
        assert_eq!(check(id, &[local(3), local(0), one.clone()], &locals), SiteCheck::Never);
        assert_eq!(check(id, &[local(1), one.clone()], &locals), SiteCheck::StreamsKept);
        assert_eq!(check(id, &[local(2)], &locals), SiteCheck::StreamsKept);
        // A local the routine does not declare (a temporary), a global and any other expression may hold one.
        assert_eq!(check(id, &[local(9)], &locals), SiteCheck::StreamsKept);
        assert_eq!(
            check(id, &[ir::Arg::Ref(ir::Place::Global(0))], &locals),
            SiteCheck::StreamsKept
        );
        // `Blob.CreateOutStream`, `Blob.Import` and `Clear` are checked whatever their operands.
        for id in [ids::BLOB_CREATEOUTSTREAM_1, ids::BLOB_IMPORT_1, ids::SYSTEM_CLEAR_1] {
            assert_eq!(check(id, &[local(0)], &locals), SiteCheck::Always);
        }
    }
}
