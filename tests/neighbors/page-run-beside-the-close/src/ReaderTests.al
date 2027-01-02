// The readers of the last error nobody measured after a close that raised one of its own keep the handler's error.
codeunit 88316 "CEM Run Beside Reader Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Help: Codeunit "CEM Help";

    local procedure RunCardInAssertError()
    var
        Row: Record "CEM Row";
    begin
        Help.Setup('query', 'card', 7);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Page.Run(Page::"CEM Card", Row);
        end;
    end;

    [PageHandler]
    procedure CardFails(var P: TestPage "CEM Card")
    begin
        Error('CEM handler error');
    end;

    [Test]
    [HandlerFunctions('CardFails')]
    procedure NothingRead()
    begin
        RunCardInAssertError();
    end;

    [Test]
    [HandlerFunctions('CardFails')]
    procedure CallStackOfTheHandler()
    begin
        RunCardInAssertError();
        if not GetLastErrorCallStack().Contains('CardFails') then
            Error('the call stack: %1', GetLastErrorCallStack());
    end;
}
