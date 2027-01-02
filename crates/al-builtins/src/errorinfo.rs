//! `ErrorInfo`: a property bag describing an error (corpus:"Test ErrorInfo Type",
//! corpus:"Test ErrorInfo ErrorType"). Raising one (`Error(ErrorInfo)`), collecting errors and the
//! callback of an action are not here: they need the error pipeline.
//!
//! ErrorInfo: the property bag, Error(ErrorInfo), collected errors. Entry points: `raise`, `copy_of`,
//! `native_for`.

use crate::describe::Describe;
use crate::native::{Ctx, NativeFn, Signal, unsupported};
use crate::signature::Signature;
use crate::value::{ErrorInfoBuilt, ErrorInfoState, LibraryValue, Value};
use std::cell::RefCell;
use std::rc::Rc;

mod add_action;

type Out = Result<Value, Signal>;

/// An entry of `CALLSTACKS`: the cell of an `ErrorInfo` value and its `Callstack`.
type CallstackEntry = (std::rc::Weak<RefCell<LibraryValue>>, Rc<str>);

thread_local! {
    /// The `Callstack` of a collected error, by the cell of the `ErrorInfo` value that carries it (`set_callstack_of`; `copy_of`
    /// hands it on to the copy). A side table: the state struct of an `ErrorInfo` has no field for it. A `Weak` keeps its cell's
    /// address from being reused while the entry lives; dead entries go at the next insert.
    static CALLSTACKS: RefCell<Vec<CallstackEntry>> = const { RefCell::new(Vec::new()) };
}

/// The `Callstack` an `ErrorInfo` cell carries on this thread (`set_callstack_of`); `None`: none (an error not collected).
pub fn callstack_of(cell: &Rc<RefCell<LibraryValue>>) -> Option<Rc<str>> {
    CALLSTACKS.with_borrow(|t| {
        t.iter()
            .find(|(w, _)| std::ptr::eq(w.as_ptr(), Rc::as_ptr(cell)))
            .map(|(_, s)| s.clone())
    })
}

fn put_callstack(cell: &Rc<RefCell<LibraryValue>>, stack: Rc<str>) {
    CALLSTACKS.with_borrow_mut(|t| {
        t.retain(|(w, _)| w.strong_count() > 0);
        t.retain(|(w, _)| !std::ptr::eq(w.as_ptr(), Rc::as_ptr(cell)));
        t.push((Rc::downgrade(cell), stack));
    });
}

/// Sets what `Callstack` of an `ErrorInfo` value reads (a collected error: the frames of its `Error` call).
pub fn set_callstack_of(v: &Value, stack: &str) {
    if let Value::Library(_, cell) = v {
        put_callstack(cell, stack.into());
    }
}

/// `Callstack`: empty until the error is raised (corpus:"PA Misc Contracts"/ErrorInfo_Callstack_IsAvailable); a
/// collected error has the frames of its `Error` call, a CR LF after each, and on BC 27.5 the runner's frames after them
/// (corpus:"LT AG Callstack Full Text"; al-vm `collected_call_stack`). A frame whose format is not pinned stands as
/// the untracked mark, so no text function reads past it.
fn callstack(_: &mut dyn Ctx, r: Option<&mut Value>, _: &mut [Value]) -> Out {
    let cell = match &r {
        Some(Value::Library(_, cell)) => Some(cell.clone()),
        _ => None,
    };
    with_state(r, |_| ())?;
    let stack = cell.and_then(|c| callstack_of(&c));
    Ok(Value::Text(stack.as_deref().unwrap_or_default().to_string().into()))
}

fn option(type_name: &str, ordinal: i32) -> Value {
    let members: std::sync::Arc<[String]> = crate::sysenum::option_members(type_name)
        .expect("a system option")
        .into();
    Value::Option(ordinal, members)
}

fn with_state<R>(r: Option<&mut Value>, f: impl FnOnce(&mut ErrorInfoState) -> R) -> Result<R, Signal> {
    let Some(Value::Library(_, cell)) = r else {
        return unsupported("ErrorInfo method without a receiver");
    };
    let mut held = cell.borrow_mut();
    // A declared but never created ErrorInfo takes a property and gives it back
    // (corpus:"Probe Http FileUpload FE"/FieldError_WithErrorInfoAndWithText sets
    // `Message` on one and raises it). It is not collectible (corpus:"PA Misc Contracts":
    // ErrorInfo_UnsetAndOrdinals).
    if matches!(&*held, LibraryValue::Empty) {
        *held = LibraryValue::ErrorInfo(fresh(String::new(), false));
    }
    match &mut *held {
        LibraryValue::ErrorInfo(s) => Ok(f(s)),
        other => unsupported(format!(
            "ErrorInfo method on an ErrorInfo nobody created ({})",
            other.describe()
        )),
    }
}

/// A write to the ErrorInfo of a property corpus PR 2462 did not set before `FieldError` (`ErrorInfoBuilt`).
fn set(r: Option<&mut Value>, f: impl FnOnce(&mut ErrorInfoState)) -> Out {
    with_state(r, |s| {
        f(s);
        s.built = ErrorInfoBuilt::Other;
    })
    .map(|()| Value::Null)
}

/// A write to the ErrorInfo of Message, Title, DetailedMessage, DataClassification or ErrorType.
fn set_measured(r: Option<&mut Value>, f: impl FnOnce(&mut ErrorInfoState)) -> Out {
    with_state(r, |s| {
        f(s);
        if s.built != ErrorInfoBuilt::Other {
            s.built = ErrorInfoBuilt::Measured;
        }
    })
    .map(|()| Value::Null)
}

fn text(a: &[Value], i: usize) -> Result<String, Signal> {
    match a.get(i).and_then(crate::native::text_of) {
        Some(t) => Ok(t.to_string()),
        None => unsupported(format!("a text argument, got {}", a.get(i).describe())),
    }
}

/// A text that is only stored (a message, a title): a call stack text is carried (`text_of_carrying_call_stack`).
fn text_stored(a: &[Value], i: usize) -> Result<String, Signal> {
    match a.get(i).and_then(crate::native::text_of_carrying_call_stack) {
        Some(t) => Ok(t.to_string()),
        None => unsupported(format!("a text argument, got {}", a.get(i).describe())),
    }
}

fn int(a: &[Value], i: usize) -> Result<i32, Signal> {
    match a.get(i) {
        Some(Value::Integer(n)) => Ok(*n),
        other => unsupported(format!("an Integer argument, got {}", other.describe())),
    }
}

fn option_arg(a: &[Value], i: usize) -> Result<i32, Signal> {
    match a.get(i) {
        Some(Value::Option(o, _)) => Ok(*o),
        other => unsupported(format!("an option argument, got {}", other.describe())),
    }
}

fn fresh(message: String, collectible: bool) -> ErrorInfoState {
    ErrorInfoState {
        message,
        title: String::new(),
        detailed_message: String::new(),
        control_name: String::new(),
        // Verbosity::Error and DataClassification::CustomerContent (the file header of corpus:"Test ErrorInfo Type").
        verbosity: 1,
        data_classification: 0,
        error_type: None,
        collectible,
        table_id: 0,
        record_id: None,
        system_id: None,
        field_no: 0,
        page_no: 0,
        custom_dimensions: None,
        actions: 0,
        built: ErrorInfoBuilt::Measured,
        collected_field_error: None,
        main_message: None,
    }
}

fn wrap(s: ErrorInfoState) -> Value {
    Value::Library("ErrorInfo".into(), Rc::new(RefCell::new(LibraryValue::ErrorInfo(s))))
}

/// `ErrorInfo.Create()` is collectible; `Create(Message[, Collectible, ...])` is not unless asked
/// (the file header of corpus:"Test ErrorInfo Type", corpus:"Test ErrorInfo Type"/Create_WithMessage_SetsMessageAndLeavesOtherDefaults, corpus:"Test ErrorInfo Type"/TextAccessors_RoundTrip_AndAreMutuallyIndependent).
fn create(ctx: &mut dyn Ctx, _: Option<&mut Value>, a: &mut [Value]) -> Out {
    if a.is_empty() {
        let mut s = fresh(String::new(), true);
        s.built = ErrorInfoBuilt::CreateNoMessage;
        return Ok(wrap(s));
    }
    let collectible = match a.get(1) {
        None => false,
        Some(Value::Boolean(b)) => *b,
        Some(other) => return unsupported(format!("ErrorInfo.Create with Collectible {}", other.describe())),
    };
    let mut s = fresh(text_stored(a, 0)?, collectible);
    if let Some(rec @ Value::Record(_)) = a.get_mut(2) {
        let id = ctx.record(crate::record_op::RecordOp::RecordId, Some(rec), &mut [])?;
        if let Value::Library(_, l) = &id {
            if let LibraryValue::RecordId { table_no, .. } = &*l.borrow() {
                s.table_id = *table_no as i32;
            }
        }
        s.record_id = Some(id);
        // The SystemId is the record's (corpus:"BC ErrorInfo SystemId"/SystemId_From_Create_With_Record), which is not read here:
        // a read of it is refused.
        s.system_id = Some(Value::Unknown(std::sync::Arc::from(
            "the SystemId of an ErrorInfo created with a record (the record's SystemId is not carried over yet)",
        )));
    } else if a.get(2).is_some() {
        return unsupported("ErrorInfo.Create with a record argument that is not a record");
    }
    if a.len() > 3 {
        s.field_no = int(a, 3)?;
    }
    if a.len() > 4 {
        s.built = ErrorInfoBuilt::Other;
        s.page_no = int(a, 4)?;
    }
    if a.len() > 5 {
        s.control_name = text(a, 5)?;
    }
    if a.len() > 6 {
        s.verbosity = option_arg(a, 6)?;
    }
    if a.len() > 7 {
        s.data_classification = option_arg(a, 7)?;
    }
    if a.len() > 8 {
        return unsupported("ErrorInfo.Create with custom dimensions (not pinned)");
    }
    Ok(wrap(s))
}

/// `ErrorInfo.Create('literal' [, Collectible])`, the message a string literal (the lowering picks this id). It creates what
/// `Create` creates and records that it was built from a literal alone, or from a literal and Collectible true.
pub(crate) fn create_literal(ctx: &mut dyn Ctx, r: Option<&mut Value>, a: &mut [Value]) -> Out {
    let literal_only = matches!(a.get(1), None | Some(Value::Boolean(true)));
    let v = create(ctx, r, a)?;
    if let Value::Library(_, cell) = &v
        && literal_only
    {
        if let LibraryValue::ErrorInfo(s) = &mut *cell.borrow_mut() {
            s.built = ErrorInfoBuilt::CreateLiteral;
        }
    }
    Ok(v)
}

macro_rules! text_prop {
    ($name:ident, $field:ident, $set:ident) => {
        fn $name(_: &mut dyn Ctx, r: Option<&mut Value>, a: &mut [Value]) -> Out {
            if a.is_empty() {
                return with_state(r, |s| Value::Text(s.$field.clone().into()));
            }
            let t = text_stored(a, 0)?;
            $set(r, |s| s.$field = t)
        }
    };
}
text_prop!(message_text, message, set_measured);
text_prop!(title, title, set_measured);
text_prop!(detailed_message, detailed_message, set_measured);
text_prop!(control_name, control_name, set);

macro_rules! int_prop {
    ($name:ident, $field:ident) => {
        fn $name(_: &mut dyn Ctx, r: Option<&mut Value>, a: &mut [Value]) -> Out {
            if a.is_empty() {
                return with_state(r, |s| Value::Integer(s.$field));
            }
            let n = int(a, 0)?;
            set(r, |s| s.$field = n)
        }
    };
}
int_prop!(field_no, field_no);
int_prop!(page_no, page_no);
int_prop!(table_id, table_id);

macro_rules! option_prop {
    ($name:ident, $field:ident, $ty:literal, $set:ident) => {
        fn $name(_: &mut dyn Ctx, r: Option<&mut Value>, a: &mut [Value]) -> Out {
            if a.is_empty() {
                return with_state(r, |s| option($ty, s.$field));
            }
            let o = option_arg(a, 0)?;
            $set(r, |s| s.$field = o)
        }
    };
}
option_prop!(verbosity, verbosity, "Verbosity", set);
option_prop!(
    data_classification,
    data_classification,
    "DataClassification",
    set_measured
);

fn collectible(_: &mut dyn Ctx, r: Option<&mut Value>, a: &mut [Value]) -> Out {
    if a.is_empty() {
        return with_state(r, |s| Value::Boolean(s.collectible));
    }
    let Some(Value::Boolean(b)) = a.first() else {
        return unsupported(format!("Collectible with {}", a.first().describe()));
    };
    let b = *b;
    with_state(r, |s| {
        s.collectible = b;
        s.built = ErrorInfoBuilt::Other;
    })
    .map(|()| Value::Null)
}

/// Both members round-trip (corpus:"Test ErrorInfo ErrorType"); the default is Client
/// (corpus:"Probe Property Assign Forms"/ErrorInfo_EnumProperties_AssignThenReadBothForms, BC 27.5).
fn error_type(_: &mut dyn Ctx, r: Option<&mut Value>, a: &mut [Value]) -> Out {
    if a.is_empty() {
        return with_state(r, |s| option("ErrorType", s.error_type.unwrap_or(0)));
    }
    let o = option_arg(a, 0)?;
    set_measured(r, |s| s.error_type = Some(o))
}

/// `Err.RecordId := Rid` reads back and leaves the TableId as it was (corpus:"Probe Property Assign Forms"/ErrorInfo_RecordId_AssignAndDefault).
fn record_id(_: &mut dyn Ctx, r: Option<&mut Value>, a: &mut [Value]) -> Out {
    if let Some(id) = a.first() {
        let id = id.clone();
        return set(r, |s| s.record_id = Some(id));
    }
    Ok(with_state(r, |s| s.record_id.clone())?.unwrap_or_else(|| Value::Library("RecordId".into(), Rc::default())))
}

/// `Err.SystemId := G` reads back, a null Guid reads as null, and a fresh ErrorInfo holds a null Guid
/// (corpus:"LT EnT ErrorInfo Props"/Create_Defaults, corpus:"LT EnT ErrorInfo Props"/Create_FullOverload, corpus:"LT EnT ErrorInfo Props"/Properties_RecordId_SystemId).
fn system_id(_: &mut dyn Ctx, r: Option<&mut Value>, a: &mut [Value]) -> Out {
    if let Some(g) = a.first() {
        let g = match g {
            Value::Guid(_) => g.clone(),
            // A text as Format writes a Guid converts (corpus PR 3303, InternalErrorInfo_*EveryProperty_PropertiesAfter); no other form is pinned here.
            Value::Text(t) => match crate::ops::parse_guid(t.audited_str()) {
                Some(id) if crate::format::format_guid(&id) == t.audited_str() => Value::Guid(id),
                _ => return unsupported(format!("SystemId with {}", g.describe())),
            },
            other => return unsupported(format!("SystemId with {}", other.describe())),
        };
        return set(r, |s| s.system_id = Some(g));
    }
    Ok(with_state(r, |s| s.system_id.clone())?.unwrap_or(Value::Guid([0; 16])))
}

/// A fresh ErrorInfo carries no custom dimensions (corpus:"Test ErrorInfo Type"/CustomDimensions_FreshIsEmpty_AndRoundTripsAssignedEntries). An assigned
/// dictionary is held, not copied: an entry added to it later shows through `CustomDimensions()`
/// (corpus:"Probe Property Assign Forms"/ErrorInfo_CustomDimensions_Assign, BC 27.5). So is the empty one a read gives: `CustomDimensions.Add` on a
/// fresh ErrorInfo keeps the entry (corpus:"LT SyT Error Forms"/ErrorInfo_Properties `customdims after add`,
/// corpus:"LT PnB ErrorInfo"/RoRaiseFull, corpus:"LT PnB ErrorInfo"/RO_CollectedErrorInfo_Internal_And_Client, corpus:"LT PnB ErrorInfo"/RO_CollectedErrorInfo_Internal_NotCleared_ScopeExit `dims=1:Dim1=Val1`).
fn custom_dimensions(_: &mut dyn Ctx, r: Option<&mut Value>, a: &mut [Value]) -> Out {
    if a.is_empty() {
        // The dictionary is handed out by reference: a later `Add` on it is a write to the ErrorInfo.
        return with_state(r, |s| {
            s.built = ErrorInfoBuilt::Other;
            s.custom_dimensions
                .get_or_insert_with(|| Value::Dictionary(Rc::new(RefCell::new(Vec::new()))))
                .clone()
        });
    }
    let Some(d @ Value::Dictionary(_)) = a.first() else {
        return unsupported(format!("CustomDimensions with {}", a.first().describe()));
    };
    let held = d.clone();
    set(r, |s| s.custom_dimensions = Some(held))
}

/// Actions are stored for the client; there is none in a test, so they only have to bind and not
/// disturb the object (corpus:"Test ErrorInfo Type"/AddAction_WithRealTarget_NoThrow_AndLeavesStateIntact, corpus:"Test ErrorInfo Type"/AddNavigationAction_NoThrow_AndLeavesStateIntact).
fn add_action(c: &mut dyn Ctx, r: Option<&mut Value>, a: &mut [Value]) -> Out {
    text(a, 0)?;
    let codeunit = int(a, 1)?;
    let method = text(a, 2)?;
    add_action::check(c, codeunit, &method, a.len() > 3)?;
    set(r, |s| s.actions += 1)
}

fn add_navigation_action(_: &mut dyn Ctx, r: Option<&mut Value>, _: &mut [Value]) -> Out {
    set(r, |s| s.actions += 1)
}

/// `Error(ErrorInfo)`: raises the message as it is for a client error
/// (corpus:"Test ErrorInfo ErrorType"/ErrorType_RoundTrips_BothMembers, corpus:"Test ErrorInfo ErrorType"/ClientErrorType_ReportsTheMessageVerbatim). A collectible one is collected inside a collecting scope.
pub fn raise(c: &mut dyn Ctx, _: Option<&mut Value>, a: &mut [Value]) -> Out {
    let Some(info @ Value::Library(_, cell)) = a.first() else {
        return unsupported(format!("Error with {} as an ErrorInfo", a.first().describe()));
    };
    let (message, internal, collectible) = match &*cell.borrow() {
        LibraryValue::ErrorInfo(s) => (s.message.clone(), s.error_type == Some(1), s.collectible),
        _ => return unsupported("Error with an ErrorInfo nobody created"),
    };
    if internal {
        return raise_internal(c, info, collectible);
    }
    // A collectible error inside a `[ErrorBehavior(Collect)]` scope is kept and execution goes on
    // (corpus:"Test ErrorInfo Type"/CollectibleError_UnderCollectScope_DoesNotAbortCaller); a non-collectible one unwinds even there (corpus:"Test ErrorInfo Type"/NonCollectibleError_InCollectScope_IsNotCollected).
    if collectible && c.collect_error(info) {
        return Ok(Value::Null);
    }
    Err(dialog_error(message, None, None))
}

/// The correlation id of every collected Internal error, in a test session (corpus PR 3303, InternalErrorInfo_*_NewIdRaisedEmptyIdCollected
/// and InternalErrorInfo_TwoInOneScope_BothEmptyId): only a raise makes an id.
const COLLECTED_ID: &str = "00000000-0000-0000-0000-000000000000";

/// `Error(ErrorInfo)` of an Internal ErrorInfo: a fixed text and a correlation id stand for its message (corpus:"PA Misc Contracts"/ErrorInfo_ErrorClientAndInternal).
/// One rule for every set of properties (corpus PR 2878, PropertySets_*), for whatever was done with the ErrorInfo before (corpus PR 3303)
/// and for whatever the open scopes hold (corpus PR 2878, HeldErrors_*):
/// - raised, a new id after a backslash; the exception `GetLastErrorObject` answers has the same id after a line break;
/// - collected, `collect_internal`.
fn raise_internal(c: &mut dyn Ctx, info: &Value, collectible: bool) -> Out {
    if collectible {
        let copy = copy_of(info).expect("an ErrorInfo");
        let id = crate::pagefmt::guid_text(&c.new_guid());
        let in_worker = c.in_background_session();
        collect_internal(&copy, collected_text(&id), in_worker.then(|| bare(&id)));
        if c.collect_error(&copy) {
            assume_if(in_worker);
            return Ok(Value::Null);
        }
    }
    let id = crate::pagefmt::guid_text(&c.new_guid());
    // The variable that was raised reads CustomerContent (corpus PR 3303, InternalErrorInfo_RaisedEveryProperty_PropertiesAfter).
    state_mut_of(info, |s| s.data_classification = 0);
    Err(dialog_error(
        raised_text(bare(&id)),
        Some(collected_text(bare(&id))),
        Some(raised_text(&id)),
    ))
}

/// `copy` of an Internal ErrorInfo is about to be collected, by `Error` or by `TestField`: its Message is the
/// generic text, a line break and the empty id, whatever Message it had (corpus PR 3303). The variable itself keeps its Message and
/// DataClassification (corpus PR 3303, InternalErrorInfo_GivenTo*_PropertiesAfter). `main_message`: see `ErrorInfoState::main_message`.
/// `worker_id`: the new id main gives in a background session (page background task, StartSession), which no corpus test measures
/// (assumption `errorinfo-internal-text`).
fn collect_internal(copy: &Value, main_message: String, worker_id: Option<&str>) {
    state_mut_of(copy, |s| {
        s.message = collected_text(worker_id.unwrap_or(COLLECTED_ID));
        s.main_message = Some(main_message);
    });
}

/// The error `Error(ErrorInfo)` raises. The flag's text for any classification, the default one, custom dimensions included
/// (corpus:"LT P86 Last Error"/ErrorInfo_CustomerContent, corpus:"LT P86 Last Error"/ErrorInfo_OtherClassifications, corpus:"LT P86 Last Error"/ErrorInfo_DefaultClassification, corpus:"LT P86 Last Error"/ErrorInfo_CustomDimensions, corpus:"LT P86 Last Error"/ErrorInfo_DimensionsAndCustomerContent).
fn dialog_error(message: String, exception_message: Option<String>, main_text: Option<String>) -> Signal {
    Signal::Error(Box::new(crate::native::AlError {
        message,
        code: "Dialog".into(),
        origin: crate::native::ErrorOrigin::Redacted(crate::native::PERSONAL_DATA_REMOVED.into()),
        exception_message,
        main_text,
        ..Default::default()
    }))
}

/// The measured form of a correlation id: 36 characters, lower case hex with dashes and no braces (corpus:"LT EIT Internal Text"/Internal_Asserterror_MessageMethod_Text,
/// corpus:"LT EIT Internal Text"/Internal_Collected_Message).
fn bare(braced: &str) -> &str {
    braced.trim_matches(['{', '}'])
}

/// The Message of a collected Internal error: the generic text, CR LF, `Correlation ID: ` and its correlation id.
fn collected_text(id: &str) -> String {
    format!("{INTERNAL_ERROR_TEXT}\r\nCorrelation ID: {id}")
}

/// The text an Internal error raises: the generic text, a backslash and its correlation id.
fn raised_text(id: &str) -> String {
    format!("{INTERNAL_ERROR_TEXT}\\Correlation ID: {id}")
}

fn assume_if(unpinned: bool) {
    if unpinned {
        crate::assumptions::assume(crate::assumptions::Assumption::ErrorInfoInternalText);
    }
}

/// The text an Internal error shows instead of its message (corpus:"PA Misc Contracts":
/// ErrorInfo_ErrorClientAndInternal).
pub const INTERNAL_ERROR_TEXT: &str =
    "An error has occurred. If the error persists, please contact your system administrator.";

/// A copy of an `ErrorInfo` value that shares nothing with the original, its `Callstack` included.
pub fn copy_of(v: &Value) -> Option<Value> {
    let Value::Library(name, cell) = v else { return None };
    let copy = match &*cell.borrow() {
        LibraryValue::ErrorInfo(s) => Rc::new(RefCell::new(LibraryValue::ErrorInfo(s.clone()))),
        _ => return None,
    };
    if let Some(stack) = callstack_of(cell) {
        put_callstack(&copy, stack);
    }
    Some(Value::Library(name.clone(), copy))
}

/// A failing `TestField` that collects: the field it names and the text the same call raises without an ErrorInfo.
pub struct TestFieldError<'a> {
    pub table_id: i32,
    pub field_no: i32,
    pub raised: &'a str,
    /// `TestField(Field, Value, ErrorInfo)`.
    pub with_value: bool,
}

/// What a collecting `TestField` writes into `copy` of an Internal ErrorInfo: `collect_internal`, then DetailedMessage (the raised text),
/// TableId and FieldNo. Measured for the form without a value and an ErrorInfo with a Message: all three are filled where it has none of
/// them (corpus PR 3303, InternalErrorInfo_CollectedByTestFieldNoProperty_PropertiesAfter) and kept where it has all
/// (InternalErrorInfo_CollectedByTestFieldEveryProperty_PropertiesAfter). Any other shape keeps main's answer: TableId and FieldNo of the
/// field, DetailedMessage as it was. The answer is whether the RecordId of the row is measured too: the ErrorInfo had none of the four.
pub fn testfield_collect_internal(c: &mut dyn Ctx, copy: &Value, error: &TestFieldError) -> bool {
    let given = message_of(copy).filter(|m| !m.is_empty());
    let measured = given.is_some() && !error.with_value;
    let worker_id = c
        .in_background_session()
        .then(|| crate::pagefmt::guid_text(&c.new_guid()));
    assume_if(worker_id.is_some());
    collect_internal(
        copy,
        given.unwrap_or_else(|| error.raised.to_string()),
        worker_id.as_deref().map(bare),
    );
    state_mut_of(copy, |s| {
        let given = [!s.detailed_message.is_empty(), s.table_id != 0, s.field_no != 0];
        if measured && given == [true; 3] {
            return false;
        }
        s.table_id = error.table_id;
        s.field_no = error.field_no;
        if measured && given == [false; 3] {
            s.detailed_message = error.raised.to_string();
            return s.record_id.is_none();
        }
        false
    })
    .unwrap_or(false)
}

/// The error a collecting scope raises when it ends holding one Internal error `held`: its Message with a backslash where that has
/// a line break, the empty id included (corpus PR 3303, InternalErrorInfo_*_NewIdRaisedEmptyIdCollected `end`), code Dialog
/// (corpus:"PA Misc Contracts"/ErrorCollection_ScopeExitText). `GetLastErrorText(true)` answers the not-classified text
/// (corpus:"LT EIP Internal Props"/NoProperty_Fresh_EveryPath) and the exception `GetLastErrorObject` answers has the collected Message
/// (corpus:"LT EIO Last Error Object"/Internal_CollectedLeave_LastErrorObject). One that `FieldError` collected is not measured and gets main's answer.
pub fn internal_scope_end_error(held: &Value) -> crate::native::AlError {
    let (collected, main_message) = state_of(held, |s| (s.message.clone(), s.main_message.clone())).unwrap_or_default();
    let raised = |m: &str| m.replace("\r\n", "\\");
    let (origin, main_origin) = match main_message {
        Some(_) => (
            crate::native::ErrorOrigin::Redacted(crate::native::NOT_CLASSIFIED.into()),
            Some(crate::native::ErrorOrigin::Unknown),
        ),
        None => (crate::native::ErrorOrigin::Unknown, None),
    };
    crate::native::AlError {
        message: raised(&collected),
        code: "Dialog".into(),
        origin,
        main_text: main_message.as_deref().map(raised),
        exception_message: main_message.is_some().then_some(collected),
        main_origin,
        ..Default::default()
    }
}

/// `f` on the state of an `ErrorInfo` value; `None` for any other value.
fn state_of<R>(v: &Value, f: impl FnOnce(&ErrorInfoState) -> R) -> Option<R> {
    let Value::Library(_, cell) = v else { return None };
    match &*cell.borrow() {
        LibraryValue::ErrorInfo(s) => Some(f(s)),
        _ => None,
    }
}

/// `f` on the state of an `ErrorInfo` value, to change it; `None` for any other value.
fn state_mut_of<R>(v: &Value, f: impl FnOnce(&mut ErrorInfoState) -> R) -> Option<R> {
    let Value::Library(_, cell) = v else { return None };
    match &mut *cell.borrow_mut() {
        LibraryValue::ErrorInfo(s) => Some(f(s)),
        _ => None,
    }
}

/// Whether an `ErrorInfo` value has ErrorType Internal.
pub fn is_internal(v: &Value) -> bool {
    state_of(v, |s| s.error_type == Some(1)).unwrap_or(false)
}

/// Sets the message of an `ErrorInfo` value and answers whether it is collectible.
pub fn set_message_of(v: &Value, message: &str) -> bool {
    state_mut_of(v, |s| {
        s.message = message.to_string();
        s.main_message = None;
        s.collectible
    })
    .unwrap_or(false)
}

/// Whether an `ErrorInfo` value is collectible.
pub fn is_collectible(v: &Value) -> bool {
    state_of(v, |s| s.collectible).unwrap_or(false)
}

/// Sets the table and field an `ErrorInfo` value names (what a collected `TestField` records).
pub fn set_origin_of(v: &Value, table_id: i32, field_no: i32) {
    state_mut_of(v, |s| {
        s.table_id = table_id;
        s.field_no = field_no;
    });
}

/// Sets the RecordId an `ErrorInfo` value names (what a collected `TestField` records).
pub fn set_record_id_of(v: &Value, record_id: Value) {
    state_mut_of(v, |s| s.record_id = Some(record_id));
}

/// The message of an `ErrorInfo` value.
pub fn message_of(v: &Value) -> Option<String> {
    state_of(v, |s| s.message.clone())
}

/// How an `ErrorInfo` value was built. One with custom dimensions is `Other` (corpus PR 2462 ran none). A line break in
/// its Message changes nothing: the Message never shows.
pub fn built_of(v: &Value) -> Option<ErrorInfoBuilt> {
    state_of(v, |s| {
        if s.custom_dimensions.is_some() {
            ErrorInfoBuilt::Other
        } else {
            s.built
        }
    })
}

/// Marks the copy a measured `FieldError` is about to collect, with the Message it holds.
pub fn mark_collected_field_error(copy: &Value) {
    state_mut_of(copy, |s| s.collected_field_error = Some(s.message.clone()));
}

/// The copy of a collected error that AL code receives: it no longer carries the `FieldError` mark, so that raising it
/// again leaves the scope-end text unknown (no cell measured that).
pub fn copy_handed_out(held: &Value) -> Option<Value> {
    let copy = copy_of(held)?;
    state_mut_of(&copy, |s| s.collected_field_error = None);
    Some(copy)
}

/// Whether the copy still holds the Message a measured `FieldError` collected it with.
pub fn is_collected_field_error(held: &Value) -> bool {
    state_of(held, |s| s.collected_field_error.as_ref() == Some(&s.message)).unwrap_or(false)
}

pub fn native_for(sig: &Signature) -> Option<NativeFn> {
    if sig.receiver != "ErrorInfo" {
        return None;
    }
    Some(match sig.name.as_str() {
        "Create" => create,
        "Message" => message_text,
        "Title" => title,
        "DetailedMessage" => detailed_message,
        "ControlName" => control_name,
        "FieldNo" => field_no,
        "PageNo" => page_no,
        "TableId" => table_id,
        "Verbosity" => verbosity,
        "DataClassification" => data_classification,
        "Collectible" => collectible,
        "ErrorType" => error_type,
        "RecordId" => record_id,
        "SystemId" => system_id,
        "CustomDimensions" => custom_dimensions,
        "AddAction" => add_action,
        "AddNavigationAction" => add_navigation_action,
        "Callstack" => callstack,
        _ => return None,
    })
}
