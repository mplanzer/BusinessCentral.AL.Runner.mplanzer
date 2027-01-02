TestPageOptionWithoutCaption => {
    id: "testpage-option-without-caption",
    assumed: "What a TestPage control bound to an Option or an Enum answers depends on the number and its caption alone, not on the source, the page or the open (al-vm pages/option_without_caption.rs). A number has no caption when it has no member, its member has no name or its caption is empty (in the OptionCaption of the control or the field, a list shorter than the members included, or as Caption = '' of an enum value); a caption of blanks is one. Without a caption Value shows the number, AsInteger and AsDecimal answer 0, AsBoolean false, AsDate 0D and AsTime 0T, and AssertEquals passes for its text and for every Integer without a caption. With a caption AsDate follows the rule of any whole number (testpage-field-as-date-of-whole-number) for every ordinal, also of a control bound to an expression, whose AssertEquals compares an Integer with the caption of that number. An Enum control with an OptionCaption takes the entry at the position of the value. BlankZero shows nothing for 0 and for a number without a caption, and no Integer without a caption equals that blank. In a cuegroup only AsDate, by the rule of any whole number for every number, and AssertEquals of an Integer or a text, which compares the number, are covered.",
    tests: "No Microsoft test.",
    probe: "Corpus pull request 3360 (open), tests/al-language/datatypes/testfield/data-type/TestPageOptionWithoutMember.al, codeunit \"TP Option Without Member\": 14 numbers from -100 to 7304851 on table fields with and without OptionCaption, controls with a longer and a shorter one, page variables, a procedure, an extensible and a fixed enum, an extension control, a list and a request page, and blank names and captions; at 0, 1, 3, 4, 5 and 999 a FlowField, a cuegroup, an enum control with OptionCaption, HideValue, BlankZero, CaptionClass and an OptionCaption of blanks.",
    awaiting: Awaiting {
        issues: &[11458],
        cases: &[r#"corpus-pr3360:"TP Option Without Member""#],
        since: "2027-01-02",
    },
}
