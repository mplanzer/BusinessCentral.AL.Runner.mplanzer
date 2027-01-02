// The shapes next to corpus-pr3360:"TP Option Without Member": a read after SetValue over a number without a member, and on a page without a row.
page 87890 "NB Option Shapes"
{
    PageType = Card;
    SourceTable = "NB Option Row";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Plain; Rec.Opt) {  }
            }
        }
    }
}

table 87890 "NB Option Row"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Opt; Option) { OptionMembers = Zero,One,Two,,Four; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 87890 "NB Option Shape Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Store(NewNumber: Integer)
    var
        Row: Record "NB Option Row";
    begin
        Row.DeleteAll();
        Row."No." := 'R1';
        Row.Opt := NewNumber;
        Row.Insert();
    end;

    [Test]
    procedure Plain_SetNumberWithoutMember()
    var
        Pg: TestPage "NB Option Shapes";
    begin
        Store(0);
        Pg.OpenEdit();
        Pg.Plain.SetValue(999);
        Error('reads ' + Pg.Plain.Value() + Format(Pg.Plain.AsInteger()));
    end;

    [Test]
    procedure Plain_SetOneOverNumberWithoutMember()
    var
        Pg: TestPage "NB Option Shapes";
    begin
        Store(999);
        Pg.OpenEdit();
        Pg.Plain.SetValue('One');
        Error('reads ' + Pg.Plain.Value() + Format(Pg.Plain.AsInteger()));
    end;

    [Test]
    procedure Plain_NoRow()
    var
        Row: Record "NB Option Row";
        Pg: TestPage "NB Option Shapes";
    begin
        Row.DeleteAll();
        Pg.OpenView();
        Error('reads ' + Pg.Plain.Value() + Format(Pg.Plain.AsInteger()));
    end;
}
