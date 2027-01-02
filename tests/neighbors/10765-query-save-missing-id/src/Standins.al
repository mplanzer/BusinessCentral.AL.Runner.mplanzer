// Stand-ins of the corpus's "Probe Observer" and of "Temp Blob", so that the corpus file next to this one runs without other apps.
codeunit 50840 "Probe Observer"
{
    var
        Seen: List of [Text];
        Wanted: List of [Text];

    procedure Observe(Name: Text; Value: Text)
    begin
        Seen.Add(Name + '=' + Masked(Value));
    end;

    procedure ObserveError(Name: Text)
    begin
        Seen.Add(Name + '|text=' + Masked(GetLastErrorText()));
        Seen.Add(Name + '|code=' + GetLastErrorCode());
    end;

    procedure Expect(Name: Text; Value: Text)
    begin
        Wanted.Add(Name + '=' + Value);
    end;

    procedure Verify()
    var
        Result: Text;
    begin
        Result := Compared();
        Clear(Seen);
        Clear(Wanted);
        if Result <> '' then
            Error(Result);
    end;

    local procedure Compared(): Text
    var
        I: Integer;
    begin
        if (Seen.Count() = 0) or (Seen.Count() <> Wanted.Count()) then
            exit(StrSubstNo('expected %1 facts but was %2', Wanted.Count(), Seen.Count()));
        for I := 1 to Seen.Count() do
            if Seen.Get(I) <> Wanted.Get(I) then
                exit(StrSubstNo('expected %1 but was %2', Wanted.Get(I), Seen.Get(I)));
    end;

    local procedure Masked(Value: Text): Text
    var
        At: Integer;
        Tail: Text;
    begin
        At := StrPos(Value, 'emit version ');
        if At = 0 then
            exit(Value);
        Tail := CopyStr(Value, At + 13);
        exit(CopyStr(Value, 1, At + 12) + 'n' + CopyStr(Tail, StrPos(Tail, '.')));
    end;
}

table 50840 "QSM Blob"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Data; Blob) { }
        field(3; Name; Text[30]) { }
        field(4; Amount; Decimal) { }
        field(5; Day; Date) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnModify()
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        Query.SaveAsCsv(99999999, OutS);
    end;
}

codeunit 50841 "Temp Blob"
{
    var
        TempRow: Record "QSM Blob" temporary;

    procedure CreateOutStream(var OutS: OutStream)
    begin
        TempRow.Data.CreateOutStream(OutS);
    end;

    procedure CreateInStream(var InS: InStream)
    begin
        TempRow.Data.CreateInStream(InS);
    end;

    procedure Length(): Integer
    begin
        exit(TempRow.Data.Length());
    end;
}
