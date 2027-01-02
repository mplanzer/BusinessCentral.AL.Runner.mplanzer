KeywordNamespaceNamesOtherPositions => {
    id: "keyword-namespace-names-other-positions",
    assumed: "A combination of word, position and place that `alcodes/keyword_namespace_names.rs` (al-sema) judges and no case of `keyword-namespace-names` holds follows the rules that entry states: each word at the three positions its place has no case for. Every place has a case with every word at one position, and the places of must-not-compile 6601 to 6609 have one word at every position (6610).",
    tests: "No Microsoft test. The AL compilers of every supported major give the first diagnostic of the rule for every word a place rejects, at every position of every place with a case, each combination compiled; al-sema gives the same. The other words of the 176 were compiled in the about 85 places of the first entry only.",
    probe: "No probe is written for these. Wanted: each word at each position.",
    awaiting: Awaiting {
        issues: &[13049],
        cases: &["no-open-probe:KeywordNamespaceOtherPositions"],
        since: "2027-01-02",
    },
}
