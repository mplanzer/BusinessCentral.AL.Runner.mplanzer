//! The arms of a `TableRelation` that `modify` blocks of table extensions set beside the field's own or each other's.
//!
//! The arms stand in order, the table's own first and then each extension's in the order BC applies the extensions
//! (`FieldInfo::relations`), and the first one whose condition holds decides, an arm without a condition always
//! (corpus:"Test TableExt Field Relation", the PYD_ModifyTableRelation_ cells). `ir::Field::relation_join` says what of that
//! the corpus pins; the readers mark the rest (al-vm `relations.rs`, `rename.rs`).
//! A relation with a text that cannot be read has no arms. A rename gets the arms of its other texts
//! (`ir::Field::relation_by_text`): it only asks which rows an arm could reach.
//! Entry points: `joined_relation`, `relation_arms_by_text`.
use super::*;
use ir::{RelationJoin, RelationMix};

/// Per text of `relations` its place when the extensions stand in the order of the object list (ascending index, the
/// field's own text first); empty when they do.
fn listed_places(relations: &[(String, Option<usize>)]) -> Vec<usize> {
    if relations.is_sorted_by_key(|(_, e)| *e) {
        return Vec::new();
    }
    let before = |e: &Option<usize>| relations.iter().filter(|(_, o)| o < e).count();
    relations.iter().map(|(_, e)| before(e)).collect()
}

/// What one `TableRelation` text ends in.
#[derive(Clone, Copy)]
enum Ends {
    /// `T`: one arm without a condition.
    Plain,
    /// `if (..) T` and `if (..) T else if (..) U`.
    Condition,
    /// `if (..) T else U`.
    Else,
}

impl Ends {
    fn of(arms: &[ir::RelationArm]) -> Option<Ends> {
        let last = arms.last()?;
        Some(match (arms.len(), last.conditions.is_empty()) {
            (_, false) => Ends::Condition,
            (1, true) => Ends::Plain,
            (_, true) => Ends::Else,
        })
    }
}

/// The mixes the corpus measures for a Validate, the table's own text first:
/// - a condition, then one text without (corpus:"Test TableExt Field Relation"/PYD_ModifyTableRelation_BaseConditional_ExtUnconditional_XY,
///   corpus:"Test TableExt Field Relation"/PYD_ModifyTableRelation_BaseConditional_ExtUnconditional_Z), or two
///   (corpus:"Test TableExt Field Relation"/PYD_ModifyTableRelation_TwoExtensions_Unconditional_XY,
///   corpus:"Test TableExt Field Relation"/PYD_ModifyTableRelation_TwoExtensions_Unconditional_Z);
/// - an else arm, then a condition (corpus:"Test TableExt Field Relation"/PYD_ModifyTableRelation_BaseElseArm_ExtConditional_XY,
///   corpus:"Test TableExt Field Relation"/PYD_ModifyTableRelation_BaseElseArm_ExtConditional_Z);
/// - no condition, then an else arm (corpus:"Test TableExt Field Relation"/PYD_ModifyTableRelation_BaseUnconditional_ExtElseArm_XY,
///   corpus:"Test TableExt Field Relation"/PYD_ModifyTableRelation_BaseUnconditional_ExtElseArm_Z).
fn measured_mix(texts: &[Ends]) -> bool {
    matches!(
        texts,
        [Ends::Condition, Ends::Plain]
            | [Ends::Condition, Ends::Plain, Ends::Plain]
            | [Ends::Else, Ends::Condition]
            | [Ends::Plain, Ends::Else]
    )
}

impl Lowerer<'_> {
    /// The arms of a field whose relation several texts set, and how they were joined. Pinned when every relation is one
    /// unconditional arm (the first decides,
    /// corpus:"Test TableExt Field Relation"/TableExt_ModifyTableRelation_Unconditional_ValidateUsesWhichTable) or every arm
    /// has a condition (corpus:"Test TableExt Field Relation"/TableExt_ModifyTableRelation_Conditional_ValidatePerCondition),
    /// the extensions in the order of the object list. No arms when one text has none (`relation_arms_of`), and for an
    /// assumed mix on a field of a kind that is not measured.
    pub(super) fn joined_relation(
        &self,
        oi: usize,
        f: &crate::members::FieldInfo,
        with_filters: bool,
    ) -> (Vec<ir::RelationArm>, RelationJoin) {
        let parts: Vec<Vec<ir::RelationArm>> = f
            .relation_texts()
            .map(|(text, scope)| self.relation_arms_of(oi, with_filters, text, scope))
            .collect();
        let listed = listed_places(&f.relations);
        let mut join = RelationJoin {
            first_text_moved: (listed.iter().position(|&p| p == 0))
                .is_some_and(|t| f.relations[t].0 != f.relations[0].0),
            ..Default::default()
        };
        if parts.iter().any(Vec::is_empty) {
            return (Vec::new(), join);
        }
        let plain = |p: &Vec<ir::RelationArm>| p.len() == 1 && p[0].conditions.is_empty();
        let all_conditional = parts.iter().flatten().all(|a| !a.conditions.is_empty());
        join.mix = if all_conditional || parts.iter().all(plain) {
            RelationMix::Pinned
        } else if listed.is_empty() && self.mix_as_measured(oi, f, &parts) {
            RelationMix::ValidatePinned
        } else {
            // Measured on a stored Code or Text field (corpus PR 3357); a mix on another field has no arms.
            let stored = f.class == crate::members::FieldClass::Normal;
            if !(stored && matches!(f.ty, Ty::Code(_) | Ty::Text(_))) {
                return (Vec::new(), join);
            }
            RelationMix::Assumed
        };
        // The first place of each text's arms in the order of the object list.
        let start = |text: usize| -> usize {
            (0..parts.len())
                .filter(|&o| listed[o] < listed[text])
                .map(|o| parts[o].len())
                .sum()
        };
        join.listed_at = (0..listed.len())
            .flat_map(|t| (0..parts[t].len()).map(move |k| (t, k)))
            .map(|(t, k)| (start(t) + k) as u32)
            .collect();
        (parts.into_iter().flatten().collect(), join)
    }

    /// Whether the relation texts of field `f` of table `oi`, with the arms `parts`, are one of the measured mixes.
    fn mix_as_measured(&self, oi: usize, f: &crate::members::FieldInfo, parts: &[Vec<ir::RelationArm>]) -> bool {
        let ends: Option<Vec<Ends>> = parts.iter().map(|p| Ends::of(p)).collect();
        self.declared_as_measured(oi, f)
            && ends.is_some_and(|e| measured_mix(&e))
            && parts.iter().flatten().all(|a| self.arm_as_measured(oi, a))
    }

    /// The arms of every text of field `f` of table `oi` that is readable alone, when several set its relation.
    pub(super) fn relation_arms_by_text(&self, oi: usize, f: &crate::members::FieldInfo) -> Vec<ir::RelationArm> {
        let texts: Vec<_> = f.relation_texts().collect();
        if texts.len() < 2 {
            return Vec::new();
        }
        let arms_of = |&(text, scope): &(&str, Option<usize>)| {
            let arms = self.relation_arms_of(oi, false, text, scope);
            if arms.is_empty() {
                self.relation_arms_of(oi, true, text, scope)
            } else {
                arms
            }
        };
        texts.iter().flat_map(arms_of).collect()
    }

    /// A Code field with a value, declared by the table itself with a relation of its own, which extensions of the table's
    /// app change (corpus:table:"LT PYD Rel Base").
    fn declared_as_measured(&self, oi: usize, f: &crate::members::FieldInfo) -> bool {
        let Some(((_, None), modifies)) = f.relations.split_first() else {
            return false;
        };
        let Some(extensions) = modifies.iter().map(|(_, e)| *e).collect::<Option<Vec<usize>>>() else {
            return false;
        };
        f.declared_in == Some(oi)
            && f.class == crate::members::FieldClass::Normal
            && matches!(f.ty, Ty::Code(_))
            && extensions
                .iter()
                .all(|&e| self.ws.objects[e].app == self.ws.objects[oi].app)
    }

    /// An arm that names a table of the app of table `oi` alone, without where(), under no condition or one
    /// `Field = const(Member)` on an Option field with a value.
    fn arm_as_measured(&self, oi: usize, arm: &ir::RelationArm) -> bool {
        let same_app = arm
            .table
            .is_some_and(|t| self.ws.objects[t].app == self.ws.objects[oi].app);
        let condition = match arm.conditions.as_slice() {
            [] => true,
            [c] => {
                let field = &self.members[oi].fields[c.field];
                !c.filter
                    && c.assumes.is_none()
                    && matches!(field.ty, Ty::Option(_))
                    && field.class == crate::members::FieldClass::Normal
            }
            _ => false,
        };
        same_app
            && condition
            && arm.field.is_none()
            && arm.assumes.is_empty()
            && arm.wheres.as_ref().is_some_and(Vec::is_empty)
    }
}
