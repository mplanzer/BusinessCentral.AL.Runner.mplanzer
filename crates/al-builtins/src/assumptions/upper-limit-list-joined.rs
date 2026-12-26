UpperLimitListJoined => {
    id: "upper-limit-list-joined",
    assumed: "field(upperlimit(F)) in a CalcFormula over a FlowFilter whose filter is a list (`|`) of values, ranges, open ends, `<`, `<=`, `>`, `>=`, `<>` and reversed ranges: BC joins the list by the rule of `filter-list-ranges-joined`. One range left whose upper end belongs to it is the limit; every other result is the more-than-one-range error with the joined list. The same types and texts are served as there, for every CalcFormula method. `3..3` alone (Integer) has the limit 3, and `>=3` (Integer) raises the error. FindFirst, FindLast and FindSet under SetAutoCalcFields, a filter on the FlowField (Count, IsEmpty, FindFirst, FindSet), a key on it (FindFirst, FindSet) and a query, on database rows and with no other FlowField in the read, raise the `Use Only Max Limit` error for every filter without a limit. CalcFields with a wildcard or `@` pattern on a Code FlowFilter, alone or in a list, raises the error `WildcardFilterExpression`. The limit does not depend on the reader, also for readers beyond the measured ones. Any other reader, and a read with two or more FlowFields, keeps the error with the filter as set.",
    tests: "None of Microsoft's tests.",
    probe: "Corpus pull request 2853: tests/al-language/objects/table/properties/calcformula/UpperLimitValueLists.al.",
    awaiting: Awaiting {
        issues: &[],
        cases: &[r#"corpus-pr2853:"REC UpperLimit List Tests""#],
        since: "2026-12-25",
    },
}
