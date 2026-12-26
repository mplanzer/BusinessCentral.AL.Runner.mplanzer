// Shapes next to the cells of corpus PR CemHandlerCaughtErrors.al (al-runner issue 8729), each measured on a Business Central
// 29.1 W1 container (3 runs): a handler that caught an error, in a close no cell measures with a caught error.
codeunit 97345 "CHN Run Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    local procedure Check(Text: Text; Code: Text; Log: Text; EndText: Text; EndCode: Text)
    begin
        Assert.AreEqual(Text, EndText, 'how the call ended, text');
        Assert.AreEqual(Code, EndCode, 'how the call ended, code');
        Assert.AreEqual(Log, Cfg.Take(), 'the triggers that ran');
        Assert.AreEqual('R1=start/ (1 rows) L1=1 L2=2', Help.Names(), 'the rows afterwards');
        Cfg.Quiet();
    end;

    [PageHandler]
    procedure CardCatchesThenOk(var P: TestPage "CEM Card")
    begin
        asserterror Error('CEM caught error');
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure ListCatchesThenOk(var P: TestPage "CEM List")
    begin
        asserterror Error('CEM caught error');
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('CardCatchesThenOk')]
    procedure CardVariableRun_HandlerCaughtWithAssertError_HandlerOk()
    var
        Row: Record "CEM Row";
    begin
        Help.Setup('none', 'card', 1);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunCardVariable(Row);
            Error('CEM_NO_ERROR');
        end;
        Check('CEM_NO_ERROR', 'Dialog', 'Q-card OK; C-card; ', GetLastErrorText(), GetLastErrorCode());
    end;

    [Test]
    [HandlerFunctions('ListCatchesThenOk')]
    procedure ListStaticRun_HandlerCaughtWithAssertError_HandlerOk()
    var
        Row: Record "CEM Row";
    begin
        Help.Setup('none', 'list', 1);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Runner.RunListStatic(Row);
            Error('CEM_NO_ERROR');
        end;
        Check('CEM_NO_ERROR', 'Dialog', 'Q-list OK; C-list; ', GetLastErrorText(), GetLastErrorCode());
    end;
}

// Catches no cell measures, each before a close that is measured after the cells' catches (al-runner issue 10306).
// One codeunit each: a refused test flags the later ones of its codeunit.
codeunit 97346 "CHN Page Run TestField"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('Caught')]
    procedure Refused()
    var
        Row: Record "CEM Row";
    begin
        Help.Setup('none', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror Runner.RunCardStatic(Row);
    end;

    [PageHandler]
    procedure Caught(var P: TestPage "CEM Card")
    var
        Row: Record "CEM Row";
    begin
        asserterror Row.TestField(Name);
        Error('CEM handler error');
    end;
}

codeunit 97348 "CHN Document TestField"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('Caught')]
    procedure Refused()
    var
        Row: Record "CEM Row";
    begin
        Help.Setup('none', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror Page.RunModal(Page::"CEM Doc", Row);
    end;

    [ModalPageHandler]
    procedure Caught(var P: TestPage "CEM Doc")
    var
        Row: Record "CEM Row";
    begin
        asserterror Row.TestField(Name);
        Error('CEM handler error');
    end;
}

codeunit 97349 "CHN Card Modal Try"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('Caught')]
    procedure Refused()
    var
        Row: Record "CEM Row";
    begin
        Help.Setup('none', 'card', 0);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror Page.RunModal(Page::"CEM Card", Row);
    end;

    [ModalPageHandler]
    procedure Caught(var P: TestPage "CEM Card")
    begin
        if TryRaise() then;
        Error('CEM handler error');
    end;

    [TryFunction]
    local procedure TryRaise()
    begin
        Error('CEM caught error');
    end;
}

codeunit 97350 "CHN Document Line Try"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [Test]
    [HandlerFunctions('Caught')]
    procedure Refused()
    var
        Row: Record "CEM Row";
    begin
        Help.Setup('none', 'card', 0);
        Row.Get('R1');
        asserterror Page.RunModal(Page::"CEM Doc", Row);
    end;

    [ModalPageHandler]
    procedure Caught(var P: TestPage "CEM Doc")
    begin
        if TryRaise() then;
        P.Lines.First();
        P.Lines.Qty.SetValue(-1);
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryRaise()
    begin
        Error('CEM caught error');
    end;
}
