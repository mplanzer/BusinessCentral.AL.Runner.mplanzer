// A temporary lone ListPart whose OnOpenPage fills it and gets a row with Rec.Get, under a host without a row
// (corpus PR 3361 measures the row left by the last Insert only).

page 87972 "NB Lone Get Lines"
{
    PageType = ListPart;
    SourceTable = "NB Lone Line";
    SourceTableTemporary = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."No.") { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        AddLine('A1');
        AddLine('B2');
        AddLine('B3');
        Rec.Get('B2');
    end;

    local procedure AddLine(LineNo: Code[10])
    begin
        Rec."No." := LineNo;
        Rec.Insert();
    end;
}

page 87973 "NB Lone Get Card Host"
{
    PageType = Card;
    SourceTable = "NB Lone Host";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { }
            part(Lines; "NB Lone Get Lines") { }
        }
    }
}

page 87974 "NB Lone Get Document Host"
{
    PageType = Document;
    SourceTable = "NB Lone Host";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { }
            part(Lines; "NB Lone Get Lines") { }
        }
    }
}

page 87975 "NB Lone Get ListPlus Host"
{
    PageType = ListPlus;
    SourceTable = "NB Lone Host";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { }
            part(Lines; "NB Lone Get Lines") { }
        }
    }
}

codeunit 87962 "NB Lone Get Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Initialize(HostRow: Boolean)
    var
        Host: Record "NB Lone Host";
    begin
        Host.DeleteAll();
        if HostRow then begin
            Host."No." := 'H';
            Host.Insert();
        end;
    end;

    [Test]
    procedure Card_NoRow_OpenView_Value()
    var
        Pg: TestPage "NB Lone Get Card Host";
    begin
        Initialize(false);
        Pg.OpenView();
        Error('reads ' + Pg.Lines.LineNo.Value());
    end;

    [Test]
    procedure Card_NoRow_OpenView_NextPrevious()
    var
        Pg: TestPage "NB Lone Get Card Host";
    begin
        Initialize(false);
        Pg.OpenView();
        Error('reads ' + Format(Pg.Lines.Next()) + Pg.Lines.LineNo.Value() + Format(Pg.Lines.Previous()) + Pg.Lines.LineNo.Value());
    end;

    [Test]
    procedure Card_NoRow_OpenEdit_Value()
    var
        Pg: TestPage "NB Lone Get Card Host";
    begin
        Initialize(false);
        Pg.OpenEdit();
        Error('reads ' + Pg.Lines.LineNo.Value());
    end;

    [Test]
    procedure Card_NoRow_OpenEdit_NextPrevious()
    var
        Pg: TestPage "NB Lone Get Card Host";
    begin
        Initialize(false);
        Pg.OpenEdit();
        Error('reads ' + Format(Pg.Lines.Next()) + Pg.Lines.LineNo.Value() + Format(Pg.Lines.Previous()) + Pg.Lines.LineNo.Value());
    end;

    [Test]
    procedure Card_Row_OpenView_Value()
    var
        Pg: TestPage "NB Lone Get Card Host";
    begin
        Initialize(true);
        Pg.OpenView();
        Error('reads ' + Pg.Lines.LineNo.Value());
    end;

    [Test]
    procedure Card_Row_OpenView_NextPrevious()
    var
        Pg: TestPage "NB Lone Get Card Host";
    begin
        Initialize(true);
        Pg.OpenView();
        Error('reads ' + Format(Pg.Lines.Next()) + Pg.Lines.LineNo.Value() + Format(Pg.Lines.Previous()) + Pg.Lines.LineNo.Value());
    end;

    [Test]
    procedure Card_Row_OpenEdit_Value()
    var
        Pg: TestPage "NB Lone Get Card Host";
    begin
        Initialize(true);
        Pg.OpenEdit();
        Error('reads ' + Pg.Lines.LineNo.Value());
    end;

    [Test]
    procedure Card_Row_OpenEdit_NextPrevious()
    var
        Pg: TestPage "NB Lone Get Card Host";
    begin
        Initialize(true);
        Pg.OpenEdit();
        Error('reads ' + Format(Pg.Lines.Next()) + Pg.Lines.LineNo.Value() + Format(Pg.Lines.Previous()) + Pg.Lines.LineNo.Value());
    end;

    [Test]
    procedure Document_NoRow_OpenView_Value()
    var
        Pg: TestPage "NB Lone Get Document Host";
    begin
        Initialize(false);
        Pg.OpenView();
        Error('reads ' + Pg.Lines.LineNo.Value());
    end;

    [Test]
    procedure Document_NoRow_OpenView_NextPrevious()
    var
        Pg: TestPage "NB Lone Get Document Host";
    begin
        Initialize(false);
        Pg.OpenView();
        Error('reads ' + Format(Pg.Lines.Next()) + Pg.Lines.LineNo.Value() + Format(Pg.Lines.Previous()) + Pg.Lines.LineNo.Value());
    end;

    [Test]
    procedure Document_NoRow_OpenEdit_Value()
    var
        Pg: TestPage "NB Lone Get Document Host";
    begin
        Initialize(false);
        Pg.OpenEdit();
        Error('reads ' + Pg.Lines.LineNo.Value());
    end;

    [Test]
    procedure Document_NoRow_OpenEdit_NextPrevious()
    var
        Pg: TestPage "NB Lone Get Document Host";
    begin
        Initialize(false);
        Pg.OpenEdit();
        Error('reads ' + Format(Pg.Lines.Next()) + Pg.Lines.LineNo.Value() + Format(Pg.Lines.Previous()) + Pg.Lines.LineNo.Value());
    end;

    [Test]
    procedure Document_Row_OpenView_Value()
    var
        Pg: TestPage "NB Lone Get Document Host";
    begin
        Initialize(true);
        Pg.OpenView();
        Error('reads ' + Pg.Lines.LineNo.Value());
    end;

    [Test]
    procedure Document_Row_OpenView_NextPrevious()
    var
        Pg: TestPage "NB Lone Get Document Host";
    begin
        Initialize(true);
        Pg.OpenView();
        Error('reads ' + Format(Pg.Lines.Next()) + Pg.Lines.LineNo.Value() + Format(Pg.Lines.Previous()) + Pg.Lines.LineNo.Value());
    end;

    [Test]
    procedure Document_Row_OpenEdit_Value()
    var
        Pg: TestPage "NB Lone Get Document Host";
    begin
        Initialize(true);
        Pg.OpenEdit();
        Error('reads ' + Pg.Lines.LineNo.Value());
    end;

    [Test]
    procedure Document_Row_OpenEdit_NextPrevious()
    var
        Pg: TestPage "NB Lone Get Document Host";
    begin
        Initialize(true);
        Pg.OpenEdit();
        Error('reads ' + Format(Pg.Lines.Next()) + Pg.Lines.LineNo.Value() + Format(Pg.Lines.Previous()) + Pg.Lines.LineNo.Value());
    end;

    [Test]
    procedure ListPlus_NoRow_OpenView_Value()
    var
        Pg: TestPage "NB Lone Get ListPlus Host";
    begin
        Initialize(false);
        Pg.OpenView();
        Error('reads ' + Pg.Lines.LineNo.Value());
    end;

    [Test]
    procedure ListPlus_NoRow_OpenView_NextPrevious()
    var
        Pg: TestPage "NB Lone Get ListPlus Host";
    begin
        Initialize(false);
        Pg.OpenView();
        Error('reads ' + Format(Pg.Lines.Next()) + Pg.Lines.LineNo.Value() + Format(Pg.Lines.Previous()) + Pg.Lines.LineNo.Value());
    end;

    [Test]
    procedure ListPlus_NoRow_OpenEdit_Value()
    var
        Pg: TestPage "NB Lone Get ListPlus Host";
    begin
        Initialize(false);
        Pg.OpenEdit();
        Error('reads ' + Pg.Lines.LineNo.Value());
    end;

    [Test]
    procedure ListPlus_NoRow_OpenEdit_NextPrevious()
    var
        Pg: TestPage "NB Lone Get ListPlus Host";
    begin
        Initialize(false);
        Pg.OpenEdit();
        Error('reads ' + Format(Pg.Lines.Next()) + Pg.Lines.LineNo.Value() + Format(Pg.Lines.Previous()) + Pg.Lines.LineNo.Value());
    end;

    [Test]
    procedure ListPlus_Row_OpenView_Value()
    var
        Pg: TestPage "NB Lone Get ListPlus Host";
    begin
        Initialize(true);
        Pg.OpenView();
        Error('reads ' + Pg.Lines.LineNo.Value());
    end;

    [Test]
    procedure ListPlus_Row_OpenView_NextPrevious()
    var
        Pg: TestPage "NB Lone Get ListPlus Host";
    begin
        Initialize(true);
        Pg.OpenView();
        Error('reads ' + Format(Pg.Lines.Next()) + Pg.Lines.LineNo.Value() + Format(Pg.Lines.Previous()) + Pg.Lines.LineNo.Value());
    end;

    [Test]
    procedure ListPlus_Row_OpenEdit_Value()
    var
        Pg: TestPage "NB Lone Get ListPlus Host";
    begin
        Initialize(true);
        Pg.OpenEdit();
        Error('reads ' + Pg.Lines.LineNo.Value());
    end;

    [Test]
    procedure ListPlus_Row_OpenEdit_NextPrevious()
    var
        Pg: TestPage "NB Lone Get ListPlus Host";
    begin
        Initialize(true);
        Pg.OpenEdit();
        Error('reads ' + Format(Pg.Lines.Next()) + Pg.Lines.LineNo.Value() + Format(Pg.Lines.Previous()) + Pg.Lines.LineNo.Value());
    end;
}
