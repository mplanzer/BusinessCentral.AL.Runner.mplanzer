//! What goes into a variable of type Action: the value of a Variant or of a `FieldRef.Value` (every other type does not compile
//! there). Entry point: `into_action`, by `Variant.Into#1` with [`INTO_ACTION`]. Pinned by corpus "DTY Action Values Tests"
//! (VariantOfNumbers_IntoAction_Raises, VariantOfTexts_IntoAction_Raises, VariantOfObjects_IntoAction_Raises,
//! VariantNeverAssigned_IntoAction_Raises, VariantOfAction_IntoAction_KeepsTheMember, FieldRefValue_IntoAction; assumption
//! `action-option-values`).

use crate::assumptions::{Assumption, assume};
use crate::native::{AlError, Signal, unpinned_text_error};
use crate::value::Value;

/// The code of `Variant.Into#1` for a Variant into an Action, at every place.
pub const INTO_ACTION: i32 = 1 << 22;
/// The same for a `FieldRef.Value`.
pub const FIELD_INTO_ACTION: i32 = 1 << 23;

fn error(language: i32, code: &str, english: String, german: Option<&str>) -> Signal {
    assume(Assumption::ActionOptionValues);
    let message = match (language, german) {
        (1033, _) => english,
        (1031, Some(text)) => text.to_string(),
        _ => unpinned_text_error(code, "the error of a value into an Action in this language").message,
    };
    Signal::Error(Box::new(AlError {
        message,
        code: code.into(),
        ..Default::default()
    }))
}

/// A Variant that holds an Action into a Boolean: No for None, Yes for every other member (corpus "DTY Action Values
/// Tests"/Members_VariantToBoolean).
pub(crate) fn into_boolean(ordinal: i32) -> Value {
    assume(Assumption::ActionOptionValues);
    Value::Boolean(ordinal != 0)
}

/// A Variant that holds an Action gives it. Any other content raises, also an Option with the same member names.
pub(super) fn from_variant(language: i32, v: Value) -> Result<Value, Signal> {
    match &v {
        Value::Option(_, members) if crate::sysenum::is_action(members) => Ok(v),
        _ => Err(error(
            language,
            "TypeConversion",
            "The expression Variant cannot be type-converted to a Action value.".into(),
            Some("Der Ausdruck Variant kann nicht in einen Action-Wert typkonvertiert werden."),
        )),
    }
}

/// A field holds no Action: every field type measured raises, and names the type of the field's value.
pub(super) fn from_field(language: i32, v: Value) -> Result<Value, Signal> {
    let held = match &v {
        Value::Boolean(_) => "NavBoolean",
        Value::Integer(_) => "NavInteger",
        Value::BigInteger(_) => "NavBigInteger",
        Value::Decimal(_) => "NavDecimal",
        Value::Text(_) => "NavText",
        Value::Code(_) => "NavCode",
        Value::Date(..) => "NavDate",
        Value::Time(_) => "NavTime",
        Value::DateTime(_) => "NavDateTime",
        Value::Duration(_) => "NavDuration",
        Value::Option(..) | Value::CaptionedOption(_) | Value::Enum(..) => "NavOption",
        _ => {
            return Err(Signal::unsupported(
                "the value of a field of this type into an Action (not pinned)",
            ));
        }
    };
    Err(error(
        language,
        "Conversion",
        format!(
            "Unable to convert from Microsoft.Dynamics.Nav.Runtime.{held} to Microsoft.Dynamics.Nav.Types.FormResult."
        ),
        None,
    ))
}
