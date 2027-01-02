// Shapes next to corpus-pr3359:"TP View Keeps Row": OnAfterGetCurrRecord, a part, a page extension, a modal list, a Worksheet, a typed row,
// a row changed, deleted or renamed in the table, a filter, a descending view and an action before or after the switch.
table 87970 "NB View Day"
{
    fields { field(1; Day; Integer) { } field(2; Note; Text[30]) { } }
    keys { key(PK; Day) { } }
}

codeunit 87970 "NB View Log"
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
}

pageextension 87970 "NB View Ext Ext" extends "NB View Ext"
{
    trigger OnAfterGetRecord()
    begin
        Log.Add('X' + Format(Rec.Day) + Rec.Note);
    end;

    var
        Log: Codeunit "NB View Log";
}

page 87970 "NB View Plain"
{
    PageType = List;
    SourceTable = "NB View Day";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Day; Rec.Day) { }
                field(Note; Rec.Note) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Show)
            {
                trigger OnAction()
                begin
                    Log.Add('act' + Format(Rec.Day));
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Day) + Rec.Note);
    end;

    var
        Log: Codeunit "NB View Log";
}

page 87971 "NB View Curr"
{
    PageType = List;
    SourceTable = "NB View Day";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Day; Rec.Day) { }
                field(Note; Rec.Note) { }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Day) + Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Day));
    end;

    var
        Log: Codeunit "NB View Log";
}

page 87972 "NB View Lines"
{
    PageType = ListPart;
    SourceTable = "NB View Day";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Day; Rec.Day) { }
                field(Note; Rec.Note) { }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Day) + Rec.Note);
    end;

    var
        Log: Codeunit "NB View Log";
}

page 87973 "NB View Host"
{
    PageType = List;
    SourceTable = "NB View Day";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Day; Rec.Day) { }
                field(Note; Rec.Note) { }
            }
            part(Lines; "NB View Lines") { SubPageLink = Day = field(Day); }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Day) + Rec.Note);
    end;

    var
        Log: Codeunit "NB View Log";
}

page 87974 "NB View Ext"
{
    PageType = List;
    SourceTable = "NB View Day";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Day; Rec.Day) { }
                field(Note; Rec.Note) { }
            }
        }
    }
}

page 87975 "NB View Sheet"
{
    PageType = Worksheet;
    SourceTable = "NB View Day";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Day; Rec.Day) { }
                field(Note; Rec.Note) { }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Day) + Rec.Note);
    end;

    var
        Log: Codeunit "NB View Log";
}

page 87976 "NB View Locked"
{
    PageType = List;
    SourceTable = "NB View Day";
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Day; Rec.Day) { }
                field(Note; Rec.Note) { }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Day) + Rec.Note);
    end;

    var
        Log: Codeunit "NB View Log";
}

codeunit 87971 "NB View Shape Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "NB View Log";

    local procedure Initialize()
    var
        Row: Record "NB View Day";
        Day: Integer;
    begin
        Row.DeleteAll();
        for Day := 1 to 6 do begin
            Row.Day := Day;
            Row.Note := '';
            Row.Insert();
        end;
        Commit();
        Log.Take();
    end;

    [Test]
    procedure Plain_ViewAtOpen()
    var
        Pg: TestPage "NB View Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Log.Take();
        Pg.View().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Plain_MovedThenView()
    var
        Pg: TestPage "NB View Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.View().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Plain_MovedThenViewThenPrevious()
    var
        Pg: TestPage "NB View Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Pg.View().Invoke();
        Log.Take();
        Pg.Previous();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Curr_ViewAtOpen()
    var
        Pg: TestPage "NB View Curr";
    begin
        Initialize();
        Pg.OpenEdit();
        Log.Take();
        Pg.View().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Curr_MovedThenView()
    var
        Pg: TestPage "NB View Curr";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.View().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Curr_MovedThenViewThenPrevious()
    var
        Pg: TestPage "NB View Curr";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Pg.View().Invoke();
        Log.Take();
        Pg.Previous();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Host_ViewAtOpen()
    var
        Pg: TestPage "NB View Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Log.Take();
        Pg.View().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Host_MovedThenView()
    var
        Pg: TestPage "NB View Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.View().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Host_MovedThenViewThenPrevious()
    var
        Pg: TestPage "NB View Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Pg.View().Invoke();
        Log.Take();
        Pg.Previous();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Ext_ViewAtOpen()
    var
        Pg: TestPage "NB View Ext";
    begin
        Initialize();
        Pg.OpenEdit();
        Log.Take();
        Pg.View().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Ext_MovedThenView()
    var
        Pg: TestPage "NB View Ext";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.View().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Ext_MovedThenViewThenPrevious()
    var
        Pg: TestPage "NB View Ext";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Pg.View().Invoke();
        Log.Take();
        Pg.Previous();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Locked_ViewAtOpen()
    var
        Pg: TestPage "NB View Locked";
    begin
        Initialize();
        Pg.OpenEdit();
        Log.Take();
        Pg.View().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Locked_MovedThenView()
    var
        Pg: TestPage "NB View Locked";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.View().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Locked_MovedThenViewThenPrevious()
    var
        Pg: TestPage "NB View Locked";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Pg.View().Invoke();
        Log.Take();
        Pg.Previous();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Plain_ActionThenView()
    var
        Pg: TestPage "NB View Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Pg.Show.Invoke();
        Log.Take();
        Pg.View().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Plain_ViewThenAction()
    var
        Pg: TestPage "NB View Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Pg.View().Invoke();
        Log.Take();
        Pg.Show.Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Plain_TypedThenView()
    var
        Pg: TestPage "NB View Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Pg.Note.SetValue('typed');
        Log.Take();
        Pg.View().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Plain_ChangedThenView()
    var
        Row: Record "NB View Day";
        Pg: TestPage "NB View Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Row.Get(3);
        Row.Note := 'new';
        Row.Modify();
        Log.Take();
        Pg.View().Invoke();
        Log.Add(Pg.Note.Value());
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Plain_DeletedThenView()
    var
        Row: Record "NB View Day";
        Pg: TestPage "NB View Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Row.Get(3);
        Row.Delete();
        Log.Take();
        Pg.View().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Plain_FilterThenView()
    var
        Pg: TestPage "NB View Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Filter.SetFilter(Day, '2..5');
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.View().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Plain_DescendingThenView()
    var
        Pg: TestPage "NB View Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Filter.Ascending(false);
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.View().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Plain_LastThenView()
    var
        Pg: TestPage "NB View Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Last();
        Log.Take();
        Pg.View().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Plain_LastPreviousThenView()
    var
        Pg: TestPage "NB View Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Last();
        Pg.Previous();
        Log.Take();
        Pg.View().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Plain_ChangedThenViewThenPrevious()
    var
        Row: Record "NB View Day";
        Pg: TestPage "NB View Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Row.Get(3);
        Row.Note := 'new';
        Row.Modify();
        Pg.View().Invoke();
        Log.Take();
        Pg.Previous();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Plain_RenamedThenView()
    var
        Row: Record "NB View Day";
        Pg: TestPage "NB View Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Row.Get(3);
        Row.Rename(9);
        Log.Take();
        Pg.View().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Ext_ChangedThenView()
    var
        Row: Record "NB View Day";
        Pg: TestPage "NB View Ext";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Row.Get(3);
        Row.Note := 'new';
        Row.Modify();
        Log.Take();
        Pg.View().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Curr_ChangedThenView()
    var
        Row: Record "NB View Day";
        Pg: TestPage "NB View Curr";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Row.Get(3);
        Row.Note := 'new';
        Row.Modify();
        Log.Take();
        Pg.View().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Curr_TypedThenView()
    var
        Pg: TestPage "NB View Curr";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Pg.Note.SetValue('typed');
        Log.Take();
        Pg.View().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Plain_ViewMovedClose()
    var
        Pg: TestPage "NB View Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.Close();
        Error('reads ' + Log.Take());
    end;

    [Test]
    procedure Curr_ViewMovedClose()
    var
        Pg: TestPage "NB View Curr";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.Close();
        Error('reads ' + Log.Take());
    end;

    [Test]
    procedure Host_ViewMovedClose()
    var
        Pg: TestPage "NB View Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.Close();
        Error('reads ' + Log.Take());
    end;

    [Test]
    procedure Ext_ViewMovedClose()
    var
        Pg: TestPage "NB View Ext";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.Close();
        Error('reads ' + Log.Take());
    end;

    [Test]
    procedure Plain_MovedViewClose()
    var
        Pg: TestPage "NB View Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Pg.View().Invoke();
        Log.Take();
        Pg.Close();
        Error('reads ' + Log.Take());
    end;

    [Test]
    procedure Curr_MovedViewClose()
    var
        Pg: TestPage "NB View Curr";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Pg.View().Invoke();
        Log.Take();
        Pg.Close();
        Error('reads ' + Log.Take());
    end;

    [Test]
    procedure Host_MovedViewClose()
    var
        Pg: TestPage "NB View Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Pg.View().Invoke();
        Log.Take();
        Pg.Close();
        Error('reads ' + Log.Take());
    end;

    [Test]
    procedure Ext_MovedViewClose()
    var
        Pg: TestPage "NB View Ext";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Pg.View().Invoke();
        Log.Take();
        Pg.Close();
        Error('reads ' + Log.Take());
    end;

    [Test]
    procedure Plain_ViewMovedGoToKeyClose()
    var
        Pg: TestPage "NB View Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Next();
        Pg.Next();
        Pg.GoToKey(5);
        Log.Take();
        Pg.Close();
        Error('reads ' + Log.Take());
    end;

    [Test]
    procedure Plain_ViewLastClose()
    var
        Pg: TestPage "NB View Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Last();
        Log.Take();
        Pg.Close();
        Error('reads ' + Log.Take());
    end;

    [Test]
    procedure Plain_ViewMovedChangedClose()
    var
        Row: Record "NB View Day";
        Pg: TestPage "NB View Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Next();
        Pg.Next();
        Row.Get(3);
        Row.Note := 'new';
        Row.Modify();
        Log.Take();
        Pg.Close();
        Error('reads ' + Log.Take());
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Modal_MovedThenView()
    begin
        Initialize();
        Page.RunModal(Page::"NB View Plain");
        Error('reads ' + Log.Take());
    end;

    [ModalPageHandler]
    procedure ListHandler(var Pg: TestPage "NB View Plain")
    begin
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.View().Invoke();
        Log.Add(Pg.Day.Value());
    end;
}

// Refused, or ended by BC with an exception of its own.
codeunit 87972 "NB View Refused Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "NB View Log";

    local procedure Initialize()
    var
        Row: Record "NB View Day";
        Day: Integer;
    begin
        Row.DeleteAll();
        for Day := 1 to 6 do begin
            Row.Day := Day;
            Row.Note := '';
            Row.Insert();
        end;
        Commit();
        Log.Take();
    end;

    [Test]
    procedure Plain_ViewMovedEdit()
    var
        Pg: TestPage "NB View Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.Edit().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Curr_ViewMovedEdit()
    var
        Pg: TestPage "NB View Curr";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.Edit().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Host_ViewMovedEdit()
    var
        Pg: TestPage "NB View Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.Edit().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Ext_ViewMovedEdit()
    var
        Pg: TestPage "NB View Ext";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.Edit().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Sheet_ViewAtOpen()
    var
        Pg: TestPage "NB View Sheet";
    begin
        Initialize();
        Pg.OpenEdit();
        Log.Take();
        Pg.View().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Sheet_MovedThenView()
    var
        Pg: TestPage "NB View Sheet";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.View().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Sheet_MovedThenViewThenPrevious()
    var
        Pg: TestPage "NB View Sheet";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Pg.View().Invoke();
        Log.Take();
        Pg.Previous();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Sheet_ViewMovedEdit()
    var
        Pg: TestPage "NB View Sheet";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.Edit().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Locked_ViewMovedEdit()
    var
        Pg: TestPage "NB View Locked";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.Edit().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Plain_GoToKeyThenView()
    var
        Pg: TestPage "NB View Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.GoToKey(4);
        Log.Take();
        Pg.View().Invoke();
        Error('reads ' + Pg.Day.Value() + Log.Take());
    end;

    [Test]
    procedure Plain_ViewEditMovedClose()
    var
        Pg: TestPage "NB View Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Edit().Invoke();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.Close();
        Error('reads ' + Log.Take());
    end;
}
