//! al-runner issue 13049: a namespace segment the AL compiler does not take as a name. Every expectation is the first
//! diagnostic the AL compilers of every supported major gave for that shape (the same code and place on all). The pins are
//! corpus must-not-compile 6600-6611, 6620-6647 and 6650-6673; until they are in the pinned corpus the rule is assumption `keyword-namespace-names`.

use super::*;

/// The first diagnostic of this check's codes in the last of `files`: its code and the text it stands before.
fn first(files: &[&str]) -> Option<(&'static str, String)> {
    let ws = load(files);
    let last = format!("f{}.al", files.len() - 1);
    let src = files[files.len() - 1];
    let mut found: Vec<_> = check_workspace(&ws)
        .into_iter()
        .filter(|d| d.file == last && matches!(d.code, "AL0379" | "AL0107" | "AL0105" | "AL0301" | "AL0104"))
        .collect();
    found.sort_by_key(|d| d.offset);
    let d = found.first()?;
    Some((d.code, src[d.offset..].chars().take(9).collect()))
}

const OWN: &str = "namespace Own.Good;\ntable 50100 \"T\" { fields { field(1; \"No.\"; Code[20]) { } } }\ninterface \"I\" { }\ninterface \"J\" { }\n";

fn hit(code: &'static str, at: &str) -> Option<(&'static str, String)> {
    Some((code, at.to_string()))
}

#[test]
fn a_keyword_or_a_quoted_segment_in_namespace_and_using() {
    for (line, want) in [
        ("namespace Event;", hit("AL0379", "Event; co")),
        ("namespace A.Key.B;", hit("AL0379", "Key.B; co")),
        ("using A.Begin;", hit("AL0379", "Begin; co")),
        ("namespace A.\"Foo\";", hit("AL0379", "\"Foo\"; co")),
        ("using \"Foo Bar\".A;", hit("AL0379", "\"Foo Bar\"")),
        ("namespace A.If.Table.Local;", None),
        ("using System.Text;", None),
    ] {
        assert_eq!(first(&[&format!("{line} codeunit 50101 X {{ }}")]), want, "{line}");
    }
    let ws = load(&[
        "namespace A.\"Foo\".\"Bar\";\ncodeunit 50101 X { }\n",
        "namespace A.Key;\ncodeunit 50102 Y { }\n",
    ]);
    let texts: Vec<String> = check_workspace(&ws)
        .into_iter()
        .filter(|d| d.code == "AL0379")
        .map(|d| d.message)
        .collect();
    let text = |name: &str| {
        format!(
            "The name '{name}' cannot be used as an identifier because it does not comply with the Common Language Specification"
        )
    };
    assert_eq!(texts, [text("\"Foo\""), text("\"Bar\""), text("")]);
}

#[test]
fn a_keyword_segment_of_a_name_outside_code() {
    for shape in [
        "codeunit 50101 X { var R: Record §.\"T\"; }",
        "codeunit 50101 X { procedure P(var R: Record §.\"T\" temporary) begin end; }",
        "codeunit 50101 X { procedure P(): Enum §.\"E\" begin end; }",
        "codeunit 50101 X { trigger OnRun() var R: array[2] of Record §.\"T\"; begin end; }",
        "codeunit 50101 X { var L: Dictionary of [Integer, List of [Interface §.\"I\"]]; }",
        "tableextension 50101 X extends §.\"T\" { }",
        "pagecustomization X customizes §.\"P\" { }",
        "report 50101 X { dataset { dataitem(D; §.\"T\") { } } }",
        "query 50101 X { elements { dataitem(D; §.\"T\") { } } }",
        "xmlport 50101 X { schema { textelement(R) { tableelement(D; §.\"T\") { } } } }",
        "page 50101 X { layout { area(Content) { part(S; §.\"P\") { } } } }",
        "table 50101 X { fields { field(1; E; Enum §.\"E\") { } } }",
    ] {
        for segments in ["Key", "Key.A", "A.Key.B", "A.Key"] {
            let src = shape.replace('§', segments);
            let (code, at) = first(&[OWN, &src]).unwrap_or_else(|| panic!("not refused: {src}"));
            assert_eq!((code, &at[..3]), ("AL0107", "Key"), "{src}");
        }
        for segments in ["A.\"Key\"", "A.If", "Table.Lookup", "A.Event2"] {
            assert_eq!(first(&[OWN, &shape.replace('§', segments)]), None, "{shape} {segments}");
        }
    }
}

#[test]
fn a_keyword_segment_in_a_property() {
    for shape in [
        "page 50101 X { SourceTable = §.\"T\"; }",
        "codeunit 50101 X { TableNo = §.\"T\"; }",
        "codeunit 50101 X { Permissions = tabledata Own.Good.\"T\" = r, tabledata §.\"T\" = r; }",
        "table 50101 X { fields { field(1; A; Code[20]) { TableRelation = §.\"T\".\"No.\" where(\"No.\" = const('A')); } } }",
        "table 50101 X { fields { field(1; A; Code[20]) { TableRelation = if (A = const('A')) §.\"T\"; } } }",
        "table 50101 X { fields { field(1; A; Integer) { FieldClass = FlowField; CalcFormula = count(§.\"T\" where(\"No.\" = const('A'))); } } }",
        "page 50101 X { actions { area(Processing) { action(A) { RunObject = page §.\"P\"; } } } }",
    ] {
        for (word, rejected) in [
            ("Lookup", true),
            ("False", true),
            ("PageExtension", true),
            ("Key", false),
            ("Event", false),
        ] {
            let src = shape.replace('§', &format!("A.{word}"));
            let want = rejected.then(|| ("AL0107", &word[..word.len().min(9)]));
            let got = first(&[OWN, &src]);
            assert_eq!(
                got.as_ref().map(|(c, at)| (*c, &at[..word.len().min(at.len())])),
                want,
                "{src}"
            );
        }
        assert_eq!(
            first(&[OWN, &shape.replace('§', "A.\"Lookup\"")]),
            None,
            "{shape} quoted"
        );
    }
}

#[test]
fn the_first_segment_of_a_list_item_and_a_relation() {
    for (src, want) in [
        (
            "codeunit 50101 X implements Key.\"I\" { }",
            hit("AL0105", "Key.\"I\" {"),
        ),
        (
            "codeunit 50101 X implements Begin.\"I\" { }",
            hit("AL0107", "implement"),
        ),
        (
            "codeunit 50101 X implements Own.Good.\"J\", Key.\"I\" { }",
            hit("AL0105", "Key.\"I\" {"),
        ),
        (
            "codeunit 50101 X implements Own.Good.\"J\", End.\"I\" { }",
            hit("AL0301", ", End.\"I\""),
        ),
        (
            "codeunit 50101 X implements A.Begin.\"I\" { }",
            hit("AL0107", "Begin.\"I\""),
        ),
        ("interface X extends Key.\"I\" { }", hit("AL0105", "Key.\"I\" {")),
        ("interface X extends Var.\"I\" { }", hit("AL0104", "Var.\"I\" {")),
        (
            "interface X extends Own.Good.\"J\", Var.\"I\" { }",
            hit("AL0301", ", Var.\"I\""),
        ),
        (
            "permissionset 50101 X { IncludedPermissionSets = Where.\"P\"; }",
            hit("AL0105", "Where.\"P\""),
        ),
        (
            "table 50101 X { fields { field(1; A; Code[20]) { TableRelation = If.\"T\"; } } }",
            hit("AL0104", ".\"T\"; } }"),
        ),
        (
            "table 50101 X { fields { field(1; A; Code[20]) { TableRelation = if (A = const('A')) If.\"T\" else Own.Good.\"T\"; } } }",
            hit("AL0107", "If.\"T\" el"),
        ),
        (
            "table 50101 X { fields { field(1; A; Code[20]) { TableRelation = if (A = const('A')) Own.Good.\"T\" else If.\"T\"; } } }",
            hit("AL0104", ".\"T\"; } }"),
        ),
    ] {
        assert_eq!(first(&[OWN, src]), want, "{src}");
    }
}

#[test]
fn a_keyword_segment_in_a_subscribers_publisher() {
    let src = |segments: &str| {
        format!(
            "codeunit 50101 X {{ [EventSubscriber(ObjectType::Table, Database::{segments}.\"T\", OnAfterInsertEvent, '', false, false)] local procedure P() begin end; }}"
        )
    };
    assert_eq!(first(&[OWN, &src("And")]), hit("AL0107", "And.\"T\", "));
    assert_eq!(first(&[OWN, &src("A.Exit.B")]), hit("AL0107", "Exit.B.\"T"));
    for accepted in ["A.Key", "A.\"And\"", "Own.Good"] {
        assert_eq!(first(&[OWN, &src(accepted)]), None, "{accepted}");
    }
}

#[test]
fn a_table_named_by_a_keyword_before_a_field() {
    let table = "table 50100 \"Lookup\" { fields { field(1; Code; Code[20]) { } field(2; Amt; Decimal) { } } }\n";
    for shape in [
        "table 50101 X { fields { field(1; A; Code[20]) { TableRelation = §.Code where(Code = const('A')); } } }",
        "table 50101 X { fields { field(1; A; Decimal) { FieldClass = FlowField; CalcFormula = sum(§.Amt); } } }",
    ] {
        let found = first(&[table, &shape.replace('§', "Lookup")]);
        assert_eq!(
            found.map(|(c, at)| (c, at[..7].to_string())),
            hit("AL0107", "Lookup."),
            "{shape}"
        );
        assert_eq!(
            first(&[table, &shape.replace('§', "\"Lookup\"")]),
            None,
            "{shape} quoted"
        );
    }
}
