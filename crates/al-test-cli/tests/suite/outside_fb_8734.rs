//! Code just past the cells of corpus:"LT NK Tests" and corpus:"LT NK More Tests" (al-runner issue 8734): extra code around
//! `CurrPage.SaveRecord()` and `CurrPage.Update(false)` on the new line the table field's OnValidate inserted, on a List page with
//! OnAfterGetRecord, OnAfterGetCurrRecord and a CardPart FactBox (`al-vm` pages/code_inserted_new_line.rs,
//! `Triggers::FactboxExtra`). The corpus pins the cells; these neighbors keep their refusals.

use al_builtins::assumptions::Assumption::{HostSaveRecordRefreshesLinkedParts, RanAfterRefusedStep};
use al_test_cli::report::Outcome;

/// The neighbors just past the cells, each with BC's answer (3 runs of 3 on BC 29.1).
const NEIGHBORS: &str = include_str!("../fixtures/8734-new-line-extra-code-factbox/Neighbors.al");

/// Code just past the cells keeps a refusal: the page's OnAfterGetRecord sets a field of Rec, the part's OnAfterGetRecord
/// writes another table, a modify of the row through another record before the save, a write of another table before the save,
/// a page without OnAfterGetCurrRecord, CurrPage.Update(true) or Update() without a save or Update(true) after it (only the
/// page without triggers measures Update(true) after the save, ListNewLineExtraCode.al:476), Previous() or Next() after the
/// landing, Previous(), Previous() then Next(), or Close() after a SetValue, Close() right after the landing,
/// OnAfterGetCurrRecord setting a field of the new line at New(), and OnAfterGetCurrRecord setting a filter on Rec in the
/// refresh, and after a save without an Update: a primary-key field of Rec set, Rec moved to another row, or a key field set
/// with a write of another table. The save without an Update after it, with a row before, Rec read again by its key after
/// it, and a row of another table modified after it run as the cells :701, :713 and :816 measure them, under host-save-record-refreshes-linked-parts only.
#[test]
fn issue_8734_neighbors_are_refused() {
    let mut o = super::outside_fb_8712::outcomes(NEIGHBORS, "LT NG Tests");
    assert_eq!(o.len(), 15);
    // Each in its own codeunit, so that no earlier refused test hides its result.
    for cu in [
        "LT NG Prev Next Tests",
        "LT NG Close Tests",
        "LT NG Key Kept Tests",
        "LT NG Key Set Tests",
        "LT NG Key Moved Tests",
        "LT NG Key Other Tests",
        "LT NG Other Modified Tests",
    ] {
        let one = super::outside_fb_8712::outcomes(NEIGHBORS, cu);
        assert_eq!(one.len(), 1, "{cu}");
        o.extend(one);
    }
    // The first one runs after refused tests of its codeunit, which adds their mark.
    let own = |marks: &[_]| {
        let kept = marks.iter().filter(|m| **m != RanAfterRefusedStep);
        kept.copied().collect::<Vec<_>>()
    };
    let ran: Vec<_> = o
        .iter()
        .filter(|(name, r, marks)| match name.as_str() {
            "NewLine_SaveRecordWithoutUpdate_RowBefore_ShowsAndSavesTheRow"
            | "NewLine_RecFoundAgainAfterSaveRecordWithoutUpdate_KeepsTheRow"
            | "NewLine_AnotherTableModifiedAfterSaveRecordWithoutUpdate_ShowsAndSavesTheRow" => {
                !(*r == Outcome::Pass && own(marks) == [HostSaveRecordRefreshesLinkedParts])
            }
            _ => !matches!(r, Outcome::NotRun(_)),
        })
        .map(|(name, r, _)| format!("{name}: {r:?}"))
        .collect();
    assert!(ran.is_empty(), "{ran:#?}");
}
