XliffImplicitFieldCaption => {
    id: "xliff-implicit-field-caption",
    assumed: "A field of a table (no Caption, no CaptionML, no CaptionClass; not declared by a table extension; its table not extended) whose app ships a translation file with the unit `Table <table> - Field <field> - Property Caption` reads that unit's target in FieldCaption and FieldRef.Caption (`UdenTekst` for a Code field under 1030, also an Option and an Enum field), in every language, from the file that `xliff-file-order` names; the `<source>` of the unit does not matter. Without a unit that counts, or in any other shape, the field name stays.",
    tests: "No Microsoft test reads this shape; the outside reporter measured it on major 28 with a da-DK file (al-runner issue 10063).",
    probe: "corpus PR 1862 (branch probe-sshadows-t2, tests/al-language/localization/app-xliff/TranslatedCaptionsDa.al and Translations/AL Language Coverage Tests.da-DK.xlf), measured on majors 27, 28 and 29 by a standalone app, the same results on all three. FieldCaptions: FieldCaption and FieldRef.Caption of NoCap, Opt and St under 1030 give the unit's target; FieldRef.Name stays the field name; under 1033 the field name. The other languages and the en-US file: a standalone app on the 28 series, minor 5, 18 languages (`LocXlfRegularOrder.al`, see `xliff-file-order`).",
    awaiting: Awaiting {
        issues: &[10063],
        cases: &[r#"corpus-pr1862:"LT DK Tests"/FieldCaptions"#],
        since: "2026-12-02",
    },
}
