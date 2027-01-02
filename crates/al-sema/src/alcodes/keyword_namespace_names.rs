//! AL0379, AL0107, AL0105, AL0301 and AL0104 for a namespace segment the AL compiler does not take as a name
//! (`namespace Probe.Event;`, `using Probe.Key;`, `Record Probe.Key."My Table"`; al-runner issue 13049).
//!
//! A file holds a namespace name in four kinds of place, and each has its own words:
//!
//! - `namespace` and `using`: AL0379 for the words of [`PARAM_NAME_KEYWORDS`], and for every quoted segment
//!   (`namespace "Foo";`), which names the segment with its quotes.
//! - A name outside code: an object type of a variable, parameter, return value or element type, the target of `extends`,
//!   `implements` and `customizes`, the object argument of the sections of [`ARGUMENTS`], a table field's enum. AL0107 for
//!   the same words; a quoted segment compiles.
//! - A property that names an object ([`PROPERTIES`]): AL0107 for the 15 words of [`PROPERTY_KEYWORDS`]; a quoted segment
//!   compiles. On an owner that cannot have the property, or cannot change it
//!   in a `modify`, the compiler can name the property instead (AL0124, AL0246); the code does not compile either way.
//! - The publisher of an `[EventSubscriber]` (`Database::Ns.X."T"`): AL0107 for the words rejected as a member in code
//!   ([`MEMBER_KEYWORDS`]); a quoted segment compiles.
//!
//! The first segment of `implements`, of an interface's `extends` and of a permission set list, and an `if` that starts a
//! table relation's name, give other first diagnostics ([`head`]). A segment in code (`Database::Ns.If."T"`) belongs to
//! `keyword_member_names.rs`. The object name after the last `.` is not judged here;
//! a table before a field in a TableRelation or CalcFormula (`Lookup.Code`, `sum(Lookup.Amt)`) is, because the compiler
//! rejects the same 15 words there with the same first diagnostic (case 6611).
//!
//! Measured with the AL compilers of every supported major, which agree: the 176 words of the compiler's keyword table,
//! each as the only, first, middle and last segment, unquoted and quoted, in about 125 places. Must-not-compile
//! 6600-6614, 6620-6647 and 6650-6673 of the corpus branch `13049-namespace-keywords` have every rejected word in every
//! place, and one word at every position; until they are pinned the rule is assumption `keyword-namespace-names`, and
//! `keyword-namespace-names-other-positions` has the combinations without a case.
//! alc's recovery after the first diagnostic is not reproduced: one diagnostic per name, and one per
//! quoted segment of a `namespace` or `using` line.

use super::keyword_member_names::MEMBER_KEYWORDS;
use super::{IDENTIFIER_EXPECTED, PARAM_NAME_KEYWORDS, push};
use crate::workspace::{AppKind, Diagnostic, ObjKind, Workspace};
use al_builtins::assumptions::Assumption;
use al_syntax::{SyntaxKind, SyntaxNode, SyntaxToken, ast};

/// A compile refusal ends before any test runs, so it carries no flagged-pass mark; the entries are named here so that
/// deleting one at the pin names this check.
const _: Assumption = Assumption::KeywordNamespaceNames;
const _: Assumption = Assumption::KeywordNamespaceNamesOtherPositions;

/// The words rejected as a segment in a property's object name.
pub(super) const PROPERTY_KEYWORDS: &[&str] = &[
    "ascending",
    "const",
    "descending",
    "else",
    "exist",
    "false",
    "if",
    "lookup",
    "pageextension",
    "profileextension",
    "sorting",
    "tableextension",
    "true",
    "upperlimit",
    "where",
];

/// The properties whose value names an object (lower case).
const PROPERTIES: &[&str] = &[
    "accessbypermission",
    "calcformula",
    "cardpageid",
    "defaultimplementation",
    "drilldownpageid",
    "excludedpermissionsets",
    "implementation",
    "includedpermissionsets",
    "lookuppageid",
    "permissions",
    "rolecenter",
    "runobject",
    "sourcetable",
    "tableno",
    "tablerelation",
    "unknownvalueimplementation",
];

/// The sections with an object name among their `;`-separated arguments, and its place.
const ARGUMENTS: &[(&str, usize)] = &[("dataitem", 1), ("tableelement", 1), ("part", 1), ("usercontrol", 1)];

/// A diagnostic and its offset.
type Found = (&'static str, String, usize);

/// What a name is the operand of, which decides the first diagnostic of its first segment.
#[derive(Clone, Copy, PartialEq, Eq)]
enum Role {
    /// Every segment gives AL0107.
    Name,
    /// An item of an `implements` list.
    Implements,
    /// An item of an interface's `extends` list.
    InterfaceExtends,
    /// An item of IncludedPermissionSets or ExcludedPermissionSets.
    PermissionSets,
    /// The table of a TableRelation.
    TableRelation,
}

/// The diagnostics of the `namespace` and `using` lines of every file of the workspace's own apps that holds an object
/// from `first` on, in file order.
pub(super) fn check_files(ws: &Workspace, first: usize, out: &mut Vec<Diagnostic>) {
    let files: std::collections::BTreeSet<usize> = ws.objects[first..]
        .iter()
        .filter(|o| ws.kinds[o.app] != AppKind::Dependency)
        .map(|o| o.file)
        .collect();
    for file in files {
        let root = SyntaxNode::new_root(ws.green(file));
        for line in root
            .children()
            .filter(|n| matches!(n.kind(), SyntaxKind::NamespaceDecl | SyntaxKind::UsingDecl))
        {
            for segment in significant(&line).iter().skip(1) {
                let keyword = segment.kind() == SyntaxKind::Ident && listed(PARAM_NAME_KEYWORDS, segment);
                if !keyword && segment.kind() != SyntaxKind::QuotedIdent {
                    continue;
                }
                let name = if keyword { "" } else { segment.text() };
                let message = format!(
                    "The name '{name}' cannot be used as an identifier because it does not comply with the Common Language Specification"
                );
                push(out, ws, file, start(segment), "AL0379", message);
                // The name ends at the word; alc reads on after a quoted segment.
                if keyword {
                    break;
                }
            }
        }
    }
}

/// The diagnostics of the names outside code in object `oi`: its header, its type references `types`, its sections'
/// arguments and its properties.
pub(super) fn check(ws: &Workspace, oi: usize, obj: &ast::Object, types: &[SyntaxNode], out: &mut Vec<Diagnostic>) {
    let file = ws.objects[oi].file;
    let mut found = Vec::new();
    header(obj, &mut found);
    for ty in types {
        let own: Vec<SyntaxToken> = ty.children_with_tokens().filter_map(|e| e.into_token()).collect();
        name(&without_trivia(own), PARAM_NAME_KEYWORDS, Role::Name, None, &mut found);
    }
    for node in ast::find_nodes(
        obj.syntax(),
        |k| matches!(k, SyntaxKind::Section | SyntaxKind::Property | SyntaxKind::Attribute),
        |k| !matches!(k, SyntaxKind::Block | SyntaxKind::VarSection),
    ) {
        if let Some(section) = ast::Section::cast(node.clone()) {
            argument(ws.objects[oi].kind, &section, &mut found);
        } else if let Some(p) = ast::Property::cast(node.clone()) {
            property(&p, &mut found);
        } else if let Some(a) = ast::Attribute::cast(node)
            && a.name().eq_ignore_ascii_case("EventSubscriber")
        {
            for arg in significant(a.syntax()).split(|t| t.kind() == SyntaxKind::Comma) {
                name(arg, &MEMBER_KEYWORDS, Role::Name, None, &mut found);
            }
        }
    }
    for (code, message, at) in found {
        // The text the workspace spliced in is not the author's.
        if !ws.is_synthetic_at(file, at) {
            push(out, ws, file, at, code, message);
        }
    }
}

/// The names after `extends`, `implements` and `customizes` in the object's header.
fn header(obj: &ast::Object, found: &mut Vec<Found>) {
    let own: Vec<SyntaxToken> = obj
        .syntax()
        .children_with_tokens()
        .filter_map(|e| e.into_token())
        .collect();
    let toks = without_trivia(own);
    let interface = obj.kind() == "interface";
    // The object's own name can be such a word; the clauses start after it, at a word that no `.` precedes.
    let clause = |i: usize| {
        let word = |w: &str| toks[i].kind() == SyntaxKind::Ident && toks[i].text().eq_ignore_ascii_case(w);
        let free = i > 1
            && toks[i - 1].kind() != SyntaxKind::Dot
            && toks.get(i + 1).is_some_and(|t| t.kind() != SyntaxKind::Dot);
        match () {
            () if !free => None,
            () if word("implements") => Some(Role::Implements),
            () if word("extends") && interface => Some(Role::InterfaceExtends),
            () if word("extends") || word("customizes") => Some(Role::Name),
            () => None,
        }
    };
    let starts: Vec<(usize, Role)> = (0..toks.len()).filter_map(|i| clause(i).map(|r| (i, r))).collect();
    for (n, &(at, role)) in starts.iter().enumerate() {
        let end = starts.get(n + 1).map_or(toks.len(), |s| s.0);
        let mut before = &toks[at];
        for item in toks[at + 1..end].split_inclusive(|t| t.kind() == SyntaxKind::Comma) {
            name(item, PARAM_NAME_KEYWORDS, role, Some(before), found);
            before = item.last().unwrap_or(before);
        }
    }
}

/// The object name among the arguments of `section`.
fn argument(kind: ObjKind, section: &ast::Section, found: &mut Vec<Found>) {
    let keyword = section.name().to_ascii_lowercase();
    let table = matches!(kind, ObjKind::Table | ObjKind::TableExtension);
    let place = match ARGUMENTS.iter().find(|(k, _)| *k == keyword) {
        Some(&(_, at)) => at,
        None if table && keyword == "field" => 2,
        None => return,
    };
    let Some(args) = section
        .syntax()
        .children()
        .find(|n| n.kind() == SyntaxKind::SectionArgs)
    else {
        return;
    };
    let toks = significant(&args);
    if let Some(arg) = toks.split(|t| t.kind() == SyntaxKind::Semicolon).nth(place) {
        name(arg, PARAM_NAME_KEYWORDS, Role::Name, None, found);
    }
}

/// The object names in the value of a property of [`PROPERTIES`]. The conditions of a relation or formula
/// (`where(..)`, `if (..)`) hold field names and values and are not judged.
fn property(p: &ast::Property, found: &mut Vec<Found>) {
    let property = p.name().to_ascii_lowercase();
    // In the `modify` of an action the compilers read these two properties only; a report extension's request page with
    // another one there compiles, whatever its value names.
    let read = matches!(property.as_str(), "accessbypermission" | "runobject") || !in_action_modify(p);
    if !PROPERTIES.contains(&property.as_str()) || !read {
        return;
    }
    let Some(value) = p.syntax().children().find(|n| n.kind() == SyntaxKind::PropertyValue) else {
        return;
    };
    let role = match property.as_str() {
        "includedpermissionsets" | "excludedpermissionsets" => Role::PermissionSets,
        "tablerelation" => Role::TableRelation,
        _ => Role::Name,
    };
    // A formula's table stands in the parentheses of its method.
    let depth_of_names = usize::from(property == "calcformula");
    let toks = significant(&value);
    let in_name = |t: &SyntaxToken| matches!(t.kind(), SyntaxKind::Ident | SyntaxKind::QuotedIdent | SyntaxKind::Dot);
    let (mut depth, mut from) = (0usize, 0usize);
    for (i, t) in toks.iter().enumerate() {
        match t.kind() {
            SyntaxKind::LParen => depth += 1,
            SyntaxKind::RParen => depth = depth.saturating_sub(1),
            _ => {}
        }
        // Two names in a row (`tabledata Ns."T"`, `else Ns."T"`) are two names.
        let goes_on = toks
            .get(i + 1)
            .is_some_and(|n| in_name(t) && in_name(n) && (t.kind() == SyntaxKind::Dot || n.kind() == SyntaxKind::Dot));
        if goes_on {
            continue;
        }
        if depth == depth_of_names {
            let before = from.checked_sub(1).map(|b| &toks[b]);
            name(&toks[from..=i], PROPERTY_KEYWORDS, role, before, found);
        }
        from = i + 1;
    }
}

/// Whether `p` stands in a `modify` of an `actions` section.
fn in_action_modify(p: &ast::Property) -> bool {
    let sections = p.syntax().ancestors().filter_map(ast::Section::cast);
    let names: Vec<String> = sections.take(2).map(|s| s.name().to_ascii_lowercase()).collect();
    names == ["modify", "actions"]
}

/// The diagnostic of the first segment of `toks` (a name and what stands around it) that is one of `words`: a word
/// before a `.`. `before` is the token before the name, where the first diagnostic of a list item can stand.
fn name(toks: &[SyntaxToken], words: &[&str], role: Role, before: Option<&SyntaxToken>, found: &mut Vec<Found>) {
    let segment = toks
        .windows(2)
        .position(|w| w[0].kind() == SyntaxKind::Ident && w[1].kind() == SyntaxKind::Dot && listed(words, &w[0]));
    if let Some(i) = segment {
        let special = if i == 0 { head(role, &toks[0], before) } else { None };
        found.push(special.unwrap_or_else(|| ("AL0107", IDENTIFIER_EXPECTED.to_string(), start(&toks[i]))));
    }
}

/// The first diagnostic of a first segment where it is not AL0107 at the word.
fn head(role: Role, word: &SyntaxToken, before: Option<&SyntaxToken>) -> Option<Found> {
    let lower = word.text().to_ascii_lowercase();
    let ends_list = matches!(lower.as_str(), "begin" | "end" | "var");
    let keyword = || {
        let message = format!("Syntax error, identifier expected; '{lower}' is a keyword");
        ("AL0105", message, start(word))
    };
    match role {
        Role::Name => None,
        Role::PermissionSets => Some(keyword()),
        // After a condition (`if (..) If."T"`) the word is read as the table's name.
        Role::TableRelation if before.is_some_and(|b| b.kind() == SyntaxKind::RParen) => None,
        Role::TableRelation => (lower == "if").then(|| {
            let end = word.text_range().end().into();
            ("AL0104", "Syntax error, '(' expected".to_string(), end)
        }),
        Role::Implements | Role::InterfaceExtends if !ends_list => Some(keyword()),
        Role::Implements | Role::InterfaceExtends => {
            let before = before?;
            Some(if before.kind() == SyntaxKind::Comma {
                let message = "A list must end with a member; not a separator ,.";
                ("AL0301", message.to_string(), start(before))
            } else if role == Role::Implements {
                ("AL0107", IDENTIFIER_EXPECTED.to_string(), start(before))
            } else {
                ("AL0104", "Syntax error, '{' expected".to_string(), start(word))
            })
        }
    }
}

fn listed(words: &[&str], t: &SyntaxToken) -> bool {
    words.contains(&t.text().to_ascii_lowercase().as_str())
}

fn start(t: &SyntaxToken) -> usize {
    t.text_range().start().into()
}

fn significant(n: &SyntaxNode) -> Vec<SyntaxToken> {
    without_trivia(n.descendants_with_tokens().filter_map(|e| e.into_token()).collect())
}

fn without_trivia(toks: Vec<SyntaxToken>) -> Vec<SyntaxToken> {
    toks.into_iter().filter(|t| !t.kind().is_trivia()).collect()
}
