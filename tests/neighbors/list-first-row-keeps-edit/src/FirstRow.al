// The shapes of corpus "SRS First Tests" with the values of BC 28.5: the first row of a list holds an edit, and a move stays on it.
table 70500 "FRK Row"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Value; Text[20]) { }
        field(3; Note; Text[40]) { }
        field(4; "Same Value"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("FRK Row" where(Value = field(Value)));
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnModify()
    begin
        Note := 'modified ' + Value;
    end;
}

codeunit 70501 "FRK Log"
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

page 70502 "FRK List"
{
    PageType = List;
    SourceTable = "FRK Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Value; Rec.Value) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field("Same Value"; Rec."Same Value") { ApplicationArea = All; }
                field(Checked; Rec.Value)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('validate ' + Rec.Value + ', before ' + xRec.Value);
                    end;
                }
                field(Assist; Rec.Note)
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    begin
                        Log.Add('assist ' + Rec.Value + ', before ' + xRec.Value);
                    end;
                }
                field(PageVariable; PageVariable)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('variable ' + Rec.Value + ', before ' + xRec.Value);
                    end;
                }
                field(Shown; Shown) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('look ' + Rec.Value + ', before ' + xRec.Value);
                end;
            }
            action(ModifyRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'by action';
                    Rec.Modify(false);
                end;
            }
            action(RunCodeunit)
            {
                ApplicationArea = All;
                RunObject = codeunit "FRK Run";
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Shown := 'read ' + Rec.Value;
    end;

    var
        Log: Codeunit "FRK Log";
        PageVariable: Text;
        Shown: Text;
}

page 70503 "FRK Served"
{
    PageType = List;
    SourceTable = "FRK Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Value; Rec.Value) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field("Same Value"; Rec."Same Value") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('look ' + Rec.Value + ', before ' + xRec.Value);
                end;
            }
            action(ModifyRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'by action';
                    Rec.Modify(false);
                end;
            }
            action(RunCodeunit)
            {
                ApplicationArea = All;
                RunObject = codeunit "FRK Run";
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Rec.Next(Steps));
    end;

    var
        Log: Codeunit "FRK Log";
}

page 70506 "FRK Current"
{
    PageType = List;
    SourceTable = "FRK Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Value; Rec.Value) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field("Same Value"; Rec."Same Value") { ApplicationArea = All; }
                field(Checked; Rec.Value)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('validate ' + Rec.Value + ', before ' + xRec.Value);
                    end;
                }
                field(Assist; Rec.Note)
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    begin
                        Log.Add('assist ' + Rec.Value + ', before ' + xRec.Value);
                    end;
                }
                field(PageVariable; PageVariable)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('variable ' + Rec.Value + ', before ' + xRec.Value);
                    end;
                }
                field(Shown; Shown) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Box; "FRK Box")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('look ' + Rec.Value + ', before ' + xRec.Value);
                end;
            }
            action(ModifyRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'by action';
                    Rec.Modify(false);
                end;
            }
            action(RunCodeunit)
            {
                ApplicationArea = All;
                RunObject = codeunit "FRK Run";
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Shown := 'current ' + Rec.Value;
    end;

    var
        Log: Codeunit "FRK Log";
        PageVariable: Text;
        Shown: Text;
}

page 70505 "FRK Box"
{
    PageType = CardPart;
    SourceTable = "FRK Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Value; Rec.Value) { ApplicationArea = All; }
        }
    }
}

page 70508 "FRK Part"
{
    PageType = ListPart;
    SourceTable = "FRK Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Value; Rec.Value) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field("Same Value"; Rec."Same Value") { ApplicationArea = All; }
                field(Checked; Rec.Value)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('validate ' + Rec.Value + ', before ' + xRec.Value);
                    end;
                }
                field(Assist; Rec.Note)
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    begin
                        Log.Add('assist ' + Rec.Value + ', before ' + xRec.Value);
                    end;
                }
                field(PageVariable; PageVariable)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('variable ' + Rec.Value + ', before ' + xRec.Value);
                    end;
                }
                field(Shown; Shown) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('look ' + Rec.Value + ', before ' + xRec.Value);
                end;
            }
            action(ModifyRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Note := 'by action';
                    Rec.Modify(false);
                end;
            }
            action(RunCodeunit)
            {
                ApplicationArea = All;
                RunObject = codeunit "FRK Run";
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Shown := 'read ' + Rec.Value;
    end;

    var
        Log: Codeunit "FRK Log";
        PageVariable: Text;
        Shown: Text;
}

page 70509 "FRK Host"
{
    PageType = Document;
    SourceTable = "FRK Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "FRK Part") { ApplicationArea = All; }
        }
    }
}

codeunit 70504 "FRK Run"
{
    TableNo = "FRK Row";

    trigger OnRun()
    var
        Log: Codeunit "FRK Log";
    begin
        Log.Add('codeunit ' + Rec.Value);
    end;
}

codeunit 70507 "FRK Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "FRK Log";
        Observer: Codeunit "FRK Observer";

    local procedure Initialize()
    var
        Row: Record "FRK Row";
    begin
        Row.DeleteAll();
        AddRow('A');
        AddRow('B');
        AddRow('C');
        Log.Take();
    end;

    local procedure AddRow(No: Code[10])
    var
        Row: Record "FRK Row";
    begin
        Row.Init();
        Row."No." := No;
        Row.Value := 'old';
        Row.Insert(false);
    end;

    local procedure GetRow(No: Code[10]) Row: Record "FRK Row"
    begin
        Row.Get(No);
    end;

    local procedure Stored() Result: Text
    var
        Row: Record "FRK Row";
    begin
        Row.SetFilter(Note, '<>%1', '');
        if Row.FindSet() then
            repeat
                Result += Row."No." + ' ' + Row.Value + '/' + Row.Note + ';';
            until Row.Next() = 0;
        exit('|' + Result + '|' + Log.Take());
    end;

    [Test]
    procedure FirstRow_List_Previous_ThenNext()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Expect('4 Previous', 'Yes A/new/modified new|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_First_ThenNext()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 First', Format(Rows.First()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 First', 'Yes A/new/||');
        Observer.Expect('3 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Expect('4 Previous', 'Yes A/new/modified new|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_PreviousTwiceAndFirst_ThenNext()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('4 First', Format(Rows.First()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('5 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('6 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 Previous', 'No A/new/||');
        Observer.Expect('4 First', 'Yes A/new/||');
        Observer.Expect('5 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Expect('6 Previous', 'Yes A/new/modified new|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_GoToRecord_ThenNext()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 GoToRecord A', Format(Rows.GoToRecord(GetRow('A'))) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 GoToRecord A', 'Yes A/new/||');
        Observer.Expect('3 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Expect('4 Previous', 'Yes A/new/modified new|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_GoToKey_ThenNext()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 GoToKey A', Format(Rows.GoToKey('A')) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 GoToKey A', 'Yes A/new/||');
        Observer.Expect('3 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Expect('4 Previous', 'Yes A/new/modified new|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_GoToKeyLowercase_ThenNext()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 GoToKey a', Format(Rows.GoToKey('a')) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 GoToKey a', 'No A/new/modified new|A new/modified new;|');
        Observer.Expect('3 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_ActionModifiesRec_RowNotEdited()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.ModifyRec.Invoke();
        Observer.Observe('1 ModifyRec', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 ModifyRec', 'A/old/by action|A old/by action;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_PreviousAndGoToRecord_ThenClose()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 GoToRecord A', Format(Rows.GoToRecord(GetRow('A'))) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.Close();
        Observer.Observe('4 Close', Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 GoToRecord A', 'Yes A/new/||');
        Observer.Expect('4 Close', '|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_SecondRow_GoToRecord_Saves()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Observer.Observe('1 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.Value.SetValue('new');
        Observer.Observe('2 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 GoToRecord B', Format(Rows.GoToRecord(GetRow('B'))) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('4 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('5 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 Next', 'Yes B/old/||');
        Observer.Expect('2 SetValue', 'B/new/||');
        Observer.Expect('3 GoToRecord B', 'Yes B/new/modified new|B new/modified new;|');
        Observer.Expect('4 Next', 'Yes C/old/|B new/modified new;|');
        Observer.Expect('5 Previous', 'Yes B/new/modified new|B new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_ThenLast()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 Last', Format(Rows.Last()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 Last', 'Yes C/old/|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_ThenGoToRecordOfAnotherRow()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 GoToRecord C', Format(Rows.GoToRecord(GetRow('C'))) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 GoToRecord C', 'Yes C/old/|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_ThenFilter()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.Filter.SetFilter("No.", '<>Y');
        Observer.Observe('3 filter', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 filter', 'A/new/modified new|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_ThenNew()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.New();
        Observer.Observe('3 New', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 New', '//|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_ThenClose()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.Close();
        Observer.Observe('3 Close', Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 Close', '|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_First_ThenClose()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 First', Format(Rows.First()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.Close();
        Observer.Observe('3 Close', Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 First', 'Yes A/new/||');
        Observer.Expect('3 Close', '|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_ThenAction()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.Look.Invoke();
        Observer.Observe('3 Look', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 Look', 'A/new/modified new|A new/modified new;|look new, before new;');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_ThenActionModifiesRec()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.ModifyRec.Invoke();
        Observer.Observe('3 ModifyRec', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 ModifyRec', 'A/new/by action|A new/by action;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_First_ThenRunObject()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 First', Format(Rows.First()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.RunCodeunit.Invoke();
        Observer.Observe('3 RunCodeunit', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 First', 'Yes A/new/||');
        Observer.Expect('3 RunCodeunit', 'A/new/modified new|A new/modified new;|codeunit new;');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_ThenSecondEdit()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.Value.SetValue('newer');
        Observer.Observe('3 second SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('4 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('5 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 second SetValue', 'A/newer/||');
        Observer.Expect('4 Next', 'Yes B/old/|A newer/modified newer;|');
        Observer.Expect('5 Previous', 'Yes A/newer/modified newer|A newer/modified newer;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_ThenStoredValue_Next()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.Value.SetValue('old');
        Observer.Observe('3 SetValue of the stored value', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('4 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 SetValue of the stored value', 'A/old/||');
        Observer.Expect('4 Next', 'Yes B/old/|A old/modified old;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_StoredValue_Previous_Next()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.Value.SetValue('old');
        Observer.Observe('2 SetValue of the stored value', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('4 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 SetValue of the stored value', 'A/old/||');
        Observer.Expect('3 Previous', 'No A/old/||');
        Observer.Expect('4 Next', 'Yes B/old/|A old/modified old;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_StoredValueValidated_Previous_Close()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Checked.SetValue('old');
        Observer.Observe('1 SetValue of the stored value, OnValidate', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.Close();
        Observer.Observe('3 Close', Stored());
        Observer.Expect('1 SetValue of the stored value, OnValidate', 'A/old/||validate old, before old;');
        Observer.Expect('2 Previous', 'No A/old/||');
        Observer.Expect('3 Close', '|A old/modified old;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_StoredValueOnly_Previous_Close()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('old');
        Observer.Observe('1 SetValue of the stored value', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.Close();
        Observer.Observe('3 Close', Stored());
        Observer.Expect('1 SetValue of the stored value', 'A/old/||');
        Observer.Expect('2 Previous', 'No A/old/||');
        Observer.Expect('3 Close', '||');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_BlankSetToBlank_Previous_Close()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Note.SetValue('');
        Observer.Observe('1 SetValue of the blank Note', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.Close();
        Observer.Observe('3 Close', Stored());
        Observer.Expect('1 SetValue of the blank Note', 'A/old/||');
        Observer.Expect('2 Previous', 'No A/old/||');
        Observer.Expect('3 Close', '||');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_BlankSetToBlank_Previous_ThenPageVariable()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Note.SetValue('');
        Observer.Observe('1 SetValue of the blank Note', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.PageVariable.SetValue('typed');
        Observer.Observe('3 SetValue of the page variable', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue of the blank Note', 'A/old/||');
        Observer.Expect('2 Previous', 'No A/old/||');
        Observer.Expect('3 SetValue of the page variable', 'A/old/||variable old, before old;');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_ThenAssistEdit()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.Assist.AssistEdit();
        Observer.Observe('3 AssistEdit', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('4 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 AssistEdit', 'A/new/||assist new, before old;');
        Observer.Expect('4 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_ThenPageVariable()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.PageVariable.SetValue('typed');
        Observer.Observe('3 SetValue of the page variable', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 SetValue of the page variable', 'A/new/modified new|A new/modified new;|variable new, before new;');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_StoredValueValidated_Previous_ThenPageVariable()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Checked.SetValue('old');
        Observer.Observe('1 SetValue of the stored value, OnValidate', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.PageVariable.SetValue('typed');
        Observer.Observe('3 SetValue of the page variable', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue of the stored value, OnValidate', 'A/old/||validate old, before old;');
        Observer.Expect('2 Previous', 'No A/old/||');
        Observer.Expect('3 SetValue of the page variable', 'A/old/modified old|A old/modified old;|variable old, before old;');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_StoredValueOnly_Previous_ThenPageVariable()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('old');
        Observer.Observe('1 SetValue of the stored value', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.PageVariable.SetValue('typed');
        Observer.Observe('3 SetValue of the page variable', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue of the stored value', 'A/old/||');
        Observer.Expect('2 Previous', 'No A/old/||');
        Observer.Expect('3 SetValue of the page variable', 'A/old/||variable old, before old;');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_RowInsertedBefore()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        AddRow('0');
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('5 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('4 Previous', 'No A/new/||');
        Observer.Expect('5 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_OpenedOnTheFirstRow_First()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.Trap();
        Page.Run(Page::"FRK List", GetRow('A'));
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 First', Format(Rows.First()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 First', 'Yes A/new/||');
        Observer.Expect('3 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_OpenedOnTheSecondRow_Previous()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.Trap();
        Page.Run(Page::"FRK List", GetRow('B'));
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'B/new/||');
        Observer.Expect('2 Previous', 'Yes A/old/|B new/modified new;|');
        Observer.Expect('3 Next', 'Yes B/new/modified new|B new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_OpenedOnTheSecondRow_PreviousTwice()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.Trap();
        Page.Run(Page::"FRK List", GetRow('B'));
        Observer.Observe('1 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.Value.SetValue('new');
        Observer.Observe('2 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('4 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 Previous', 'Yes A/old/||');
        Observer.Expect('2 SetValue', 'A/new/||');
        Observer.Expect('3 Previous', 'No A/new/||');
        Observer.Expect('4 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_Served_Previous_ThenNext()
    var
        Rows: TestPage "FRK Served";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Expect('4 Previous', 'Yes A/new/modified new|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_Served_First_ThenActionModifiesRec()
    var
        Rows: TestPage "FRK Served";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 First', Format(Rows.First()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Rows.ModifyRec.Invoke();
        Observer.Observe('3 ModifyRec', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 First', 'Yes A/new/||');
        Observer.Expect('3 ModifyRec', 'A/new/by action|A new/by action;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_Served_ActionModifiesRec_RowNotEdited()
    var
        Rows: TestPage "FRK Served";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.ModifyRec.Invoke();
        Observer.Observe('1 ModifyRec', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 ModifyRec', 'A/old/by action|A old/by action;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_Served_OpenedOnTheSecondRow_Previous()
    var
        Rows: TestPage "FRK Served";
    begin
        Initialize();
        Rows.Trap();
        Page.Run(Page::"FRK Served", GetRow('B'));
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'B/new/||');
        Observer.Expect('2 Previous', 'Yes A/old/|B new/modified new;|');
        Observer.Expect('3 Next', 'Yes B/new/modified new|B new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_Served_GoToRecord_ThenNext()
    var
        Rows: TestPage "FRK Served";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 GoToRecord A', Format(Rows.GoToRecord(GetRow('A'))) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 GoToRecord A', 'Yes A/new/||');
        Observer.Expect('3 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_Current_Previous_ThenNext()
    var
        Rows: TestPage "FRK Current";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + '/' + Rows.Box.Value.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + '/' + Rows.Box.Value.Value() + Stored());
        Observer.Observe('3 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + '/' + Rows.Box.Value.Value() + Stored());
        Observer.Observe('4 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + '/' + Rows.Box.Value.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new//old||');
        Observer.Expect('2 Previous', 'No A/new//old||');
        Observer.Expect('3 Next', 'Yes B/old//old|A new/modified new;|');
        Observer.Expect('4 Previous', 'Yes A/new/modified new/new|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_Current_First_ThenRunObject()
    var
        Rows: TestPage "FRK Current";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + '/' + Rows.Box.Value.Value() + Stored());
        Observer.Observe('2 First', Format(Rows.First()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + '/' + Rows.Box.Value.Value() + Stored());
        Rows.RunCodeunit.Invoke();
        Observer.Observe('3 RunCodeunit', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + '/' + Rows.Box.Value.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new//old||');
        Observer.Expect('2 First', 'Yes A/new//old||');
        Observer.Expect('3 RunCodeunit', 'A/new/modified new/new|A new/modified new;|codeunit new;');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_Current_Previous_ThenAction()
    var
        Rows: TestPage "FRK Current";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + '/' + Rows.Box.Value.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + '/' + Rows.Box.Value.Value() + Stored());
        Rows.Look.Invoke();
        Observer.Observe('3 Look', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + '/' + Rows.Box.Value.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new//old||');
        Observer.Expect('2 Previous', 'No A/new//old||');
        Observer.Expect('3 Look', 'A/new/modified new/new|A new/modified new;|look new, before new;');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_Current_First_ThenAssistEdit()
    var
        Rows: TestPage "FRK Current";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + '/' + Rows.Box.Value.Value() + Stored());
        Observer.Observe('2 First', Format(Rows.First()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + '/' + Rows.Box.Value.Value() + Stored());
        Rows.Assist.AssistEdit();
        Observer.Observe('3 AssistEdit', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + '/' + Rows.Box.Value.Value() + Stored());
        Observer.Observe('4 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + '/' + Rows.Box.Value.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new//old||');
        Observer.Expect('2 First', 'Yes A/new//old||');
        Observer.Expect('3 AssistEdit', 'A/new//old||assist new, before old;');
        Observer.Expect('4 Next', 'Yes B/old//old|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_Part_Previous_ThenNext()
    var
        Host: TestPage "FRK Host";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Lines.Value.SetValue('new');
        Observer.Observe('1 SetValue', Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value() + '/' + Host.Lines.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Host.Lines.Previous()) + ' ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value() + '/' + Host.Lines.Note.Value() + Stored());
        Observer.Observe('3 Next', Format(Host.Lines.Next()) + ' ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value() + '/' + Host.Lines.Note.Value() + Stored());
        Observer.Observe('4 Previous', Format(Host.Lines.Previous()) + ' ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value() + '/' + Host.Lines.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('3 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Expect('4 Previous', 'Yes A/new/modified new|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_Part_GoToRecord_ThenNext()
    var
        Host: TestPage "FRK Host";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Lines.Value.SetValue('new');
        Observer.Observe('1 SetValue', Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value() + '/' + Host.Lines.Note.Value() + Stored());
        Observer.Observe('2 GoToRecord A', Format(Host.Lines.GoToRecord(GetRow('A'))) + ' ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value() + '/' + Host.Lines.Note.Value() + Stored());
        Observer.Observe('3 Next', Format(Host.Lines.Next()) + ' ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value() + '/' + Host.Lines.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 GoToRecord A', 'Yes A/new/||');
        Observer.Expect('3 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_Part_StoredValueValidated_Previous_ThenPageVariable()
    var
        Host: TestPage "FRK Host";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Lines.Checked.SetValue('old');
        Observer.Observe('1 SetValue of the stored value, OnValidate', Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value() + '/' + Host.Lines.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Host.Lines.Previous()) + ' ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value() + '/' + Host.Lines.Note.Value() + Stored());
        Host.Lines.PageVariable.SetValue('typed');
        Observer.Observe('3 SetValue of the page variable', Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value() + '/' + Host.Lines.Note.Value() + Stored());
        Observer.Expect('1 SetValue of the stored value, OnValidate', 'A/old/||validate old, before old;');
        Observer.Expect('2 Previous', 'No A/old/||');
        Observer.Expect('3 SetValue of the page variable', 'A/old/modified old|A old/modified old;|variable old, before old;');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_Part_First_ThenAssistEdit()
    var
        Host: TestPage "FRK Host";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Lines.Value.SetValue('new');
        Observer.Observe('1 SetValue', Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value() + '/' + Host.Lines.Note.Value() + Stored());
        Observer.Observe('2 First', Format(Host.Lines.First()) + ' ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value() + '/' + Host.Lines.Note.Value() + Stored());
        Host.Lines.Assist.AssistEdit();
        Observer.Observe('3 AssistEdit', Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value() + '/' + Host.Lines.Note.Value() + Stored());
        Observer.Observe('4 Next', Format(Host.Lines.Next()) + ' ' + Host.Lines."No.".Value() + '/' + Host.Lines.Value.Value() + '/' + Host.Lines.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 First', 'Yes A/new/||');
        Observer.Expect('3 AssistEdit', 'A/new/||assist new, before old;');
        Observer.Expect('4 Next', 'Yes B/old/|A new/modified new;|');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_RowDeleted_Next()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        GetRow('A').Delete(false);
        Observer.Observe('4 Next', Format(Rows.Next()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('4 Next', 'No A/new/||');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_RowDeleted_Last()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        GetRow('A').Delete(false);
        Observer.Observe('4 Last', Format(Rows.Last()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('4 Last', 'Yes A/new/||');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_RowDeleted_Action()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        GetRow('A').Delete(false);
        Rows.Look.Invoke();
        Observer.Observe('4 Look', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('4 Look', 'A/new/||');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRow_List_Previous_RowDeleted_Close()
    var
        Rows: TestPage "FRK List";
    begin
        Initialize();
        Rows.OpenEdit();
        Rows.Value.SetValue('new');
        Observer.Observe('1 SetValue', Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        Observer.Observe('2 Previous', Format(Rows.Previous()) + ' ' + Rows."No.".Value() + '/' + Rows.Value.Value() + '/' + Rows.Note.Value() + Stored());
        GetRow('A').Delete(false);
        asserterror Rows.Close();
        Observer.ObserveError('4 Close');
        Observer.Expect('1 SetValue', 'A/new/||');
        Observer.Expect('2 Previous', 'No A/new/||');
        Observer.Expect('4 Close|text', 'The SRS Row does not exist. Identification fields and values: No.=''A''');
        Observer.Expect('4 Close|code', 'TestWrapped');
        Observer.Verify();
    end;
}

codeunit 70520 "FRK Observer"
{
    var
        Got: Text;
        Want: Text;

    procedure Observe(Name: Text; Value: Text)
    begin
        Got += Name + '=' + Value + ' ';
    end;

    procedure ObserveError(Name: Text)
    begin
        Observe(Name + '|text', GetLastErrorText());
        Observe(Name + '|code', GetLastErrorCode());
    end;

    procedure Expect(Name: Text; Value: Text)
    begin
        Want += Name + '=' + Value + ' ';
    end;

    procedure Verify()
    var
        Shown: Text;
        Expected: Text;
    begin
        Shown := Got;
        Expected := Want;
        Got := '';
        Want := '';
        if Shown <> Expected then
            Error('expected %1, shown %2', Expected, Shown);
    end;
}
