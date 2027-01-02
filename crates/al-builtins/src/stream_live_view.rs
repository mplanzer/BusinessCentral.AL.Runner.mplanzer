//! A stream on a Blob field is a view of the buffer the field holds, with a position of its own: when a measured route
//! replaces that buffer's content, an `InStream` made before reads the new content from where it stood, and an `OutStream`
//! made before writes into the new content at its own position (assumption `instream-live-view`, al-runner issue 10529,
//! open corpus PR 2077, InStreamBeforeBlobWrite.al and InStreamBeforeBlobWriteCells.al). A copy of a buffer is no part of
//! that view, and neither is a record that holds the same buffer: only the streams of the record whose field is assigned follow.
//!
//! BC measured on 27.5, 28.5 and 29.0: a reader made before `Temp Blob.FromFieldRef`, `FromRecord`, `FromRecordRef` or
//! `Rec.Data := Other.Data` (:154, :183, :212, :241, :511, :765) reads the new content, and `Clear` of the Temp Blob leaves
//! it reading nothing (:330). An assignment on a copy of the record (a by-value parameter, `Copy := Rec`, `Copy`, a temporary
//! copy) reaches no stream of the first variable (Cells.al:227-357); a `var` parameter does (:246). The runner replaces the
//! field's buffer by a copy at an assignment (al-vm `blob_transfer`), so the old buffer lists the buffers that took its place
//! ([`assigned_over`], [`detached`]). The VM notes on each stream the record field it was made on ([`View::set_holder`], called
//! after `Blob.CreateInStream` and `Blob.CreateOutStream`), and the stream follows a link only to the buffer its own field
//! holds now ([`follow`], [`follow_out`]). A buffer a `CalcFields` loads other bytes into in place counts [`LiveView::reloads`],
//! one a whole copy cuts (`stream_copy_cut`) counts [`LiveView::cuts`].
//!
//! A stream that stood past the end of a replaced content reads bytes of freed memory in BC (:154, :511, :670 `full` cells,
//! and CellsAl :865-2300 for positions of 7 and more): [`refuse_read_past_end`] refuses a read there. EOS, Length, Position,
//! ResetPosition and `Position :=` answer (every cell of Cells.al:865-2300 asserts them). The mark is the stream's own
//! ([`View::replaced`]): a stream made after the replace never refuses.
//!
//! Entry points: [`follow`], [`follow_for_read`], [`follow_out`], [`refuse_read_past_end`], [`assigned_over`], [`detached`], [`load_bytes`],
//! [`View`], [`LiveView`].

use crate::assumptions::{Assumption, assume};
use crate::native::{Signal, unsupported};
use crate::stream::{BlobBuf, BlobCell, BlobRef, InState, Source, new_blob};
use crate::value::{RecordState, Value};
use std::cell::RefCell;
use std::rc::{Rc, Weak};
use std::sync::Arc;
use std::sync::atomic::{AtomicBool, Ordering};

/// What happened to a buffer under the streams that read or write it.
#[derive(Debug, Default)]
pub struct LiveView {
    /// The buffers an assignment put in the place of this one in a field (one per holder that assigned).
    successors: Vec<BlobRef>,
    /// The buffer a `Clear` of the Temp Blob put in the place of this one: the streams on it read and write nothing visible.
    detached: Option<BlobRef>,
    /// How often a `CalcFields` loaded other bytes into this buffer in place.
    reloads: u32,
    /// How often a whole copy cut this buffer.
    cuts: u32,
    /// The OutStreams opened on this buffer (`stream_copy_cut`).
    pub(crate) outs: crate::stream_copy_cut::Outs,
    /// Where the DotNet `GZipStream`s made on this Blob stand. No part of a stored form: they end with their session.
    pub(crate) dotnet: Option<crate::stream_borrowed::Stand>,
    /// The furthest byte written since the first DotNet `GZipStream.CopyTo` that left the position in front of its bytes
    /// (`stream_borrowed::write_in_place`), while `BlobBuf::dotnet_ahead` holds; 0 in a Blob
    /// loaded from its stored form.
    pub(crate) copied_end: usize,
    /// The buffer the record went on with when it left this one to the streams opened before (`blob_replaced`).
    left_for: Option<(std::sync::Weak<BlobCell>, Assumption)>,
    /// What became of that buffer since: what is left to ask once it is gone.
    left_since: Option<Arc<Since>>,
    /// The record left this buffer because its Insert failed.
    left_at_insert: bool,
    /// In the buffer the record went on with: every one it left, the last one at the end, each with the same [`Since`].
    came_from: Vec<(std::sync::Weak<BlobCell>, Arc<Since>)>,
    /// The buffer is the unloaded copy a temporary record got when it left its row's Blob (`blob_replaced::leave_row`).
    left_unread: bool,
    /// An InStream was opened on that copy before the first write.
    pub(crate) read_before_write: bool,
    /// The record stored that copy, which a row holds then.
    left_stored: bool,
    /// The record left a Blob by `blob-new-after-failed-call` before it held this one, also through a Clear.
    left_by_rule: bool,
    /// `CalcFields` loaded that copy, or emptied it where there is no row.
    calculated: bool,
    /// An Insert stored another content than that copy's, or the Blob of a failed call ([`stored_apart`]).
    stored_apart: Option<StoredApart>,
    /// The buffer is the new Blob a record got at a failed call (`blob_replaced::new_after_failed_call`);
    /// whether the row of a temporary record held the one before.
    after_failed_call: Option<bool>,
    /// What it held then, where the call wrote into the record's Blob and the value from before came back.
    came_back: Option<Vec<u8>>,
    /// The OutStreams, by what the buffer counted when they were made, that wrote into it through [`position_known`], and whether
    /// `CreateOutStream` or a Clear put the buffer's one write position back since the last of them did.
    writers: (Vec<u32>, bool),
    /// What the buffer held when its record kept it although it left a row: the streams opened before stay with the record
    /// ([`kept_by_record`]).
    kept: Option<Kept>,
}

/// What became of a buffer that took the place of one its record left.
#[derive(Debug, Default)]
struct Since {
    /// Its content changed, or the record left it too.
    changed: AtomicBool,
    /// An assignment to the field put another buffer in its place: the streams on the buffer left before would have followed.
    assigned_over: AtomicBool,
    /// A `CalcFields` loaded other content into it: without the rule into the one left.
    loaded: AtomicBool,
}

/// See [`LiveView::kept`].
#[derive(Debug)]
struct Kept {
    content: Vec<u8>,
    /// Only an InStream made up to this count of [`BlobBuf::content_edits`] shows it.
    readers: Option<u32>,
}

/// A copy of a buffer stands in no view: it replaced nothing and nothing replaced it.
impl Clone for LiveView {
    fn clone(&self) -> Self {
        LiveView::default()
    }
}

/// What an Insert stored after the record left a Blob.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum StoredApart {
    /// What `CalcFields` loaded; the buffer's `content_edits` at the Insert.
    Calculated(u32),
    /// A written or cleared Blob, or the one of a failed call.
    Other,
}

impl LiveView {
    /// The buffer lost its last bytes in place (`stream_copy_cut`): an InStream beyond the new end reads freed memory in BC.
    pub(crate) fn shortened(&mut self) {
        self.cuts = self.cuts.wrapping_add(1);
    }

    /// The record got the buffer as an unloaded copy when it left its row's Blob.
    pub(crate) fn left_unread(&mut self) {
        self.left_unread = true;
    }

    /// Sets a flag of every buffer left. One that has it already has passed it on to those before.
    fn note_since(&self, flag: impl Fn(&Since) -> &AtomicBool) {
        for (_, since) in self.came_from.iter().rev() {
            if flag(since).swap(true, Ordering::Relaxed) {
                return;
            }
        }
    }

    /// The content of the buffer changed, or its record leaves it too.
    pub(crate) fn changed(&self) {
        self.note_since(|since| &since.changed);
    }

    /// Whether a write goes over what a `CalcFields` loaded into that copy after the stream was opened. Not after an Insert: in BC
    /// the write goes to the row then and not to the record (measured), which is not served.
    pub(crate) fn loaded_after_left(&self) -> bool {
        self.left_unread && !self.left_stored
    }

    /// See [`left_unread`].
    pub(crate) fn is_left_unread(&self) -> bool {
        self.left_unread
    }

    /// Whether another buffer took the place of this one for some stream.
    pub(crate) fn has_replacement(&self) -> bool {
        !self.successors.is_empty() || self.detached.is_some()
    }

    /// Whether `other` links to the same buffers and counts the same reloads (`BlobBuf::differing_fields`).
    pub(crate) fn same_as(&self, other: &LiveView) -> bool {
        (self.reloads, self.cuts) == (other.reloads, other.cuts)
            && self.successors.len() == other.successors.len()
            && self
                .successors
                .iter()
                .zip(&other.successors)
                .all(|(a, b)| Arc::ptr_eq(a, b))
            && match (&self.detached, &other.detached) {
                (None, None) => true,
                (Some(a), Some(b)) => Arc::ptr_eq(a, b),
                _ => false,
            }
            && match (&self.left_for, &other.left_for) {
                (None, None) => true,
                (Some(a), Some(b)) => a.0.ptr_eq(&b.0) && a.1 == b.1,
                _ => false,
            }
            && (self.left_unread, self.after_failed_call) == (other.left_unread, other.after_failed_call)
            && (self.came_back.is_some(), self.kept.is_some()) == (other.came_back.is_some(), other.kept.is_some())
    }
}

/// The record field a stream was made on, and what the stream did about replaced buffers.
#[derive(Debug, Clone, Default)]
pub struct View {
    /// The record and field `Blob.CreateInStream` or `Blob.CreateOutStream` ran on; `None` for a stream made otherwise.
    holder: Option<(Weak<RefCell<RecordState>>, usize)>,
    /// The stream moved to another buffer: every use of it runs through the assumption.
    moved: bool,
    /// The stream predates a replace of the content it reads (it moved, or a `CalcFields` loaded other bytes in place).
    pub replaced: bool,
    /// [`LiveView::reloads`] of the buffer the stream read when it last looked.
    seen_reloads: u32,
    /// [`LiveView::cuts`] of that buffer then, for an InStream.
    seen_cuts: u32,
    /// [`BlobBuf::saved_mark`](crate::stream::BlobBuf) of the buffer when the stream was made: the report save whose content
    /// the stream was made on.
    made_on: Option<Arc<str>>,
    /// A report event handed the stream to its subscriber ([`LibraryValue::report_event_stream`](crate::value::LibraryValue)).
    pub(crate) report_event: bool,
}

impl View {
    /// The view of a stream just made on `buf`.
    pub(crate) fn of(buf: &BlobRef) -> View {
        let buf = buf.borrow();
        View {
            seen_reloads: buf.live_view.reloads,
            seen_cuts: buf.live_view.cuts,
            made_on: buf.saved_mark().cloned(),
            ..View::default()
        }
    }

    /// The view of the stream a report event hands to its subscriber.
    pub(crate) fn of_report_event() -> View {
        View {
            report_event: true,
            ..View::default()
        }
    }

    /// Whether the stream moved to another buffer (assumption `instream-live-view`).
    pub fn moved(&self) -> bool {
        self.moved
    }

    /// Whether the stream was made on the content the save that left `mark` wrote. No for a stream made before that save,
    /// which BC may give nothing to read (corpus PR 2077, InStreamBeforeBlobWrite.al:812).
    pub(crate) fn made_on(&self, mark: &Arc<str>) -> bool {
        self.made_on.as_ref().is_some_and(|on| Arc::ptr_eq(on, mark))
    }

    /// Whether `buf`, which the stream reads, is still the content of what it was made on: it was made on no record field, or
    /// that field lives and holds `buf`. No for a field that another buffer took without the stream following (`follow`), and
    /// for a record that is gone.
    pub(crate) fn still_holds(&self, buf: &BlobRef) -> bool {
        self.holder.is_none() || self.held().is_some_and(|held| Arc::ptr_eq(&held, buf))
    }

    /// The stream was made on field `field` of `record`.
    pub fn set_holder(&mut self, record: &Rc<RefCell<RecordState>>, field: usize) {
        self.holder = Some((Rc::downgrade(record), field));
    }

    /// The buffer the holder's field holds now, when the holder lives and is not borrowed.
    fn held(&self) -> Option<BlobRef> {
        let (record, field) = self.holder.as_ref()?;
        let record = record.upgrade()?;
        let record = record.try_borrow().ok()?;
        match record.fields.get(*field) {
            Some(Value::Blob(b)) => Some(b.clone()),
            _ => None,
        }
    }

    /// The live record whose field the stream was made on, when that field holds `buf` now.
    pub(crate) fn holder_of(&self, buf: &BlobRef) -> Option<Rc<RefCell<RecordState>>> {
        let held = self.held()?;
        if !Arc::ptr_eq(&held, buf) {
            return None;
        }
        self.holder.as_ref()?.0.upgrade()
    }

    /// The buffer that replaced `buf` for this stream, if one did: the buffer its field holds now when `buf` leads there
    /// through assignments, else the buffer a `Clear` of the Temp Blob left.
    fn replacement(&self, buf: &BlobRef) -> Option<Replacement> {
        if !buf.borrow().live_view.has_replacement() {
            return None;
        }
        if let Some(held) = self.held()
            && !Arc::ptr_eq(&held, buf)
            && reaches(buf, &held)
        {
            return Some(Replacement::Assigned(held));
        }
        buf.borrow().live_view.detached.clone().map(Replacement::Detached)
    }

    /// Notes a cut of `buf` by a whole copy, for an InStream that reads it.
    fn note_cut(&mut self, buf: &BlobRef) {
        let cuts = buf.borrow().live_view.cuts;
        if cuts != self.seen_cuts {
            self.seen_cuts = cuts;
            self.replaced = true;
        }
    }

    /// Whether [`follow_out`] of an OutStream on `buf` changes nothing: no buffer took the place of this one, the stream
    /// never moved, it saw every reload, and no record left the buffer.
    pub(crate) fn rests_on(&self, buf: &BlobBuf) -> bool {
        let live = &buf.live_view;
        !self.moved && self.seen_reloads == live.reloads && !live.has_replacement() && live.left_for.is_none()
    }

    /// Moves the stream's view of `buf` to the buffer that replaced it; notes a reload of the content in place.
    fn settle(&mut self, buf: &BlobRef) -> Option<BlobRef> {
        let reloads = buf.borrow().live_view.reloads;
        if reloads != self.seen_reloads {
            self.seen_reloads = reloads;
            self.replaced = true;
        }
        let next = self.replacement(buf);
        // A stream the Temp Blob's `Clear` detached reads and writes an empty buffer at any position: every cell measures it
        // (Cells.al:1909-2235), so it never stands in freed memory.
        match &next {
            Some(Replacement::Assigned(_)) => {
                self.moved = true;
                self.replaced = true;
            }
            Some(Replacement::Detached(_)) => self.moved = true,
            None => {}
        }
        if self.moved {
            assume(Assumption::InstreamLiveView);
        }
        next.map(|r| match r {
            Replacement::Assigned(b) | Replacement::Detached(b) => b,
        })
    }
}

/// The buffer that took the place of one a stream was made on.
enum Replacement {
    /// The buffer the stream's own field holds after assignments.
    Assigned(BlobRef),
    /// The empty buffer of a `Clear` of the Temp Blob.
    Detached(BlobRef),
}

/// Whether the buffers `from` lists as successors lead to `to`.
fn reaches(from: &BlobRef, to: &BlobRef) -> bool {
    let mut open = vec![from.clone()];
    while let Some(b) = open.pop() {
        for next in b.borrow().live_view.successors.iter() {
            if Arc::ptr_eq(next, to) {
                return true;
            }
            open.push(next.clone());
        }
    }
    false
}

/// `Target.Field := Source` (al-vm `blob_transfer`) gave the field the buffer `new` in the place of `old`: the streams of that
/// field on `old` read `new` (corpus PR 2077, InStreamBeforeBlobWrite.al:511 Rec.Data := Other.Data, :154 FromFieldRef).
pub fn assigned_over(old: &BlobRef, new: &BlobRef) {
    if !Arc::ptr_eq(old, new) {
        let mut old = old.borrow_mut();
        old.live_view.successors.push(new.clone());
        old.live_view.note_since(|since| &since.assigned_over);
        if let Some(stand) = &old.live_view.dotnet {
            new.borrow_mut().live_view.dotnet.get_or_insert_with(|| stand.clone());
        }
    }
}

/// `Clear` of the Temp Blob that holds `old` (InStreamBeforeBlobWrite.al:330): the streams on it read nothing from now on.
pub fn detached(old: &BlobRef) {
    let empty = new_blob();
    let mut old = old.borrow_mut();
    empty.borrow_mut().live_view.dotnet = old.live_view.dotnet.clone();
    old.live_view.detached = Some(empty);
}

/// Whether the record got `b` as an unloaded copy when it left its row's Blob, and neither loaded nor wrote it since.
pub fn left_unread(b: &BlobRef) -> bool {
    let b = b.borrow();
    b.live_view.left_unread && !b.loaded && !b.written
}

/// The record got `b` at a failed Insert: after one a stream writes into a copy of its own without the assumption too
/// (`BlobBuf::temp_inserted`), so [`left_behind`] does not ask.
pub(crate) fn left_at_failed_insert(b: &BlobRef) {
    if let Some((old, _)) = b.borrow_mut().live_view.came_from.last_mut() {
        if let Some(old) = old.upgrade() {
            old.borrow_mut().live_view.left_at_insert = true;
        }
        *old = std::sync::Weak::new();
    }
}

/// The buffers the record of `b` left by `blob-new-after-failed-call`, where something still holds them, the last one first.
pub fn left_behind(b: &BlobRef) -> impl Iterator<Item = Arc<BlobCell>> + use<> {
    let b = b.clone();
    let count = b.borrow().live_view.came_from.len();
    (0..count).rev().filter_map(move |i| {
        let old = b.borrow().live_view.came_from.get(i)?.0.upgrade()?;
        let by_rule = matches!(
            old.borrow().live_view.left_for,
            Some((_, Assumption::BlobNewAfterFailedCall))
        );
        by_rule.then_some(old)
    })
}

/// Whether `b` is the copy a record got when it left its row's Blob, whatever it did with it but an Insert.
pub fn left_copy(b: &BlobRef) -> bool {
    left_unread(b) || b.borrow().live_view.loaded_after_left()
}

/// Whether the record inserted `b` after it left another buffer, for a write of the OutStream `made`. In BC the row then holds a Blob
/// of its own in most of the measured forms (corpus PR 3304, Blob_LeftRow_Insert_*), which the runtime does not serve: a write that
/// main refuses stays refused. Main serves one through a stream opened between a `CalcFields` and the Insert, and, where the record
/// left at a failed Insert (`held` is false: no row holds the Blob it left), all but the others after a `CalcFields`.
pub fn stored_apart(b: &BlobRef, made: Option<u32>, held: bool) -> bool {
    match b.borrow().live_view.stored_apart {
        Some(StoredApart::Calculated(edits)) => made.is_none_or(|made| made > edits),
        Some(StoredApart::Other) => held,
        None => false,
    }
}

/// Whether `b` is such a copy that the record did not write: a Modify leaves the row's Blob where it is.
pub fn unwritten_copy(b: &BlobBuf) -> bool {
    b.live_view.left_unread && !b.written
}

/// An assignment put another buffer in the place of `b` in its field, which the streams on a buffer the record left before would
/// have followed. Only the mark: [`assigned_over`] is for the streams on `b`.
pub fn taken_over(b: &BlobRef) {
    b.borrow().live_view.note_since(|since| &since.assigned_over);
}

/// Whether the next write of the OutStream `made` into `b`, which its record got when it left another buffer, goes where that stream
/// stands: in BC every OutStream has a position of its own (measured; corpus PR 3304, Blob_LeftRow_Streams_*), the buffer has one
/// for all of them.
pub fn position_known(b: &BlobRef, made: Option<u32>) -> bool {
    let (Some(made), mut b) = (made, b.borrow_mut()) else {
        return true;
    };
    let (writers, put_back) = &mut b.live_view.writers;
    let known = match writers.last() {
        Some(last) if *last == made => !*put_back,
        Some(_) => *put_back && !writers.contains(&made),
        None => true,
    };
    writers.push(made);
    writers.dedup();
    *put_back = false;
    known
}

/// `CreateOutStream` put the buffer's write position back to its start.
pub(crate) fn position_put_back(b: &mut BlobBuf) {
    b.live_view.writers.1 = true;
}

/// The Blob in `b` is cleared in place: what its record left stays known.
pub(crate) fn cleared(b: &mut BlobBuf, fresh: &mut BlobBuf) {
    b.live_view.changed();
    // After a failed Insert an InStream made on the buffer would keep what it held without the rule.
    let at_insert = b
        .live_view
        .came_from
        .last()
        .is_some_and(|(old, _)| old.ptr_eq(&std::sync::Weak::new()));
    let reader = match b.written {
        true => b.live_view.read_before_write,
        false => b.line_breaks.in_creates > 0,
    };
    if at_insert && b.live_view.left_unread && reader {
        assume(Assumption::BlobNewAfterFailedCall);
    }
    fresh.live_view.stored_apart = b.live_view.stored_apart;
    fresh.live_view.left_by_rule = b.live_view.left_by_rule;
    fresh.live_view.came_from = std::mem::take(&mut b.live_view.came_from);
    fresh.live_view.writers = (b.live_view.writers.0.clone(), true);
}

/// `b` is the new Blob its record got at a failed call, with the value from before the call where that is `back` in the place of
/// what the call wrote.
/// `of_row`: the row of a temporary record held the Blob before.
pub fn after_failed_call(b: &BlobRef, back: bool, of_row: bool) {
    let mut b = b.borrow_mut();
    b.live_view.after_failed_call = Some(of_row);
    b.live_view.came_back = back.then(|| b.bytes.clone());
}

/// `copy` of `b` went to another holder: a look at it shows what a look at `b` does.
pub(crate) fn copied(b: &BlobRef, copy: &BlobRef) {
    let (b, mut copy) = (b.borrow(), copy.borrow_mut());
    copy.live_view.came_back = b.live_view.came_back.clone();
    copy.live_view.after_failed_call = b.live_view.after_failed_call;
    copy.live_view.left_unread = b.live_view.left_unread;
}

/// Whether the record got `b` at a failed call, and the row of the temporary record held the Blob before.
pub fn left_row_at_failed_call(b: &BlobRef) -> bool {
    b.borrow().live_view.after_failed_call == Some(true)
}

/// `CalcFields` of a temporary record that holds `b` reads `row`: the record and the row would share one buffer but for the
/// failed call.
pub fn read_from_row(b: &BlobBuf, row: &BlobBuf) {
    if b.live_view.after_failed_call.is_some() && b.bytes != row.bytes {
        assume(Assumption::BlobNewAfterFailedCall);
    }
}

/// The record that holds `b` stores it.
pub fn saved(b: &mut BlobBuf, insert: bool) {
    let unread = b.live_view.left_unread && !b.loaded && !b.written;
    b.live_view.left_stored = b.live_view.left_unread;
    if insert && !unread && b.live_view.left_by_rule {
        b.live_view.stored_apart = Some(match b.live_view.calculated {
            true => StoredApart::Calculated(b.content_edits),
            false => StoredApart::Other,
        });
    }
    // A first write shorter than the content it took the place of: without the rule the rest of that would be stored.
    let shorter = b.live_view.left_unread && b.replaced_longer.is_some();
    if came_back(b) || insert && (unread || shorter) {
        assume(Assumption::BlobNewAfterFailedCall);
    }
}

/// The value that came back after a failed call is still there.
fn came_back(b: &BlobBuf) -> bool {
    b.live_view.came_back.as_ref().is_some_and(|back| *back == b.bytes)
}

/// The temporary record keeps `b` where another value went into its key or an Insert failed, and the streams opened before stay
/// with it. Marked where they show what was written since: to an InStream made before (`readers`), or to every look.
pub fn kept_by_record(b: &BlobRef, readers: bool) {
    let mut b = b.borrow_mut();
    b.live_view.kept = Some(Kept {
        content: b.bytes.clone(),
        readers: readers.then_some(b.content_edits),
    });
}

/// The record whose field held `old` goes on with `new`; the streams on `old` stay there by the rule of `assumption`
/// (`blob_replaced`). Marked where that shows: [`look_at_left`] and [`write_to_left`].
pub fn left_for(old: &BlobRef, new: &BlobRef, assumption: Assumption) {
    let since = Arc::new(Since::default());
    let view = &mut old.borrow_mut().live_view;
    // A fill loop leaves one buffer per row: `new` takes the list over, `old` keeps the last entry for the streams on it.
    let mut came_from = std::mem::take(&mut view.came_from);
    view.came_from.extend(came_from.last().cloned());
    if came_from.len().is_power_of_two() {
        // Nobody asks about a buffer that is gone.
        came_from.retain(|(left, since)| left.strong_count() > 0 || Arc::strong_count(since) > 1);
    }
    came_from.push((Arc::downgrade(old), since.clone()));
    {
        let new = &mut new.borrow_mut().live_view;
        new.came_from = came_from;
        new.left_by_rule = view.left_by_rule || assumption == Assumption::BlobNewAfterFailedCall;
    }
    view.changed();
    view.left_for = Some((Arc::downgrade(new), assumption));
    view.left_since = Some(since);
}

/// A look at `b` through something other than the record that left it: the answer differs from a shared buffer's when the content
/// of the buffer the record ended at does, when another buffer took the place of that one, or when it is gone and not known.
/// Not for a record whose Insert failed: a stream opened then writes into a copy without the rule too ([`left_at_failed_insert`]).
/// A copy a record got by `blob-new-after-failed-call` that is gone and never changed made no difference: a shared buffer would
/// have been replaced in the field as well.
pub fn look_at_left(b: &BlobBuf) {
    if let Some((next, assumption)) = &b.live_view.left_for
        && !(b.live_view.left_at_insert && !loaded_since(&b.live_view))
        && !ends_at_content(next, &b.bytes)
        && !(*assumption == Assumption::BlobNewAfterFailedCall && gone_unchanged(next, &b.live_view))
    {
        assume(*assumption);
    }
    let kept = b.live_view.kept.as_ref();
    if came_back(b) || kept.is_some_and(|k| k.readers.is_none() && k.content != b.bytes) {
        assume(Assumption::BlobNewAfterFailedCall);
    }
}

/// [`look_at_left`] of a reader of the content: an unloaded copy a record got when it left its row's Blob has no text, where the
/// Blob it left has.
pub fn look_at_content(b: &BlobBuf) {
    look_at_left(b);
    look_at_unread(b);
}

/// The part of [`look_at_content`] for the text alone.
pub(crate) fn look_at_unread(b: &BlobBuf) {
    if b.live_view.left_unread && !b.loaded && !b.written {
        assume(Assumption::BlobNewAfterFailedCall);
    }
}

fn loaded_since(view: &LiveView) -> bool {
    view.left_since
        .as_ref()
        .is_some_and(|s| s.loaded.load(Ordering::Relaxed))
}

fn gone_unchanged(next: &std::sync::Weak<BlobCell>, view: &LiveView) -> bool {
    next.strong_count() == 0
        && view
            .left_since
            .as_ref()
            .is_some_and(|s| !s.changed.load(Ordering::Relaxed))
}

/// Whether the record that went on with `next`, and maybe left that one too, has `bytes` now.
fn ends_at_content(next: &std::sync::Weak<BlobCell>, bytes: &[u8]) -> bool {
    let mut next = next.clone();
    while let Some(b) = next.upgrade() {
        let b = b.borrow();
        match &b.live_view.left_for {
            Some((further, _)) => next = further.clone(),
            None => return !b.live_view.has_replacement() && b.bytes == bytes,
        }
    }
    false
}

/// A write to `b`: the record that left it does not see it. Nor would it without the rule once its field holds neither buffer, but
/// for a value assigned to the field, which the streams on `b` would have followed.
pub fn write_to_left(b: &BlobRef) {
    let b = b.borrow();
    let Some((next, assumption)) = &b.live_view.left_for else {
        return;
    };
    let since = b.live_view.left_since.as_ref();
    let assigned_over = since.is_some_and(|s| s.assigned_over.load(Ordering::Relaxed));
    if *assumption == Assumption::BlobNewAfterFailedCall && gone_unchanged(next, &b.live_view) && !assigned_over {
        return;
    }
    assume(*assumption);
}

/// `CalcFields` loaded `bytes` into `buf` in place (InStreamBeforeBlobWrite.al:670): a stream past their end reads freed
/// memory in BC (`refuse_read_past_end`).
pub fn load_bytes(buf: &mut BlobBuf, bytes: Vec<u8>) {
    buf.live_view.calculated = buf.live_view.left_by_rule;
    if buf.bytes != bytes {
        buf.live_view.reloads = buf.live_view.reloads.wrapping_add(1);
        // After CreateOutStream or a Clear the record would hold a buffer of its own without the rule too.
        let apart = buf.live_view.writers.1 || !buf.live_view.writers.0.is_empty();
        if !apart {
            buf.live_view.note_since(|since| &since.loaded);
        }
        buf.content_written();
    }
    buf.bytes = bytes;
}

/// Before a use of `s`: moves it to the buffer that replaced the one it reads, keeping its position (assumption
/// `instream-live-view`).
pub fn follow(s: &mut InState) {
    settle(s);
    crate::stream_borrowed::used_by_al(s);
}

/// [`follow`] without a use of the stream.
pub(crate) fn settle(s: &mut InState) {
    let Some(buf) = s.live_blob().cloned() else {
        return;
    };
    s.view.note_cut(&buf);
    if let Some(next) = s.view.settle(&buf) {
        look_at_content(&next.borrow());
        s.source = Source::Live(next);
        s.on_blob_field = false;
    } else {
        let on = buf.clone();
        let buf = buf.borrow();
        look_at_content(&buf);
        let since = buf.live_view.left_since.as_ref();
        // Not a stream made on the row since, whose own field holds the buffer.
        if since.is_some_and(|s| s.assigned_over.load(Ordering::Relaxed)) && !s.view.still_holds(&on) {
            assume(Assumption::BlobNewAfterFailedCall);
        }
        if let Some(Kept {
            content,
            readers: Some(edits),
        }) = &buf.live_view.kept
            && s.created_edits <= *edits
            && *content != buf.bytes
        {
            assume(Assumption::BlobNewAfterFailedCall);
        }
    }
}

/// [`follow`] for a consumer that reads the rest of the stream (`XmlDocument.ReadFrom`, `Media.ImportStream`, an XMLport import,
/// `CopyStream` into a .NET stream): a read like `ReadText`, so it refuses where `ReadText` does ([`refuse_read_past_end`]).
pub fn follow_for_read(s: &mut InState) -> Result<(), Signal> {
    s.pos.note_use();
    follow(s);
    refuse_read_past_end(s, false)
}

/// All bytes of the stream, for a reader that looks at the content before it reads: no use of the stream.
pub fn look_at_whole(s: &mut InState) -> Vec<u8> {
    settle(s);
    s.with_data(<[u8]>::to_vec)
}

/// Before a write through an `OutStream` on `b`: moves it to the buffer that replaced `b`, at the position it stood at. The write
/// goes over the new content from there, and where the position lies beyond the new content the bytes between are those of
/// the old buffer (InStreamBeforeBlobWriteCells.al:495 `XYllo`, :534 `hellofXY`). A position beyond the old content is not
/// measured and refuses.
pub(crate) fn follow_out(b: &mut BlobRef, view: &mut View) -> Result<(), Signal> {
    let Some(next) = view.settle(b) else {
        write_to_left(b);
        return Ok(());
    };
    write_to_left(&next);
    {
        let old = b.borrow();
        let mut new = next.borrow_mut();
        let at = old.write_pos;
        if at > new.bytes.len() {
            let have = new.bytes.len();
            let Some(stale) = old.bytes.get(have..at) else {
                return unsupported(
                    "a write through an OutStream made before its Blob was replaced, from a position beyond the old content (not measured)",
                );
            };
            new.bytes.extend_from_slice(stale);
        }
        crate::stream_copy_cut::moved_in(&mut new, &old);
        new.write_pos = at;
        new.dotnet_ahead = old.dotnet_ahead;
        new.xml_position = old.xml_position;
        new.live_view.copied_end = old.live_view.copied_end;
    }
    *b = next;
    Ok(())
}

/// Whether a write through the OutStream on `b` with view `view` reaches no buffer a field holds: a `Clear` of the Temp Blob
/// detached it (InStreamBeforeBlobWriteCells.al:604: the write is accepted and the Blob stays as the new OutStream left it).
pub fn writes_nowhere(b: &BlobRef, view: &View) -> bool {
    (view.moved && !view.replaced) || matches!(view.replacement(b), Some(Replacement::Detached(_)))
}

/// A read through `s` (any use but the ones `served` marks: EOS, Length, Position, `ResetPosition` and `Position :=`)
/// refuses when `s` stands past the end of a Blob whose content was replaced under it: BC returns bytes of freed memory
/// there, no value is measured. The refusal sits at the read, where those bytes would enter an AL variable, a copy or an output.
pub(crate) fn refuse_read_past_end(s: &InState, served: bool) -> Result<(), Signal> {
    if s.view.replaced && !served && s.pos.get() > s.len() {
        return unsupported(
            "use of an InStream that stands past the end of a Blob whose content was replaced under it (BC returns bytes of freed memory; only EOS, Length, Position, ResetPosition and Position := are measured)",
        );
    }
    Ok(())
}

#[cfg(test)]
#[path = "stream_live_view_tests.rs"]
mod tests;
