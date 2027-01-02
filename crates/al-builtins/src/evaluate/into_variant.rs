//! `Evaluate` into a Variant that holds an Action: BC reads nothing and the Variant keeps its value, also for a text an Action
//! variable takes (corpus "DTY Action Values Tests"/Evaluate_VariantThatHoldsAnAction_IsRejected). Every other content goes to
//! [`super::evaluate`]. Entry point: `evaluate_into_variant`.
use crate::assumptions::{Assumption, assume};
use crate::native::{Ctx, Signal, unpinned_text_error};
use crate::value::Value;

pub fn evaluate_into_variant(c: &mut dyn Ctx, r: Option<&mut Value>, a: &mut [Value]) -> Result<Value, Signal> {
    if !matches!(a.first(), Some(Value::Option(_, members)) if crate::sysenum::is_action(members)) {
        return super::evaluate(c, r, a);
    }
    assume(Assumption::ActionOptionValues);
    if c.ret_used() {
        return Ok(Value::Boolean(false));
    }
    let code = "NotSupportedType";
    match c.language() {
        1033 => crate::native::raise("The type Variant is unknown.", code),
        _ => Err(Signal::Error(Box::new(unpinned_text_error(
            code,
            "the error of Evaluate into a Variant in this language",
        )))),
    }
}
