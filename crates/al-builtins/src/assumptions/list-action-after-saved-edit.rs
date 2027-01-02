ListActionAfterSavedEdit => {
    id: "list-action-after-saved-edit",
    assumed: "On a page with a repeater, an action that changes Rec and stores it itself (Rec.Modify) leaves nothing to save: the page runs neither OnModifyRecord nor OnModify a second time, whether the test edited the row before (the page then saves that edit before the action) or not, also with an OnModifyRecord that answers false or stores the row itself. And after an action with RunObject of a codeunit, when the page saved an edit before it, the one part of the list (a factbox, CardPart or ListPart, with or without SubPageLink and row triggers) reads its row again and shows the saved value. Keep the earlier answer: an action that runs while the edit is still unsaved, a page without a repeater, and a list with more than one part.",
    tests: "No Microsoft test. Found by two generated grids on a local BC: 1,605 and 628 step sequences; the action cells cover 20 list shapes, the factbox cells 10.",
    probe: "Corpus branch first-row-keeps-edit, codeunit 92497 \"SRS First Tests\": FirstRow_List_Previous_ThenActionModifiesRec, FirstRow_Served_First_ThenActionModifiesRec, FirstRow_List_ActionModifiesRec_RowNotEdited, FirstRow_Served_ActionModifiesRec_RowNotEdited and FirstRow_Current_First_ThenRunObject.",
    awaiting: Awaiting {
        issues: &[],
        cases: &[r#"corpus-pr2895:"SRS Tests"/EditedFirstRow_List_First_SavesNothing"#],
        since: "2027-01-02",
    },
}
