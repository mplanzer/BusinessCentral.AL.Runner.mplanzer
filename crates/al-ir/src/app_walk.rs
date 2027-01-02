//! The order in which BC goes through the apps of a program and through the table extensions of one table.
//!
//! One rule for the run (al-vm `app_graph.rs`, `dispatch.rs`, `ext_validate_order.rs`) and the compile (al-sema
//! `workspace/extension_order.rs`), which hold the dependency edges in graphs of their own. The pins are cited there.
//! Entry points: `dependency_walk`, `extensions_in_order`.

/// The apps reached by a depth-first walk from `roots`, in the order the walk leaves them: each app's dependencies before it
/// (`direct`, ascending app id), the roots in the order given. An app is placed once.
pub fn dependency_walk<'g>(apps: usize, direct: impl Fn(usize) -> &'g [usize], roots: &[usize]) -> Vec<usize> {
    let mut placed = vec![false; apps];
    let mut entered = vec![false; apps];
    let mut out = Vec::with_capacity(apps);
    let children = |a: usize| {
        let mut d = direct(a).to_vec();
        d.reverse(); // popped from the end
        d
    };
    // Depth first with an explicit stack: (app, its dependencies still to visit).
    for &root in roots {
        if entered[root] {
            continue;
        }
        entered[root] = true;
        let mut stack: Vec<(usize, Vec<usize>)> = vec![(root, children(root))];
        while let Some((a, rest)) = stack.last_mut() {
            match rest.pop() {
                Some(d) if !entered[d] => {
                    entered[d] = true;
                    stack.push((d, children(d)));
                }
                Some(_) => {}
                None => {
                    let a = *a;
                    stack.pop();
                    if !placed[a] {
                        placed[a] = true;
                        out.push(a);
                    }
                }
            }
        }
    }
    out
}

/// An extension object: its place in the object list, its app and its object id.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Extension {
    pub object: usize,
    pub app: usize,
    pub id: Option<u32>,
}

/// The extensions `exts` of one table in the order BC applies them: the apps that hold one are the roots of the walk in
/// ascending app id (`keys`, lower case), inside an app the ascending object id. An app `keys` does not hold is no
/// start: its extensions come first, as they have no place.
pub fn extensions_in_order<'g>(
    keys: &[String],
    direct: impl Fn(usize) -> &'g [usize],
    exts: &[Extension],
) -> Vec<usize> {
    let mut roots: Vec<usize> = exts.iter().map(|e| e.app).filter(|&a| a < keys.len()).collect();
    roots.sort_by(|&a, &b| keys[a].cmp(&keys[b]).then(a.cmp(&b)));
    roots.dedup();
    let apps = dependency_walk(keys.len(), direct, &roots);
    let mut out = exts.to_vec();
    out.sort_by_key(|e| (apps.iter().position(|&a| a == e.app), e.id));
    out.into_iter().map(|e| e.object).collect()
}

#[cfg(test)]
mod tests {
    use super::*;

    /// Object 0 and 1 in app 0 (highest app id), 2 in app 1 (lowest id, depends on app 0), 3 in app 2.
    #[test]
    fn a_dependency_goes_before_a_lower_app_id_and_the_object_id_decides_in_an_app() {
        let keys = ["9", "0", "1"].map(String::from);
        let edges: [&[usize]; 3] = [&[], &[0], &[]];
        let ext = |object, app, id| Extension {
            object,
            app,
            id: Some(id),
        };
        let exts = [ext(0, 0, 20), ext(1, 0, 10), ext(2, 1, 5), ext(3, 2, 1)];
        assert_eq!(extensions_in_order(&keys, |a| edges[a], &exts), [1, 0, 2, 3]);
        assert_eq!(extensions_in_order(&keys, |a| edges[a], &exts[1..2]), [1]);
    }
}
