ConstLinkedPartKeepsRowsAtHostMove => {
    id: "const-linked-part-keeps-rows-at-host-move",
    assumed: "A part whose SubPageLink has only const(..) and filter(..) terms (no field of the host, no Provider), with or without rows, on a top-level Card or Document host: a move of the host from a stored row to a stored row (Next, Previous, First, Last, GoToKey, GoToRecord, a filter set on the host page) does not read the part again. It runs no trigger, shows the rows it read before, also when code added or changed a row since, and keeps its place. Pinned and not assumed: a GoToKey of a host opened for view. Not assumed and as before: a part on which something was typed and is not saved, a host that stood on no row or on a new row when the part was read, another host page type.",
    tests: "None of Microsoft's tests; al-runner issue 11746.",
    probe: "Corpus pull request 2915, codeunit PG ELR Tests: ConstList_*, ConstCard_*, DocConst_*, FilterList_* and ConstRow_* with *_HostMoves_PartReadsNothing.",
    awaiting: Awaiting {
        issues: &[11746],
        cases: &[r#"corpus-pr2915:"PG ELR Tests""#],
        since: "2026-12-26",
    },
}
