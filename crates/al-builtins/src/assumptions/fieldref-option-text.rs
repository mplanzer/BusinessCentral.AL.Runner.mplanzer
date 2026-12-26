FieldrefOptionText => {
    id: "fieldref-option-text",
    assumed: "A text given to `FieldRef.Validate` or `FieldRef.Value :=` never names a member of an Option or Enum field (al-vm `fieldref_option_text`). Under GlobalLanguage 1033 a text of letters and blanks that names a member, through `FieldRef.Validate` into both kinds of field and through `FieldRef.Value :=` into an Enum field, raises the pinned Evaluate error of a name as written (corpus:\"LT OT Validate Tests\"/ValidateText_EnumField, al-version `member_text_into_option_evaluate_error`) and the field keeps its value; the text `-1` through `FieldRef.Validate` into an Option field stores the ordinal -1. Of an argument written as a Text the same holds in these cells too: one blank, two blanks, and a member name behind one blank raise that error; `-1` is the ordinal -1 in both calls and both kinds of field; and under GlobalLanguage 1031, through `FieldRef.Validate` into an Enum field or an Option field with OptionCaption and a blank first member, all these texts and every single word raise the error in German (`Der Wert „<text>“ kann nicht in Typ Option ausgewertet werden.`, before al-version `member_text_into_option_evaluate_error` `Typ NavOption ist unbekannt.`). The pins hold these cells: every text that names a member and `-1` on an Option field with OptionCaption and a blank first member under 1033 through `FieldRef.Validate` (corpus:\"LT OT Validate Tests\"/ValidateText_OptionField), and a name or caption as written on an Enum field and on an Option field without OptionCaption. Every other text, argument and language keeps main's path.",
    tests: "No Microsoft test found.",
    probe: "OptionEnumTextConversion.al ValidateText_EveryText_* and AssignText_EveryText_*: every member name and caption as declared, in lower and upper case, blanks, `-1` and `99`, on Option fields with and without OptionCaption and on an Enum field, English, and German through Validate; measured on two local BC versions (corpus PR 2879).",
    awaiting: Awaiting {
        issues: &[10058],
        cases: &[
            r#"corpus-pr2879:"LT OT Validate Tests"/ValidateText_EveryText_OptionCaptionNoBlank"#,
            r#"corpus-pr2879:"LT OT Validate Tests"/ValidateText_EveryText_NoOptionCaption"#,
            r#"corpus-pr2879:"LT OT Validate Tests"/ValidateText_EveryText_NoOptionCaptionNoBlank"#,
            r#"corpus-pr2879:"LT OT Validate Tests"/ValidateText_EveryText_Enum"#,
            r#"corpus-pr2879:"LT OT Validate Tests"/AssignText_EveryText_Enum"#,
            r#"corpus-pr2879:"LT OT Validate Tests"/ValidateText_EveryText_OptionCaption"#,
            r#"corpus-pr2879:"LT OT Validate Tests"/AssignText_EveryText_OptionCaption"#,
            r#"corpus-pr2879:"LT OT Validate Tests"/AssignText_EveryText_OptionCaptionNoBlank"#,
            r#"corpus-pr2879:"LT OT Validate Tests"/AssignText_EveryText_NoOptionCaption"#,
            r#"corpus-pr2879:"LT OT Validate Tests"/AssignText_EveryText_NoOptionCaptionNoBlank"#,
            r#"corpus-pr2879:"LT OT Validate Tests"/ValidateText_EveryText_Language1031"#,
            r#"corpus-pr2879:"LT OT Validate Tests"/ValidateText_EveryText_Enum_Language1031"#,
        ],
        since: "2026-12-26",
    },
}
