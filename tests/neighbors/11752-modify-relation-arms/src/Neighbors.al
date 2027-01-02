// Neighbors of the relation that several modify() blocks set (al-runner issue 11752, corpus file TableExtRelationArmOrder.al): conditions on other field
// types, orders that change nothing, an app that only pulls another one forward, rows a rename must leave alone, and the shapes still refused.

enum 71600 "MRO Shade"
{
    value(0; Light) { }
    value(1; Dark) { }
}

table 71601 "MRO C"
{
    fields
    {
        field(1; Code; Code[20]) { }
    }
    keys { key(PK; Code) { } }
}

table 71602 "MRO D"
{
    fields
    {
        field(1; Code; Code[20]) { }
    }
    keys { key(PK; Code) { } }
}

table 71603 "MRO E"
{
    fields
    {
        field(1; Code; Code[20]) { }
    }
    keys { key(PK; Code) { } }
}

table 71604 "MRO Other Line"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Kind; Option) { OptionMembers = X,Y," "; }
        field(3; Numbered; Integer) { TableRelation = if (Kind = const(X)) "MRO E"; }
        field(4; Short; Code[4]) { TableRelation = if (Kind = const(X)) "MRO E"; }
        field(5; BlankCond; Code[20]) { TableRelation = if (Kind = const(X)) "MRO E"; }
    }
    keys { key(PK; Id) { } }
}

tableextension 71604 "MRO Other Line Ext" extends "MRO Other Line"
{
    fields
    {
        modify(Numbered) { TableRelation = "MRO E"; }
        modify(Short) { TableRelation = "MRO E"; }
        modify(BlankCond) { TableRelation = if (Kind = const(" ")) "MRO E"; }
    }
}

table 71600 "MRO Line"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Kind; Option) { OptionMembers = X,Y,Z; }
        field(3; Shade; Enum "MRO Shade") { }
        field(4; Number; Integer) { }
        field(5; Count; Integer) { FieldClass = FlowField; CalcFormula = count("MRO Apps Line"); }
        field(10; CondPlain; Code[20]) { TableRelation = if (Kind = const(X)) "MRO C"; }
        field(11; PlainCond; Code[20]) { TableRelation = "MRO C"; }
        field(12; EnumCond; Code[20]) { TableRelation = if (Shade = const(Dark)) "MRO C"; }
        field(13; IntCond; Code[20]) { TableRelation = if (Number = const(1)) "MRO C"; }
        field(14; OrderPlain; Code[20]) { }
        field(15; OrderSame; Code[20]) { }
        field(16; Listed; Code[20]) { }
        field(17; FlowCond; Code[20]) { TableRelation = if (Count = const(0)) "MRO C"; }
    }
    keys { key(PK; Id) { } }
}

tableextension 71602 "MRO Line Two" extends "MRO Line"
{
    fields
    {
        modify(CondPlain) { TableRelation = "MRO D"; }
        modify(PlainCond) { TableRelation = if (Kind = const(X)) "MRO D"; }
        modify(EnumCond) { TableRelation = "MRO D"; }
        modify(IntCond) { TableRelation = "MRO D"; }
        modify(OrderPlain) { TableRelation = "MRO C"; }
        modify(OrderSame) { TableRelation = "MRO C"; }
        modify(Listed) { TableRelation = "MRO C"; }
        modify(FlowCond) { TableRelation = "MRO D"; }
    }
}

tableextension 71601 "MRO Line One" extends "MRO Line"
{
    fields
    {
        modify(OrderPlain) { TableRelation = "MRO D"; }
        modify(OrderSame) { TableRelation = "MRO C"; }
    }
}

tableextension 71603 "MRO Line Three" extends "MRO Line"
{
    fields
    {
        modify(Listed) { TableRelation = "MRO D"; }
    }
}

page 71600 "MRO Card"
{
    PageType = Card;
    SourceTable = "MRO Other Line";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Short; Rec.Short) { }
        }
    }
}

// A test after a refused one is flagged: first what both binaries pass, then what main refuses, then what stays refused.
codeunit 71610 "MRO Unchanged Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seen: Text;

    [Test]
    procedure Validate_CondPlain()
    // A pinned mix: a clean pass before and after.
    var
        Line: Record "MRO Line";
    begin
        Seed();
        Check(Line.FieldNo(CondPlain), Line.Kind::X, 'ONLYA');
        Check(Line.FieldNo(CondPlain), Line.Kind::X, 'ONLYB');
        Check(Line.FieldNo(CondPlain), Line.Kind::Y, 'ONLYB');
        Same(Seen, 'taken|MRO C|taken|');
    end;

    [Test]
    procedure Validate_OrderSame()
    // Both extensions name one table.
    var
        Line: Record "MRO Line";
    begin
        Seed();
        Check(Line.FieldNo(OrderSame), Line.Kind::X, 'ONLYA');
        Check(Line.FieldNo(OrderSame), Line.Kind::X, 'ONLYB');
        Same(Seen, 'taken|MRO C|');
    end;

    [Test]
    procedure Validate_Listed()
    // The lower object id stands first in this file: a clean pass before and after.
    var
        Line: Record "MRO Line";
    begin
        Seed();
        Check(Line.FieldNo(Listed), Line.Kind::X, 'ONLYA');
        Check(Line.FieldNo(Listed), Line.Kind::X, 'ONLYB');
        Same(Seen, 'taken|MRO C|');
    end;

    [Test]
    procedure Rename_NoRowHolds()
    // No row holds the key: a clean pass before and after.
    var
        Line: Record "MRO Line";
        Related: Record "MRO C";
        Id: Integer;
    begin
        Seed();
        Insert(Line.FieldNo(CondPlain), 1, Line.Kind::X, 'BOTH');
        Insert(Line.FieldNo(CondPlain), 2, Line.Kind::Y, 'BOTH');
        Related.Get('ONLYA');
        Related.Rename('NEW');
        for Id := 1 to 2 do begin
            Line.Get(Id);
            Seen += Line.CondPlain + '|';
        end;
        Same(Seen, 'BOTH|BOTH|');
    end;

    [Test]
    procedure Rename_ConditionFails()
    // The condition of the arm fails for the row: a clean pass before and after.
    var
        Line: Record "MRO Line";
        Related: Record "MRO C";
        Id: Integer;
    begin
        Seed();
        Insert(Line.FieldNo(CondPlain), 1, Line.Kind::Y, 'BOTH');
        Related.Get('BOTH');
        Related.Rename('NEW');
        for Id := 1 to 1 do begin
            Line.Get(Id);
            Seen += Line.CondPlain + '|';
        end;
        Same(Seen, 'BOTH|');
    end;

    [Test]
    procedure Columns_Listed()
    // The order of the file.
    var
        Line: Record "MRO Line";
        FieldRow: Record Field;
    begin
        Seed();
        FieldRow.Get(Database::"MRO Line", Line.FieldNo(Listed));
        Seen := Format(FieldRow.RelationTableNo);
        Same(Seen, '71601');
    end;

    [Test]
    procedure Metadata_Listed()
    // The order of the file: a clean pass before and after.
    var
        Line: Record "MRO Line";
        Relations: Record "Table Relations Metadata";
    begin
        Seed();
        Relations.SetRange("Table ID", Database::"MRO Line");
        Relations.SetRange("Field No.", Line.FieldNo(Listed));
        Relations.FindSet();
        repeat
            Seen += Format(Relations."Related Table ID") + '|';
        until Relations.Next() = 0;
        Same(Seen, '71601|71602|');
    end;

    [Test]
    procedure Apps_Bare()
    // P has the lower app id.
    var
        Line: Record "MRO Apps Line";
        LineRef: RecordRef;
    begin
        Seed();
        LineRef.GetTable(Line);
        Seen := Format(LineRef.Field(Line.FieldNo(Bare)).Relation) + '|';
        LineRef.Field(Line.FieldNo(Kind)).Value := 0;
        if TryCheck(LineRef, Line.FieldNo(Bare), 'ONLYA') then
            Seen += 'taken|'
        else
            Seen += Related() + '|';
        LineRef.Field(Line.FieldNo(Kind)).Value := 0;
        if TryCheck(LineRef, Line.FieldNo(Bare), 'ONLYB') then
            Seen += 'taken|'
        else
            Seen += Related() + '|';
        Same(Seen, '71700|taken|MRO A|');
    end;

    [Test]
    procedure Apps_Owned()
    // The own relation stands first: a clean pass before and after.
    var
        Line: Record "MRO Apps Line";
        LineRef: RecordRef;
    begin
        Seed();
        LineRef.GetTable(Line);
        Seen := Format(LineRef.Field(Line.FieldNo(Owned)).Relation) + '|';
        LineRef.Field(Line.FieldNo(Kind)).Value := 0;
        if TryCheck(LineRef, Line.FieldNo(Owned), 'ONLYA') then
            Seen += 'taken|'
        else
            Seen += Related() + '|';
        Same(Seen, '71700|taken|');
    end;

    local procedure Seed()
    var
        Line: Record "MRO Line";
        A: Record "MRO A";
        B: Record "MRO B";
        C: Record "MRO C";
        D: Record "MRO D";
    begin
        Seen := '';
        Line.DeleteAll();
        A.DeleteAll();
        B.DeleteAll();
        C.DeleteAll();
        D.DeleteAll();
        A.Code := 'ONLYA';
        A.Insert();
        A.Code := 'BOTH';
        A.Insert();
        B.Code := 'ONLYB';
        B.Insert();
        B.Code := 'BOTH';
        B.Insert();
        C.Code := 'ONLYA';
        C.Insert();
        C.Code := 'BOTH';
        C.Insert();
        D.Code := 'ONLYB';
        D.Insert();
        D.Code := 'BOTH';
        D.Insert();
        Commit();
    end;

    local procedure Check(FieldNo: Integer; Kind: Option; Value: Text)
    var
        Line: Record "MRO Line";
        LineRef: RecordRef;
    begin
        Line.Kind := Kind;
        LineRef.GetTable(Line);
        if TryCheck(LineRef, FieldNo, Value) then
            Seen += 'taken|'
        else
            Seen += Related() + '|';
    end;

    [TryFunction]
    local procedure TryCheck(LineRef: RecordRef; FieldNo: Integer; Value: Text)
    begin
        if LineRef.Field(FieldNo).Type = FieldType::Integer then
            LineRef.Field(FieldNo).Validate(7)
        else
            LineRef.Field(FieldNo).Validate(Value);
    end;

    /// The related table that the last error names, or the error.
    local procedure Related(): Text
    var
        Words: Text;
        Start: Integer;
    begin
        Words := 'cannot be found in the related table (';
        Start := StrPos(GetLastErrorText(), Words);
        if Start = 0 then
            exit(GetLastErrorText());
        Words := CopyStr(GetLastErrorText(), Start + StrLen(Words));
        exit(CopyStr(Words, 1, StrPos(Words, ')') - 1));
    end;

    local procedure Insert(FieldNo: Integer; Id: Integer; Kind: Option; Value: Code[20])
    var
        Line: Record "MRO Line";
        LineRef: RecordRef;
    begin
        Line.Id := Id;
        Line.Kind := Kind;
        LineRef.GetTable(Line);
        LineRef.Field(FieldNo).Value := Value;
        LineRef.Insert();
    end;

    local procedure Same(Actual: Text; Expected: Text)
    begin
        if Actual <> Expected then
            Error('%1 instead of %2', Actual, Expected);
    end;
}

codeunit 71611 "MRO Served Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seen: Text;

    [Test]
    procedure Validate_PlainCond()
    var
        Line: Record "MRO Line";
    begin
        Seed();
        Check(Line.FieldNo(PlainCond), Line.Kind::X, 'ONLYB');
        Check(Line.FieldNo(PlainCond), Line.Kind::Y, 'ONLYA');
        Same(Seen, 'MRO C|taken|');
    end;

    [Test]
    procedure Validate_EnumCond()
    // Shade is Light: the second arm.
    var
        Line: Record "MRO Line";
    begin
        Seed();
        Check(Line.FieldNo(EnumCond), Line.Kind::X, 'ONLYB');
        Check(Line.FieldNo(EnumCond), Line.Kind::Y, 'ONLYA');
        Same(Seen, 'taken|MRO D|');
    end;

    [Test]
    procedure Validate_IntCond()
    // Number is 0: the second arm.
    var
        Line: Record "MRO Line";
    begin
        Seed();
        Check(Line.FieldNo(IntCond), Line.Kind::X, 'ONLYB');
        Check(Line.FieldNo(IntCond), Line.Kind::Y, 'ONLYA');
        Same(Seen, 'taken|MRO D|');
    end;

    [Test]
    procedure Validate_FlowCond()
    // The condition is on a FlowField that counts no row.
    var
        Line: Record "MRO Line";
    begin
        Seed();
        Check(Line.FieldNo(FlowCond), Line.Kind::X, 'ONLYA');
        Check(Line.FieldNo(FlowCond), Line.Kind::Y, 'ONLYB');
        Same(Seen, 'taken|MRO C|');
    end;

    [Test]
    procedure Validate_OrderPlain()
    // The lower object id stands later in this file.
    var
        Line: Record "MRO Line";
    begin
        Seed();
        Check(Line.FieldNo(OrderPlain), Line.Kind::X, 'ONLYA');
        Check(Line.FieldNo(OrderPlain), Line.Kind::X, 'ONLYB');
        Same(Seen, 'MRO D|taken|');
    end;

    [Test]
    procedure Validate_Blank()
    // A blank value is not checked.
    var
        Line: Record "MRO Line";
    begin
        Seed();
        Check(Line.FieldNo(PlainCond), Line.Kind::X, '');
        Same(Seen, 'taken|');
    end;

    [Test]
    procedure RecordValidate_PlainCond()
    var
        Line: Record "MRO Line";
    begin
        Seed();
        Line.Kind := Line.Kind::X;
        asserterror Line.Validate(PlainCond, 'ONLYB');
        Seen += Related() + '|';
        Line.Validate(PlainCond, 'ONLYA');
        Seen += Line.PlainCond;
        Same(Seen, 'MRO C|ONLYA');
    end;

    [Test]
    procedure Rename_PlainCond_B()
    // An earlier arm applies to the row, it follows the later one all the same.
    var
        Line: Record "MRO Line";
        Related: Record "MRO D";
        Id: Integer;
    begin
        Seed();
        Insert(Line.FieldNo(PlainCond), 1, Line.Kind::X, 'BOTH');
        Insert(Line.FieldNo(PlainCond), 2, Line.Kind::Y, 'BOTH');
        Related.Get('BOTH');
        Related.Rename('NEW');
        for Id := 1 to 2 do begin
            Line.Get(Id);
            Seen += Line.PlainCond + '|';
        end;
        Same(Seen, 'NEW|BOTH|');
    end;

    [Test]
    procedure Rename_CondPlain_A()
    var
        Line: Record "MRO Line";
        Related: Record "MRO C";
        Id: Integer;
    begin
        Seed();
        Insert(Line.FieldNo(CondPlain), 1, Line.Kind::X, 'BOTH');
        Insert(Line.FieldNo(CondPlain), 2, Line.Kind::Y, 'BOTH');
        Related.Get('BOTH');
        Related.Rename('NEW');
        for Id := 1 to 2 do begin
            Line.Get(Id);
            Seen += Line.CondPlain + '|';
        end;
        Same(Seen, 'NEW|BOTH|');
    end;

    [Test]
    procedure Rename_CondPlain_B()
    var
        Line: Record "MRO Line";
        Related: Record "MRO D";
        Id: Integer;
    begin
        Seed();
        Insert(Line.FieldNo(CondPlain), 1, Line.Kind::X, 'BOTH');
        Insert(Line.FieldNo(CondPlain), 2, Line.Kind::Y, 'BOTH');
        Related.Get('BOTH');
        Related.Rename('NEW');
        for Id := 1 to 2 do begin
            Line.Get(Id);
            Seen += Line.CondPlain + '|';
        end;
        Same(Seen, 'NEW|NEW|');
    end;

    [Test]
    procedure Columns_OrderPlain()
    var
        Line: Record "MRO Line";
        FieldRow: Record Field;
    begin
        Seed();
        FieldRow.Get(Database::"MRO Line", Line.FieldNo(OrderPlain));
        Seen := Format(FieldRow.RelationTableNo);
        Same(Seen, '71602');
    end;

    [Test]
    procedure Columns_FilterOnOrderPlain()
    // A filter on the column leaves the row out.
    var
        Line: Record "MRO Line";
        FieldRow: Record Field;
    begin
        Seed();
        FieldRow.SetRange(TableNo, Database::"MRO Line");
        FieldRow.SetRange("No.", Line.FieldNo(OrderPlain));
        FieldRow.SetRange(RelationTableNo, Database::"MRO C");
        if FieldRow.IsEmpty() then
            Seen := 'empty';
        Same(Seen, 'empty');
    end;

    [Test]
    procedure Metadata_PlainCond()
    var
        Line: Record "MRO Line";
        Relations: Record "Table Relations Metadata";
    begin
        Seed();
        Relations.SetRange("Table ID", Database::"MRO Line");
        Relations.SetRange("Field No.", Line.FieldNo(PlainCond));
        Relations.FindSet();
        repeat
            Seen += Format(Relations."Related Table ID") + '|';
        until Relations.Next() = 0;
        Same(Seen, '71601|71602|');
    end;

    [Test]
    procedure Metadata_OrderPlain()
    var
        Line: Record "MRO Line";
        Relations: Record "Table Relations Metadata";
    begin
        Seed();
        Relations.SetRange("Table ID", Database::"MRO Line");
        Relations.SetRange("Field No.", Line.FieldNo(OrderPlain));
        Relations.FindSet();
        repeat
            Seen += Format(Relations."Related Table ID") + '|';
        until Relations.Next() = 0;
        Same(Seen, '71602|71601|');
    end;

    [Test]
    procedure Apps_Mixed()
    // P has a condition, Q has none.
    var
        Line: Record "MRO Apps Line";
        LineRef: RecordRef;
    begin
        Seed();
        LineRef.GetTable(Line);
        Seen := Format(LineRef.Field(Line.FieldNo(Mixed)).Relation) + '|';
        LineRef.Field(Line.FieldNo(Kind)).Value := 0;
        if TryCheck(LineRef, Line.FieldNo(Mixed), 'ONLYB') then
            Seen += 'taken|'
        else
            Seen += Related() + '|';
        LineRef.Field(Line.FieldNo(Kind)).Value := 1;
        if TryCheck(LineRef, Line.FieldNo(Mixed), 'ONLYB') then
            Seen += 'taken|'
        else
            Seen += Related() + '|';
        Same(Seen, '71700|MRO A|taken|');
    end;

    [Test]
    procedure Apps_Pulled()
    // App S has the lowest id and depends on Q, so Q comes before P.
    var
        Line: Record "MRO Pulled Line";
        LineRef: RecordRef;
    begin
        Seed();
        LineRef.GetTable(Line);
        Seen := Format(LineRef.Field(Line.FieldNo(Bare)).Relation) + '|';
        LineRef.Field(Line.FieldNo(Kind)).Value := 0;
        if TryCheck(LineRef, Line.FieldNo(Bare), 'ONLYB') then
            Seen += 'taken|'
        else
            Seen += Related() + '|';
        LineRef.Field(Line.FieldNo(Kind)).Value := 0;
        if TryCheck(LineRef, Line.FieldNo(Bare), 'ONLYA') then
            Seen += 'taken|'
        else
            Seen += Related() + '|';
        Same(Seen, '71701|taken|MRO B|');
    end;

    local procedure Seed()
    var
        Line: Record "MRO Line";
        A: Record "MRO A";
        B: Record "MRO B";
        C: Record "MRO C";
        D: Record "MRO D";
    begin
        Seen := '';
        Line.DeleteAll();
        A.DeleteAll();
        B.DeleteAll();
        C.DeleteAll();
        D.DeleteAll();
        A.Code := 'ONLYA';
        A.Insert();
        A.Code := 'BOTH';
        A.Insert();
        B.Code := 'ONLYB';
        B.Insert();
        B.Code := 'BOTH';
        B.Insert();
        C.Code := 'ONLYA';
        C.Insert();
        C.Code := 'BOTH';
        C.Insert();
        D.Code := 'ONLYB';
        D.Insert();
        D.Code := 'BOTH';
        D.Insert();
        Commit();
    end;

    local procedure Check(FieldNo: Integer; Kind: Option; Value: Text)
    var
        Line: Record "MRO Line";
        LineRef: RecordRef;
    begin
        Line.Kind := Kind;
        LineRef.GetTable(Line);
        if TryCheck(LineRef, FieldNo, Value) then
            Seen += 'taken|'
        else
            Seen += Related() + '|';
    end;

    [TryFunction]
    local procedure TryCheck(LineRef: RecordRef; FieldNo: Integer; Value: Text)
    begin
        if LineRef.Field(FieldNo).Type = FieldType::Integer then
            LineRef.Field(FieldNo).Validate(7)
        else
            LineRef.Field(FieldNo).Validate(Value);
    end;

    /// The related table that the last error names, or the error.
    local procedure Related(): Text
    var
        Words: Text;
        Start: Integer;
    begin
        Words := 'cannot be found in the related table (';
        Start := StrPos(GetLastErrorText(), Words);
        if Start = 0 then
            exit(GetLastErrorText());
        Words := CopyStr(GetLastErrorText(), Start + StrLen(Words));
        exit(CopyStr(Words, 1, StrPos(Words, ')') - 1));
    end;

    local procedure Insert(FieldNo: Integer; Id: Integer; Kind: Option; Value: Code[20])
    var
        Line: Record "MRO Line";
        LineRef: RecordRef;
    begin
        Line.Id := Id;
        Line.Kind := Kind;
        LineRef.GetTable(Line);
        LineRef.Field(FieldNo).Value := Value;
        LineRef.Insert();
    end;

    local procedure Same(Actual: Text; Expected: Text)
    begin
        if Actual <> Expected then
            Error('%1 instead of %2', Actual, Expected);
    end;
}

codeunit 71612 "MRO Refused Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seen: Text;

    [Test]
    procedure Validate_Numbered()
    // An Integer field related to a Code key.
    var
        Line: Record "MRO Other Line";
    begin
        Seed();
        Check(Line.FieldNo(Numbered), Line.Kind::X, '7');
        Same(Seen, 'MRO E|');
    end;

    [Test]
    procedure Page_Short()
    // A related key longer than the field: BC words the length error of a control in its own way.
    var
        Line: Record "MRO Other Line";
        Card: TestPage "MRO Card";
    begin
        Seed();
        Line.DeleteAll();
        Line.Insert();
        Card.OpenEdit();
        Card.GoToRecord(Line);
        asserterror Card.Short.SetValue('ONLYA');
        if StrPos(GetLastErrorText(), 'Validation error for Field: Short') <> 1 then
            Error(GetLastErrorText());
    end;

    [Test]
    procedure Validate_BlankCond()
    // The extension asks for a blank member that is not the first: no arm applies to Y.
    var
        Line: Record "MRO Other Line";
    begin
        Seed();
        Check(Line.FieldNo(BlankCond), Line.Kind::Y, 'ONLYA');
        Same(Seen, 'taken|');
    end;

    [Test]
    procedure Rename_ToBlank()
    var
        Line: Record "MRO Line";
        Related: Record "MRO C";
    begin
        Seed();
        Related.Get('BOTH');
        asserterror Related.Rename('');
        Seen := CopyStr(GetLastErrorText(), 1, 17);
        Same(Seen, 'The Code field on');
    end;

    local procedure Seed()
    var
        Line: Record "MRO Line";
        A: Record "MRO A";
        B: Record "MRO B";
        C: Record "MRO C";
        D: Record "MRO D";
    begin
        Seen := '';
        Line.DeleteAll();
        A.DeleteAll();
        B.DeleteAll();
        C.DeleteAll();
        D.DeleteAll();
        A.Code := 'ONLYA';
        A.Insert();
        A.Code := 'BOTH';
        A.Insert();
        B.Code := 'ONLYB';
        B.Insert();
        B.Code := 'BOTH';
        B.Insert();
        C.Code := 'ONLYA';
        C.Insert();
        C.Code := 'BOTH';
        C.Insert();
        D.Code := 'ONLYB';
        D.Insert();
        D.Code := 'BOTH';
        D.Insert();
        Commit();
    end;

    local procedure Check(FieldNo: Integer; Kind: Option; Value: Text)
    var
        Line: Record "MRO Other Line";
        LineRef: RecordRef;
    begin
        Line.Kind := Kind;
        LineRef.GetTable(Line);
        if TryCheck(LineRef, FieldNo, Value) then
            Seen += 'taken|'
        else
            Seen += Related() + '|';
    end;

    [TryFunction]
    local procedure TryCheck(LineRef: RecordRef; FieldNo: Integer; Value: Text)
    begin
        if LineRef.Field(FieldNo).Type = FieldType::Integer then
            LineRef.Field(FieldNo).Validate(7)
        else
            LineRef.Field(FieldNo).Validate(Value);
    end;

    /// The related table that the last error names, or the error.
    local procedure Related(): Text
    var
        Words: Text;
        Start: Integer;
    begin
        Words := 'cannot be found in the related table (';
        Start := StrPos(GetLastErrorText(), Words);
        if Start = 0 then
            exit(GetLastErrorText());
        Words := CopyStr(GetLastErrorText(), Start + StrLen(Words));
        exit(CopyStr(Words, 1, StrPos(Words, ')') - 1));
    end;

    local procedure Same(Actual: Text; Expected: Text)
    begin
        if Actual <> Expected then
            Error('%1 instead of %2', Actual, Expected);
    end;
}
