ListActionAfterSavedEdit => {
    id: "list-action-after-saved-edit",
    assumed: "On a list whose edited row the page saved before a page action: an action that changes Rec and stores it itself (Rec.Modify) leaves nothing to save, so the page does not run OnModify a second time; and after an action with RunObject of a codeunit the parts of the list read their row again, so a factbox shows the saved value (parts without row triggers only). Keep the earlier answer: an action that runs before the edit is saved, a page that is no list, and the reads of a part with row triggers.",
    tests: "No Microsoft test. Found by a generated grid on a local BC: 1,605 step sequences over 15 list shapes.",
    probe: "Corpus branch first-row-keeps-edit, codeunit 92497 \"SRS First Tests\": FirstRow_List_Previous_ThenActionModifiesRec, FirstRow_Served_First_ThenActionModifiesRec and FirstRow_Current_First_ThenRunObject.",
    awaiting: Awaiting {
        issues: &[],
        cases: &[r#"corpus-pr2895:"SRS Tests"/EditedFirstRow_List_First_SavesNothing"#],
        since: "2027-01-02",
    },
}
