OptionEvaluateWhiteSpace => {
    id: "option-evaluate-white-space",
    assumed: "`Evaluate` into one of the platform's option types that `system_option_eval` reads (Action, ObjectType, Verbosity, TelemetryScope, DataClassification, TransactionType, ReportFormat, ErrorType, DefaultLayout, TestPermissions, DataScope, ExecutionContext, NotificationScope, WebServiceActionResultCode, FieldClass) leaves out every white space character around the text (line feed, vertical tab, form feed, carriage return, next line, no-break space and the Unicode spaces), also in the error of the statement form. A zero width space, a byte order mark and every other control character are no white space: the text is rejected. A text with a NUL character refuses. The error holds a TAB and the other characters inside the text as they are. `-0` and `-00` are the number 0. The error of the statement form is in German, French, Dutch and Danish under those languages, and in English under every other one.",
    tests: "No Microsoft test found.",
    probe: "tests/al-language/datatypes/option/platform-options/PlatformOptions.al, codeunit 89977 \"DTY Platform Option Tests\" (tests *_EvaluateWhiteSpaceAndMinusZero, *_Evaluate_ControlCharacters and *_Evaluate_RejectedText_OtherLanguages, each for all 14 types other than Action) and ActionValues.al, codeunit 89976, measured on local BC of three versions; their corpus pull request is not open yet.",
    awaiting: Awaiting {
        issues: &[],
        cases: &["no-open-probe:PlatformOptions"],
        since: "2027-01-02",
    },
}
