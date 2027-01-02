//! The name of a permission set in AllObj and AllObjWithCaption, and what rests on assumption `permission-set-object-name`.
//!
//! "Object Name", from BC 29 on "Name", and "Object Caption" hold the name in upper case; the declared Caption is not read
//! (corpus-pr99999:"Test AllObj Virtual Table"/AllObj_PermissionSet_NameIsUpperCase). Only ASCII names are served so: another
//! name stays as declared, with its caption.
//!
//! A read of such a value from a returned row marks the assumption when it differs from the declared one ([`value_mark`]). A
//! filter or an order on it marks only when the declared value answers it differently ([`marked`]).

use super::mat::Entry;
use super::objects::{ALL_OBJ, ALL_OBJ_WITH_CAPTION, Catalog, caption_value, object_type};
use crate::Engine;
use crate::platform::{cell, column};
use al_builtins::assumptions::Assumption;
use al_builtins::record_fields::ValueMark;
use al_builtins::value::Value;
use al_data::TableDef;
use al_ir::{ObjKind, ObjectHead};

const OBJECT_NAME: u32 = 4;
const NAME: u32 = 5;
const OBJECT_CAPTION: u32 = 20;

/// The name of permission set `o` as the rows hold it; `None` for any other object and for a name that is not ASCII.
pub(super) fn upper_name(o: &ObjectHead) -> Option<Value> {
    (o.kind == ObjKind::PermissionSet && o.name.is_ascii()).then(|| Value::Text(o.name.to_ascii_uppercase().into()))
}

/// The columns of object `o`'s row in platform table `table` that rest on the assumption, each with the value of the
/// declaration where it has one ("Name" has none: a read of it was refused).
fn changed(t: &TableDef, table: u32, o: &ObjectHead) -> Vec<(usize, Option<Value>)> {
    let Some(upper) = upper_name(o) else {
        return Vec::new();
    };
    let declared = |id: u32| match id {
        OBJECT_NAME => Some(Value::Text(o.name.clone().into())),
        OBJECT_CAPTION => Some(caption_value(o, 249)),
        _ => None,
    };
    let ids: &[u32] = match table {
        ALL_OBJ => &[OBJECT_NAME, NAME],
        ALL_OBJ_WITH_CAPTION => &[OBJECT_NAME, NAME, OBJECT_CAPTION],
        _ => &[],
    };
    ids.iter()
        .filter_map(|&id| Some((column(t, id)?, declared(id))))
        .filter(|(_, v)| !matches!((v, &upper), (Some(Value::Text(d)), Value::Text(u)) if d == u))
        .collect()
}

/// `e`, the row of object `o` in platform table `table`, with the marks of the module header.
pub(super) fn marked(t: &TableDef, table: u32, o: &ObjectHead, e: Entry) -> Entry {
    let changed = changed(t, table, o);
    if changed.is_empty() {
        return e;
    }
    let a = Assumption::PermissionSetObjectName;
    let cols = changed.iter().map(|(c, _)| *c).collect();
    let declared = changed.into_iter().filter_map(|(c, v)| Some((c, v?))).collect();
    e.and_in(a, cols).with_other(a, declared)
}

/// The mark of the name and caption of `row`, a row of the database table `table`, when it is a permission set's. Told by the
/// row's key (Object Type, Object ID).
pub(super) fn value_mark(engine: &Engine, table: u32, t: &TableDef, row: &[Value]) -> Option<ValueMark> {
    let (Some(Value::Option(ty, _)), Some(Value::Integer(id))) = (cell(t, row, 1), cell(t, row, 3)) else {
        return None;
    };
    if object_type(ObjKind::PermissionSet) != Some(*ty) {
        return None;
    }
    let id = u32::try_from(*id).ok()?;
    let c = Catalog::new(engine);
    let set = c
        .objects
        .iter()
        .find(|o| o.kind == ObjKind::PermissionSet && o.id == Some(id))?;
    let cols = changed(t, table, set).into_iter().map(|(at, _)| at);
    ValueMark::on(cols, Assumption::PermissionSetObjectName)
}
