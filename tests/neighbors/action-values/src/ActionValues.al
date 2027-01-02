table 50000 "NAV Row"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Opt; Option) { OptionMembers = None,OK,Cancel,LookupOK,LookupCancel,Yes,No,RunObject,RunSystem; }
        field(3; Num; Integer) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

page 50001 "NAV Dialog"
{
    PageType = StandardDialog;
}

page 50000 "NAV Card"
{
    PageType = Card;
    SourceTable = "NAV Row";
    layout { area(Content) { field(Num; Rec.Num) { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "NAV Log";
        Held: Variant;
        Num: Integer;
    begin
        Held := CloseAction;
        Num := Held;
        Log.Add(Format(CloseAction) + '=' + Format(Num) + '=' + Format(CloseAction, 0, 9));
    end;
}

codeunit 50001 "NAV Log"
{
    SingleInstance = true;

    var
        Lines: Text;

    procedure Add(Line: Text)
    begin
        Lines += Line + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Lines;
        Lines := '';
    end;
}

interface "NAV Reader"
{
    procedure Read(A: Action): Text;
}

codeunit 50002 "NAV Reader Impl" implements "NAV Reader"
{
    procedure Read(A: Action): Text
    begin
        exit(Format(A) + '=' + Format(A, 0, 2));
    end;
}

codeunit 50003 "NAV Publisher"
{
    [IntegrationEvent(false, false)]
    procedure OnAction(var A: Action)
    begin
    end;
}

codeunit 50004 "NAV Subscriber"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"NAV Publisher", 'OnAction', '', false, false)]
    local procedure Read(var A: Action)
    begin
        Evaluate(A, 'Print');
    end;
}

codeunit 50000 "NAV Tests"
{
    Subtype = Test;

    local procedure Check(Actual: Text; Expected: Text)
    begin
        if Actual <> Expected then
            Error('[%1], expected [%2]', Actual, Expected);
    end;

    local procedure Number(V: Variant) Num: Integer
    begin
        Num := V;
    end;

    [TryFunction]
    local procedure TryRead(V: Variant; var A: Action)
    begin
        A := V;
    end;

    local procedure Name(A: Action): Text
    begin
        case A of
            Action::None:
                exit('none');
            Action::RunObject:
                exit('object');
            Action::RunSystem:
                exit('system');
            else
                exit('other');
        end;
    end;

    [Test]
    procedure Case_ReadByName()
    var
        A: Action;
    begin
        Evaluate(A, 'RunObject');
        Check(Name(A), 'object');
        Evaluate(A, '10');
        Check(Name(A), 'system');
        Evaluate(A, 'Print');
        Check(Name(A), 'other');
    end;

    [Test]
    procedure Case_Literals_AsOnMain()
    begin
        Check(Name(Action::RunObject) + Name(Action::RunSystem) + Name(Action::OK), 'objectsystemother');
    end;

    [Test]
    procedure Comparisons_WithoutTheNewMembers()
    var
        A: Action;
    begin
        A := Action::Yes;
        Check(Format(A = Action::Yes) + Format(A <> Action::No) + Format(A in [Action::OK, Action::Yes]), 'YesYesYes');
        Check(Format(A) + Format(A, 0, 2), 'YesYes');
    end;

    [Test]
    procedure Interface_Parameter()
    var
        Impl: Codeunit "NAV Reader Impl";
        Reader: Interface "NAV Reader";
        A: Action;
    begin
        Reader := Impl;
        Check(Reader.Read(Action::RunSystem), 'RunSystem=RunSystem');
        Evaluate(A, 'ExcelDataset');
        Check(Reader.Read(A), 'ExcelDataset=ExcelDataset');
    end;

    [Test]
    procedure Event_Parameter()
    var
        Publisher: Codeunit "NAV Publisher";
        Subscriber: Codeunit "NAV Subscriber";
        A: Action;
    begin
        BindSubscription(Subscriber);
        Publisher.OnAction(A);
        Check(Format(A) + Format(Number(A)), 'Print11');
    end;

    [Test]
    procedure Texts_StrSubstNoAndConcat()
    var
        A: Action;
    begin
        Evaluate(A, 'Preview');
        Check(StrSubstNo('%1/%2', A, Action::RunObject), 'Preview/RunObject');
    end;

    [Test]
    procedure Try_VariantOfAnInteger()
    var
        A: Action;
    begin
        A := Action::Yes;
        Check(Format(TryRead(1, A)) + Format(A), 'NoYes');
        Check(GetLastErrorText(), 'The expression Variant cannot be type-converted to a Action value.');
    end;

    [Test]
    procedure Option_OfTheNineNames()
    var
        Row: Record "NAV Row";
        Ok: Boolean;
    begin
        Row.Opt := Row.Opt::RunObject;
        Check(Format(Row.Opt) + Format(Number(Row.Opt)), 'RunObject7');
        Ok := Evaluate(Row.Opt, 'Print');
        Check(Format(Ok), 'No');
    end;

    [Test]
    procedure Option_OfTheNineNames_FormatString_AsOnMain()
    var
        Row: Record "NAV Row";
    begin
        Row.Opt := Row.Opt::RunObject;
        Check(Format(Row.Opt, 0, '<Standard Format,2>'), 'RunObject');
    end;

    [Test]
    procedure Page_CloseAction_AsOnMain()
    var
        Log: Codeunit "NAV Log";
        Card: TestPage "NAV Card";
    begin
        Log.Take();
        Card.OpenEdit();
        Card.Close();
        Check(Log.Take(), 'OK=1=OK;');
    end;

    [Test]
    [HandlerFunctions('DialogHandler')]
    procedure Page_RunModalResult()
    var
        Card: Page "NAV Dialog";
        Result: Action;
    begin
        Result := Card.RunModal();
        Check(Format(Result) + Format(Number(Result)) + Format(Result = Action::OK), 'OK1Yes');
    end;

    [ModalPageHandler]
    procedure DialogHandler(var Card: TestPage "NAV Dialog")
    begin
        Card.OK().Invoke();
    end;

    [Test]
    procedure Format_SessionLanguageFrench()
    var
        A: Action;
        Old: Integer;
        Result: Text;
    begin
        Old := GlobalLanguage();
        GlobalLanguage(1036);
        A := Action::OK;
        Result := Format(A) + Format(A, 0, 2);
        GlobalLanguage(Old);
        Check(Result, 'OKOK');
    end;

    [Test]
    procedure Format_StandardNumberFrench()
    begin
        GlobalLanguage(1036);
        asserterror Check(Format(Action::OK, 0, 3), '');
        GlobalLanguage(1033);
        Check(GetLastErrorCode(), 'InvalidStandardFormat');
    end;

    [Test]
    procedure Evaluate_VariantOfAnInteger_AsOnMain()
    var
        Held: Variant;
        Ok: Boolean;
    begin
        Held := 1;
        Ok := Evaluate(Held, 'x');
        Check(Format(Held), '1');
    end;
}
