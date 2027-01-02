// Shapes next to corpus-pr3361:"TP Lone Part Tests": a Provider part behind the lone part, a hidden part, a page extension, a subscriber,
// actions, a procedure the host calls, other host types, a host without a source table, a host run by code, and writes.
table 87960 "NB Lone Host"
{
    fields { field(1; "No."; Code[10]) { } }
    keys { key(PK; "No.") { } }
}

table 87961 "NB Lone Line"
{
    fields { field(1; "No."; Code[10]) { } field(2; Note; Text[30]) { } }
    keys { key(PK; "No.") { } }
}

codeunit 87960 "NB Lone Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    [EventSubscriber(ObjectType::Page, Page::"NB Lone Sub", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure OnRow(var Rec: Record "NB Lone Line")
    begin
        Add('sub' + Rec."No.");
    end;
}

pageextension 87960 "NB Lone Ext Ext" extends "NB Lone Ext"
{
    trigger OnAfterGetRecord()
    begin
        Log.Add('ext' + Rec."No.");
    end;

    var
        Log: Codeunit "NB Lone Log";
}

page 87960 "NB Lone Lines"
{
    PageType = ListPart;
    SourceTable = "NB Lone Line";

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

    procedure RowNo(): Text
    begin
        exit(Rec."No.");
    end;
}

page 87961 "NB Lone Ext"
{
    PageType = ListPart;
    SourceTable = "NB Lone Line";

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
}

page 87962 "NB Lone Sub"
{
    PageType = ListPart;
    SourceTable = "NB Lone Line";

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

    trigger OnAfterGetRecord()
    begin
        Log.Add('own' + Rec."No.");
    end;

    var
        Log: Codeunit "NB Lone Log";
}

page 87963 "NB Lone Act"
{
    PageType = ListPart;
    SourceTable = "NB Lone Line";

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

    actions
    {
        area(Processing)
        {
            action(LogRow)
            {
                trigger OnAction()
                begin
                    Log.Add('act' + Rec."No.");
                end;
            }
            action(NextRow)
            {
                trigger OnAction()
                begin
                    Rec.Next();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    var
        Log: Codeunit "NB Lone Log";
}

page 87964 "NB Lone Calc"
{
    PageType = ListPart;
    SourceTable = "NB Lone Line";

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

    trigger OnAfterGetCurrRecord()
    begin
        Seen := Rec."No.";
    end;

    var
        Seen: Text;

    procedure SeenNo(): Text
    begin
        exit(Seen);
    end;
}

page 87965 "NB Lone Card Host"
{
    PageType = Card;
    SourceTable = "NB Lone Host";

    layout
    {
        area(Content)
        {
            part(Lead; "NB Lone Lines") { }
            part(Follow; "NB Lone Lines") { Provider = Lead; SubPageLink = "No." = field("No."); }
            part(Hidden; "NB Lone Lines") { Visible = false; }
            part(Ext; "NB Lone Ext") { }
            part(Sub; "NB Lone Sub") { }
            part(Act; "NB Lone Act") { }
            part(Calc; "NB Lone Calc") { }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AskPart)
            {
                trigger OnAction()
                begin
                    Log.Add('ask' + CurrPage.Lead.Page.RowNo() + '/' + CurrPage.Calc.Page.SeenNo());
                end;
            }
        }
    }

    var
        Log: Codeunit "NB Lone Log";
}

page 87966 "NB Lone Document Host"
{
    PageType = Document;
    SourceTable = "NB Lone Host";

    layout
    {
        area(Content)
        {
            part(Lead; "NB Lone Lines") { }
            part(Follow; "NB Lone Lines") { Provider = Lead; SubPageLink = "No." = field("No."); }
            part(Hidden; "NB Lone Lines") { Visible = false; }
            part(Ext; "NB Lone Ext") { }
            part(Sub; "NB Lone Sub") { }
            part(Act; "NB Lone Act") { }
            part(Calc; "NB Lone Calc") { }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AskPart)
            {
                trigger OnAction()
                begin
                    Log.Add('ask' + CurrPage.Lead.Page.RowNo() + '/' + CurrPage.Calc.Page.SeenNo());
                end;
            }
        }
    }

    var
        Log: Codeunit "NB Lone Log";
}

page 87967 "NB Lone ListPlus Host"
{
    PageType = ListPlus;
    SourceTable = "NB Lone Host";

    layout
    {
        area(Content)
        {
            part(Lead; "NB Lone Lines") { }
            part(Follow; "NB Lone Lines") { Provider = Lead; SubPageLink = "No." = field("No."); }
            part(Hidden; "NB Lone Lines") { Visible = false; }
            part(Ext; "NB Lone Ext") { }
            part(Sub; "NB Lone Sub") { }
            part(Act; "NB Lone Act") { }
            part(Calc; "NB Lone Calc") { }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AskPart)
            {
                trigger OnAction()
                begin
                    Log.Add('ask' + CurrPage.Lead.Page.RowNo() + '/' + CurrPage.Calc.Page.SeenNo());
                end;
            }
        }
    }

    var
        Log: Codeunit "NB Lone Log";
}

page 87968 "NB Lone NavigatePage Host"
{
    PageType = NavigatePage;
    SourceTable = "NB Lone Host";

    layout
    {
        area(Content)
        {
            part(Lead; "NB Lone Lines") { }
            part(Follow; "NB Lone Lines") { Provider = Lead; SubPageLink = "No." = field("No."); }
            part(Hidden; "NB Lone Lines") { Visible = false; }
            part(Ext; "NB Lone Ext") { }
            part(Sub; "NB Lone Sub") { }
            part(Act; "NB Lone Act") { }
            part(Calc; "NB Lone Calc") { }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AskPart)
            {
                trigger OnAction()
                begin
                    Log.Add('ask' + CurrPage.Lead.Page.RowNo() + '/' + CurrPage.Calc.Page.SeenNo());
                end;
            }
        }
    }

    var
        Log: Codeunit "NB Lone Log";
}

page 87969 "NB Lone Worksheet Host"
{
    PageType = Worksheet;
    SourceTable = "NB Lone Host";

    layout
    {
        area(Content)
        {
            part(Lead; "NB Lone Lines") { }
            part(Follow; "NB Lone Lines") { Provider = Lead; SubPageLink = "No." = field("No."); }
            part(Hidden; "NB Lone Lines") { Visible = false; }
            part(Ext; "NB Lone Ext") { }
            part(Sub; "NB Lone Sub") { }
            part(Act; "NB Lone Act") { }
            part(Calc; "NB Lone Calc") { }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AskPart)
            {
                trigger OnAction()
                begin
                    Log.Add('ask' + CurrPage.Lead.Page.RowNo() + '/' + CurrPage.Calc.Page.SeenNo());
                end;
            }
        }
    }

    var
        Log: Codeunit "NB Lone Log";
}

page 87970 "NB Lone StandardDialog Host"
{
    PageType = StandardDialog;
    SourceTable = "NB Lone Host";

    layout
    {
        area(Content)
        {
            part(Lead; "NB Lone Lines") { }
            part(Follow; "NB Lone Lines") { Provider = Lead; SubPageLink = "No." = field("No."); }
            part(Hidden; "NB Lone Lines") { Visible = false; }
            part(Ext; "NB Lone Ext") { }
            part(Sub; "NB Lone Sub") { }
            part(Act; "NB Lone Act") { }
            part(Calc; "NB Lone Calc") { }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AskPart)
            {
                trigger OnAction()
                begin
                    Log.Add('ask' + CurrPage.Lead.Page.RowNo() + '/' + CurrPage.Calc.Page.SeenNo());
                end;
            }
        }
    }

    var
        Log: Codeunit "NB Lone Log";
}

page 87971 "NB Lone Sourceless Host"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            part(Lead; "NB Lone Lines") { }
            part(Hidden; "NB Lone Lines") { Visible = false; }
            part(Ext; "NB Lone Ext") { }
            part(Sub; "NB Lone Sub") { }
            part(Act; "NB Lone Act") { }
            part(Calc; "NB Lone Calc") { }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AskPart)
            {
                trigger OnAction()
                begin
                    Log.Add('ask' + CurrPage.Lead.Page.RowNo() + '/' + CurrPage.Calc.Page.SeenNo());
                end;
            }
        }
    }

    var
        Log: Codeunit "NB Lone Log";
}

codeunit 87961 "NB Lone Shape Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "NB Lone Log";

    local procedure Initialize()
    var
        Host: Record "NB Lone Host";
    begin
        Host.DeleteAll();
        NoLines();
        AddLine('A1');
        AddLine('B2');
        AddLine('B3');
        Log.Take();
    end;

    local procedure NoLines()
    var
        Line: Record "NB Lone Line";
    begin
        Line.DeleteAll();
    end;

    local procedure AddLine(LineNo: Code[10])
    var
        Line: Record "NB Lone Line";
    begin
        Line."No." := LineNo;
        Line.Insert();
    end;

    [Test]
    procedure Card_OpenView_Value()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Error('reads ' + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure Card_OpenView_FirstNext()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Error('reads ' + Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value() + Format(Pg.Lead.Next()) + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure Card_OpenEdit_Value()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Error('reads ' + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure Card_OpenEdit_FirstNext()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Error('reads ' + Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value() + Format(Pg.Lead.Next()) + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure Document_OpenView_Value()
    var
        Pg: TestPage "NB Lone Document Host";
    begin
        Initialize();
        Pg.OpenView();
        Error('reads ' + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure Document_OpenView_FirstNext()
    var
        Pg: TestPage "NB Lone Document Host";
    begin
        Initialize();
        Pg.OpenView();
        Error('reads ' + Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value() + Format(Pg.Lead.Next()) + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure Document_OpenEdit_Value()
    var
        Pg: TestPage "NB Lone Document Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Error('reads ' + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure Document_OpenEdit_FirstNext()
    var
        Pg: TestPage "NB Lone Document Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Error('reads ' + Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value() + Format(Pg.Lead.Next()) + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure ListPlus_OpenView_Value()
    var
        Pg: TestPage "NB Lone ListPlus Host";
    begin
        Initialize();
        Pg.OpenView();
        Error('reads ' + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure ListPlus_OpenView_FirstNext()
    var
        Pg: TestPage "NB Lone ListPlus Host";
    begin
        Initialize();
        Pg.OpenView();
        Error('reads ' + Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value() + Format(Pg.Lead.Next()) + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure ListPlus_OpenEdit_Value()
    var
        Pg: TestPage "NB Lone ListPlus Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Error('reads ' + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure ListPlus_OpenEdit_FirstNext()
    var
        Pg: TestPage "NB Lone ListPlus Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Error('reads ' + Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value() + Format(Pg.Lead.Next()) + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure NavigatePage_OpenView_Value()
    var
        Pg: TestPage "NB Lone NavigatePage Host";
    begin
        Initialize();
        Pg.OpenView();
        Error('reads ' + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure NavigatePage_OpenView_FirstNext()
    var
        Pg: TestPage "NB Lone NavigatePage Host";
    begin
        Initialize();
        Pg.OpenView();
        Error('reads ' + Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value() + Format(Pg.Lead.Next()) + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure NavigatePage_OpenEdit_Value()
    var
        Pg: TestPage "NB Lone NavigatePage Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Error('reads ' + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure NavigatePage_OpenEdit_FirstNext()
    var
        Pg: TestPage "NB Lone NavigatePage Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Error('reads ' + Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value() + Format(Pg.Lead.Next()) + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure Worksheet_OpenView_Value()
    var
        Pg: TestPage "NB Lone Worksheet Host";
    begin
        Initialize();
        Pg.OpenView();
        Error('reads ' + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure Worksheet_OpenView_FirstNext()
    var
        Pg: TestPage "NB Lone Worksheet Host";
    begin
        Initialize();
        Pg.OpenView();
        Error('reads ' + Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value() + Format(Pg.Lead.Next()) + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure Worksheet_OpenEdit_Value()
    var
        Pg: TestPage "NB Lone Worksheet Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Error('reads ' + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure Worksheet_OpenEdit_FirstNext()
    var
        Pg: TestPage "NB Lone Worksheet Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Error('reads ' + Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value() + Format(Pg.Lead.Next()) + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure StandardDialog_OpenView_Value()
    var
        Pg: TestPage "NB Lone StandardDialog Host";
    begin
        Initialize();
        Pg.OpenView();
        Error('reads ' + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure StandardDialog_OpenView_FirstNext()
    var
        Pg: TestPage "NB Lone StandardDialog Host";
    begin
        Initialize();
        Pg.OpenView();
        Error('reads ' + Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value() + Format(Pg.Lead.Next()) + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure StandardDialog_OpenEdit_Value()
    var
        Pg: TestPage "NB Lone StandardDialog Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Error('reads ' + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure StandardDialog_OpenEdit_FirstNext()
    var
        Pg: TestPage "NB Lone StandardDialog Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Error('reads ' + Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value() + Format(Pg.Lead.Next()) + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure Sourceless_OpenView_Value()
    var
        Pg: TestPage "NB Lone Sourceless Host";
    begin
        Initialize();
        Pg.OpenView();
        Error('reads ' + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure Sourceless_OpenView_FirstNext()
    var
        Pg: TestPage "NB Lone Sourceless Host";
    begin
        Initialize();
        Pg.OpenView();
        Error('reads ' + Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value() + Format(Pg.Lead.Next()) + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure Sourceless_OpenEdit_Value()
    var
        Pg: TestPage "NB Lone Sourceless Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Error('reads ' + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure Sourceless_OpenEdit_FirstNext()
    var
        Pg: TestPage "NB Lone Sourceless Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Error('reads ' + Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value() + Format(Pg.Lead.Next()) + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure Provider_OpenView_Value()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Error('reads ' + Pg.Follow.LineNo.Value());
    end;

    [Test]
    procedure Provider_OpenView_AfterNext()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Lead.Next();
        Error('reads ' + Pg.Follow.LineNo.Value());
    end;

    [Test]
    procedure Hidden_OpenView_Value()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Error('reads ' + Pg.Hidden.LineNo.Value());
    end;

    [Test]
    procedure Extension_OpenView_Value()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Error('reads ' + Pg.Ext.LineNo.Value() + Log.Take());
    end;

    [Test]
    procedure Subscriber_OpenView_Value()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Error('reads ' + Pg.Sub.LineNo.Value() + Log.Take());
    end;

    [Test]
    procedure Action_OpenView_LogRow()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Act.LogRow.Invoke();
        Error('reads ' + Pg.Act.LineNo.Value() + Log.Take());
    end;

    [Test]
    procedure Action_OpenView_NextRow()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Act.NextRow.Invoke();
        Error('reads ' + Pg.Act.LineNo.Value() + Log.Take());
    end;

    [Test]
    procedure HostAction_OpenView_AskPart()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Pg.AskPart.Invoke();
        Error('reads ' + Pg.Lead.LineNo.Value() + Log.Take());
    end;

    [Test]
    procedure Editable_OpenView()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Error('reads ' + Format(Pg.Lead.Editable()) + Format(Pg.Lead.LineNo.Editable()) + Format(Pg.Lead.LineNo.Enabled()));
    end;

    [Test]
    procedure AssertEquals_OpenView()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Lead.LineNo.AssertEquals('A1');
        Error('reads ' + 'equal');
    end;

    [Test]
    procedure GoToRecord_OpenView()
    var
        Line: Record "NB Lone Line";
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Line.Get('B2');
        Error('reads ' + Format(Pg.Lead.GoToRecord(Line)) + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure FindFirstField_OpenView()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Error('reads ' + Format(Pg.Lead.FindFirstField(LineNo, 'B2')) + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure SortDescending_OpenView()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Lead.Filter.Ascending(false);
        Error('reads ' + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure HostFilterTwice_OpenView()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Pg.Filter.SetFilter("No.", 'Y');
        Error('reads ' + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure HostFirst_OpenView()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Error('reads ' + Format(Pg.First()) + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure NoLines_OpenView()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        NoLines();
        Pg.OpenView();
        Error('reads ' + Pg.Lead.LineNo.Value() + Format(Pg.Lead.First()));
    end;

    [Test]
    procedure LineInsertedAfterOpen_OpenView()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenView();
        AddLine('A0');
        Error('reads ' + Pg.Lead.LineNo.Value() + Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure Provider_OpenEdit_Value()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Error('reads ' + Pg.Follow.LineNo.Value());
    end;

    [Test]
    procedure Provider_OpenEdit_AfterNext()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Lead.Next();
        Error('reads ' + Pg.Follow.LineNo.Value());
    end;

    [Test]
    procedure Hidden_OpenEdit_Value()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Error('reads ' + Pg.Hidden.LineNo.Value());
    end;

    [Test]
    procedure Extension_OpenEdit_Value()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Error('reads ' + Pg.Ext.LineNo.Value() + Log.Take());
    end;

    [Test]
    procedure Subscriber_OpenEdit_Value()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Error('reads ' + Pg.Sub.LineNo.Value() + Log.Take());
    end;

    [Test]
    procedure Action_OpenEdit_LogRow()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Act.LogRow.Invoke();
        Error('reads ' + Pg.Act.LineNo.Value() + Log.Take());
    end;

    [Test]
    procedure Action_OpenEdit_NextRow()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Act.NextRow.Invoke();
        Error('reads ' + Pg.Act.LineNo.Value() + Log.Take());
    end;

    [Test]
    procedure HostAction_OpenEdit_AskPart()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.AskPart.Invoke();
        Error('reads ' + Pg.Lead.LineNo.Value() + Log.Take());
    end;

    [Test]
    procedure Editable_OpenEdit()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Error('reads ' + Format(Pg.Lead.Editable()) + Format(Pg.Lead.LineNo.Editable()) + Format(Pg.Lead.LineNo.Enabled()));
    end;

    [Test]
    procedure AssertEquals_OpenEdit()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Lead.LineNo.AssertEquals('A1');
        Error('reads ' + 'equal');
    end;

    [Test]
    procedure GoToRecord_OpenEdit()
    var
        Line: Record "NB Lone Line";
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Line.Get('B2');
        Error('reads ' + Format(Pg.Lead.GoToRecord(Line)) + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure FindFirstField_OpenEdit()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Error('reads ' + Format(Pg.Lead.FindFirstField(LineNo, 'B2')) + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure SortDescending_OpenEdit()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Lead.Filter.Ascending(false);
        Error('reads ' + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure HostFilterTwice_OpenEdit()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Filter.SetFilter("No.", 'X');
        Pg.Filter.SetFilter("No.", 'Y');
        Error('reads ' + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure HostFirst_OpenEdit()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Error('reads ' + Format(Pg.First()) + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure NoLines_OpenEdit()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        NoLines();
        Pg.OpenEdit();
        Error('reads ' + Pg.Lead.LineNo.Value() + Format(Pg.Lead.First()));
    end;

    [Test]
    procedure LineInsertedAfterOpen_OpenEdit()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        AddLine('A0');
        Error('reads ' + Pg.Lead.LineNo.Value() + Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure ViewAction_AfterOpenEdit()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Error('reads ' + Pg.Lead.LineNo.Value());
    end;

    [Test]
    procedure Trap_PageRun()
    var
        Pg: TestPage "NB Lone Card Host";
    begin
        Initialize();
        Pg.Trap();
        Page.Run(Page::"NB Lone Card Host");
        Error('reads ' + Pg.Lead.LineNo.Value());
    end;
}
