//! Which overload of a procedure AL code declares BC calls when several take the arguments by a conversion between the
//! scalar types Option, Integer, BigInteger, Decimal, Char, Byte, Enum, Variant, Duration, Text and Code.
//!
//! Every argument type has one order of parameter types ([`level`]): the overload whose parameter comes first wins,
//! whatever the order of declaration. An Option value goes to an Integer parameter before an Option one; an option
//! member (`O::B`) is an Integer constant and has the Integer's order. Of several parameters, the overload that is
//! nowhere later and somewhere earlier than each other one wins.
//!
//! Assumption `overload-conversion-order`. It is marked only where the choice differs from the one the other rules make
//! (`pick`, `enum_overload.rs`). Undecided, so those rules stand: a tie (BC reports AL0196 for one argument), overloads
//! that cross (one earlier here, another there), and every type or constant without a measured order.
use super::overload_access::Reach;
use super::*;
use crate::members::ProcParam;

/// How an argument is written, as far as its order depends on it.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub(crate) enum ArgForm {
    /// An option member (`O::B`, `Rec.Field::B`), in parentheses or not.
    Member,
    /// A number, in parentheses or not.
    Number(i64),
    /// An expression of numbers only.
    Constant,
    /// Anything else.
    Value,
}

/// What one argument says about one parameter.
enum Place {
    /// The parameter's place in the argument's order, 0 first.
    At(u8),
    /// The place at most this early: BC versions differ, or the value of the constant decides. The overload can keep another
    /// one from winning and never wins itself.
    Maybe(u8),
    /// The argument does not convert to it: the overload does not count.
    Not,
    /// No measured order.
    Unknown,
}

impl<'a> Checker<'a> {
    /// The overload of `cands` (each of the call's arity) that the conversion order chooses, or `None` where it does not
    /// decide. `undecided`: the arguments another rule types (`field_only_args`, `variant_args`); `forms`: how
    /// each argument is written.
    pub(crate) fn overload_by_order<'c>(
        &self,
        sc: &Scope,
        node: &SyntaxNode,
        cands: &[&'c Cand],
        args: &[Ty],
        undecided: &[usize],
        forms: &[ArgForm],
    ) -> Option<&'c Cand> {
        if cands.len() < 2 {
            return None;
        }
        let params: Vec<&[ProcParam]> = cands.iter().map(|c| self.params_of(c)).collect::<Option<_>>()?;
        let mut places: Vec<Option<Vec<u8>>> = vec![Some(Vec::new()); cands.len()];
        let mut sure = vec![true; cands.len()];
        for (i, arg) in args.iter().enumerate() {
            let same = |p: &&[ProcParam]| p[i].by_var == params[0][i].by_var && p[i].ty == params[0][i].ty;
            if params.iter().all(same) {
                continue;
            }
            if undecided.contains(&i) {
                return None;
            }
            let form = forms.get(i).copied().unwrap_or(ArgForm::Value);
            for (k, (c, p)) in cands.iter().zip(&params).enumerate() {
                match self.place(sc, c, i, arg, form, &p[i]) {
                    Place::At(n) => places[k].iter_mut().for_each(|v| v.push(n)),
                    Place::Maybe(n) => {
                        places[k].iter_mut().for_each(|v| v.push(n));
                        sure[k] = false;
                    }
                    Place::Not => places[k] = None,
                    Place::Unknown => return None,
                }
            }
        }
        // Last, because it reads the declaring objects.
        for (c, at) in cands.iter().zip(&mut places) {
            match self.overload_reach(sc, node, c) {
                Reach::Open => {}
                Reach::Hidden => *at = None,
                Reach::Unknown => return None,
            }
        }
        let wins = |a: &[u8], b: &[u8]| a != b && a.iter().zip(b).all(|(x, y)| x <= y);
        let left: Vec<(usize, Vec<u8>)> = places
            .into_iter()
            .enumerate()
            .filter_map(|(i, p)| Some((i, p?)))
            .collect();
        left.iter()
            .find(|(i, a)| sure[*i] && left.iter().all(|(j, b)| i == j || wins(a, b)))
            .map(|(i, _)| cands[*i])
    }

    fn params_of(&self, c: &Cand) -> Option<&[ProcParam]> {
        match &c.target {
            Res::Proc { object, offset } => Some(&self.members[*object].procedure_at(*offset)?.params),
            _ => None,
        }
    }

    fn place(&self, sc: &Scope, c: &Cand, i: usize, arg: &Ty, form: ArgForm, p: &ProcParam) -> Place {
        // `Action`, `PromptMode` and `TextEncoding` are types of their own in BC and options here.
        if platform_option(arg) || platform_option(&p.ty) {
            return Place::Unknown;
        }
        let fit = self.enum_arg_fit(sc, &c.target, i, arg);
        if p.by_var {
            return match (arg, &p.ty) {
                (Ty::Option(_), Ty::Enum(_)) | (Ty::Enum(_), Ty::Option(_)) => Place::Unknown,
                (Ty::Enum(_), Ty::Enum(_)) => match fit {
                    EnumFit::Same => Place::At(0),
                    EnumFit::No => Place::Not,
                    _ => Place::Unknown,
                },
                (Ty::Enum(_), Ty::Object(ObjKind::Interface, _)) => Place::Unknown,
                // A `var` Option takes an option with other members too.
                (a, t) if std::mem::discriminant(a) == std::mem::discriminant(t) => level(arg, form, &p.ty),
                (a, t) if scalar(a) && (scalar(t) || not_scalar(t)) => Place::Not,
                _ => Place::Unknown,
            };
        }
        match (arg, &p.ty) {
            (Ty::Enum(_), Ty::Enum(_)) => match fit {
                EnumFit::Same => Place::At(0),
                EnumFit::Converts => Place::At(2),
                EnumFit::No => Place::Not,
                EnumFit::NotEnum => Place::Unknown,
            },
            // An enum the front end cannot resolve has no order.
            (Ty::Enum(n), _) if self.resolve_quiet(sc.file, ObjKind::Enum, n).is_none() => Place::Unknown,
            // An interface the enum implements (corpus-pr3354:"LANG Overload Order Tests"/Overload_EnumThatImplementsAnInterface).
            (Ty::Enum(_), Ty::Object(ObjKind::Interface, n)) => {
                match self.resolve_quiet(sc.file, ObjKind::Interface, n) {
                    Some(_) if self.implements_param(sc.file, arg, &c.param_tys[i]) => Place::At(3),
                    Some(_) => Place::Not,
                    None => Place::Unknown,
                }
            }
            _ => level(arg, form, &p.ty),
        }
    }
}

/// The place of the by-value parameter type `t` in the order of an argument of type `arg`, measured for every pair
/// of these types (corpus-pr3354:"LANG Overload Order Tests"); the compilers agree for every three of them.
fn level(arg: &Ty, form: ArgForm, t: &Ty) -> Place {
    use Place::{At, Maybe, Not, Unknown};
    let member = form == ArgForm::Member;
    // Of the other types only a Text and a Code take one of these arguments, a Char.
    if scalar(arg) && not_scalar(t) || (matches!(t, Ty::Text(_) | Ty::Code(_)) && !matches!(arg, Ty::Char)) {
        return Not;
    }
    match (arg, t) {
        // An Option parameter with the argument's own members ties with the Integer one: BC reports AL0196.
        (Ty::Option(a), Ty::Option(p)) if !member => At(u8::from(a != p)),
        (Ty::Option(_), _) if !member => match t {
            Ty::Integer => At(0),
            Ty::BigInteger => At(2),
            Ty::Decimal => At(3),
            Ty::Variant => At(4),
            Ty::Enum(_) => At(5),
            Ty::Char | Ty::Byte | Ty::Duration => At(6),
            _ => Unknown,
        },
        (Ty::Integer | Ty::Option(_), _) => match t {
            Ty::Integer => At(0),
            Ty::BigInteger => At(2),
            Ty::Decimal => At(3),
            Ty::Variant => At(4),
            Ty::Option(_) => At(5),
            Ty::Enum(_) => At(6),
            Ty::Duration => At(7),
            // A constant goes to a Char up to 32767 and to a Byte up to 255 before a BigInteger.
            Ty::Char | Ty::Byte => match form {
                ArgForm::Number(n) if n <= if *t == Ty::Byte { 255 } else { 32767 } => At(1),
                ArgForm::Constant => Maybe(1),
                _ => At(7),
            },
            _ => Unknown,
        },
        (Ty::BigInteger, _) => match t {
            Ty::BigInteger => At(0),
            Ty::Decimal => At(1),
            Ty::Variant => At(2),
            Ty::Option(_) => At(3),
            Ty::Integer | Ty::Char | Ty::Byte | Ty::Duration => At(4),
            // BC 27 and 28 do not convert it to an enum, BC 29 does.
            Ty::Enum(_) => Maybe(3),
            _ => Unknown,
        },
        (Ty::Decimal, _) => match t {
            Ty::Decimal => At(0),
            Ty::Variant => At(1),
            Ty::Option(_) => At(2),
            Ty::Integer | Ty::BigInteger | Ty::Char | Ty::Byte | Ty::Duration => At(3),
            Ty::Enum(_) => Not,
            _ => Unknown,
        },
        (Ty::Char, _) => match t {
            Ty::Char => At(0),
            Ty::Integer | Ty::BigInteger => At(1),
            Ty::Decimal => At(2),
            Ty::Text(_) | Ty::Code(_) => At(3),
            Ty::Variant => At(4),
            Ty::Option(_) => At(5),
            Ty::Byte | Ty::Duration => At(6),
            Ty::Enum(_) => Not,
            _ => Unknown,
        },
        (Ty::Byte, _) => match t {
            Ty::Byte => At(0),
            Ty::Integer | Ty::BigInteger => At(1),
            Ty::Decimal => At(2),
            Ty::Variant => At(3),
            Ty::Char => At(4),
            Ty::Option(_) => At(5),
            Ty::Duration => At(6),
            Ty::Enum(_) => Not,
            _ => Unknown,
        },
        (Ty::Enum(_), _) => match t {
            Ty::Integer => At(1),
            Ty::Variant => At(4),
            Ty::Option(_) => At(5),
            Ty::Decimal | Ty::Char | Ty::Byte | Ty::Duration => Not,
            // BC 27 and 28 do not convert it to a BigInteger, BC 29 does.
            Ty::BigInteger => Maybe(5),
            _ => Unknown,
        },
        _ => Unknown,
    }
}

/// A type whose order of parameter types is measured.
fn scalar(t: &Ty) -> bool {
    matches!(
        t,
        Ty::Option(_) | Ty::Integer | Ty::BigInteger | Ty::Decimal | Ty::Char | Ty::Byte | Ty::Enum(_)
    )
}

/// A parameter type that takes none of the [`scalar`] arguments (corpus-pr3354:"LANG Overload Order Tests"/Overload_AmongOtherTypes).
fn not_scalar(t: &Ty) -> bool {
    matches!(
        t,
        Ty::Boolean
            | Ty::Date
            | Ty::Time
            | Ty::DateTime
            | Ty::DateFormula
            | Ty::Guid
            | Ty::Record { .. }
            | Ty::Object(..)
            | Ty::List(_)
            | Ty::Dictionary(..)
            | Ty::Array(..)
            | Ty::Builtin(_)
    )
}

fn platform_option(t: &Ty) -> bool {
    use al_builtins::value::{ACTION_MEMBERS, PROMPT_MODE_MEMBERS};
    let Ty::Option(m) = t else { return false };
    m.iter().eq(ACTION_MEMBERS.iter())
        || m.iter().eq(PROMPT_MODE_MEMBERS.iter())
        || *m == crate::types::text_encoding_members()
}
