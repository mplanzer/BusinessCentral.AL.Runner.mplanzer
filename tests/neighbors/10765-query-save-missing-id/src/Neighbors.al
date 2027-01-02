// The shapes next to the measured ones: the readers of the last error no cell has, a caller no cell has, and the static saves of
// queries that exist.
query 50840 "QSM Rows"
{
    OrderBy = ascending(Id);

    elements
    {
        dataitem(Row; "QSM Blob")
        {
            filter(IdFilter; Id) { }
            column(Id; Id) { }
            column(Name; Name) { }
            column(Amount; Amount) { }
            column(Day; Day) { }
        }
    }
}

query 50841 "QSM Filtered"
{
    elements
    {
        dataitem(Row; "QSM Blob")
        {
            column(Id; Id) { }
        }
    }

    trigger OnBeforeOpen()
    begin
        CurrQuery.SetRange(Id, 2);
    end;
}

codeunit 50842 "QSM Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        TempBlob: Codeunit "Temp Blob";

    local procedure Initialize(var OutS: OutStream)
    var
        Row: Record "QSM Blob";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Name := 'a "b", c';
        Row.Amount := 1.5;
        Row.Day := 20270102D;
        Row.Insert();
        Row.Id := 2;
        Row.Name := '';
        Row.Amount := 0;
        Row.Day := 0D;
        Row.Insert();
        ClearLastError();
        Clear(TempBlob);
        TempBlob.CreateOutStream(OutS);
    end;

    local procedure Content() Result: Text
    var
        InS: InStream;
    begin
        TempBlob.CreateInStream(InS);
        InS.Read(Result);
    end;

    local procedure Same(Actual: Text; Expected: Text)
    begin
        if Actual <> Expected then
            Error('expected %1 but was %2', Expected, Actual);
    end;

    [Test]
    procedure Used_Csv_LastErrorNotRead()
    var
        OutS: OutStream;
    begin
        Initialize(OutS);
        if Query.SaveAsCsv(99999999, OutS) then
            Error('saved');
    end;

    [Test]
    procedure Used_Csv_TextWithoutCustomerContent()
    var
        OutS: OutStream;
    begin
        Initialize(OutS);
        if Query.SaveAsCsv(99999999, OutS) then
            Error('saved');
        if GetLastErrorText(true) = 'x' then
            Error('x');
    end;

    [Test]
    procedure Used_Xml_ReplacesAnEarlierError()
    var
        OutS: OutStream;
    begin
        Initialize(OutS);
        asserterror Error('earlier');
        if Query.SaveAsXml(99999999, OutS) then
            Error('saved');
        Same(GetLastErrorCode(), 'MetadataNotFound');
    end;

    [Test]
    procedure Dropped_Csv_TableOnModify_Code()
    var
        Row: Record "QSM Blob";
        OutS: OutStream;
    begin
        Initialize(OutS);
        Row.Get(1);
        asserterror Row.Modify(true);
        Same(GetLastErrorCode(), 'AL:MetadataNotFound');
    end;

    [Test]
    procedure Dropped_Csv_ModifyAll_Code()
    var
        Row: Record "QSM Blob";
        OutS: OutStream;
    begin
        Initialize(OutS);
        asserterror Row.ModifyAll(Name, 'z', true);
        Same(GetLastErrorCode(), 'AL:MetadataNotFound');
    end;

    [Test]
    procedure Dropped_Csv_NotCaught()
    var
        OutS: OutStream;
    begin
        Initialize(OutS);
        Query.SaveAsCsv(99999999, OutS);
    end;

    [Test]
    procedure Exists_Json_SameAsTheVariable()
    var
        Rows: Query "QSM Rows";
        OutS: OutStream;
        Static: Text;
    begin
        Initialize(OutS);
        Query.SaveAsJson(Query::"QSM Rows", OutS);
        Static := Content();
        Clear(TempBlob);
        TempBlob.CreateOutStream(OutS);
        Rows.SaveAsJson(OutS);
        Same(Static, Content());
    end;

    [Test]
    procedure Exists_Json_OnBeforeOpen()
    var
        OutS: OutStream;
    begin
        Initialize(OutS);
        Query.SaveAsJson(Query::"QSM Filtered", OutS);
        Same(Content(), '[{"Id":2}]');
    end;

    [Test]
    procedure Exists_Json_NoFilterOfAnOpenVariable()
    var
        Rows: Query "QSM Filtered";
        OutS: OutStream;
    begin
        Initialize(OutS);
        Rows.SetRange(Id, 1);
        Rows.Open();
        if not Query.SaveAsJson(Query::"QSM Rows", OutS) then
            Error('not saved');
        if StrPos(Content(), '"Id":2') = 0 then
            Error('filtered: %1', Content());
    end;

    [Test]
    procedure Exists_Csv()
    var
        OutS: OutStream;
    begin
        Initialize(OutS);
        Query.SaveAsCsv(Query::"QSM Filtered", OutS);
        if StrPos(Content(), '2') = 0 then
            Error('no row: %1', Content());
    end;

    [Test]
    procedure Exists_Xml()
    var
        OutS: OutStream;
    begin
        Initialize(OutS);
        Query.SaveAsXml(Query::"QSM Filtered", OutS);
        if StrPos(Content(), '2') = 0 then
            Error('no row: %1', Content());
    end;
}

// Refuses: no cell has the caller a ModifyAll makes. In a codeunit of its own, because a refusal marks the tests after it.
codeunit 50843 "QSM Refused"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Dropped_Csv_ModifyAll_Text()
    var
        Row: Record "QSM Blob";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        asserterror Row.ModifyAll(Name, 'z', true);
        if StrPos(GetLastErrorText(), 'QSM') = 0 then
            Error('another text');
    end;
}
