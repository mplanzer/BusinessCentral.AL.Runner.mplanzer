//! Which overloads a call can reach. BC chooses only among those: a procedure that is out of reach does not compete, also
//! when its parameter type is the argument's own (corpus-pr3354:"LANG Overload Order Tests"/Overload_RestrictedOverload_EveryCaller).
//!
//! - `local`: reached by the bare name or `this.` in the object that declares it, not through a variable of that object,
//!   `Rec` or an extension;
//! - `protected`: reached in the object, its extensions and the extensions' own extensions of the same object, through any
//!   receiver, and nowhere else;
//! - `internal`: reached in the app that declares it.
//!
//! Entry point: `Checker::overload_reach`.
use super::*;

/// Whether a call can reach an overload.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub(super) enum Reach {
    Open,
    Hidden,
    /// An `internal` procedure of another app, or a `local` one named in a `with` statement: not measured.
    Unknown,
}

impl Checker<'_> {
    /// How far the call at `node` (the call, or its callee without an argument list) reaches the overload `c`.
    pub(super) fn overload_reach(&self, sc: &Scope, node: &SyntaxNode, c: &Cand) -> Reach {
        let Res::Proc { object, offset } = c.target else {
            return Reach::Open;
        };
        let declared_in = self.ws.object_ast(object);
        let Some(routine) = declared_in
            .routines()
            .find(|r| usize::from(r.syntax().text_range().start()) == offset)
        else {
            return Reach::Unknown;
        };
        let out_of = |outside: bool| if outside { Reach::Hidden } else { Reach::Open };
        if routine.is_local() {
            return match object == sc.oi && named_without_receiver(node) {
                true if !sc.withs.is_empty() => Reach::Unknown,
                own => out_of(!own),
            };
        }
        if routine.is_protected() {
            return out_of(self.extended_or_self(object) != self.extended_or_self(sc.oi));
        }
        match self.ws.objects[object].app == self.ws.objects[sc.oi].app {
            false if routine.is_internal() => Reach::Unknown,
            _ => Reach::Open,
        }
    }

    /// The object that the extension object `i` extends, else `i` itself.
    fn extended_or_self(&self, i: usize) -> usize {
        let o = &self.ws.objects[i];
        let base = match o.kind {
            ObjKind::TableExtension => ObjKind::Table,
            ObjKind::PageExtension => ObjKind::Page,
            ObjKind::ReportExtension => ObjKind::Report,
            _ => return i,
        };
        let Some(name) = &o.extends else { return i };
        match self.ws.resolve_ref(o.file, base, name) {
            Resolution::Found(b) => b,
            _ => i,
        }
    }
}

/// `Name(..)` or `this.Name(..)`.
fn named_without_receiver(node: &SyntaxNode) -> bool {
    let callee = match node.kind() {
        SyntaxKind::CallExpr => node.children().next(),
        _ => Some(node.clone()),
    };
    callee.is_some_and(|c| match c.kind() {
        SyntaxKind::MemberExpr => c.children().next().is_some_and(|r| is_this_keyword(&r)),
        _ => true,
    })
}
