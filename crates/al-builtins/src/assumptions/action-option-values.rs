ActionOptionValues => {
    id: "action-option-values",
    assumed: "A value of type Action. `Evaluate` reads the 23 members the platform has, also the 14 AL cannot name (CloseOK 7, FormHelp 8, Print 11 to ExcelDataset 22), by name, by the beginning of a name and by number, and RunObject is 9, RunSystem 10: a Variant or a FieldRef hands these numbers on. A Variant into a variable, a parameter, a function result or an array element of type Action gives the Action it holds and raises TypeConversion for every other content, a blank Variant and an Option with the same member names included; a `FieldRef.Value` raises Conversion and names the type of the field's value. `Format` with a standard format number other than 0, 1, 2 and 9 raises InvalidStandardFormat. `Format` with a format string serves `<Standard Format,N>`, and `<Filler Character,c>`, `<Precision,a:b>`, `<Comma,c>` and `<1000Character,c>`, which write nothing; a name in any case, also cut short. Every other code, `<Text>` and `<Number>` among them, raises InvalidFormatString. The errors are in English and German; in another session language the code is served and the text refuses. An Option with the nine names AL knows is an Option. Refused: a negative standard format number and one past 10 in a format string, and a code that raises beside a standard format that does not exist.",
    tests: "No Microsoft test found.",
    probe: "tests/al-language/datatypes/action/data-type/ActionValues.al, codeunit 88170 \"DTY Action Values Tests\", measured on local BC of three versions; its corpus pull request is not open yet.",
    awaiting: Awaiting {
        issues: &[],
        cases: &["no-open-probe:ActionValues"],
        since: "2027-01-02",
    },
}
