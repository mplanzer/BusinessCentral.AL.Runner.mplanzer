//! `Evaluate` into a Variant that holds one of the [`measured`] contents: BC reads nothing and the Variant keeps its value, also
//! for a text a variable of that type takes (corpus "DTY Action Values Tests"/Evaluate_VariantThatHoldsAnAction_IsRejected,
//! Evaluate_VariantThatHoldsAnotherType_IsRejected, Evaluate_VariantThatHoldsALabelOrAPlatformOption_IsRejected; assumption `evaluate-into-variant`). Content no test measured goes to
//! [`super::evaluate`]. Entry point: `evaluate_into_variant`.
use crate::assumptions::{Assumption, assume};
use crate::error_texts::Texts;
use crate::native::{Ctx, Signal};
use crate::value::Value;

/// The contents measured.
fn measured(held: &Value) -> bool {
    matches!(
        held,
        Value::Integer(_)
            | Value::BigInteger(_)
            | Value::Decimal(_)
            | Value::Boolean(_)
            | Value::Byte(_)
            | Value::Char(_)
            | Value::Text(_)
            | Value::TextConst(..)
            | Value::Code(_)
            | Value::Date(..)
            | Value::Time(_)
            | Value::DateTime(_)
            | Value::Duration(_)
            | Value::Option(..)
            | Value::CaptionedOption(_)
            | Value::Enum(..)
            | Value::Guid(_)
            | Value::Null
    )
}

pub fn evaluate_into_variant(c: &mut dyn Ctx, r: Option<&mut Value>, a: &mut [Value]) -> Result<Value, Signal> {
    if !a.first().is_some_and(measured) {
        return super::evaluate(c, r, a);
    }
    assume(Assumption::EvaluateIntoVariant);
    if c.ret_used() {
        return Ok(Value::Boolean(false));
    }
    let code = "NotSupportedType";
    let text = Texts {
        en: "The type Variant is unknown.".into(),
        de: "Typ Variant ist unbekannt.".into(),
        fr: "Type Variant inconnu.".into(),
        nl: "Het type Variant is onbekend.".into(),
        da: "Typen Variant kendes ikke.".into(),
    };
    crate::native::raise(
        text.or_unpinned(
            c.language(),
            code,
            "the error of Evaluate into a Variant in this language",
        ),
        code,
    )
}
