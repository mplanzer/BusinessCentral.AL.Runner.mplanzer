OptionEvaluateWhiteSpace => {
    id: "option-evaluate-white-space",
    assumed: "`Evaluate` into one of the platform's option types that `system_option_eval` reads (Action, ObjectType, Verbosity, TelemetryScope, DataClassification, TransactionType, ReportFormat, ErrorType, DefaultLayout, TestPermissions, DataScope, ExecutionContext, NotificationScope, WebServiceActionResultCode, FieldClass) leaves out every white space character around the text (line feed, vertical tab, form feed, carriage return, next line, no-break space and the Unicode spaces), also in the error of the statement form. A zero width space, a byte order mark and the control characters 28 and 31 are no white space: the text is rejected. `-0` and `-00` are the number 0. Under GlobalLanguage 1031 the error of the statement form is in German; in a language other than English and German its text refuses.",
    tests: "No Microsoft test found.",
    probe: "tests/al-language/datatypes/option/platform-options/PlatformOptions.al, codeunit 88171 \"DTY Platform Option Tests\" (tests *_EvaluateWhiteSpaceAndMinusZero) and ActionValues.al, codeunit 88170, measured on local BC of three versions; their corpus pull request is not open yet.",
    awaiting: Awaiting {
        issues: &[],
        cases: &["no-open-probe:PlatformOptions"],
        since: "2027-01-02",
    },
}
