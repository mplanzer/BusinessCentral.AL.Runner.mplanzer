//! Whether the code of an object stands in the implicit `with Rec do`: the app's feature `NoImplicitWith` switches it off,
//! and `#pragma implicitwith disable`, `enable` or `restore` before the object changes that.
//!
//! Measured with the compiler of BC 28.5 by its warning AL0604: the last of these directives before the object counts, one
//! inside the object counts from the next object on, `restore` is the app's own setting, and upper and lower case and
//! blanks do not matter. One in an inactive branch of `#if` does not count (corpus-pr3358:"LT ImplIf Tests"); the
//! preprocessor makes it disabled text.
//!
//! Entry points: `Workspace::set_no_implicit_with`, `Workspace::implicit_with`.
use super::Workspace;
use al_syntax::{SyntaxKind, SyntaxNode};

impl Workspace {
    /// Sets whether each app whose manifest the caller read has the feature `NoImplicitWith`: (app id, value).
    pub fn set_no_implicit_with(&mut self, apps: Vec<(String, bool)>) {
        self.no_implicit_with = apps;
    }

    /// Whether object `oi` has the implicit `with`; `None` when the manifest of its app was not read.
    pub(crate) fn implicit_with(&self, oi: usize) -> Option<bool> {
        let id = &self.apps[self.objects[oi].app].id;
        let (_, off) = (self.no_implicit_with.iter()).find(|(app, _)| app.eq_ignore_ascii_case(id))?;
        Some(pragma_before(self.object_ast(oi).syntax()).unwrap_or(!off))
    }
}

/// What the last `#pragma implicitwith` before `object` in its file says; `None` without one and after `restore`.
fn pragma_before(object: &SyntaxNode) -> Option<bool> {
    let first = object.first_token()?;
    std::iter::successors(first.prev_token(), |t| t.prev_token())
        .filter(|t| t.kind() == SyntaxKind::Directive)
        .find_map(|t| setting(t.text()))
        .flatten()
}

/// `Some(None)` for `restore`; `None` for any other directive.
fn setting(directive: &str) -> Option<Option<bool>> {
    let text = directive.trim_start_matches('#').to_ascii_lowercase();
    let mut words = text.split_whitespace();
    if (words.next(), words.next()) != (Some("pragma"), Some("implicitwith")) {
        return None;
    }
    match words.next()? {
        "disable" => Some(Some(false)),
        "enable" => Some(Some(true)),
        "restore" => Some(None),
        _ => None,
    }
}

#[cfg(test)]
mod tests {
    use crate::workspace::{AppSource, Workspace};

    /// The cells measured with the compiler, in their order in one file; the last one has a pragma in an inactive branch.
    const OBJECTS: &str = "
table 1 T0 { }
#pragma implicitwith disable
table 2 T1 {
#pragma implicitwith restore
 fields { } }
table 3 T2 {
#pragma implicitwith disable
 fields { } }
table 4 T3 { }
#pragma implicitwith enable
table 5 T4 { }
#pragma implicitwith restore
table 6 T5 { }
#  PRAGMA  ImplicitWith  DISABLE // note
table 7 T6 { }
#pragma warning disable AL0001
table 8 T7 { }
#if NOT_DEFINED
#pragma implicitwith enable
#else
#region A
#endregion
#endif
table 9 T8 { }
";

    #[test]
    fn the_last_pragma_before_the_object_decides_else_the_feature() {
        let load = |manifest: Option<bool>| {
            let app = AppSource {
                id: "a".into(),
                name: "A".into(),
                dependencies: Vec::new(),
                files: vec![("a.al".into(), OBJECTS.into())],
            };
            let mut ws = Workspace::load(vec![app], &Default::default());
            ws.set_no_implicit_with(manifest.map(|off| ("A".to_string(), off)).into_iter().collect());
            (0..9).map(|oi| ws.implicit_with(oi)).collect::<Vec<_>>()
        };
        let on = [true, false, true, false, true, true, false, false, false];
        assert_eq!(load(Some(false)), on.map(Some));
        let feature = [false, false, false, false, true, false, false, false, false];
        assert_eq!(load(Some(true)), feature.map(Some));
        assert_eq!(load(None), [None; 9]);
    }
}
