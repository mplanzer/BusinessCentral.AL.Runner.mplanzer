NoRowHostLonePartReads => {
    id: "no-row-host-lone-part-reads",
    assumed: "A part without a SubPageLink entry and without a Provider, under a Card, Document or ListPlus host opened with OpenView that shows no row (its table is empty, or a filter of the test takes its row), reads and shows its rows as on a host that stands on a row, with the same page triggers (al-vm pages/open/lone_part.rs). Served for a ListPart and a CardPart without OnFindRecord and OnNextRecord, in the content area and in the FactBoxes, with or without a SubPageView, over a stored or a temporary source. A ListPart over a temporary source that its OnOpenPage filled opens on the row Rec was left on, also under such a host opened with OpenEdit (part_rec_row.rs, plain-part-get-later-row). Measured on a local BC too (neighbor app 11450-lone-part-under-host-without-row): OnAfterGetRecord of a page extension and of a subscriber, actions of the part and of the host, a procedure of the part the host calls, GoToRecord, FindFirstField, a descending view, AssertEquals, a host with two filters, and a temporary ListPart that got its row with Rec.Get. Not covered, as before: a part with OnFindRecord or OnNextRecord outside the shapes of no-row-host-unlinked-part-reads, and a part with a SubPageLink, which shows no row.",
    tests: "No Microsoft test.",
    probe: "Corpus pull request 3361 (open), tests/al-language/pages/parts/TestPageLonePart.al and TestPageLonePartSources.al, codeunits \"TP Lone Part Tests\" and \"TP Lone Part2 Tests\": the value, the moves, GoToKey and a filter of the part, its page triggers and the host rows after Close, on an empty host table, after a filter without a match and on a host with a row, opened for view and for edit, under a Card, a Document, a ListPlus and a List.",
    awaiting: Awaiting {
        issues: &[11450],
        cases: &[r#"corpus-pr3361:"TP Lone Part Tests""#, r#"corpus-pr3361:"TP Lone Part2 Tests""#],
        since: "2027-01-02",
    },
}
