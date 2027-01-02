KeywordNamespaceNamesOtherPositions => {
    id: "keyword-namespace-names-other-positions",
    assumed: "The combinations `alcodes/keyword_namespace_names.rs` (al-sema) judges and no case of `keyword-namespace-names` holds follow the rules that entry states: each word at the positions its place has no case for, and the places without a case, which are a type in a table, table extension, page, page extension, report, xmlport and query (globals, procedures and triggers), a profile extension's `extends` and RoleCenter, a user control, a table relation and a source table in a request page, a nested table element and query data item, CalcFormula in a table extension and AccessByPermission of a part. Every other place the parser reads as one of these (a property of the list `PROPERTIES` on any object or control, a type in any declaration, a header clause of any object) is judged too.",
    tests: "No Microsoft test. Compiled with the AL compilers of every supported major, each combination as a file of its own: every word at every position of each place with a case, and and the 56 words rejected in some place, each at every position, in the places named above. All give the first diagnostic of the rule, and al-sema gives the same. Not compiled: the places of the last sentence that are not named; the rule is carried over to them.",
    probe: "No probe is written for these. Wanted: each word at each position, and the places named above.",
    awaiting: Awaiting {
        issues: &[13049],
        cases: &["no-open-probe:KeywordNamespaceOtherPositions"],
        since: "2027-01-02",
    },
}
