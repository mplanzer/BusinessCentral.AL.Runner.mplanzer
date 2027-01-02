ListActionAfterSavedEdit => {
    id: "list-action-after-saved-edit",
    assumed: "On a page with a repeater, an action that changes Rec and stores it itself (Rec.Modify) leaves nothing to save: the page runs neither OnModifyRecord nor OnModify a second time, whether the test edited the row before (the page then saves that edit before the action) or not, also with an OnModifyRecord that stores the row itself. Known to differ from BC: when OnModifyRecord answers false to the save of an edit that Previous or First kept, it runs a second time before the action (BC asks once; the earlier answer asked once at the move and once at the action). And after an action with RunObject of a codeunit, when the page saved an edit before it, the one part of the list (a factbox, CardPart or ListPart, with or without SubPageLink and row triggers) reads its row again and shows the saved value. Keep the earlier answer: an action that runs while the edit is still unsaved, a page without a repeater, and a list with more than one part.",
    tests: "No Microsoft test. Found by two generated grids on a local BC: 1,605 and 628 step sequences; the action cells cover 20 list shapes, the factbox cells 10.",
    probe: "Corpus pull request 3365, codeunit 92497 \"SRS First Tests\": FirstRow_List_Previous_ThenActionModifiesRec, FirstRow_Served_First_ThenActionModifiesRec, FirstRow_List_ActionModifiesRec_RowNotEdited, FirstRow_Served_ActionModifiesRec_RowNotEdited and FirstRow_Current_First_ThenRunObject.",
    awaiting: Awaiting {
        issues: &[],
        cases: &[r#"corpus-pr3365:"SRS First Tests"/FirstRow_List_Previous_ThenActionModifiesRec"#, r#"corpus-pr3365:"SRS First Tests"/FirstRow_Served_First_ThenActionModifiesRec"#, r#"corpus-pr3365:"SRS First Tests"/FirstRow_List_ActionModifiesRec_RowNotEdited"#, r#"corpus-pr3365:"SRS First Tests"/FirstRow_Served_ActionModifiesRec_RowNotEdited"#, r#"corpus-pr3365:"SRS First Tests"/FirstRow_Current_First_ThenRunObject"#],
        since: "2027-01-02",
    },
}
