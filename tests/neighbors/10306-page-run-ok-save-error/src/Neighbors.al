// Shapes next to corpus:"CEM Page Handler Tests"/CardStaticRun_HandlerEditOk_PageModifyRecordError (a save that fails at OK in the
// handler of Page.Run) and next to the ways a handler catches an error first (al-runner issue 10306, part
// page-handler-caught-error-close). One codeunit per shape: a refused one flags no other. The expected texts are the pins', or main's
// where no test pins the shape.
codeunit 50199 "NB Failing"
{
    trigger OnRun()
    begin
        Error('NB caught');
    end;
}

page 50198 "NB Plain"
{
    PageType = Card;
    SourceTable = "CEM Code";
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } } }
}

codeunit 50100 "NB Ok_LastStatement"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure Ok_LastStatement()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('modrec', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunCardStatic(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> 'M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    begin
        P.Name.SetValue('EDIT');
        P.OK().Invoke();
    end;
}

codeunit 50101 "NB Ok_LastStatement_InIfBranc"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure Ok_LastStatement_InIfBranch()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('modrec', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunCardStatic(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> 'M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    begin
        P.Name.SetValue('EDIT');
        if Cfg.Mode() = 0 then P.OK().Invoke();
    end;
}

codeunit 50102 "NB Ok_AfterAssertErrorCatch"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure Ok_AfterAssertErrorCatch()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('modrec', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunCardStatic(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> 'M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    begin
        asserterror Error('NB caught');
        P.Name.SetValue('EDIT');
        P.OK().Invoke();
    end;
}

codeunit 50103 "NB Ok_AfterCatchInAProcedure"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure Ok_AfterCatchInAProcedure()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('modrec', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunCardStatic(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> 'M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    begin
        CatchInAProcedure();
        P.Name.SetValue('EDIT');
        P.OK().Invoke();
    end;

    local procedure CatchInAProcedure()
    begin
        asserterror Error('NB caught');
    end;
}

codeunit 50104 "NB Ok_TableRefusesTheRow"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure Ok_TableRefusesTheRow()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('none', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunCardStatic(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        Error('No Business Central answer is measured here: %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    begin
        P.Name.SetValue('FAILMOD');
        P.OK().Invoke();
    end;
}

codeunit 50105 "NB Ok_ThenAssignment"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure Ok_ThenAssignment()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('modrec', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunCardStatic(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        Error('No Business Central answer is measured here: %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    begin
        P.Name.SetValue('EDIT');
        P.OK().Invoke();
        Cfg.Add('after');
    end;
}

codeunit 50106 "NB Ok_ThenReadsThePage"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure Ok_ThenReadsThePage()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('modrec', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunCardStatic(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        Error('No Business Central answer is measured here: %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    begin
        P.Name.SetValue('EDIT');
        P.OK().Invoke();
        Cfg.Add(P.Name.Value());
    end;
}

codeunit 50107 "NB Ok_ThenHandlerError"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure Ok_ThenHandlerError()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('modrec', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunCardStatic(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        Error('No Business Central answer is measured here: %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    begin
        P.Name.SetValue('EDIT');
        P.OK().Invoke();
        Error('NB handler error');
    end;
}

codeunit 50108 "NB Ok_InAProcedure"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure Ok_InAProcedure()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('modrec', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunCardStatic(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        Error('No Business Central answer is measured here: %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    begin
        P.Name.SetValue('EDIT');
        OkInAProcedure(P);
    end;

    local procedure OkInAProcedure(var P: TestPage "CEM Card")
    begin
        P.OK().Invoke();
    end;
}

codeunit 50109 "NB Ok_UnderAssertError"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure Ok_UnderAssertError()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('modrec', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunCardStatic(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        Error('No Business Central answer is measured here: %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    begin
        P.Name.SetValue('EDIT');
        asserterror P.OK().Invoke();
    end;
}

codeunit 50110 "NB Ok_InALoop"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure Ok_InALoop()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('modrec', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunCardStatic(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        Error('No Business Central answer is measured here: %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    begin
        P.Name.SetValue('EDIT');
        repeat P.OK().Invoke();
        until true;
    end;
}

codeunit 50111 "NB Ok_AfterAnotherBuiltin"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure Ok_AfterAnotherBuiltin()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('modrec', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunCardStatic(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        Error('No Business Central answer is measured here: %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    begin
        Cfg.Add(CopyStr('NB', 1, 1));
        P.Name.SetValue('EDIT');
        P.OK().Invoke();
    end;
}

codeunit 50112 "NB Ok_AfterValueAssigned"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure Ok_AfterValueAssigned()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('modrec', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunCardStatic(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        Error('No Business Central answer is measured here: %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    begin
        P.Name.Value := 'EDIT';
        P.OK().Invoke();
    end;
}

codeunit 50113 "NB Ok_AfterTryFunctionCatch"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure Ok_AfterTryFunctionCatch()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('modrec', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunCardStatic(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        Error('No Business Central answer is measured here: %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    begin
        if TryRaise() then;
        P.Name.SetValue('EDIT');
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryRaise()
    begin
        Error('NB caught');
    end;
}

codeunit 50114 "NB Ok_AfterCodeunitRunCatch"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure Ok_AfterCodeunitRunCatch()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('modrec', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunCardStatic(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        Error('No Business Central answer is measured here: %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    begin
        if Codeunit.Run(Codeunit::"NB Failing") then;
        P.Name.SetValue('EDIT');
        P.OK().Invoke();
    end;
}

codeunit 50115 "NB Ok_CardVariable"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure Ok_CardVariable()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('modrec', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunCardVariable(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> 'M-card EDIT; Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; Q-card OK; C-card;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    begin
        P.Name.SetValue('EDIT');
        P.OK().Invoke();
    end;
}

codeunit 50116 "NB Ok_List"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure Ok_List()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('modrec', 'list', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunListStatic(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        Error('No Business Central answer is measured here: %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM List")
    begin
        P.Name.SetValue('EDIT');
        P.OK().Invoke();
    end;
}

codeunit 50117 "NB Caught_AssertError"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure Caught_AssertError()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('none', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunCardStatic(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | Dialog | CEM handler error | Q-card OK; C-card;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    begin
        asserterror Error('NB caught');
        Error('CEM handler error');
    end;
}

codeunit 50118 "NB Caught_TryFunction"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure Caught_TryFunction()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('none', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunCardStatic(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | Dialog | CEM handler error | Q-card OK; C-card;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    begin
        if TryRaise() then;
        Error('CEM handler error');
    end;

    [TryFunction]
    local procedure TryRaise()
    begin
        Error('NB caught');
    end;
}

codeunit 50119 "NB Caught_CodeunitRun"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure Caught_CodeunitRun()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('none', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunCardStatic(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | Dialog | CEM handler error | Q-card OK; C-card;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    begin
        if Codeunit.Run(Codeunit::"NB Failing") then;
        Error('CEM handler error');
    end;
}

codeunit 50120 "NB Caught_ReadFromText"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure Caught_ReadFromText()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('none', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunCardStatic(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | Dialog | CEM handler error | Q-card OK; C-card;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    var
        Json: JsonObject;
    begin
        if Json.ReadFrom('x') then;
        Error('CEM handler error');
    end;
}

codeunit 50121 "NB Caught_BeforeTheRunOnly"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure Caught_BeforeTheRunOnly()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('close', 'card', 0);
        asserterror Error('NB caught before');
        ClearLastError();
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunCardStatic(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> 'Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    begin
    end;
}

codeunit 50122 "NB Caught_NothingInATriggerTh"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure Caught_NothingInATriggerThatCatchesNothing()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('query', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunCardStatic(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> 'Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    begin
    end;
}

codeunit 50123 "NB Caught_ReturnsNoError"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure Caught_ReturnsNoError()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('none', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunCardStatic(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> 'Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    var
        Number: Integer;
    begin
        if Evaluate(Number, 'x') then;
    end;
}

codeunit 50124 "NB Caught_InOnQueryClosePage"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure Caught_InOnQueryClosePage()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('close', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Cfg.SetCatchInQuery(); Runner.RunCardStatic(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> 'Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    begin
    end;
}

codeunit 50125 "NB Caught_TestField"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure Caught_TestField()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('none', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunCardStatic(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | Dialog | CEM handler error | Q-card OK; C-card;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    var
        Row: Record "CEM Row";
    begin
        asserterror Row.TestField(Name);
        Error('CEM handler error');
    end;
}

codeunit 50126 "NB Caught_ArrayReadFrom"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure Caught_ArrayReadFrom()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('none', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunCardStatic(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | Dialog | CEM handler error | Q-card OK; C-card;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    var
        Items: JsonArray;
    begin
        if Items.ReadFrom('x') then;
        Error('CEM handler error');
    end;
}

codeunit 50127 "NB Caught_InANestedHandler"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH,PlainH')]
    procedure Caught_InANestedHandler()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('none', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunCardStatic(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | Dialog | CEM handler error | Q-card OK; C-card;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    begin
        Page.Run(Page::"NB Plain");
        Error('CEM handler error');
    end;

    [PageHandler]
    procedure PlainH(var P: TestPage "NB Plain")
    begin
        asserterror Error('NB caught');
    end;
}

codeunit 50128 "NB Caught_ByEvaluate"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure Caught_ByEvaluate()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('query', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunCardStatic(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> 'Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    var
        Number: Integer;
    begin
        if Evaluate(Number, 'x') then;
    end;
}

codeunit 50129 "NB ModalCaught_AssertError"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure ModalCaught_AssertError()
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup('none', 'card', 0);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Card", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | Dialog | CEM handler error | Q-card LookupCancel; C-card;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [ModalPageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    begin
        asserterror Error('NB caught');
        Error('CEM handler error');
    end;
}

codeunit 50130 "NB ModalCaught_Nothing"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure ModalCaught_Nothing()
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup('none', 'card', 0);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Card", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | Dialog | CEM handler error | Q-card LookupCancel; C-card;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [ModalPageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    begin
        Error('CEM handler error');
    end;
}

codeunit 50131 "NB ModalCaught_TryFunction"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure ModalCaught_TryFunction()
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup('none', 'card', 0);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Card", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | Dialog | CEM handler error | Q-card LookupCancel; C-card;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [ModalPageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    begin
        if TryRaise() then;
        Error('CEM handler error');
    end;

    [TryFunction]
    local procedure TryRaise()
    begin
        Error('NB caught');
    end;
}

codeunit 50132 "NB DocCaught_TryFunction"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure DocCaught_TryFunction()
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup('none', 'doc', 0);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Doc", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [ModalPageHandler]
    procedure PageH(var P: TestPage "CEM Doc")
    begin
        if TryRaise() then;
        Error('CEM handler error');
    end;

    [TryFunction]
    local procedure TryRaise()
    begin
        Error('NB caught');
    end;
}

codeunit 50133 "NB DocCaught_ArrayReadFrom"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure DocCaught_ArrayReadFrom()
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup('none', 'doc', 0);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Doc", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [ModalPageHandler]
    procedure PageH(var P: TestPage "CEM Doc")
    var
        Items: JsonArray;
    begin
        if Items.ReadFrom('x') then;
        Error('CEM handler error');
    end;
}

codeunit 50134 "NB DocLineRefusesOk_AfterTryF"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure DocLineRefusesOk_AfterTryFunction()
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup('none', 'doc', 0);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Doc", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> 'None L-mod R1 1 -1; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | L-mod R1 1 -1;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [ModalPageHandler]
    procedure PageH(var P: TestPage "CEM Doc")
    begin
        if TryRaise() then;
        P.Lines.First();
        P.Lines.Qty.SetValue(-1);
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryRaise()
    begin
        Error('NB caught');
    end;
}

codeunit 50135 "NB DocLineRefusesOk_AfterAsse"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure DocLineRefusesOk_AfterAssertError()
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup('none', 'doc', 0);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Doc", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> 'None L-mod R1 1 -1; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | L-mod R1 1 -1;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [ModalPageHandler]
    procedure PageH(var P: TestPage "CEM Doc")
    begin
        asserterror Error('NB caught');
        P.Lines.First();
        P.Lines.Qty.SetValue(-1);
        P.OK().Invoke();
    end;
}

codeunit 50136 "NB ModalCaught_InConfirmHandl"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH,ConfirmH')]
    procedure ModalCaught_InConfirmHandler()
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup('none', 'card', 0);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Card", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | Dialog | CEM handler error | Q-card LookupCancel; C-card;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [ModalPageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    begin
        if Confirm('NB confirm') then;
        Error('CEM handler error');
    end;

    [ConfirmHandler]
    procedure ConfirmH(Question: Text; var Reply: Boolean)
    begin
        asserterror Error('NB caught');
        Reply := true;
    end;
}

codeunit 50137 "NB ModalCaught_InSubscriber"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure ModalCaught_InSubscriber()
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup('none', 'card', 0);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Card", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | Dialog | CEM handler error | Q-card LookupCancel; C-card;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [ModalPageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    var
        Failing: Codeunit "NB Publisher";
    begin
        Failing.OnNeighbor();
        Error('CEM handler error');
    end;
}

codeunit 50138 "NB ModalCaught_AfterAWrite"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure ModalCaught_AfterAWrite()
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup('none', 'card', 0);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Card", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | Dialog | CEM handler error | Q-card LookupCancel; C-card;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [ModalPageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    var
        Log: Record "NB Note";
    begin
        Log.Insert();
        asserterror Error('NB caught');
        Error('CEM handler error');
    end;
}

codeunit 50139 "NB ModalCaught_AfterAWriteIns"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure ModalCaught_AfterAWriteInside()
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup('none', 'card', 0);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Card", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | Dialog | CEM handler error | Q-card LookupCancel; C-card;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [ModalPageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    var
        Log: Record "NB Note";
    begin
        asserterror begin
            Log.Insert();
            Error('NB caught');
        end;
        Error('CEM handler error');
    end;
}

codeunit 50140 "NB ModalCaught_ThenAWrite"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure ModalCaught_ThenAWrite()
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup('none', 'card', 0);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Card", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | Dialog | CEM handler error | Q-card LookupCancel; C-card;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [ModalPageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    var
        Log: Record "NB Note";
    begin
        asserterror Error('NB caught');
        Log.Insert();
        Error('CEM handler error');
    end;
}

codeunit 50141 "NB DocCaught_InConfirmHandler"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH,ConfirmH')]
    procedure DocCaught_InConfirmHandler()
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup('none', 'doc', 0);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Doc", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [ModalPageHandler]
    procedure PageH(var P: TestPage "CEM Doc")
    begin
        if Confirm('NB confirm') then;
        Error('CEM handler error');
    end;

    [ConfirmHandler]
    procedure ConfirmH(Question: Text; var Reply: Boolean)
    begin
        asserterror Error('NB caught');
        Reply := true;
    end;
}

codeunit 50142 "NB DocCaught_InSubscriber"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure DocCaught_InSubscriber()
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup('none', 'doc', 0);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Doc", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [ModalPageHandler]
    procedure PageH(var P: TestPage "CEM Doc")
    var
        Failing: Codeunit "NB Publisher";
    begin
        Failing.OnNeighbor();
        Error('CEM handler error');
    end;
}

codeunit 50143 "NB DocCaught_AfterAWrite"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure DocCaught_AfterAWrite()
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup('none', 'doc', 0);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Doc", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [ModalPageHandler]
    procedure PageH(var P: TestPage "CEM Doc")
    var
        Log: Record "NB Note";
    begin
        Log.Insert();
        asserterror Error('NB caught');
        Error('CEM handler error');
    end;
}

codeunit 50144 "NB DocCaught_AfterAWriteInsid"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure DocCaught_AfterAWriteInside()
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup('none', 'doc', 0);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Doc", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [ModalPageHandler]
    procedure PageH(var P: TestPage "CEM Doc")
    var
        Log: Record "NB Note";
    begin
        asserterror begin
            Log.Insert();
            Error('NB caught');
        end;
        Error('CEM handler error');
    end;
}

codeunit 50145 "NB DocCaught_ThenAWrite"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure DocCaught_ThenAWrite()
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup('none', 'doc', 0);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Doc", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [ModalPageHandler]
    procedure PageH(var P: TestPage "CEM Doc")
    var
        Log: Record "NB Note";
    begin
        asserterror Error('NB caught');
        Log.Insert();
        Error('CEM handler error');
    end;
}

codeunit 50146 "NB DocRefusedValue_ThenAWrite"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure DocRefusedValue_ThenAWrite()
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup('none', 'doc', 0);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Doc", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | TestValidation | Validation error for Field: Name,  Message = ''CEM table modify refused (Select Refresh to discard errors)'' | M-doc FAILMOD; T-mod R1 FAILMOD;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [ModalPageHandler]
    procedure PageH(var P: TestPage "CEM Doc")
    var
        Note: Record "NB Note";
    begin
        asserterror Error('NB caught');
        Note.Insert();
        P.Name.SetValue('FAILMOD');
    end;
}

codeunit 50147 "NB DocRefusedValue_AfterACatc"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure DocRefusedValue_AfterACatch()
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup('none', 'doc', 0);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Doc", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | TestValidation | Validation error for Field: Name,  Message = ''CEM table modify refused (Select Refresh to discard errors)'' | M-doc FAILMOD; T-mod R1 FAILMOD;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [ModalPageHandler]
    procedure PageH(var P: TestPage "CEM Doc")
    begin
        asserterror Error('NB caught');
        P.Name.SetValue('FAILMOD');
    end;
}

codeunit 50148 "NB DocOkMessage_ThenAWrite"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure DocOkMessage_ThenAWrite()
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup('query', 'doc', 0);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Doc", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [ModalPageHandler]
    procedure PageH(var P: TestPage "CEM Doc")
    var
        Note: Record "NB Note";
    begin
        asserterror Error('NB caught');
        Note.Insert();
        P.Name.SetValue('EDIT');
        P.OK().Invoke();
    end;
}

codeunit 50149 "NB DocOkMessage_WriteBetweenC"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure DocOkMessage_WriteBetweenCalls()
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup('query', 'doc', 0);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Doc", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [ModalPageHandler]
    procedure PageH(var P: TestPage "CEM Doc")
    var
        Note: Record "NB Note";
    begin
        asserterror Error('NB caught');
        P.Name.SetValue('EDIT');
        Note.Insert();
        P.OK().Invoke();
    end;
}

codeunit 50150 "NB DocOkMessage_AfterACatch"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure DocOkMessage_AfterACatch()
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup('query', 'doc', 0);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Doc", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [ModalPageHandler]
    procedure PageH(var P: TestPage "CEM Doc")
    begin
        asserterror Error('NB caught');
        P.Name.SetValue('EDIT');
        P.OK().Invoke();
    end;
}

codeunit 50151 "NB DocOkMessage_WriteWithoutA"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure DocOkMessage_WriteWithoutACatch()
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup('query', 'doc', 0);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Doc", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [ModalPageHandler]
    procedure PageH(var P: TestPage "CEM Doc")
    var
        Note: Record "NB Note";
    begin
        Note.Insert();
        P.Name.SetValue('EDIT');
        P.OK().Invoke();
    end;
}

codeunit 50152 "NB CloseTrigger_CardRun"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure CloseTrigger_CardRun()
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup('none', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Cfg.SetCatchInQuery();
            Runner.RunCardStatic(Row);
            Seen := Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | Dialog | NB caught in a trigger | Q-card OK; C-card;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [PageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    begin
        Error('CEM handler error');
    end;
}

codeunit 50153 "NB CloseTrigger_CardModal"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure CloseTrigger_CardModal()
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup('none', 'card', 0);
        Row.Get('R1');
        asserterror begin
            Cfg.SetCatchInQuery();
            Res := Page.RunModal(Page::"CEM Card", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | Dialog | NB caught in a trigger | Q-card LookupCancel; C-card;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [ModalPageHandler]
    procedure PageH(var P: TestPage "CEM Card")
    begin
        Error('CEM handler error');
    end;
}

codeunit 50154 "NB CloseTrigger_Doc"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure CloseTrigger_Doc()
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup('none', 'doc', 0);
        Row.Get('R1');
        asserterror begin
            Cfg.SetCatchInQuery();
            Res := Page.RunModal(Page::"CEM Doc", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | Dialog | NB caught in a trigger | Q-doc LookupCancel; C-doc;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [ModalPageHandler]
    procedure PageH(var P: TestPage "CEM Doc")
    begin
        Error('CEM handler error');
    end;

    [TryFunction]
    local procedure TryRaise()
    begin
        Error('NB caught');
    end;
}

codeunit 50155 "NB CloseTrigger_DocQueryFails"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure CloseTrigger_DocQueryFails()
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup('query', 'doc', 0);
        Row.Get('R1');
        asserterror begin
            Cfg.SetCatchInQuery();
            Res := Page.RunModal(Page::"CEM Doc", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-doc LookupCancel;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [ModalPageHandler]
    procedure PageH(var P: TestPage "CEM Doc")
    begin
        Error('CEM handler error');
    end;
}

codeunit 50156 "NB CloseTrigger_DocCloseFails"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('PageH')]
    procedure CloseTrigger_DocCloseFails()
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup('close', 'doc', 0);
        Row.Get('R1');
        asserterror begin
            Cfg.SetCatchInQuery();
            Res := Page.RunModal(Page::"CEM Doc", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + ' | ' + Help.Names();
        Cfg.Quiet();
        if Seen <> ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-doc LookupCancel; C-doc;  | R1=start/ (1 rows) L1=1 L2=2' then
            Error('OBS %1', Seen);
    end;

    [ModalPageHandler]
    procedure PageH(var P: TestPage "CEM Doc")
    begin
        Error('CEM handler error');
    end;
}

table 50190 "NB Note"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 50191 "NB Publisher"
{
    [IntegrationEvent(false, false)]
    procedure OnNeighbor()
    begin
    end;
}

codeunit 50192 "NB Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"NB Publisher", OnNeighbor, '', false, false)]
    local procedure CatchAnError()
    begin
        asserterror Error('NB caught');
    end;
}
