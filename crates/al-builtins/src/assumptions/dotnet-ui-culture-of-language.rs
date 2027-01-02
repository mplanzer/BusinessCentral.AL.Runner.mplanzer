DotnetUiCultureOfLanguage => {
    id: "dotnet-ui-culture-of-language",
    assumed: "CultureInfo.CurrentUICulture is the culture of the language that GlobalLanguage(n) set, in the procedure or trigger that set it and in everything it calls. In the caller, after the error that leaves an asserterror block and in the next test it is the session's again, although GlobalLanguage() keeps n. CurrReport.Language := n and Language of a report variable do not change it. A UI culture that AL code sets ends the same way, and the later one of the two counts. CultureInfo.DisplayName is in the language of the UI culture. Before, the runner answered en-US, or the culture AL code set last. Marked when that differs. Languages of the probe: 1031, 2057, 1036, 1041, 1025, 3079, 2055, 4108, 1030, 1053, 1034, 3082, 1046, 2070, 2052, 1028, 1038, 1029, 1045, 1049, 1055, 3081, 4105, 5129, 1040, 1043, 2067, 1044 and 1035. Any other language keeps en-US, and so does a language in a session or page background task that AL code starts. What else .NET writes in the UI culture keeps main's answer.",
    tests: "No Microsoft test: the probe's run on a local BC on Linux of the 29 series (minor 0).",
    probe: "tests/al-language-onprem-dotnet/dotnet/report-culture/DotNetCultureScope.al (corpus pull request 2908, codeunit 99387).",
    awaiting: Awaiting {
        issues: &[10613],
        cases: &[
            r#"corpus-pr2908:"DOT CuScope Tests"/CultureScope_UiCultureOfLanguage"#,
            r#"corpus-pr2908:"DOT CuScope Tests"/CultureScope_UiCultureOfLanguage_AssertErrorBlock"#,
            r#"corpus-pr2908:"DOT CuScope Tests"/CultureScope_UiCultureOfLanguage_InAReport"#,
            r#"corpus-pr2908:"DOT CuScope Tests"/CultureScope_UiCultureOfLanguage_AndAlCode"#,
            r#"corpus-pr2908:"DOT CuScope Tests"/CultureScope_UiCultureOfLanguage_Names"#,
            r#"corpus-pr2908:"DOT CuScope Tests"/CultureScope_UiCultureOfLanguage_DisplayName"#,
        ],
        since: "2027-01-02",
    },
}
