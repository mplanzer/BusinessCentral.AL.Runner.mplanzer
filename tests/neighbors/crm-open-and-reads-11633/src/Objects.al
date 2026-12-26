// Neighbors of RecordRef.Open and the record reads of a table with TableType = CRM (al-runner issue 11633). The corpus file
// CrmRecordRefOpen.al measures the plain shapes; these cross them with a second key, a view, several records, a run in between.
table 50920 "NCO Row"
{
    TableType = CRM;
    fields
    {
        field(1; K; Guid) { }
        field(2; Name; Text[30])
        {
            trigger OnValidate()
            begin
                Amount += 100;
            end;
        }
        field(3; Amount; Integer) { }
        field(4; Entries; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("NCO Side" where("Row Id" = field(K), "Entry No." = field("Entry Filter")));
        }
        field(5; "Entry Filter"; Integer) { FieldClass = FlowFilter; }
        field(6; Picture; Blob) { }
        field(7; "Same Kind"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("NCO Row" where(Name = field(Name)));
        }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
        key(ByAmount; Amount) { }
    }

    trigger OnInsert()
    begin
        Amount += 1000;
    end;
}

table 50921 "NCO Side"
{
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "Row Id"; Guid) { }
        field(3; "Crm Rows"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("NCO Row" where(K = field("Row Id")));
        }
    }
    keys { key(PK; "Entry No.") { Clustered = true; } }
}

table 50922 "NCO Plain"
{
    Caption = 'A Plain Caption';
    fields
    {
        field(1; K; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Amount; Integer) { }
    }
    keys { key(PK; K) { Clustered = true; } }
}

codeunit 50923 "NCO Lib"
{
    // Rows 1 (one, 30), 2 (two, 20) and 3 (three, 10) in the default connection; side entries 1 and 2 for row 1, 3 for row 2.
    procedure Seed()
    var
        Side: Record "NCO Side";
        I: Integer;
    begin
        Connect('A');
        AddRow(1, 'one', 30);
        AddRow(2, 'two', 20);
        AddRow(3, 'three', 10);
        Side.DeleteAll();
        for I := 1 to 3 do begin
            Side."Entry No." := I;
            Side."Row Id" := IdOf((I + 1) div 2);
            Side.Insert();
        end;
    end;

    procedure AddRow(Number: Integer; Name: Text; Amount: Integer)
    var
        Row: Record "NCO Row";
    begin
        Row.K := IdOf(Number);
        Row.Name := CopyStr(Name, 1, 30);
        Row.Amount := Amount;
        Row.Insert();
    end;

    procedure IdOf(Number: Integer) Id: Guid
    begin
        Evaluate(Id, '{00000000-0000-0000-0000-00000000000' + Format(Number) + '}');
    end;

    procedure Connect(Name: Text)
    begin
        Disconnect(Name);
        RegisterTableConnection(TableConnectionType::CRM, Name, '@@test@@');
        SetDefaultTableConnection(TableConnectionType::CRM, Name);
    end;

    procedure Disconnect(Name: Text)
    begin
        if HasTableConnection(TableConnectionType::CRM, Name) then
            UnregisterTableConnection(TableConnectionType::CRM, Name);
    end;

    procedure Same(Got: Text; Expected: Text)
    begin
        if Got <> Expected then
            Error('expected %1, got %2', Expected, Got);
    end;
}

codeunit 50924 "NCO Open In Run"
{
    trigger OnRun()
    var
        Ref: RecordRef;
    begin
        Ref.Open(Database::"NCO Row");
        Ref.FindLast();
        Error(Format(Ref.Field(2).Value()));
    end;
}
