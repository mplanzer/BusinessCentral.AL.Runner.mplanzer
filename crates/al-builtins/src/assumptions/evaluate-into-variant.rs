EvaluateIntoVariant => {
    id: "evaluate-into-variant",
    assumed: "`Evaluate` into a variable or parameter of type Variant reads no text: it answers false and the Variant keeps its value, also for a text that a variable of the held type takes. A format number changes nothing (an Action, an Integer and a Text measured). With the result unused it raises NotSupportedType, in English, German, French, Dutch and Danish; in another session language the text refuses. Measured with an Action, Integer, BigInteger, Decimal, Boolean, Byte, Char, Text, Code, Date, Time, DateTime, Duration, Option (also a field with an OptionCaption), ObjectType, Enum, Guid, Label and TextConst in the Variant, and with a Variant never assigned. Any other content keeps the answer it had.",
    tests: "No Microsoft test found.",
    probe: "tests/al-language/datatypes/action/data-type/ActionValues.al, codeunit 89976 \"DTY Action Values Tests\" (tests Evaluate_Variant*), measured on local BC of three versions; its corpus pull request is not open yet.",
    awaiting: Awaiting {
        issues: &[],
        cases: &["no-open-probe:ActionValues"],
        since: "2027-01-02",
    },
}
