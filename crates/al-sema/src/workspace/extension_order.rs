//! The order in which BC applies the table extensions of one table, for what the compile joins from them: the texts of a
//! field's `TableRelation` (`members::FieldInfo::relations`). The rule is the run's (`al_ir::app_walk`; its pins are in
//! al-vm `ext_validate_order.rs`), on the dependency lists of the workspace. Entry point: `extensions_in_order`.

use super::Workspace;
use al_ir::app_walk;

impl Workspace {
    /// The extensions of object `table` in the order BC applies them. An extension that changes nothing in question counts
    /// too: its app starts a walk. Records a use of an implied dependency (`implied_use.rs`) for the table's app and the
    /// extensions' when the order rests on one.
    pub(crate) fn extensions_in_order(&self, table: usize) -> Vec<usize> {
        let exts: Vec<app_walk::Extension> = self
            .extensions_of(table)
            .iter()
            .map(|&e| app_walk::Extension {
                object: e,
                app: self.objects[e].app,
                id: self.objects[e].id,
            })
            .collect();
        let keys: Vec<String> = self.apps.iter().map(|a| a.id.to_ascii_lowercase()).collect();
        // The apps each app names, in ascending app id.
        let order = |names: &dyn Fn(usize) -> Vec<String>| {
            let direct: Vec<Vec<usize>> = (0..keys.len())
                .map(|a| {
                    let names = names(a);
                    let named = |b: &usize| *b != a && names.iter().any(|d| d.eq_ignore_ascii_case(&keys[*b]));
                    let mut out: Vec<usize> = (0..keys.len()).filter(named).collect();
                    out.sort_by_key(|&b| &keys[b]);
                    out
                })
                .collect();
            app_walk::extensions_in_order(&keys, |a| &direct[a], &exts)
        };
        let mut answer = order(&|a| self.apps[a].dependencies.clone());
        let mut apps: Vec<usize> = exts.iter().map(|e| e.app).chain([self.objects[table].app]).collect();
        apps.sort_unstable();
        apps.dedup();
        for app in apps {
            answer = self.record_if_differs(app, answer, |_, declared| order(&|a| declared[a].clone()));
        }
        answer
    }
}
