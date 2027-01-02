// Every expected value is the one Business Central gives. Rows with another outcome on main are in differences.tsv.
codeunit 50400 "NRT Tests"
{
    Subtype = Test;

    [Test]
    procedure OwnTable()
    var
        Row: Record AllObj;
    begin
        Check(Format(Row.Get(Row."Object Type"::Table, 50400), 0, 9), 'false');
    end;

    [Test]
    procedure OwnTableData()
    var
        Row: Record AllObj;
    begin
        Check(Format(Row.Get(Row."Object Type"::TableData, 50400), 0, 9), 'false');
    end;

    [Test]
    procedure OwnTableWithCaption()
    var
        Row: Record AllObjWithCaption;
    begin
        Check(Format(Row.Get(Row."Object Type"::Table, 50400), 0, 9), 'false');
    end;

    [Test]
    procedure OwnTableDataWithCaption()
    var
        Row: Record AllObjWithCaption;
    begin
        Check(Format(Row.Get(Row."Object Type"::TableData, 50400), 0, 9), 'false');
    end;

    [Test]
    procedure DependencyTable()
    var
        Row: Record AllObj;
    begin
        Check(Format(Row.Get(Row."Object Type"::Table, 50450), 0, 9), 'false');
    end;

    [Test]
    procedure PlatformTable()
    var
        Row: Record AllObj;
    begin
        Check(Format(Row.Get(Row."Object Type"::Table, 2000000072), 0, 9), 'false');
    end;

    [Test]
    procedure FilterOnTheName()
    var
        Row: Record AllObj;
    begin
        Row.SetRange("Object Name", 'NRT Removed');
        Check(Format(Row.Count()), '0');
    end;

    [Test]
    procedure FilterOnTheCaption()
    var
        Row: Record AllObjWithCaption;
    begin
        Row.SetRange("Object Caption", 'NRT Removed Caption');
        Check(Format(Row.IsEmpty(), 0, 9), 'true');
    end;

    [Test]
    procedure WalkOverTheRange()
    var
        Row: Record AllObj;
        Found: Text;
    begin
        Row.SetRange("Object Type", Row."Object Type"::Table);
        Row.SetRange("Object ID", 50400, 50402);
        if Row.FindSet() then
            repeat
                Found += Format(Row."Object ID") + ' ';
            until Row.Next() = 0;
        Check(Found, '50401 50402 ');
    end;

    [Test]
    procedure WalkBackwards()
    var
        Row: Record AllObj;
    begin
        Row.SetRange("Object Type", Row."Object Type"::Table);
        Row.SetRange("Object ID", 50400, 50401);
        Row.FindLast();
        Check(Format(Row.Next(-1)), '0');
    end;

    [Test]
    procedure ThroughRecordRef()
    var
        Ref: RecordRef;
    begin
        Ref.Open(Database::AllObj);
        Ref.Field(3).SetRange(50400);
        Ref.Field(1).SetRange(1);
        Check(Format(Ref.Count()), '0');
    end;

    [Test]
    procedure CopyIntoATemporaryRecord()
    var
        Row: Record AllObj;
        Buffer: Record AllObj temporary;
    begin
        Row.SetRange("Object ID", 50400);
        Row.SetFilter("Object Type", '%1|%2', Row."Object Type"::Table, Row."Object Type"::TableData);
        if Row.FindSet() then
            repeat
                Buffer := Row;
                Buffer.Insert();
            until Row.Next() = 0;
        Check(Format(Buffer.Count()), '0');
    end;

    local procedure Check(Actual: Text; Expected: Text)
    begin
        if Actual <> Expected then
            Error('got [%1], expected [%2]', Actual, Expected);
    end;
}

codeunit 50401 "NRT Kept"
{
    Subtype = Test;

    [Test]
    procedure PendingTable()
    var
        Row: Record AllObj;
    begin
        Check(Format(Row.Get(Row."Object Type"::Table, 50401), 0, 9), 'true');
    end;

    [Test]
    procedure LiveTable()
    var
        Row: Record AllObj;
    begin
        Check(Format(Row.Get(Row."Object Type"::Table, 50402), 0, 9), 'true');
    end;

    [Test]
    procedure CodeunitWithTheIdOfTheRemovedTable()
    var
        Row: Record AllObj;
    begin
        Check(Format(Row.Get(Row."Object Type"::Codeunit, 50400), 0, 9), 'true');
    end;

    [Test]
    procedure FilterThatLeavesTheRemovedTableOut()
    var
        Row: Record AllObj;
    begin
        Row.SetRange("Object ID", 50401, 50402);
        Row.SetRange("Object Type", Row."Object Type"::Table);
        Check(Format(Row.Count()), '2');
    end;

    [Test]
    procedure FirstRowBeforeTheRemovedTable()
    var
        Row: Record AllObj;
    begin
        Row.SetRange("Object Type", Row."Object Type"::Table);
        Row.SetRange("Object ID", 50399, 50402);
        Row.FindLast();
        Check(Format(Row."Object ID"), '50402');
    end;

    [Test]
    procedure TableMetadataKeepsItsRow()
    var
        Row: Record "Table Metadata";
    begin
        Row.Get(50400);
        Check(Row.Name + Format(Row.ObsoleteState), 'NRT RemovedRemoved');
    end;

    [Test]
    procedure FieldKeepsItsRows()
    var
        Row: Record Field;
    begin
        Row.SetRange(TableNo, 50400);
        Row.SetRange("No.", 1);
        Check(Format(Row.Count()), '1');
    end;

    local procedure Check(Actual: Text; Expected: Text)
    begin
        if Actual <> Expected then
            Error('got [%1], expected [%2]', Actual, Expected);
    end;
}
