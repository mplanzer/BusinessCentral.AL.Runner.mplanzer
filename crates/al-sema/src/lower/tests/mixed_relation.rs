//! `mixed_relation.rs`: each measured mix is pinned for Validate, one changed fact makes it assumed, and the extensions' arms
//! stand in the order BC applies the extensions.
use super::lower_src;
use al_ir::RelationMix::{Assumed, Pinned, ValidatePinned};

const COND: &str = "if (Kind = const(X)) A";

/// The field `Ref` of `Line`, with the relations that the extensions set.
fn lowered(field: &str, extensions: &[(u32, &str)]) -> al_ir::Field {
    let mut src = format!(
        "enum 50100 Kinds {{ value(0; X) {{ }} value(1; Y) {{ }} }} \
         table 50101 A {{ fields {{ field(1; K; Code[20]) {{ }} field(2; Flag; Boolean) {{ }} }} keys {{ key(PK; K) {{ }} }} }} \
         table 50102 B {{ fields {{ field(1; K; Code[20]) {{ }} field(2; Flag; Boolean) {{ }} }} keys {{ key(PK; K) {{ }} }} }} \
         table 50103 Line {{ fields {{ field(1; Id; Integer) {{ }} field(2; Kind; Option) {{ OptionMembers = X,Y,Z; }} \
         field(3; EnumKind; Enum Kinds) {{ }} field(4; Num; Integer) {{ }} \
         field(5; FilterKind; Option) {{ FieldClass = FlowFilter; OptionMembers = X,Y,Z; }} {field} }} \
         keys {{ key(PK; Id) {{ }} }} }}"
    );
    for (id, relation) in extensions {
        src.push_str(&format!(
            " tableextension {id} Ext{id} extends Line {{ fields {{ modify(Ref) {{ TableRelation = {relation}; }} }} }}"
        ));
    }
    let (_, l) = lower_src(&src);
    let line = l.program.objects.iter().find(|o| o.name == "Line").expect("compiled");
    let fields = &line.table.as_ref().expect("a table").fields;
    fields.iter().find(|f| f.name == "Ref").expect("the field").clone()
}

fn mix(field: &str, extensions: &[(u32, &str)]) -> al_ir::RelationMix {
    let f = lowered(field, extensions);
    assert!(
        !(f.relation_arms.is_empty() && f.relation_runtime.is_empty()),
        "no arms"
    );
    f.relation_join.mix
}

fn code(relation: &str) -> String {
    format!("field(10; Ref; Code[20]) {{ TableRelation = {relation}; }}")
}

#[test]
fn the_measured_mixes_are_pinned_for_validate() {
    assert_eq!(mix(&code(COND), &[(50110, "B")]), ValidatePinned);
    assert_eq!(mix(&code(COND), &[(50110, "B"), (50111, "A")]), ValidatePinned);
    let with_else = "if (Kind = const(X)) A else B";
    assert_eq!(
        mix(&code(with_else), &[(50110, "if (Kind = const(Z)) A")]),
        ValidatePinned
    );
    assert_eq!(mix(&code("A"), &[(50110, with_else)]), ValidatePinned);
}

#[test]
fn another_mix_or_order_is_assumed() {
    assert_eq!(mix(&code("A"), &[(50110, COND)]), Assumed);
    assert_eq!(mix(&code(COND), &[(50110, "if (Kind = const(Y)) B else A")]), Assumed);
    assert_eq!(mix(&code(COND), &[(50110, COND), (50111, "B")]), Assumed);
    assert_eq!(mix(&code(COND), &[(50110, "B"), (50111, COND)]), Assumed);
    // The order in the file is not the order of the object ids.
    assert_eq!(mix(&code(COND), &[(50111, "B"), (50110, "A")]), Assumed);
    // Not mixed.
    assert_eq!(mix(&code(COND), &[(50110, "if (Kind = const(Y)) B")]), Pinned);
    assert_eq!(mix(&code("A"), &[(50110, "B")]), Pinned);
}

#[test]
fn an_unread_text_leaves_no_arms() {
    let f = lowered(&code(COND), &[(50110, "if (Nope = const(X)) B")]);
    assert!(f.relation_arms.is_empty() && f.relation_runtime.is_empty());
    assert_eq!(f.relation_by_text.len(), 1);
}

#[test]
fn an_arm_of_another_form_is_assumed() {
    for relation in ["B where(Flag = const(true))", "B.K"] {
        assert_eq!(mix(&code(COND), &[(50110, relation)]), Assumed, "{relation}");
    }
    for condition in [
        "Kind = filter(X)",
        "EnumKind = const(X)",
        "Num = const(1)",
        "FilterKind = const(X)",
        "Kind = const(X), Num = const(1)",
    ] {
        let relation = format!("if ({condition}) A");
        assert_eq!(mix(&code(&relation), &[(50110, "B")]), Assumed, "{relation}");
    }
}

#[test]
fn a_field_of_another_kind_is_assumed_or_has_no_arms() {
    let relation = format!("TableRelation = {COND};");
    let text = format!("field(10; Ref; Text[20]) {{ {relation} }}");
    assert_eq!(mix(&text, &[(50110, "B")]), Assumed);
    for field in [
        format!("field(10; Ref; Integer) {{ {relation} }}"),
        format!("field(10; Ref; Code[20]) {{ FieldClass = FlowFilter; {relation} }}"),
    ] {
        let f = lowered(&field, &[(50110, "B")]);
        assert!(f.relation_arms.is_empty() && f.relation_runtime.is_empty(), "{field}");
        assert_eq!(f.relation_by_text.len(), 2, "{field}");
    }
    // No relation of its own: the first extension's stands first.
    assert_eq!(
        mix("field(10; Ref; Code[20]) { }", &[(50110, COND), (50111, "B")]),
        Assumed
    );
}

/// The lower object id comes first, wherever it stands in the file, and each arm knows its place in the file's order.
#[test]
fn the_extensions_stand_in_the_order_of_their_ids() {
    let f = lowered("field(10; Ref; Code[20]) { }", &[(50111, "B"), (50110, "A")]);
    let tables: Vec<&str> = f.relation_arms.iter().map(|a| a.table_name.as_str()).collect();
    assert_eq!(tables, ["A", "B"]);
    assert_eq!(
        (f.relation_join.listed_at, f.relation_join.first_text_moved),
        (vec![1, 0], true)
    );
    let f = lowered(&code(COND), &[(50111, COND), (50110, "if (Kind = const(Y)) B")]);
    assert_eq!(
        (f.relation_join.listed_at, f.relation_join.first_text_moved),
        (vec![0, 2, 1], false)
    );
    let f = lowered("field(10; Ref; Code[20]) { }", &[(50110, "A"), (50111, "B")]);
    assert!(f.relation_join.listed_at.is_empty());
}
