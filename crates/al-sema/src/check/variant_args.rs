//! Arguments that take a Variant overload over a typed one.
use super::*;

impl Checker<'_> {
    /// For the next `pick`: the arguments that are a bare field name (`field_only_args`), those that are a
    /// `FieldRef.Value()` call (`variant_args`) and how each one is written (`arg_forms`).
    pub(crate) fn set_pick_args(&mut self, sc: &Scope, field_only: Vec<usize>, args: &[SyntaxNode]) {
        self.field_only_args = field_only;
        self.variant_args = (0..args.len())
            .filter(|&i| self.is_fieldref_value(sc, &args[i]))
            .collect();
        self.arg_forms = args.iter().map(|a| self.arg_form(sc, a)).collect();
    }

    /// How `arg`, already checked, is written (`overload_order.rs`).
    fn arg_form(&self, sc: &Scope, arg: &SyntaxNode) -> ArgForm {
        let inner = |n: &SyntaxNode| n.children().next().map_or(ArgForm::Value, |c| self.arg_form(sc, &c));
        match arg.kind() {
            SyntaxKind::ParenExpr => inner(arg),
            SyntaxKind::Literal => arg
                .text()
                .to_string()
                .trim()
                .parse()
                .map_or(ArgForm::Constant, ArgForm::Number),
            SyntaxKind::PrefixExpr | SyntaxKind::TernaryExpr | SyntaxKind::BinExpr
                if arg
                    .children()
                    .all(|c| matches!(self.arg_form(sc, &c), ArgForm::Constant | ArgForm::Number(_))) =>
            {
                ArgForm::Constant
            }
            _ if matches!(self.res_at(sc, arg).map(Res::inner), Some(Res::OptionValue(_))) => ArgForm::Member,
            _ => ArgForm::Value,
        }
    }

    /// Whether `arg`, already checked, is a `FieldRef.Value()` call. Passed to procedures overloaded on Integer and Variant, or
    /// on Decimal and Variant, it takes the Variant one whatever type the field has (types/date-time/
    /// corpus:"LT Y62 Undefined Date"/FieldRefValue_OverloadPick_EmptyAndSet, writer Y62: Date, Time, DateTime, Duration and Decimal fields,
    /// empty and set).
    pub(crate) fn is_fieldref_value(&self, sc: &Scope, arg: &SyntaxNode) -> bool {
        matches!(self.res_at(sc, arg), Some(Res::Builtin(id)) if id == "FieldRef.Value#1")
    }
}

impl Checker<'_> {
    /// AL0122: the result of a built-in method that returns nothing is assigned. Pinned for `HttpContent.Clear()`
    /// (must-not-compile 2615-httpcontent-clear-result-used.al: `Result := Req.Content.Clear();` into a Boolean). Other
    /// built-ins without a result are not judged here.
    pub(crate) fn al_no_result_builtin_assignment(&mut self, sc: &Scope, rhs: &SyntaxNode, target: &Ty) {
        let cleared = matches!(self.res_at(sc, rhs), Some(Res::Builtin(id)) if id == "HttpContent.Clear#1");
        if cleared && !self.ws.is_dependency(sc.oi) && rhs.kind() == SyntaxKind::CallExpr {
            self.diag(
                sc,
                rhs,
                "AL0122",
                format!("Cannot implicitly convert type 'None' to '{target}'"),
            );
        }
    }
}
