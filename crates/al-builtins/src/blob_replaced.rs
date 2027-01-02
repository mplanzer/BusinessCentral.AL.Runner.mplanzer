//! How the buffer of a Blob field came into its record field since the last save or fetch (`BlobBuf::replaced`): what tells a
//! value nobody saved from a stored one, and whether a temporary record still shares the buffer with its row. Read by al-vm
//! `records/blob_in_hand.rs` (`CalcFields`, assumption `blob-calcfields-by-stored-row`).

use crate::assumptions::Assumption;
use crate::stream::{BlobCell, BlobRef, copy_blob_temp_row, copy_for_assignment};

/// Whether a buffer took the place of another one in its record field since the last save or fetch (`BlobBuf::replaced`).
#[derive(Debug, Default, Clone)]
pub enum Replaced {
    #[default]
    No,
    /// The temporary record's own Insert stored the buffer empty, and the record still holds it as its row's, whether or not the
    /// row was deleted since. A Modify, a CalcFields, another value in a primary key field or a failed call ends it.
    Shared,
    /// The record holds it apart from the row under its key: `CalcFields` loaded it, or a temporary record went apart from its row
    /// ([`part`]). A value assigned after it does not reach the row.
    Own,
    /// The record's own Insert or Modify stored its content. In BC a record that takes it over keeps the value at `CalcFields`, but
    /// its Modify does not store it (corpus PR 2866, `InsertedTemporaryRecord_*`): not served, also not after a move.
    Saved,
    /// A move put it there.
    Yes,
    /// `Target.Field := Source` of a temporary record put it there, in place of the buffer `row` (the first one of a chain),
    /// which the row holds. `kept`: the record and the row went apart since, and this buffer, the record's one until then, stands
    /// for the row's Blob. A stream opened on it before still writes there, one opened after writes into the record's buffer only
    /// (tests CalcFields_WriteAfterSplit_* and CalcFields_StreamAcrossSplit_* of codeunit "REC CalcFields Writer Tests", corpus
    /// PR 2900, open).
    Assigned {
        row: std::sync::Weak<BlobCell>,
        kept: Option<BlobRef>,
    },
    /// The row of a temporary record holds a value assigned before this one, which the runtime did not store, or two rows hold
    /// the buffer.
    Unserved,
}

/// The record whose field holds `b` goes apart from its temporary row, which holds the buffer the value in `b` was assigned over.
/// The value stays in `b`, for the row and the streams opened before, and the field gets the copy returned here.
pub fn part(b: &BlobRef) -> Option<BlobRef> {
    let Replaced::Assigned { row, kept: None } = b.borrow().replaced.clone() else {
        return None;
    };
    let mut copy = b.borrow().clone();
    copy.shared_pos = None;
    copy.replaced = Replaced::Assigned {
        row,
        kept: Some(b.clone()),
    };
    // Without the saved state (`BlobRef::saved`): a value assigned since the last save has none.
    let own = BlobRef::of(BlobCell::new(copy));
    crate::stream_live_view::left_for(b, &own, Assumption::BlobCalcFieldsByStoredRow);
    Some(own)
}

/// What the field gets when another value goes into a primary key field of a temporary record, or its Insert fails, while `b` is
/// still its row's Blob ([`Replaced::Shared`], and a value assigned since): an unloaded copy, which has the content's `Length`
/// and no text until `CalcFields`, and which an Insert does not store. `b` stays with the row and the streams opened before.
/// `None` for any other buffer, and for an empty one, which keeps the path of `temp_blob_share.rs` (assumption
/// `blob-new-after-failed-call`).
pub fn leave_row(b: &BlobRef, by_key: bool) -> Option<BlobRef> {
    let replaced = match &b.borrow().replaced {
        Replaced::Shared => Replaced::Own,
        Replaced::Assigned { row, kept: None } => Replaced::Assigned {
            row: row.clone(),
            kept: Some(b.clone()),
        },
        _ => return None,
    };
    if b.borrow().bytes.is_empty() {
        return None;
    }
    let own = copy_blob_temp_row(b);
    {
        let mut own = own.borrow_mut();
        own.temp_read = true;
        own.replaced = replaced;
        own.live_view.left_unread();
    }
    crate::stream_live_view::left_for(b, &own, Assumption::BlobNewAfterFailedCall);
    if !by_key {
        crate::stream_live_view::left_at_failed_insert(&own);
    }
    Some(own)
}

/// The value of `b` and what its record did with it, as they are before a call that may fail.
pub fn before_call(b: &BlobRef) -> BlobRef {
    let mut copy = copy_for_assignment(b);
    copy.set_saved(b.saved());
    {
        let (old, mut new) = (b.borrow(), copy.borrow_mut());
        new.assigned_unsaved = old.assigned_unsaved;
        new.never_loaded_insert = old.never_loaded_insert;
        (new.temp_read, new.own_temp_read) = (old.temp_read, old.own_temp_read);
    }
    copy
}

/// What the field of any record gets when a guarded `Codeunit.Run` with the record or its Rename fails: a new Blob with the value.
/// `b` stays with the streams opened before, and with the row of a temporary record (assumption `blob-new-after-failed-call`).
/// `before` is [`before_call`], where the call may have written to it.
pub fn new_after_failed_call(b: &BlobRef, before: Option<BlobRef>) -> BlobRef {
    let back = before.is_some();
    let of_row = matches!(
        b.borrow().replaced,
        Replaced::Shared | Replaced::Assigned { kept: None, .. }
    );
    let own = before.unwrap_or_else(|| before_call(b));
    {
        let mut new = own.borrow_mut();
        new.replaced = replaced_of_copy(b);
        new.replaced.own();
        new.first_write_truncates = false;
    }
    unopened(&own);
    crate::stream_live_view::after_failed_call(&own, back, of_row);
    crate::stream_live_view::left_for(b, &own, Assumption::BlobNewAfterFailedCall);
    own
}

/// `copy` is a new Blob with the unloaded content of one a stream was opened on: what a write through that stream does to the
/// content stays there, nothing was written into this Blob.
fn unopened(copy: &BlobRef) {
    let mut new = copy.borrow_mut();
    if new.render_pending.as_deref() == Some(crate::stream::UNLOADED_WRITE) {
        (new.render_pending, new.loaded) = (None, false);
        new.live_view.left_unread();
    }
}

/// `copy` of `b` goes to another holder. Where a record got `b` unloaded when it left its row's Blob, `copy` is unloaded as well
/// (measured through `RecordRef.GetTable` and `SetTable`).
pub fn copied_unread(b: &BlobRef, copy: &BlobRef) {
    crate::stream_live_view::copied(b, copy);
    if crate::stream_live_view::left_unread(b) {
        copy.borrow_mut().first_write_truncates = false;
    }
}

/// `b`, the unloaded copy a record got when it left its row's Blob, went into a field as the empty Blob `to`: without the rule its
/// content would have gone there, which shows until a write reaches the content's end (`BlobBuf::replaced_longer`).
pub fn moved_unread(b: &BlobRef, to: &BlobRef) {
    if !std::sync::Arc::ptr_eq(b, to) && to.borrow().bytes.is_empty() && crate::stream_live_view::left_unread(b) {
        let len = b.borrow().bytes.len();
        let mut to = to.borrow_mut();
        to.replaced_longer = Some(len);
        to.live_view.left_unread();
    }
}

/// The state of a copy of `b` in the field of another record, or of the same one: the row holds `b`, not the copy.
pub fn replaced_of_copy(b: &BlobRef) -> Replaced {
    match &b.borrow().replaced {
        Replaced::Shared => Replaced::No,
        Replaced::Assigned { row, kept: None } => Replaced::Assigned {
            row: row.clone(),
            kept: Some(b.clone()),
        },
        state => state.clone(),
    }
}

/// The state after a `Clear` of the field in place: a temporary record still holds its row's Blob.
pub fn still_of_row(replaced: &Replaced) -> Replaced {
    match replaced {
        Replaced::Shared | Replaced::Assigned { kept: None, .. } => replaced.clone(),
        _ => Replaced::No,
    }
}

impl Replaced {
    /// The record goes apart from its row and nothing was assigned since the row took the buffer.
    pub fn own(&mut self) {
        if matches!(self, Replaced::No | Replaced::Shared) {
            *self = Replaced::Own;
        }
    }

    /// A save stored the buffer. A temporary record and its row still share an empty one, content is copied to the row.
    pub fn saved(&mut self, empty: bool) {
        *self = match self {
            Replaced::No if empty => Replaced::No,
            Replaced::Shared if empty => Replaced::Shared,
            Replaced::Assigned { .. } | Replaced::Unserved if empty => Replaced::Unserved,
            _ if empty => Replaced::Own,
            _ => Replaced::Saved,
        };
    }
}
