// What a PageHandler of Page.Run does beside the close of its page (al-runner issue 10306): a part of the cells of
// CemRunBesideTests.al in the corpus. Each test is named <page run>_<handler>_<failure>_<beside> and asserts what BC 28.5 gave.
// "CEM Run Beside Left Tests" has the cells the runner does not serve; one may leave its page open for the next.
codeunit 88308 "CEM Run Beside Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Beside: Codeunit "CEM Beside";
        Runs: Codeunit "CEM Beside Runs";
        What: Integer;

    local procedure Initialize()
    begin
        What := 0;
        Help.Setup('none', '', 0);
    end;

    local procedure Start(Source: Text; Scope: Text; Mode: Integer; NewWhat: Integer)
    begin
        What := NewWhat;
        Help.Setup(Source, Scope, Mode);
        if What in [40 .. 49] then
            Beside.Act(What);
    end;

    // How the run ended: what it returned with (the triggers and the rows then, when it came back) | the error code | the error text |
    // the triggers and handlers | the rows after the error took back what was not committed.
    local procedure Check(Seen: Text; Expected: Text)
    begin
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + '| ' + Help.Names();
        Cfg.Quiet();
        Assert.AreEqual(Expected, Seen, 'how the run ended, the triggers and the rows');
    end;

    local procedure RunCard(Source: Text; Mode: Integer; NewWhat: Integer; Expected: Text)
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Start(Source, 'card', Mode, NewWhat);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            if What in [50 .. 59] then
                Runs.RunCard(Row)
            else begin
                Page.Run(Page::"CEM Card", Row);
            end;
            Seen := 'ran ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Check(Seen, Expected);
    end;

    local procedure TypeName(var P: TestPage "CEM Card"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
        if What >= 60 then
            Beside.Act(What);
    end;

    [PageHandler]
    procedure CardRun(var P: TestPage "CEM Card")
    begin
        if (What < 40) or (What in [50 .. 59]) then
            Beside.Act(What);
        case Cfg.Mode() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Close();
            4:
                TypeName(P, 'EDIT');
            5:
                begin
                    TypeName(P, 'EDIT');
                    P.OK().Invoke();
                end;
            7:
                Error('CEM handler error');
            8:
                TypeName(P, 'FAILMOD');
            9:
                begin
                    TypeName(P, 'FAILMOD');
                    P.OK().Invoke();
                end;
        end;
    end;

    [ConfirmHandler]
    procedure ConfirmAnswered(Question: Text; var Reply: Boolean)
    begin
        Cfg.Add('H-confirm ' + Question);
        Reply := true;
    end;

    [MessageHandler]
    procedure MessageTaken(Text: Text)
    begin
        Cfg.Add('H-message ' + Text);
    end;

    [StrMenuHandler]
    procedure MenuAnswered(Options: Text; var Choice: Integer; Instruction: Text)
    begin
        Choice := 1;
    end;

    [ModalPageHandler]
    procedure PlainModal(var P: TestPage "CEM Caught Plain")
    begin
    end;

    [PageHandler]
    procedure PlainRun(var P: TestPage "CEM Caught Plain")
    begin
    end;

    [RequestPageHandler]
    procedure RequestCancelled(var R: TestRequestPage "CEM Beside Asks")
    begin
        R.Cancel().Invoke();
    end;

    [ReportHandler]
    procedure ReportTaken(var R: Report "CEM Beside Quiet")
    begin
    end;

    [SendNotificationHandler]
    procedure NotificationTaken(var N: Notification): Boolean
    begin
        exit(true);
    end;

    [RecallNotificationHandler]
    procedure RecallTaken(var N: Notification): Boolean
    begin
        exit(true);
    end;

    [HyperlinkHandler]
    procedure LinkTaken(Url: Text[1024])
    begin
    end;

    [SessionSettingsHandler]
    procedure SettingsTaken(var Sett: SessionSettings): Boolean
    begin
        exit(true);
    end;

    [FilterPageHandler]
    procedure FilterAnswered(var R1: RecordRef): Boolean
    begin
        exit(true);
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_NoError_Nothing()
    begin
        Initialize();

        RunCard('none', 0, 0, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_NoError_InsertOther()
    begin
        Initialize();

        RunCard('none', 0, 1, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_NoError_InsertOwn()
    begin
        Initialize();

        RunCard('none', 0, 4, 'ran Q-card OK; C-card; R1=start/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_NoError_InsertCommit()
    begin
        Initialize();

        RunCard('none', 0, 7, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_NoError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('none', 0, 40, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_Returns_NoError_Confirm()
    begin
        Initialize();

        RunCard('none', 0, 20, 'ran H-confirm CW confirm?; Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-confirm CW confirm?; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Returns_NoError_Message()
    begin
        Initialize();

        RunCard('none', 0, 21, 'ran H-message CW message; Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_NoError_ViaCodeunit()
    begin
        Initialize();

        RunCard('none', 0, 51, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_NoError_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('none', 0, 52, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_Nothing()
    begin
        Initialize();

        RunCard('query', 0, 0, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_ModifyAllNoRow()
    begin
        Initialize();

        RunCard('query', 0, 10, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_LockTable()
    begin
        Initialize();

        RunCard('query', 0, 14, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,PlainRun')]
    procedure CardRun_Returns_QueryError_NestedPage()
    begin
        Initialize();

        RunCard('query', 0, 24, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_ViaLocal()
    begin
        Initialize();

        RunCard('query', 0, 50, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_ViaCodeunit()
    begin
        Initialize();

        RunCard('query', 0, 51, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseError_Nothing()
    begin
        Initialize();

        RunCard('close', 0, 0, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseError_ViaCodeunit()
    begin
        Initialize();

        RunCard('close', 0, 51, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseConfirm_Nothing()
    begin
        Initialize();

        RunCard('confirm', 0, 0, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_Returns_CloseConfirm_Confirm()
    begin
        Initialize();

        RunCard('confirm', 0, 20, 'ran H-confirm CW confirm?; Q-card OK; C-card; H-confirm CEM close confirm?; C-card confirm=Yes; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-confirm CW confirm?; Q-card OK; C-card; H-confirm CEM close confirm?; C-card confirm=Yes; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseConfirm_ViaCodeunit()
    begin
        Initialize();

        RunCard('confirm', 0, 51, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_NoError_InsertOther()
    begin
        Initialize();

        RunCard('none', 1, 1, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_NoError_InsertOther()
    begin
        Initialize();

        RunCard('none', 3, 1, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_QueryError_InsertOther()
    begin
        Initialize();

        RunCard('query', 3, 1, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_CloseError_InsertOther()
    begin
        Initialize();

        RunCard('close', 3, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_NoError_InsertOther()
    begin
        Initialize();

        RunCard('none', 4, 1, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_NoError_InsertAfterTyping()
    begin
        Initialize();

        RunCard('none', 4, 60, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_NoError_InsertCommitAfterTyping()
    begin
        Initialize();

        RunCard('none', 4, 61, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_NoError_InsertOwnAfterTyping()
    begin
        Initialize();

        RunCard('none', 4, 63, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_EditReturns_NoError_MessageAfterTyping()
    begin
        Initialize();

        RunCard('none', 4, 64, 'ran H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_ModifyRecordError_Nothing()
    begin
        Initialize();

        RunCard('modrec', 4, 0, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_ModifyRecordError_ViaCodeunit()
    begin
        Initialize();

        RunCard('modrec', 4, 51, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_NoError_InsertOther()
    begin
        Initialize();

        RunCard('none', 5, 1, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_NoError_InsertAfterTyping()
    begin
        Initialize();

        RunCard('none', 5, 60, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Close_QueryError_Message()
    begin
        Initialize();

        RunCard('query', 3, 21, 'ran H-message CW message; Q-card OK; H-message CEM query close error; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_InsertOther()
    begin
        Initialize();

        RunCard('query', 0, 1, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_ModifyOther()
    begin
        Initialize();

        RunCard('query', 0, 2, 'ran Q-card OK; R1=start/ (1 rows) L1=7 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_DeleteOther()
    begin
        Initialize();

        RunCard('query', 0, 3, 'ran Q-card OK; R1=start/ (1 rows) L1=1 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_InsertOwn()
    begin
        Initialize();

        RunCard('query', 0, 4, 'ran Q-card OK; R1=start/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_ModifyOwnRow()
    begin
        Initialize();

        RunCard('query', 0, 5, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_DeleteOwnRow()
    begin
        Initialize();

        RunCard('query', 0, 6, 'ran Q-card OK; (0 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_InsertCommit()
    begin
        Initialize();

        RunCard('query', 0, 7, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_Commit()
    begin
        Initialize();

        RunCard('query', 0, 8, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_InsertTemp()
    begin
        Initialize();

        RunCard('query', 0, 9, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_RunWrites()
    begin
        Initialize();

        RunCard('query', 0, 11, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_InsertOwnDelete()
    begin
        Initialize();

        RunCard('query', 0, 13, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('query', 0, 40, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_Returns_QueryError_Confirm()
    begin
        Initialize();

        RunCard('query', 0, 20, 'ran H-confirm CW confirm?; Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-confirm CW confirm?; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Returns_QueryError_Message()
    begin
        Initialize();

        RunCard('query', 0, 21, 'ran H-message CW message; Q-card OK; H-message CEM query close error; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MenuAnswered')]
    procedure CardRun_Returns_QueryError_StrMenu()
    begin
        Initialize();

        RunCard('query', 0, 22, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,PlainModal')]
    procedure CardRun_Returns_QueryError_Modal()
    begin
        Initialize();

        RunCard('query', 0, 23, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,RequestCancelled')]
    procedure CardRun_Returns_QueryError_RequestPage()
    begin
        Initialize();

        RunCard('query', 0, 25, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ReportTaken')]
    procedure CardRun_Returns_QueryError_Report()
    begin
        Initialize();

        RunCard('query', 0, 26, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,NotificationTaken')]
    procedure CardRun_Returns_QueryError_Notification()
    begin
        Initialize();

        RunCard('query', 0, 27, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,LinkTaken')]
    procedure CardRun_Returns_QueryError_Hyperlink()
    begin
        Initialize();

        RunCard('query', 0, 28, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,FilterAnswered')]
    procedure CardRun_Returns_QueryError_FilterPage()
    begin
        Initialize();

        RunCard('query', 0, 29, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,NotificationTaken,RecallTaken')]
    procedure CardRun_Returns_QueryError_Recall()
    begin
        Initialize();

        RunCard('query', 0, 30, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_Returns_QueryError_ConfirmBefore()
    begin
        Initialize();

        RunCard('query', 0, 41, 'ran H-confirm CW confirm?; Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-confirm CW confirm?; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Returns_QueryError_MessageBefore()
    begin
        Initialize();

        RunCard('query', 0, 42, 'ran H-message CW message; Q-card OK; H-message CEM query close error; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,PlainModal')]
    procedure CardRun_Returns_QueryError_ModalBefore()
    begin
        Initialize();

        RunCard('query', 0, 43, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('query', 0, 52, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_InsertOwnBefore()
    begin
        Initialize();

        RunCard('query', 0, 44, 'ran Q-card OK; R1=start/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,SettingsTaken')]
    procedure CardRun_Returns_QueryError_Settings()
    begin
        Initialize();

        RunCard('query', 0, 31, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseError_InsertOther()
    begin
        Initialize();

        RunCard('close', 0, 1, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseError_InsertOwn()
    begin
        Initialize();

        RunCard('close', 0, 4, 'ran Q-card OK; C-card; R1=start/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseError_InsertCommit()
    begin
        Initialize();

        RunCard('close', 0, 7, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('close', 0, 40, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_Returns_CloseError_Confirm()
    begin
        Initialize();

        RunCard('close', 0, 20, 'ran H-confirm CW confirm?; Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-confirm CW confirm?; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Returns_CloseError_Message()
    begin
        Initialize();

        RunCard('close', 0, 21, 'ran H-message CW message; Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseError_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('close', 0, 52, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunCard('confirm', 0, 1, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseConfirm_InsertOwn()
    begin
        Initialize();

        RunCard('confirm', 0, 4, 'ran Q-card OK; C-card; R1=start/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseConfirm_InsertCommit()
    begin
        Initialize();

        RunCard('confirm', 0, 7, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseConfirm_WriteBeforeRun()
    begin
        Initialize();

        RunCard('confirm', 0, 40, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Returns_CloseConfirm_Message()
    begin
        Initialize();

        RunCard('confirm', 0, 21, 'ran H-message CW message; Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseConfirm_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('confirm', 0, 52, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_QueryError_InsertOther()
    begin
        Initialize();

        RunCard('query', 1, 1, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseError_InsertOther()
    begin
        Initialize();

        RunCard('close', 1, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseError_ModifyOther()
    begin
        Initialize();

        RunCard('close', 1, 2, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseError_ModifyOwnRow()
    begin
        Initialize();

        RunCard('close', 1, 5, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunCard('confirm', 1, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_NoError_InsertOther()
    begin
        Initialize();

        RunCard('none', 2, 1, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_QueryError_InsertOther()
    begin
        Initialize();

        RunCard('query', 2, 1, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_CloseError_InsertOther()
    begin
        Initialize();

        RunCard('close', 2, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunCard('confirm', 2, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunCard('confirm', 3, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_NoError_InsertOther()
    begin
        Initialize();

        RunCard('none', 7, 1, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_NoError_ModifyOther()
    begin
        Initialize();

        RunCard('none', 7, 2, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_NoError_ModifyOwnRow()
    begin
        Initialize();

        RunCard('none', 7, 5, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_QueryError_InsertOther()
    begin
        Initialize();

        RunCard('query', 7, 1, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_CloseError_InsertOther()
    begin
        Initialize();

        RunCard('close', 7, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunCard('confirm', 7, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_QueryError_InsertOther()
    begin
        Initialize();

        RunCard('query', 4, 1, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_CloseError_InsertOther()
    begin
        Initialize();

        RunCard('close', 4, 1, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunCard('confirm', 4, 1, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_CloseConfirm_InsertAfterTyping()
    begin
        Initialize();

        RunCard('confirm', 4, 60, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_ModifyRecordError_InsertOther()
    begin
        Initialize();

        RunCard('modrec', 4, 1, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_ModifyRecordError_InsertOwn()
    begin
        Initialize();

        RunCard('modrec', 4, 4, 'ran M-card EDIT; R1=start/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_ModifyRecordError_InsertCommit()
    begin
        Initialize();

        RunCard('modrec', 4, 7, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_ModifyRecordError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('modrec', 4, 40, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_EditReturns_ModifyRecordError_Confirm()
    begin
        Initialize();

        RunCard('modrec', 4, 20, 'ran H-confirm CW confirm?; M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-confirm CW confirm?; M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_EditReturns_ModifyRecordError_Message()
    begin
        Initialize();

        RunCard('modrec', 4, 21, 'ran H-message CW message; M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_ModifyRecordError_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('modrec', 4, 52, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_ModifyRecordError_InsertAfterTyping()
    begin
        Initialize();

        RunCard('modrec', 4, 60, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_QueryError_InsertOther()
    begin
        Initialize();

        RunCard('query', 5, 1, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_QueryError_ModifyOwnRow()
    begin
        Initialize();

        RunCard('query', 5, 5, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_CloseError_InsertOther()
    begin
        Initialize();

        RunCard('close', 5, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunCard('confirm', 5, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedReturns_NoError_InsertOther()
    begin
        Initialize();

        RunCard('none', 8, 1, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedReturns_NoError_InsertAfterTyping()
    begin
        Initialize();

        RunCard('none', 8, 60, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;
}

codeunit 88314 "CEM Run Beside Others Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Beside: Codeunit "CEM Beside";
        Runs: Codeunit "CEM Beside Runs";
        What: Integer;

    local procedure Initialize()
    begin
        What := 0;
        Help.Setup('none', '', 0);
    end;

    local procedure Start(Source: Text; Scope: Text; Mode: Integer; NewWhat: Integer)
    begin
        What := NewWhat;
        Help.Setup(Source, Scope, Mode);
        if What in [40 .. 49] then
            Beside.Act(What);
    end;

    // How the run ended: what it returned with (the triggers and the rows then, when it came back) | the error code | the error text |
    // the triggers and handlers | the rows after the error took back what was not committed.
    local procedure Check(Seen: Text; Expected: Text)
    begin
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + '| ' + Help.Names();
        Cfg.Quiet();
        Assert.AreEqual(Expected, Seen, 'how the run ended, the triggers and the rows');
    end;

    local procedure RunCardVar(Source: Text; Mode: Integer; NewWhat: Integer; Expected: Text)
    var
        Row: Record "CEM Row";
        PageVar: Page "CEM Card";
        Seen: Text;
    begin
        Start(Source, 'card', Mode, NewWhat);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            if What in [50 .. 59] then
                Runs.RunCardVar(Row)
            else begin
                PageVar.SetRecord(Row);
                PageVar.Run();
            end;
            Seen := 'ran ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Check(Seen, Expected);
    end;

    local procedure RunList(Source: Text; Mode: Integer; NewWhat: Integer; Expected: Text)
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Start(Source, 'list', Mode, NewWhat);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            if What in [50 .. 59] then
                Runs.RunList(Row)
            else begin
                Page.Run(Page::"CEM List", Row);
            end;
            Seen := 'ran ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Check(Seen, Expected);
    end;

    local procedure RunWizard(Source: Text; Mode: Integer; NewWhat: Integer; Expected: Text)
    var
        Row: Record "CEM Row";
        PageVar: Page "CEM Wizard";
        Seen: Text;
    begin
        Start(Source, 'wizard', Mode, NewWhat);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            if What in [50 .. 59] then
                Runs.RunWizard(Row)
            else begin
                PageVar.SetRecord(Row);
                PageVar.Run();
            end;
            Seen := 'ran ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Check(Seen, Expected);
    end;

    local procedure TypeName(var P: TestPage "CEM Card"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
        if What >= 60 then
            Beside.Act(What);
    end;

    [PageHandler]
    procedure CardRun(var P: TestPage "CEM Card")
    begin
        if (What < 40) or (What in [50 .. 59]) then
            Beside.Act(What);
        case Cfg.Mode() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Close();
            4:
                TypeName(P, 'EDIT');
            5:
                begin
                    TypeName(P, 'EDIT');
                    P.OK().Invoke();
                end;
            7:
                Error('CEM handler error');
            8:
                TypeName(P, 'FAILMOD');
            9:
                begin
                    TypeName(P, 'FAILMOD');
                    P.OK().Invoke();
                end;
        end;
    end;

    local procedure TypeName(var P: TestPage "CEM List"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
        if What >= 60 then
            Beside.Act(What);
    end;

    [PageHandler]
    procedure ListRun(var P: TestPage "CEM List")
    begin
        if (What < 40) or (What in [50 .. 59]) then
            Beside.Act(What);
        case Cfg.Mode() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Close();
            4:
                TypeName(P, 'EDIT');
            5:
                begin
                    TypeName(P, 'EDIT');
                    P.OK().Invoke();
                end;
            7:
                Error('CEM handler error');
            8:
                TypeName(P, 'FAILMOD');
            9:
                begin
                    TypeName(P, 'FAILMOD');
                    P.OK().Invoke();
                end;
        end;
    end;

    local procedure TypeName(var P: TestPage "CEM Wizard"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
        if What >= 60 then
            Beside.Act(What);
    end;

    [PageHandler]
    procedure WizardRun(var P: TestPage "CEM Wizard")
    begin
        if (What < 40) or (What in [50 .. 59]) then
            Beside.Act(What);
        case Cfg.Mode() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Close();
            4:
                TypeName(P, 'EDIT');
            5:
                begin
                    TypeName(P, 'EDIT');
                    P.OK().Invoke();
                end;
            7:
                Error('CEM handler error');
            8:
                TypeName(P, 'FAILMOD');
            9:
                begin
                    TypeName(P, 'FAILMOD');
                    P.OK().Invoke();
                end;
        end;
    end;

    [MessageHandler]
    procedure MessageTaken(Text: Text)
    begin
        Cfg.Add('H-message ' + Text);
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Returns_NoError_Nothing()
    begin
        Initialize();

        RunCardVar('none', 0, 0, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Returns_NoError_InsertOther()
    begin
        Initialize();

        RunCardVar('none', 0, 1, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardVarRun_Returns_NoError_Message()
    begin
        Initialize();

        RunCardVar('none', 0, 21, 'ran H-message CW message; Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Returns_NoError_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('none', 0, 51, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Ok_NoError_InsertOther()
    begin
        Initialize();

        RunCardVar('none', 1, 1, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Returns_NoError_Nothing()
    begin
        Initialize();

        RunList('none', 0, 0, 'ran Q-list OK; C-list; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Returns_NoError_InsertOther()
    begin
        Initialize();

        RunList('none', 0, 1, 'ran Q-list OK; C-list; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun,MessageTaken')]
    procedure ListRun_Returns_NoError_Message()
    begin
        Initialize();

        RunList('none', 0, 21, 'ran H-message CW message; Q-list OK; C-list; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Returns_NoError_ViaCodeunit()
    begin
        Initialize();

        RunList('none', 0, 51, 'ran Q-list OK; C-list; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Ok_NoError_InsertOther()
    begin
        Initialize();

        RunList('none', 1, 1, 'ran Q-list OK; C-list; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Returns_NoError_Nothing()
    begin
        Initialize();

        RunWizard('none', 0, 0, 'ran Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Returns_NoError_InsertOther()
    begin
        Initialize();

        RunWizard('none', 0, 1, 'ran Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_Returns_NoError_Message()
    begin
        Initialize();

        RunWizard('none', 0, 21, 'ran H-message CW message; Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Returns_NoError_ViaCodeunit()
    begin
        Initialize();

        RunWizard('none', 0, 51, 'ran Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Ok_NoError_InsertOther()
    begin
        Initialize();

        RunWizard('none', 1, 1, 'ran Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Close_NoError_InsertOther()
    begin
        Initialize();

        RunWizard('none', 3, 1, 'ran Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Close_QueryError_InsertOther()
    begin
        Initialize();

        RunWizard('query', 3, 1, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Close_CloseError_InsertOther()
    begin
        Initialize();

        RunWizard('close', 3, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditReturns_NoError_InsertOther()
    begin
        Initialize();

        RunCardVar('none', 4, 1, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditOk_NoError_InsertOther()
    begin
        Initialize();

        RunCardVar('none', 5, 1, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditReturns_NoError_InsertOther()
    begin
        Initialize();

        RunList('none', 4, 1, 'ran M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditOk_NoError_InsertOther()
    begin
        Initialize();

        RunList('none', 5, 1, 'ran M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditReturns_NoError_InsertOther()
    begin
        Initialize();

        RunWizard('none', 4, 1, 'ran T-mod R1 EDIT; Q-wizard OK; C-wizard; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditOk_NoError_InsertOther()
    begin
        Initialize();

        RunWizard('none', 5, 1, 'ran T-mod R1 EDIT; Q-wizard OK; C-wizard; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Returns_QueryError_InsertOther()
    begin
        Initialize();

        RunCardVar('query', 0, 1, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Returns_CloseError_InsertOther()
    begin
        Initialize();

        RunCardVar('close', 0, 1, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Returns_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunCardVar('confirm', 0, 1, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Ok_QueryError_InsertOther()
    begin
        Initialize();

        RunCardVar('query', 1, 1, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Ok_CloseError_InsertOther()
    begin
        Initialize();

        RunCardVar('close', 1, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Ok_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunCardVar('confirm', 1, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Cancel_NoError_InsertOther()
    begin
        Initialize();

        RunCardVar('none', 2, 1, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Cancel_QueryError_InsertOther()
    begin
        Initialize();

        RunCardVar('query', 2, 1, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Cancel_CloseError_InsertOther()
    begin
        Initialize();

        RunCardVar('close', 2, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Cancel_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunCardVar('confirm', 2, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Error_NoError_InsertOther()
    begin
        Initialize();

        RunCardVar('none', 7, 1, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Error_QueryError_InsertOther()
    begin
        Initialize();

        RunCardVar('query', 7, 1, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Error_CloseError_InsertOther()
    begin
        Initialize();

        RunCardVar('close', 7, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Error_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunCardVar('confirm', 7, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Returns_QueryError_InsertOther()
    begin
        Initialize();

        RunList('query', 0, 1, 'ran Q-list OK; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Returns_CloseError_InsertOther()
    begin
        Initialize();

        RunList('close', 0, 1, 'ran Q-list OK; C-list; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Returns_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunList('confirm', 0, 1, 'ran Q-list OK; C-list; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Ok_QueryError_InsertOther()
    begin
        Initialize();

        RunList('query', 1, 1, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Ok_CloseError_InsertOther()
    begin
        Initialize();

        RunList('close', 1, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Ok_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunList('confirm', 1, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Cancel_NoError_InsertOther()
    begin
        Initialize();

        RunList('none', 2, 1, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Cancel_QueryError_InsertOther()
    begin
        Initialize();

        RunList('query', 2, 1, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Cancel_CloseError_InsertOther()
    begin
        Initialize();

        RunList('close', 2, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Cancel_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunList('confirm', 2, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Error_NoError_InsertOther()
    begin
        Initialize();

        RunList('none', 7, 1, ' | Dialog | CEM handler error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Error_QueryError_InsertOther()
    begin
        Initialize();

        RunList('query', 7, 1, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Error_CloseError_InsertOther()
    begin
        Initialize();

        RunList('close', 7, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Error_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunList('confirm', 7, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Returns_QueryError_InsertOther()
    begin
        Initialize();

        RunWizard('query', 0, 1, 'ran Q-wizard OK; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Returns_CloseError_InsertOther()
    begin
        Initialize();

        RunWizard('close', 0, 1, 'ran Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Returns_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunWizard('confirm', 0, 1, 'ran Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Ok_QueryError_InsertOther()
    begin
        Initialize();

        RunWizard('query', 1, 1, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Ok_CloseError_InsertOther()
    begin
        Initialize();

        RunWizard('close', 1, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Ok_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunWizard('confirm', 1, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Cancel_NoError_InsertOther()
    begin
        Initialize();

        RunWizard('none', 2, 1, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Cancel_QueryError_InsertOther()
    begin
        Initialize();

        RunWizard('query', 2, 1, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Cancel_CloseError_InsertOther()
    begin
        Initialize();

        RunWizard('close', 2, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Cancel_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunWizard('confirm', 2, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Close_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunWizard('confirm', 3, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Error_NoError_InsertOther()
    begin
        Initialize();

        RunWizard('none', 7, 1, ' | Dialog | CEM handler error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Error_QueryError_InsertOther()
    begin
        Initialize();

        RunWizard('query', 7, 1, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Error_CloseError_InsertOther()
    begin
        Initialize();

        RunWizard('close', 7, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Error_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunWizard('confirm', 7, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditReturns_QueryError_InsertOther()
    begin
        Initialize();

        RunCardVar('query', 4, 1, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditReturns_CloseError_InsertOther()
    begin
        Initialize();

        RunCardVar('close', 4, 1, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditReturns_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunCardVar('confirm', 4, 1, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditReturns_ModifyRecordError_InsertOther()
    begin
        Initialize();

        RunCardVar('modrec', 4, 1, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditOk_QueryError_InsertOther()
    begin
        Initialize();

        RunCardVar('query', 5, 1, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditOk_CloseError_InsertOther()
    begin
        Initialize();

        RunCardVar('close', 5, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditOk_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunCardVar('confirm', 5, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_RefusedReturns_NoError_InsertOther()
    begin
        Initialize();

        RunCardVar('none', 8, 1, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditReturns_QueryError_InsertOther()
    begin
        Initialize();

        RunList('query', 4, 1, 'ran M-list EDIT; T-mod R1 EDIT; Q-list OK; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-list EDIT; T-mod R1 EDIT; Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditReturns_CloseError_InsertOther()
    begin
        Initialize();

        RunList('close', 4, 1, 'ran M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditReturns_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunList('confirm', 4, 1, 'ran M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditReturns_ModifyRecordError_InsertOther()
    begin
        Initialize();

        RunList('modrec', 4, 1, 'ran M-list EDIT; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-list EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditOk_QueryError_InsertOther()
    begin
        Initialize();

        RunList('query', 5, 1, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-list EDIT; T-mod R1 EDIT; Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditOk_CloseError_InsertOther()
    begin
        Initialize();

        RunList('close', 5, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditOk_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunList('confirm', 5, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_RefusedReturns_NoError_InsertOther()
    begin
        Initialize();

        RunList('none', 8, 1, 'ran M-list FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-list FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditReturns_QueryError_InsertOther()
    begin
        Initialize();

        RunWizard('query', 4, 1, 'ran T-mod R1 EDIT; Q-wizard OK; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | T-mod R1 EDIT; Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditReturns_CloseError_InsertOther()
    begin
        Initialize();

        RunWizard('close', 4, 1, 'ran T-mod R1 EDIT; Q-wizard OK; C-wizard; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditReturns_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunWizard('confirm', 4, 1, 'ran T-mod R1 EDIT; Q-wizard OK; C-wizard; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditOk_QueryError_InsertOther()
    begin
        Initialize();

        RunWizard('query', 5, 1, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | T-mod R1 EDIT; Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditOk_CloseError_InsertOther()
    begin
        Initialize();

        RunWizard('close', 5, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditOk_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunWizard('confirm', 5, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_RefusedReturns_NoError_InsertOther()
    begin
        Initialize();

        RunWizard('none', 8, 1, 'ran T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;
}

codeunit 88315 "CEM Run Beside Own Row Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Beside: Codeunit "CEM Beside";
        Runs: Codeunit "CEM Beside Runs";
        What: Integer;

    local procedure Initialize()
    begin
        What := 0;
        Help.Setup('none', '', 0);
    end;

    local procedure Start(Source: Text; Scope: Text; Mode: Integer; NewWhat: Integer)
    begin
        What := NewWhat;
        Help.Setup(Source, Scope, Mode);
        if What in [40 .. 49] then
            Beside.Act(What);
    end;

    // How the run ended: what it returned with (the triggers and the rows then, when it came back) | the error code | the error text |
    // the triggers and handlers | the rows after the error took back what was not committed.
    local procedure Check(Seen: Text; Expected: Text)
    begin
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + '| ' + Help.Names();
        Cfg.Quiet();
        Assert.AreEqual(Expected, Seen, 'how the run ended, the triggers and the rows');
    end;

    local procedure RunCard(Source: Text; Mode: Integer; NewWhat: Integer; Expected: Text)
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Start(Source, 'card', Mode, NewWhat);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            if What in [50 .. 59] then
                Runs.RunCard(Row)
            else begin
                Page.Run(Page::"CEM Card", Row);
            end;
            Seen := 'ran ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Check(Seen, Expected);
    end;

    local procedure RunCardVar(Source: Text; Mode: Integer; NewWhat: Integer; Expected: Text)
    var
        Row: Record "CEM Row";
        PageVar: Page "CEM Card";
        Seen: Text;
    begin
        Start(Source, 'card', Mode, NewWhat);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            if What in [50 .. 59] then
                Runs.RunCardVar(Row)
            else begin
                PageVar.SetRecord(Row);
                PageVar.Run();
            end;
            Seen := 'ran ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Check(Seen, Expected);
    end;

    local procedure RunList(Source: Text; Mode: Integer; NewWhat: Integer; Expected: Text)
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Start(Source, 'list', Mode, NewWhat);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            if What in [50 .. 59] then
                Runs.RunList(Row)
            else begin
                Page.Run(Page::"CEM List", Row);
            end;
            Seen := 'ran ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Check(Seen, Expected);
    end;

    local procedure RunWizard(Source: Text; Mode: Integer; NewWhat: Integer; Expected: Text)
    var
        Row: Record "CEM Row";
        PageVar: Page "CEM Wizard";
        Seen: Text;
    begin
        Start(Source, 'wizard', Mode, NewWhat);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            if What in [50 .. 59] then
                Runs.RunWizard(Row)
            else begin
                PageVar.SetRecord(Row);
                PageVar.Run();
            end;
            Seen := 'ran ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Check(Seen, Expected);
    end;

    local procedure TypeName(var P: TestPage "CEM Card"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
        if What >= 60 then
            Beside.Act(What);
    end;

    [PageHandler]
    procedure CardRun(var P: TestPage "CEM Card")
    begin
        if (What < 40) or (What in [50 .. 59]) then
            Beside.Act(What);
        case Cfg.Mode() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Close();
            4:
                TypeName(P, 'EDIT');
            5:
                begin
                    TypeName(P, 'EDIT');
                    P.OK().Invoke();
                end;
            7:
                Error('CEM handler error');
            8:
                TypeName(P, 'FAILMOD');
            9:
                begin
                    TypeName(P, 'FAILMOD');
                    P.OK().Invoke();
                end;
        end;
    end;

    local procedure TypeName(var P: TestPage "CEM List"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
        if What >= 60 then
            Beside.Act(What);
    end;

    [PageHandler]
    procedure ListRun(var P: TestPage "CEM List")
    begin
        if (What < 40) or (What in [50 .. 59]) then
            Beside.Act(What);
        case Cfg.Mode() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Close();
            4:
                TypeName(P, 'EDIT');
            5:
                begin
                    TypeName(P, 'EDIT');
                    P.OK().Invoke();
                end;
            7:
                Error('CEM handler error');
            8:
                TypeName(P, 'FAILMOD');
            9:
                begin
                    TypeName(P, 'FAILMOD');
                    P.OK().Invoke();
                end;
        end;
    end;

    local procedure TypeName(var P: TestPage "CEM Wizard"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
        if What >= 60 then
            Beside.Act(What);
    end;

    [PageHandler]
    procedure WizardRun(var P: TestPage "CEM Wizard")
    begin
        if (What < 40) or (What in [50 .. 59]) then
            Beside.Act(What);
        case Cfg.Mode() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Close();
            4:
                TypeName(P, 'EDIT');
            5:
                begin
                    TypeName(P, 'EDIT');
                    P.OK().Invoke();
                end;
            7:
                Error('CEM handler error');
            8:
                TypeName(P, 'FAILMOD');
            9:
                begin
                    TypeName(P, 'FAILMOD');
                    P.OK().Invoke();
                end;
        end;
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('none', 0, 45, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Returns_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunCardVar('none', 0, 45, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Returns_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunList('none', 0, 45, 'ran Q-list OK; C-list; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Returns_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('none', 0, 45, 'ran Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('query', 0, 45, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseError_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('close', 0, 45, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseConfirm_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('confirm', 0, 45, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_ModifyRecordError_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('modrec', 4, 45, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;
}

codeunit 88318 "CEM Run Beside Left Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Beside: Codeunit "CEM Beside";
        Runs: Codeunit "CEM Beside Runs";
        What: Integer;

    local procedure Initialize()
    begin
        What := 0;
        Help.Setup('none', '', 0);
    end;

    local procedure Start(Source: Text; Scope: Text; Mode: Integer; NewWhat: Integer)
    begin
        What := NewWhat;
        Help.Setup(Source, Scope, Mode);
        if What in [40 .. 49] then
            Beside.Act(What);
    end;

    // How the run ended: what it returned with (the triggers and the rows then, when it came back) | the error code | the error text |
    // the triggers and handlers | the rows after the error took back what was not committed.
    local procedure Check(Seen: Text; Expected: Text)
    begin
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + '| ' + Help.Names();
        Cfg.Quiet();
        Assert.AreEqual(Expected, Seen, 'how the run ended, the triggers and the rows');
    end;

    local procedure RunCard(Source: Text; Mode: Integer; NewWhat: Integer; Expected: Text)
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Start(Source, 'card', Mode, NewWhat);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            if What in [50 .. 59] then
                Runs.RunCard(Row)
            else begin
                Page.Run(Page::"CEM Card", Row);
            end;
            Seen := 'ran ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Check(Seen, Expected);
    end;

    local procedure RunCardVar(Source: Text; Mode: Integer; NewWhat: Integer; Expected: Text)
    var
        Row: Record "CEM Row";
        PageVar: Page "CEM Card";
        Seen: Text;
    begin
        Start(Source, 'card', Mode, NewWhat);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            if What in [50 .. 59] then
                Runs.RunCardVar(Row)
            else begin
                PageVar.SetRecord(Row);
                PageVar.Run();
            end;
            Seen := 'ran ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Check(Seen, Expected);
    end;

    local procedure RunList(Source: Text; Mode: Integer; NewWhat: Integer; Expected: Text)
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Start(Source, 'list', Mode, NewWhat);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            if What in [50 .. 59] then
                Runs.RunList(Row)
            else begin
                Page.Run(Page::"CEM List", Row);
            end;
            Seen := 'ran ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Check(Seen, Expected);
    end;

    local procedure RunWizard(Source: Text; Mode: Integer; NewWhat: Integer; Expected: Text)
    var
        Row: Record "CEM Row";
        PageVar: Page "CEM Wizard";
        Seen: Text;
    begin
        Start(Source, 'wizard', Mode, NewWhat);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            if What in [50 .. 59] then
                Runs.RunWizard(Row)
            else begin
                PageVar.SetRecord(Row);
                PageVar.Run();
            end;
            Seen := 'ran ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Check(Seen, Expected);
    end;

    local procedure TypeName(var P: TestPage "CEM Card"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
        if What >= 60 then
            Beside.Act(What);
    end;

    [PageHandler]
    procedure CardRun(var P: TestPage "CEM Card")
    begin
        if (What < 40) or (What in [50 .. 59]) then
            Beside.Act(What);
        case Cfg.Mode() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Close();
            4:
                TypeName(P, 'EDIT');
            5:
                begin
                    TypeName(P, 'EDIT');
                    P.OK().Invoke();
                end;
            7:
                Error('CEM handler error');
            8:
                TypeName(P, 'FAILMOD');
            9:
                begin
                    TypeName(P, 'FAILMOD');
                    P.OK().Invoke();
                end;
        end;
    end;

    local procedure TypeName(var P: TestPage "CEM List"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
        if What >= 60 then
            Beside.Act(What);
    end;

    [PageHandler]
    procedure ListRun(var P: TestPage "CEM List")
    begin
        if (What < 40) or (What in [50 .. 59]) then
            Beside.Act(What);
        case Cfg.Mode() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Close();
            4:
                TypeName(P, 'EDIT');
            5:
                begin
                    TypeName(P, 'EDIT');
                    P.OK().Invoke();
                end;
            7:
                Error('CEM handler error');
            8:
                TypeName(P, 'FAILMOD');
            9:
                begin
                    TypeName(P, 'FAILMOD');
                    P.OK().Invoke();
                end;
        end;
    end;

    local procedure TypeName(var P: TestPage "CEM Wizard"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
        if What >= 60 then
            Beside.Act(What);
    end;

    [PageHandler]
    procedure WizardRun(var P: TestPage "CEM Wizard")
    begin
        if (What < 40) or (What in [50 .. 59]) then
            Beside.Act(What);
        case Cfg.Mode() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Close();
            4:
                TypeName(P, 'EDIT');
            5:
                begin
                    TypeName(P, 'EDIT');
                    P.OK().Invoke();
                end;
            7:
                Error('CEM handler error');
            8:
                TypeName(P, 'FAILMOD');
            9:
                begin
                    TypeName(P, 'FAILMOD');
                    P.OK().Invoke();
                end;
        end;
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_NoError_ModifyOwnAfterTyping()
    begin
        Initialize();

        RunCard('none', 4, 62, 'ran M-card EDIT; T-mod R1 EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_QueryError_ModifyOwnRow()
    begin
        Initialize();

        RunCard('query', 4, 5, 'ran M-card EDIT; T-mod R1 EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_NoError_ModifyOwnAfterTyping()
    begin
        Initialize();

        RunCard('none', 5, 62, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_ModifyRecordError_InsertOther()
    begin
        Initialize();

        RunCard('modrec', 5, 1, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedReturns_NoError_ModifyOwnAfterTyping()
    begin
        Initialize();

        RunCard('none', 8, 62, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedOk_NoError_InsertOther()
    begin
        Initialize();

        RunCard('none', 9, 1, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedOk_NoError_InsertAfterTyping()
    begin
        Initialize();

        RunCard('none', 9, 60, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedOk_NoError_ModifyOwnAfterTyping()
    begin
        Initialize();

        RunCard('none', 9, 62, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditReturns_NoError_ModifyOwnRow()
    begin
        Initialize();

        RunCardVar('none', 4, 5, 'ran M-card EDIT; T-mod R1 EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditOk_ModifyRecordError_InsertOther()
    begin
        Initialize();

        RunCardVar('modrec', 5, 1, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_RefusedOk_NoError_InsertOther()
    begin
        Initialize();

        RunCardVar('none', 9, 1, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditReturns_NoError_ModifyOwnRow()
    begin
        Initialize();

        RunList('none', 4, 5, 'ran M-list EDIT; T-mod R1 EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-list EDIT; T-mod R1 EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditOk_ModifyRecordError_InsertOther()
    begin
        Initialize();

        RunList('modrec', 5, 1, 'ran M-list EDIT; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-list EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_RefusedOk_NoError_InsertOther()
    begin
        Initialize();

        RunList('none', 9, 1, 'ran M-list FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-list FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditReturns_NoError_ModifyOwnRow()
    begin
        Initialize();

        RunWizard('none', 4, 5, 'ran T-mod R1 EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | T-mod R1 EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_RefusedOk_NoError_InsertOther()
    begin
        Initialize();

        RunWizard('none', 9, 1, 'ran T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;
}

// What a handler, or the test before the run, does beside the close.
codeunit 88309 "CEM Beside"
{
    procedure Act(What: Integer)
    var
        Row: Record "CEM Row";
        Line: Record "CEM Line";
        TempLine: Record "CEM Line" temporary;
        Note: Notification;
        Filters: FilterPageBuilder;
        Settings: SessionSettings;
    begin
        case What of
            1, 40, 52, 60:
                AddLine();
            2:
                begin
                    Line.Get('R1', 1);
                    Line.Qty := 7;
                    Line.Modify();
                end;
            3:
                begin
                    Line.Get('R1', 2);
                    Line.Delete();
                end;
            4, 44, 63:
                AddRow();
            5, 45, 62:
                begin
                    Row.Get('R1');
                    Row.Note := 'beside';
                    Row.Modify();
                end;
            6:
                begin
                    Row.Get('R1');
                    Row.Delete();
                end;
            7, 61:
                begin
                    AddLine();
                    Commit();
                end;
            8:
                Commit();
            9:
                begin
                    TempLine.LineNo := 1;
                    TempLine.Insert();
                end;
            10:
                begin
                    Line.SetRange(LineNo, 99);
                    Line.ModifyAll(Qty, 1);
                end;
            11:
                if not Codeunit.Run(Codeunit::"CEM Beside Writes") then
                    Error('CW not run');
            13:
                begin
                    AddRow();
                    Row.Get('R2');
                    Row.Delete();
                end;
            14:
                begin
                    Line.LockTable();
                    if Line.FindFirst() then;
                end;
            20, 41:
                if Confirm('CW confirm?') then;
            21, 42, 64:
                Message('CW message');
            22:
                if StrMenu('a,b') = 1 then;
            23, 43:
                Page.RunModal(Page::"CEM Caught Plain");
            24:
                Page.Run(Page::"CEM Caught Plain");
            25:
                Report.Run(Report::"CEM Beside Asks");
            26:
                Report.Run(Report::"CEM Beside Quiet");
            27:
                begin
                    Note.Message := 'CW note';
                    Note.Send();
                end;
            28:
                Hyperlink('https://example.com');
            29:
                begin
                    Filters.AddRecord('Line', Line);
                    Filters.RunModal();
                end;
            31:
                Settings.RequestSessionUpdate(false);
            30:
                begin
                    Note.Message := 'CW note';
                    Note.Send();
                    Note.Recall();
                end;
        end;
    end;

    local procedure AddLine()
    var
        Line: Record "CEM Line";
    begin
        Line.DocCode := 'R1';
        Line.LineNo := 9;
        Line.Qty := 9;
        Line.Insert();
    end;

    local procedure AddRow()
    var
        Row: Record "CEM Row";
    begin
        Row."Code" := 'R2';
        Row.Insert();
    end;
}

codeunit 88311 "CEM Beside Runs"
{
    procedure RunCard(var Row: Record "CEM Row")
    begin
        Page.Run(Page::"CEM Card", Row);
    end;

    procedure RunCardVar(var Row: Record "CEM Row")
    var
        PageVar: Page "CEM Card";
    begin
        PageVar.SetRecord(Row);
        PageVar.Run();
    end;

    procedure RunList(var Row: Record "CEM Row")
    begin
        Page.Run(Page::"CEM List", Row);
    end;

    procedure RunWizard(var Row: Record "CEM Row")
    var
        PageVar: Page "CEM Wizard";
    begin
        PageVar.SetRecord(Row);
        PageVar.Run();
    end;
}

codeunit 88310 "CEM Beside Writes"
{
    trigger OnRun()
    var
        Line: Record "CEM Line";
    begin
        Line.DocCode := 'R1';
        Line.LineNo := 9;
        Line.Qty := 9;
        Line.Insert();
    end;
}

report 88312 "CEM Beside Asks"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content)
            {
            }
        }
    }
}

report 88313 "CEM Beside Quiet"
{
    ProcessingOnly = true;
    UsageCategory = None;
}
