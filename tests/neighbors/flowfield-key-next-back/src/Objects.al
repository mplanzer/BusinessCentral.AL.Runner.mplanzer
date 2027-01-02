// The rows of the loops, and the FlowFields their order comes from.
table 50100 "NNB Detail"
{
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Owner; Code[10]) { }
        field(3; Amt; Decimal) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 50101 "NNB Header"
{
    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Rank; Integer) { }
        field(3; SumF; Decimal) { FieldClass = FlowField; CalcFormula = sum("NNB Detail".Amt where(Owner = field(Code))); }
        field(4; LkDecF; Decimal) { FieldClass = FlowField; CalcFormula = lookup("NNB Detail".Amt where(Owner = field(Code))); }
        field(5; NLkDecF; Decimal) { FieldClass = FlowField; CalcFormula = -lookup("NNB Detail".Amt where(Owner = field(Code))); }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}
