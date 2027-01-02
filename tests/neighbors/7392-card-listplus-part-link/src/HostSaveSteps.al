// The steps of the host that ask for a save which fails (GoToKey, GoToRecord, a filter, a key, an order, OK), and a typed row of
// another part whose save fails. Each test walks its steps and compares after each: the answer or the error code, the runs of
// OnModifyRecord, and the stored note, the row the save wrote and the stored row of the part.
page 78746 "NFL Steps Card"
{
    PageType = Card;
    SourceTable = "NFL Head";

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { }
            field(Note; Rec.Note) { }
            part(Lines; "NFL Part") { SubPageLink = "Head Code" = field("Code"); }
            part(Quiet; "NFL Save Part") { SubPageLink = "Head Code" = field("Code"); }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Raiser: Codeunit "NFL Steps Raiser";
    begin
        exit(Raiser.Raise('MOD', Rec.Note));
    end;
}

page 78747 "NFL Steps Document"
{
    PageType = Document;
    SourceTable = "NFL Head";

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { }
            field(Note; Rec.Note) { }
            part(Lines; "NFL Part") { SubPageLink = "Head Code" = field("Code"); }
            part(Quiet; "NFL Save Part") { SubPageLink = "Head Code" = field("Code"); }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Raiser: Codeunit "NFL Steps Raiser";
    begin
        exit(Raiser.Raise('MOD', Rec.Note));
    end;
}

page 78751 "NFL Steps Delayed"
{
    PageType = Document;
    SourceTable = "NFL Head";

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { }
            field(Note; Rec.Note) { }
            part(Lines; "NFL Part") { SubPageLink = "Head Code" = field("Code"); }
            part(Quiet; "NFL Delayed Part") { SubPageLink = "Head Code" = field("Code"); }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Raiser: Codeunit "NFL Steps Raiser";
    begin
        exit(Raiser.Raise('MOD', Rec.Note));
    end;
}

page 78753 "NFL Steps DelayedHost"
{
    PageType = Document;
    DelayedInsert = true;
    SourceTable = "NFL Head";

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { }
            field(Note; Rec.Note) { }
            part(Lines; "NFL Part") { SubPageLink = "Head Code" = field("Code"); }
            part(Quiet; "NFL Save Part") { SubPageLink = "Head Code" = field("Code"); }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Raiser: Codeunit "NFL Steps Raiser";
    begin
        exit(Raiser.Raise('MOD', Rec.Note));
    end;
}

page 78754 "NFL Steps Subscribed"
{
    PageType = Document;
    SourceTable = "NFL Head";

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { }
            field(Note; Rec.Note) { }
            part(Lines; "NFL Part") { SubPageLink = "Head Code" = field("Code"); }
            part(Quiet; "NFL Save Part") { SubPageLink = "Head Code" = field("Code"); }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Raiser: Codeunit "NFL Steps Raiser";
    begin
        exit(Raiser.Raise('MOD', Rec.Note));
    end;
}

page 78748 "NFL Save Part"
{
    PageType = ListPart;
    SourceTable = "NFL Quiet Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Descr; Rec.Descr) { }
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Raiser: Codeunit "NFL Steps Raiser";
    begin
        exit(Raiser.Raise('QMOD', Rec.Descr));
    end;
}

page 78752 "NFL Delayed Part"
{
    DelayedInsert = true;
    PageType = ListPart;
    SourceTable = "NFL Quiet Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Descr; Rec.Descr) { }
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Raiser: Codeunit "NFL Steps Raiser";
    begin
        exit(Raiser.Raise('QMOD', Rec.Descr));
    end;
}

codeunit 78749 "NFL Steps Raiser"
{
    procedure Raise(Kind: Text; Value: Text): Boolean
    var
        Head: Record "NFL Head";
        Log: Codeunit "NFL Log";
    begin
        Log.Add(Kind + '(' + Value + ')');
        Head.Note := CopyStr(Value, 1, MaxStrLen(Head.Note));
        case Value of
            'error':
                Error('The save is refused.');
            'testfield':
                Head.TestField(Note, '');
            'fielderror':
                Head.FieldError(Note);
            'get':
                Head.Get('NONE');
            'empty':
                Error('');
            'write':
                begin
                    Head."Code" := 'H9';
                    Head.Insert();
                    Error('The save is refused after a write.');
                end;
            'veto':
                exit(false);
        end;
        exit(true);
    end;
}

codeunit 78755 "NFL Steps Subscriber"
{
    [EventSubscriber(ObjectType::Page, Page::"NFL Steps Subscribed", OnClosePageEvent, '', false, false)]
    local procedure OnClose(var Rec: Record "NFL Head")
    begin
    end;
}

codeunit 78750 "NFL Host Save Steps"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "NFL Log";

    [Test]
    procedure Card_Error_HostKeyShown()
    begin
        CardWalks('n:error,HKey,close', 'n:error={}[n,-,q] HKey=Yes{MOD(error)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_Error_HostKeyOther()
    begin
        CardWalks('n:error,HKey2,close', 'n:error={}[n,-,q] HKey2=No{MOD(error)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_Error_HostKeyOther_Statement()
    begin
        CardWalks('n:error,HKey2S,close', 'n:error={}[n,-,q] HKey2S=TestRowNotFound{MOD(error)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_Error_HostRecordShown()
    begin
        CardWalks('n:error,HRec,close', 'n:error={}[n,-,q] HRec=Yes{MOD(error)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_Error_HostRecordOther()
    begin
        CardWalks('n:error,HRec2,close', 'n:error={}[n,-,q] HRec2=No{MOD(error)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_Error_HostFilter()
    begin
        CardWalks('n:error,HFilt,close', 'n:error={}[n,-,q] HFilt={MOD(error)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_Error_HostFilter_Read()
    begin
        CardWalks('n:error,HFilt,HRow,close', 'n:error={}[n,-,q] HFilt={MOD(error)}[n,-,q] HRow=H1/error{}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_Error_HostSortKey()
    begin
        CardWalks('n:error,HKeyO,close', 'n:error={}[n,-,q] HKeyO={MOD(error)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_Error_HostAscending()
    begin
        CardWalks('n:error,HAsc,close', 'n:error={}[n,-,q] HAsc={MOD(error)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_Error_Ok()
    begin
        CardWalks('n:error,HOK,close', 'n:error={}[n,-,q] HOK={MOD(error)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_Error_Ok_TypedAgain_LinesLast()
    begin
        CardWalks('n:error,HOK,n:fine,LLast,close', 'n:error={}[n,-,q] HOK={MOD(error)}[n,-,q] n:fine={}[n,-,q] LLast=No{}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_TestField_HostKeyShown()
    begin
        CardWalks('n:testfield,HKey,close', 'n:testfield={}[n,-,q] HKey=Yes{MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Card_TestField_HostKeyShown_Statement()
    begin
        CardWalks('n:testfield,HKeyS,close', 'n:testfield={}[n,-,q] HKeyS={MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Card_TestField_HostKeyOther()
    begin
        CardWalks('n:testfield,HKey2,close', 'n:testfield={}[n,-,q] HKey2=No{MOD(testfield) MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Card_TestField_HostKeyOther_Statement()
    begin
        CardWalks('n:testfield,HKey2S,close', 'n:testfield={}[n,-,q] HKey2S=TestRowNotFound{MOD(testfield) MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Card_TestField_HostRecordShown()
    begin
        CardWalks('n:testfield,HRec,close', 'n:testfield={}[n,-,q] HRec=Yes{MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Card_TestField_HostRecordOther()
    begin
        CardWalks('n:testfield,HRec2,close', 'n:testfield={}[n,-,q] HRec2=No{MOD(testfield) MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Card_TestField_HostRecordOther_Statement()
    begin
        CardWalks('n:testfield,HRec2S,close', 'n:testfield={}[n,-,q] HRec2S=TestRowNotFound{MOD(testfield) MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Card_TestField_HostFilter()
    begin
        CardWalks('n:testfield,HFilt,close', 'n:testfield={}[n,-,q] HFilt={MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Card_TestField_HostFilter_Read()
    begin
        CardWalks('n:testfield,HFilt,HRow,close', 'n:testfield={}[n,-,q] HFilt={MOD(testfield)}[n,-,q] HRow=H1/testfield{}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Card_TestField_HostSortKey()
    begin
        CardWalks('n:testfield,HKeyO,close', 'n:testfield={}[n,-,q] HKeyO={MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Card_TestField_HostAscending()
    begin
        CardWalks('n:testfield,HAsc,close', 'n:testfield={}[n,-,q] HAsc={MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Card_TestField_Ok()
    begin
        CardWalks('n:testfield,HOK,close', 'n:testfield={}[n,-,q] HOK={MOD(testfield) MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Card_TestField_Ok_TypedAgain_LinesLast()
    begin
        CardWalks('n:testfield,HOK,n:fine,LLast,close', 'n:testfield={}[n,-,q] HOK={MOD(testfield) MOD(testfield)}[n,-,q] n:fine={}[n,-,q] LLast=No{MOD(fine)}[fine,-,q] close={}[fine,-,q]');
    end;

    [Test]
    procedure Card_Empty_HostKeyOther()
    begin
        CardWalks('n:empty,HKey2,close', 'n:empty={}[n,-,q] HKey2=No{MOD(empty) MOD(empty)}[n,-,q] close={MOD(empty)}[n,-,q]');
    end;

    [Test]
    procedure Card_Empty_HostFilter()
    begin
        CardWalks('n:empty,HFilt,close', 'n:empty={}[n,-,q] HFilt={MOD(empty)}[n,-,q] close={MOD(empty)}[n,-,q]');
    end;

    [Test]
    procedure Card_Empty_Ok()
    begin
        CardWalks('n:empty,HOK,close', 'n:empty={}[n,-,q] HOK={MOD(empty) MOD(empty)}[n,-,q] close={MOD(empty)}[n,-,q]');
    end;

    [Test]
    procedure Card_Error_LinesLast_HostKeyShown()
    begin
        CardWalks('n:error,LLast,HKey,close', 'n:error={}[n,-,q] LLast=No{MOD(error)}[n,-,q] HKey=Yes{}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_Error_LinesLast_HostKeyOther()
    begin
        CardWalks('n:error,LLast,HKey2,close', 'n:error={}[n,-,q] LLast=No{MOD(error)}[n,-,q] HKey2=No{}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_Error_LinesLast_HostKeyOther_Statement()
    begin
        CardWalks('n:error,LLast,HKey2S,close', 'n:error={}[n,-,q] LLast=No{MOD(error)}[n,-,q] HKey2S=TestRowNotFound{}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_Error_LinesLast_HostFilter()
    begin
        CardWalks('n:error,LLast,HFilt,close', 'n:error={}[n,-,q] LLast=No{MOD(error)}[n,-,q] HFilt={}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_Error_LinesLast_HostAscending()
    begin
        CardWalks('n:error,LLast,HAsc,close', 'n:error={}[n,-,q] LLast=No{MOD(error)}[n,-,q] HAsc={}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_Error_LinesLast_Ok()
    begin
        CardWalks('n:error,LLast,HOK,close', 'n:error={}[n,-,q] LLast=No{MOD(error)}[n,-,q] HOK={}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_Error_LinesLast_HostFirst()
    begin
        CardWalks('n:error,LLast,HFirst,close', 'n:error={}[n,-,q] LLast=No{MOD(error)}[n,-,q] HFirst=Yes{}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_Error_LinesLast_HostNext()
    begin
        CardWalks('n:error,LLast,HNext,close', 'n:error={}[n,-,q] LLast=No{MOD(error)}[n,-,q] HNext=No{}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_Error_LinesLast_HostPrevious()
    begin
        CardWalks('n:error,LLast,HPrev,close', 'n:error={}[n,-,q] LLast=No{MOD(error)}[n,-,q] HPrev=No{}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_TestField_LinesLast_HostKeyShown()
    begin
        CardWalks('n:testfield,LLast,HKey,close', 'n:testfield={}[n,-,q] LLast=No{MOD(testfield)}[n,-,q] HKey=Yes{MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Card_TestField_LinesLast_HostKeyOther()
    begin
        CardWalks('n:testfield,LLast,HKey2,close', 'n:testfield={}[n,-,q] LLast=No{MOD(testfield)}[n,-,q] HKey2=No{MOD(testfield) MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Card_TestField_LinesLast_HostFilter()
    begin
        CardWalks('n:testfield,LLast,HFilt,close', 'n:testfield={}[n,-,q] LLast=No{MOD(testfield)}[n,-,q] HFilt={MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Card_TestField_LinesLast_Ok()
    begin
        CardWalks('n:testfield,LLast,HOK,close', 'n:testfield={}[n,-,q] LLast=No{MOD(testfield)}[n,-,q] HOK={MOD(testfield) MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Card_TestField_QuietTyped_Ok()
    begin
        CardWalks('n:testfield,q:ok,HOK,close', 'n:testfield={}[n,-,q] q:ok={MOD(testfield)}[n,-,q] HOK={QMOD(ok) MOD(testfield) MOD(testfield)}[n,-,ok] close={MOD(testfield)}[n,-,ok]');
    end;

    [Test]
    procedure Card_TestField_LinesLast_QuietTyped_Ok()
    begin
        CardWalks('n:testfield,LLast,q:ok,HOK,close', 'n:testfield={}[n,-,q] LLast=No{MOD(testfield)}[n,-,q] q:ok={}[n,-,q] HOK={QMOD(ok) MOD(testfield) MOD(testfield)}[n,-,ok] close={MOD(testfield)}[n,-,ok]');
    end;

    [Test]
    procedure Card_Error_LinesLast_Ok_Reopen()
    begin
        CardWalks('n:error,LLast,HOK,open,close', 'n:error={}[n,-,q] LLast=No{MOD(error)}[n,-,q] HOK={}[n,-,q] open=TestPageAlreadyOpen{}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_Error_LinesLast_Close_Reopen()
    begin
        CardWalks('n:error,LLast,close,open,close', 'n:error={}[n,-,q] LLast=No{MOD(error)}[n,-,q] close={}[n,-,q] open={}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_Veto_HostPrevious()
    begin
        CardWalks('n:veto,HPrev,close', 'n:veto={}[n,-,q] HPrev=No{MOD(veto)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_LineError_LinesLast()
    begin
        CardWalks('q:error,LLast,close', 'q:error={}[n,-,q] LLast=No{QMOD(error)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_LineError_Close()
    begin
        CardWalks('q:error,close', 'q:error={}[n,-,q] close={QMOD(error)}[n,-,q]');
    end;

    [Test]
    procedure Card_LineError_TypedAgain_LinesLast()
    begin
        CardWalks('q:error,LLast,q:fine,close', 'q:error={}[n,-,q] LLast=No{QMOD(error)}[n,-,q] q:fine={}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_LineTestField_LinesLast()
    begin
        CardWalks('q:testfield,LLast,close', 'q:testfield={}[n,-,q] LLast=No{QMOD(testfield)}[n,-,q] close={QMOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Card_LineTestField_Close()
    begin
        CardWalks('q:testfield,close', 'q:testfield={}[n,-,q] close={QMOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Card_LineEmpty_LinesLast()
    begin
        CardWalks('q:empty,LLast,close', 'q:empty={}[n,-,q] LLast=No{QMOD(empty)}[n,-,q] close={QMOD(empty)}[n,-,q]');
    end;

    [Test]
    procedure Card_LineWrite_LinesLast()
    begin
        CardWalks('q:write,LLast,close', 'q:write={}[n,-,q] LLast=No{QMOD(write)}[n,H9,q] close={}[n,H9,q]');
    end;

    [Test]
    procedure Card_LineVeto_LinesLast()
    begin
        CardWalks('q:veto,LLast,close', 'q:veto={}[n,-,q] LLast=No{QMOD(veto)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_Typed_LineError_LinesLast()
    begin
        CardWalks('n:ok,q:error,LLast,close', 'n:ok={}[n,-,q] q:error={MOD(ok)}[ok,-,q] LLast=No{QMOD(error)}[ok,-,q] close={}[ok,-,q]');
    end;

    [Test]
    procedure Card_Error_LineError_LinesLast()
    begin
        CardWalks('n:error,q:error,LLast,close', 'n:error={}[n,-,q] q:error={MOD(error)}[n,-,q] LLast=No{QMOD(error)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_LineError_Ok()
    begin
        CardWalks('q:error,HOK,close', 'q:error={}[n,-,q] HOK={QMOD(error)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_LineTestField_Ok()
    begin
        CardWalks('q:testfield,HOK,close', 'q:testfield={}[n,-,q] HOK={QMOD(testfield) QMOD(testfield)}[n,-,q] close={QMOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Card_LineError_LinesLast_Ok()
    begin
        CardWalks('q:error,LLast,HOK,close', 'q:error={}[n,-,q] LLast=No{QMOD(error)}[n,-,q] HOK={}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_LineTestField_LinesLast_Ok()
    begin
        CardWalks('q:testfield,LLast,HOK,close', 'q:testfield={}[n,-,q] LLast=No{QMOD(testfield)}[n,-,q] HOK={QMOD(testfield)}[n,-,q] close={QMOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Card_LineError_LinesLast_HostLast()
    begin
        CardWalks('q:error,LLast,HLast,close', 'q:error={}[n,-,q] LLast=No{QMOD(error)}[n,-,q] HLast=Yes{}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_FieldError_HostKeyOther()
    begin
        CardWalks('n:fielderror,HKey2,close', 'n:fielderror={}[n,-,q] HKey2=No{MOD(fielderror)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_MissingGet_HostFilter()
    begin
        CardWalks('n:get,HFilt,close', 'n:get={}[n,-,q] HFilt={MOD(get)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_AfterWrite_Ok()
    begin
        CardWalks('n:write,HOK,close', 'n:write={}[n,-,q] HOK={MOD(write)}[n,H9,q] close={}[n,H9,q]');
    end;

    [Test]
    procedure Card_Error_HostFilterExcludes()
    begin
        CardWalks('n:error,HFiltX,close', 'n:error={}[n,-,q] HFiltX={MOD(error)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Card_TestField_HostFilterExcludes()
    begin
        CardWalks('n:testfield,HFiltX,close', 'n:testfield={}[n,-,q] HFiltX={MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Card_Saved_HostKeyShown()
    begin
        CardWalks('n:ok,HKey,close', 'n:ok={}[n,-,q] HKey=Yes{MOD(ok)}[ok,-,q] close={}[ok,-,q]');
    end;

    [Test]
    procedure Card_Saved_Ok()
    begin
        CardWalks('n:ok,HOK,close', 'n:ok={}[n,-,q] HOK={MOD(ok)}[ok,-,q] close=TestPageNotOpened{}[ok,-,q]');
    end;

    [Test]
    procedure Card_LineTyped_HostFilter()
    begin
        CardWalks('q:ok,HFilt,close', 'q:ok={}[n,-,q] HFilt={}[n,-,q] close={QMOD(ok)}[n,-,ok]');
    end;

    [Test]
    procedure Card_LineEmpty_Ok()
    begin
        CardWalks('q:empty,HOK,close', 'q:empty={}[n,-,q] HOK={QMOD(empty) QMOD(empty)}[n,-,q] close={QMOD(empty)}[n,-,q]');
    end;

    [Test]
    procedure Card_LineWrite_Ok()
    begin
        CardWalks('q:write,HOK,close', 'q:write={}[n,-,q] HOK={QMOD(write)}[n,H9,q] close={}[n,H9,q]');
    end;

    [Test]
    procedure Document_Error_HostKeyShown()
    begin
        DocumentWalks('n:error,HKey,close', 'n:error={}[n,-,q] HKey=Yes{MOD(error)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_Error_HostKeyOther()
    begin
        DocumentWalks('n:error,HKey2,close', 'n:error={}[n,-,q] HKey2=No{MOD(error)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_Error_HostKeyOther_Statement()
    begin
        DocumentWalks('n:error,HKey2S,close', 'n:error={}[n,-,q] HKey2S=TestRowNotFound{MOD(error)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_Error_HostRecordShown()
    begin
        DocumentWalks('n:error,HRec,close', 'n:error={}[n,-,q] HRec=Yes{MOD(error)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_Error_HostRecordOther()
    begin
        DocumentWalks('n:error,HRec2,close', 'n:error={}[n,-,q] HRec2=No{MOD(error)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_Error_HostFilter()
    begin
        DocumentWalks('n:error,HFilt,close', 'n:error={}[n,-,q] HFilt={MOD(error)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_Error_HostFilter_Read()
    begin
        DocumentWalks('n:error,HFilt,HRow,close', 'n:error={}[n,-,q] HFilt={MOD(error)}[n,-,q] HRow=H1/error{}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_Error_HostSortKey()
    begin
        DocumentWalks('n:error,HKeyO,close', 'n:error={}[n,-,q] HKeyO={MOD(error)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_Error_HostAscending()
    begin
        DocumentWalks('n:error,HAsc,close', 'n:error={}[n,-,q] HAsc={MOD(error)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_Error_Ok()
    begin
        DocumentWalks('n:error,HOK,close', 'n:error={}[n,-,q] HOK={MOD(error)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_Error_Ok_TypedAgain_LinesLast()
    begin
        DocumentWalks('n:error,HOK,n:fine,LLast,close', 'n:error={}[n,-,q] HOK={MOD(error)}[n,-,q] n:fine={}[n,-,q] LLast=No{}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_TestField_HostKeyShown()
    begin
        DocumentWalks('n:testfield,HKey,close', 'n:testfield={}[n,-,q] HKey=Yes{MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Document_TestField_HostKeyShown_Statement()
    begin
        DocumentWalks('n:testfield,HKeyS,close', 'n:testfield={}[n,-,q] HKeyS={MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Document_TestField_HostKeyOther()
    begin
        DocumentWalks('n:testfield,HKey2,close', 'n:testfield={}[n,-,q] HKey2=No{MOD(testfield) MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Document_TestField_HostKeyOther_Statement()
    begin
        DocumentWalks('n:testfield,HKey2S,close', 'n:testfield={}[n,-,q] HKey2S=TestRowNotFound{MOD(testfield) MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Document_TestField_HostRecordShown()
    begin
        DocumentWalks('n:testfield,HRec,close', 'n:testfield={}[n,-,q] HRec=Yes{MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Document_TestField_HostRecordOther()
    begin
        DocumentWalks('n:testfield,HRec2,close', 'n:testfield={}[n,-,q] HRec2=No{MOD(testfield) MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Document_TestField_HostRecordOther_Statement()
    begin
        DocumentWalks('n:testfield,HRec2S,close', 'n:testfield={}[n,-,q] HRec2S=TestRowNotFound{MOD(testfield) MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Document_TestField_HostFilter()
    begin
        DocumentWalks('n:testfield,HFilt,close', 'n:testfield={}[n,-,q] HFilt={MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Document_TestField_HostFilter_Read()
    begin
        DocumentWalks('n:testfield,HFilt,HRow,close', 'n:testfield={}[n,-,q] HFilt={MOD(testfield)}[n,-,q] HRow=H1/testfield{}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Document_TestField_HostSortKey()
    begin
        DocumentWalks('n:testfield,HKeyO,close', 'n:testfield={}[n,-,q] HKeyO={MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Document_TestField_HostAscending()
    begin
        DocumentWalks('n:testfield,HAsc,close', 'n:testfield={}[n,-,q] HAsc={MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Document_TestField_Ok()
    begin
        DocumentWalks('n:testfield,HOK,close', 'n:testfield={}[n,-,q] HOK={MOD(testfield) MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Document_TestField_Ok_TypedAgain_LinesLast()
    begin
        DocumentWalks('n:testfield,HOK,n:fine,LLast,close', 'n:testfield={}[n,-,q] HOK={MOD(testfield) MOD(testfield)}[n,-,q] n:fine={}[n,-,q] LLast=No{MOD(fine)}[fine,-,q] close={}[fine,-,q]');
    end;

    [Test]
    procedure Document_Empty_HostKeyOther()
    begin
        DocumentWalks('n:empty,HKey2,close', 'n:empty={}[n,-,q] HKey2=No{MOD(empty) MOD(empty)}[n,-,q] close={MOD(empty)}[n,-,q]');
    end;

    [Test]
    procedure Document_Empty_HostFilter()
    begin
        DocumentWalks('n:empty,HFilt,close', 'n:empty={}[n,-,q] HFilt={MOD(empty)}[n,-,q] close={MOD(empty)}[n,-,q]');
    end;

    [Test]
    procedure Document_Empty_Ok()
    begin
        DocumentWalks('n:empty,HOK,close', 'n:empty={}[n,-,q] HOK={MOD(empty) MOD(empty)}[n,-,q] close={MOD(empty)}[n,-,q]');
    end;

    [Test]
    procedure Document_Error_LinesLast_HostKeyShown()
    begin
        DocumentWalks('n:error,LLast,HKey,close', 'n:error={}[n,-,q] LLast=No{MOD(error)}[n,-,q] HKey=Yes{}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_Error_LinesLast_HostKeyOther()
    begin
        DocumentWalks('n:error,LLast,HKey2,close', 'n:error={}[n,-,q] LLast=No{MOD(error)}[n,-,q] HKey2=No{}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_Error_LinesLast_HostKeyOther_Statement()
    begin
        DocumentWalks('n:error,LLast,HKey2S,close', 'n:error={}[n,-,q] LLast=No{MOD(error)}[n,-,q] HKey2S=TestRowNotFound{}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_Error_LinesLast_HostFilter()
    begin
        DocumentWalks('n:error,LLast,HFilt,close', 'n:error={}[n,-,q] LLast=No{MOD(error)}[n,-,q] HFilt={}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_Error_LinesLast_HostAscending()
    begin
        DocumentWalks('n:error,LLast,HAsc,close', 'n:error={}[n,-,q] LLast=No{MOD(error)}[n,-,q] HAsc={}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_Error_LinesLast_Ok()
    begin
        DocumentWalks('n:error,LLast,HOK,close', 'n:error={}[n,-,q] LLast=No{MOD(error)}[n,-,q] HOK={}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_Error_LinesLast_HostFirst()
    begin
        DocumentWalks('n:error,LLast,HFirst,close', 'n:error={}[n,-,q] LLast=No{MOD(error)}[n,-,q] HFirst=Yes{}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_Error_LinesLast_HostNext()
    begin
        DocumentWalks('n:error,LLast,HNext,close', 'n:error={}[n,-,q] LLast=No{MOD(error)}[n,-,q] HNext=No{}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_Error_LinesLast_HostPrevious()
    begin
        DocumentWalks('n:error,LLast,HPrev,close', 'n:error={}[n,-,q] LLast=No{MOD(error)}[n,-,q] HPrev=No{}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_TestField_LinesLast_HostKeyShown()
    begin
        DocumentWalks('n:testfield,LLast,HKey,close', 'n:testfield={}[n,-,q] LLast=No{MOD(testfield)}[n,-,q] HKey=Yes{MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Document_TestField_LinesLast_HostKeyOther()
    begin
        DocumentWalks('n:testfield,LLast,HKey2,close', 'n:testfield={}[n,-,q] LLast=No{MOD(testfield)}[n,-,q] HKey2=No{MOD(testfield) MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Document_TestField_LinesLast_HostFilter()
    begin
        DocumentWalks('n:testfield,LLast,HFilt,close', 'n:testfield={}[n,-,q] LLast=No{MOD(testfield)}[n,-,q] HFilt={MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Document_TestField_LinesLast_Ok()
    begin
        DocumentWalks('n:testfield,LLast,HOK,close', 'n:testfield={}[n,-,q] LLast=No{MOD(testfield)}[n,-,q] HOK={MOD(testfield) MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Document_TestField_QuietTyped_Ok()
    begin
        DocumentWalks('n:testfield,q:ok,HOK,close', 'n:testfield={}[n,-,q] q:ok={MOD(testfield)}[n,-,q] HOK={QMOD(ok) MOD(testfield) MOD(testfield)}[n,-,ok] close={MOD(testfield)}[n,-,ok]');
    end;

    [Test]
    procedure Document_TestField_LinesLast_QuietTyped_Ok()
    begin
        DocumentWalks('n:testfield,LLast,q:ok,HOK,close', 'n:testfield={}[n,-,q] LLast=No{MOD(testfield)}[n,-,q] q:ok={}[n,-,q] HOK={QMOD(ok) MOD(testfield) MOD(testfield)}[n,-,ok] close={MOD(testfield)}[n,-,ok]');
    end;

    [Test]
    procedure Document_Error_LinesLast_Ok_Reopen()
    begin
        DocumentWalks('n:error,LLast,HOK,open,close', 'n:error={}[n,-,q] LLast=No{MOD(error)}[n,-,q] HOK={}[n,-,q] open=TestPageAlreadyOpen{}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_Error_LinesLast_Close_Reopen()
    begin
        DocumentWalks('n:error,LLast,close,open,close', 'n:error={}[n,-,q] LLast=No{MOD(error)}[n,-,q] close={}[n,-,q] open={}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_Veto_HostPrevious()
    begin
        DocumentWalks('n:veto,HPrev,close', 'n:veto={}[n,-,q] HPrev=No{MOD(veto)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_LineError_LinesLast()
    begin
        DocumentWalks('q:error,LLast,close', 'q:error={}[n,-,q] LLast=No{QMOD(error)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_LineError_Close()
    begin
        DocumentWalks('q:error,close', 'q:error={}[n,-,q] close={QMOD(error)}[n,-,q]');
    end;

    [Test]
    procedure Document_LineError_TypedAgain_LinesLast()
    begin
        DocumentWalks('q:error,LLast,q:fine,close', 'q:error={}[n,-,q] LLast=No{QMOD(error)}[n,-,q] q:fine={}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_LineTestField_LinesLast()
    begin
        DocumentWalks('q:testfield,LLast,close', 'q:testfield={}[n,-,q] LLast=No{QMOD(testfield)}[n,-,q] close={QMOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Document_LineTestField_Close()
    begin
        DocumentWalks('q:testfield,close', 'q:testfield={}[n,-,q] close={QMOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Document_LineEmpty_LinesLast()
    begin
        DocumentWalks('q:empty,LLast,close', 'q:empty={}[n,-,q] LLast=No{QMOD(empty)}[n,-,q] close={QMOD(empty)}[n,-,q]');
    end;

    [Test]
    procedure Document_LineWrite_LinesLast()
    begin
        DocumentWalks('q:write,LLast,close', 'q:write={}[n,-,q] LLast=No{QMOD(write)}[n,H9,q] close={}[n,H9,q]');
    end;

    [Test]
    procedure Document_LineVeto_LinesLast()
    begin
        DocumentWalks('q:veto,LLast,close', 'q:veto={}[n,-,q] LLast=No{QMOD(veto)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_Typed_LineError_LinesLast()
    begin
        DocumentWalks('n:ok,q:error,LLast,close', 'n:ok={}[n,-,q] q:error={MOD(ok)}[ok,-,q] LLast=No{QMOD(error)}[ok,-,q] close={}[ok,-,q]');
    end;

    [Test]
    procedure Document_Error_LineError_LinesLast()
    begin
        DocumentWalks('n:error,q:error,LLast,close', 'n:error={}[n,-,q] q:error={MOD(error)}[n,-,q] LLast=No{QMOD(error)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_LineError_Ok()
    begin
        DocumentWalks('q:error,HOK,close', 'q:error={}[n,-,q] HOK={QMOD(error)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_LineTestField_Ok()
    begin
        DocumentWalks('q:testfield,HOK,close', 'q:testfield={}[n,-,q] HOK={QMOD(testfield) QMOD(testfield)}[n,-,q] close={QMOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Document_LineError_LinesLast_Ok()
    begin
        DocumentWalks('q:error,LLast,HOK,close', 'q:error={}[n,-,q] LLast=No{QMOD(error)}[n,-,q] HOK={}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_LineTestField_LinesLast_Ok()
    begin
        DocumentWalks('q:testfield,LLast,HOK,close', 'q:testfield={}[n,-,q] LLast=No{QMOD(testfield)}[n,-,q] HOK={QMOD(testfield)}[n,-,q] close={QMOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Document_LineError_LinesLast_HostLast()
    begin
        DocumentWalks('q:error,LLast,HLast,close', 'q:error={}[n,-,q] LLast=No{QMOD(error)}[n,-,q] HLast=Yes{}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_FieldError_HostKeyOther()
    begin
        DocumentWalks('n:fielderror,HKey2,close', 'n:fielderror={}[n,-,q] HKey2=No{MOD(fielderror)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_MissingGet_HostFilter()
    begin
        DocumentWalks('n:get,HFilt,close', 'n:get={}[n,-,q] HFilt={MOD(get)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_AfterWrite_Ok()
    begin
        DocumentWalks('n:write,HOK,close', 'n:write={}[n,-,q] HOK={MOD(write)}[n,H9,q] close={}[n,H9,q]');
    end;

    [Test]
    procedure Document_Error_HostFilterExcludes()
    begin
        DocumentWalks('n:error,HFiltX,close', 'n:error={}[n,-,q] HFiltX={MOD(error)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Document_TestField_HostFilterExcludes()
    begin
        DocumentWalks('n:testfield,HFiltX,close', 'n:testfield={}[n,-,q] HFiltX={MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Document_Saved_HostKeyShown()
    begin
        DocumentWalks('n:ok,HKey,close', 'n:ok={}[n,-,q] HKey=Yes{MOD(ok)}[ok,-,q] close={}[ok,-,q]');
    end;

    [Test]
    procedure Document_Saved_Ok()
    begin
        DocumentWalks('n:ok,HOK,close', 'n:ok={}[n,-,q] HOK={MOD(ok)}[ok,-,q] close=TestPageNotOpened{}[ok,-,q]');
    end;

    [Test]
    procedure Document_LineTyped_HostFilter()
    begin
        DocumentWalks('q:ok,HFilt,close', 'q:ok={}[n,-,q] HFilt={}[n,-,q] close={QMOD(ok)}[n,-,ok]');
    end;

    [Test]
    procedure Document_LineEmpty_Ok()
    begin
        DocumentWalks('q:empty,HOK,close', 'q:empty={}[n,-,q] HOK={QMOD(empty) QMOD(empty)}[n,-,q] close={QMOD(empty)}[n,-,q]');
    end;

    [Test]
    procedure Document_LineWrite_Ok()
    begin
        DocumentWalks('q:write,HOK,close', 'q:write={}[n,-,q] HOK={QMOD(write)}[n,H9,q] close={}[n,H9,q]');
    end;

    [Test]
    procedure Delayed_LineError_LinesLast()
    begin
        DelayedWalks('q:error,LLast,close', 'q:error={}[n,-,q] LLast=No{QMOD(error)}[n,-,q] close={QMOD(error)}[n,-,q]');
    end;

    [Test]
    procedure Delayed_LineError_TypedAgain_LinesLast()
    begin
        DelayedWalks('q:error,LLast,q:fine,close', 'q:error={}[n,-,q] LLast=No{QMOD(error)}[n,-,q] q:fine={}[n,-,q] close={QMOD(fine)}[n,-,fine]');
    end;

    [Test]
    procedure Delayed_LineTestField_LinesLast()
    begin
        DelayedWalks('q:testfield,LLast,close', 'q:testfield={}[n,-,q] LLast=No{QMOD(testfield)}[n,-,q] close={QMOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Delayed_LineEmpty_LinesLast()
    begin
        DelayedWalks('q:empty,LLast,close', 'q:empty={}[n,-,q] LLast=No{QMOD(empty)}[n,-,q] close={QMOD(empty)}[n,-,q]');
    end;

    [Test]
    procedure Delayed_LineVeto_LinesLast()
    begin
        DelayedWalks('q:veto,LLast,close', 'q:veto={}[n,-,q] LLast=No{QMOD(veto)}[n,-,q] close={}[n,-,q]');
    end;

    [Test]
    procedure Delayed_LineError_Ok()
    begin
        DelayedWalks('q:error,HOK,close', 'q:error={}[n,-,q] HOK={QMOD(error) QMOD(error)}[n,-,q] close={QMOD(error)}[n,-,q]');
    end;

    [Test]
    procedure Delayed_LineTestField_Ok()
    begin
        DelayedWalks('q:testfield,HOK,close', 'q:testfield={}[n,-,q] HOK={QMOD(testfield) QMOD(testfield)}[n,-,q] close={QMOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Delayed_LineError_LinesLast_Ok()
    begin
        DelayedWalks('q:error,LLast,HOK,close', 'q:error={}[n,-,q] LLast=No{QMOD(error)}[n,-,q] HOK={QMOD(error)}[n,-,q] close={QMOD(error)}[n,-,q]');
    end;

    [Test]
    procedure Delayed_LineTestField_LinesLast_Ok()
    begin
        DelayedWalks('q:testfield,LLast,HOK,close', 'q:testfield={}[n,-,q] LLast=No{QMOD(testfield)}[n,-,q] HOK={QMOD(testfield)}[n,-,q] close={QMOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure Delayed_LineError_LinesLast_HostLast()
    begin
        DelayedWalks('q:error,LLast,HLast,close', 'q:error={}[n,-,q] LLast=No{QMOD(error)}[n,-,q] HLast=Yes{}[n,-,q] close={QMOD(error)}[n,-,q]');
    end;

    [Test]
    procedure Delayed_LineEmpty_Ok()
    begin
        DelayedWalks('q:empty,HOK,close', 'q:empty={}[n,-,q] HOK={QMOD(empty) QMOD(empty)}[n,-,q] close={QMOD(empty)}[n,-,q]');
    end;

    [Test]
    procedure DelayedHost_Error_HostKeyShown()
    begin
        DelayedHostWalks('n:error,HKey,close', 'n:error={}[n,-,q] HKey=Yes{MOD(error)}[n,-,q] close={MOD(error)}[n,-,q]');
    end;

    [Test]
    procedure DelayedHost_Error_HostKeyOther()
    begin
        DelayedHostWalks('n:error,HKey2,close', 'n:error={}[n,-,q] HKey2=No{MOD(error) MOD(error)}[n,-,q] close={MOD(error)}[n,-,q]');
    end;

    [Test]
    procedure DelayedHost_Error_HostFilter()
    begin
        DelayedHostWalks('n:error,HFilt,close', 'n:error={}[n,-,q] HFilt={MOD(error)}[n,-,q] close={MOD(error)}[n,-,q]');
    end;

    [Test]
    procedure DelayedHost_Error_Ok()
    begin
        DelayedHostWalks('n:error,HOK,close', 'n:error={}[n,-,q] HOK={MOD(error) MOD(error)}[n,-,q] close={MOD(error)}[n,-,q]');
    end;

    [Test]
    procedure DelayedHost_TestField_HostKeyShown()
    begin
        DelayedHostWalks('n:testfield,HKey,close', 'n:testfield={}[n,-,q] HKey=Yes{MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure DelayedHost_TestField_HostKeyOther()
    begin
        DelayedHostWalks('n:testfield,HKey2,close', 'n:testfield={}[n,-,q] HKey2=No{MOD(testfield) MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure DelayedHost_TestField_HostFilter()
    begin
        DelayedHostWalks('n:testfield,HFilt,close', 'n:testfield={}[n,-,q] HFilt={MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure DelayedHost_TestField_Ok()
    begin
        DelayedHostWalks('n:testfield,HOK,close', 'n:testfield={}[n,-,q] HOK={MOD(testfield) MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure DelayedHost_Empty_HostKeyOther()
    begin
        DelayedHostWalks('n:empty,HKey2,close', 'n:empty={}[n,-,q] HKey2=No{MOD(empty) MOD(empty)}[n,-,q] close={MOD(empty)}[n,-,q]');
    end;

    [Test]
    procedure DelayedHost_Empty_HostFilter()
    begin
        DelayedHostWalks('n:empty,HFilt,close', 'n:empty={}[n,-,q] HFilt={MOD(empty)}[n,-,q] close={MOD(empty)}[n,-,q]');
    end;

    [Test]
    procedure DelayedHost_Empty_Ok()
    begin
        DelayedHostWalks('n:empty,HOK,close', 'n:empty={}[n,-,q] HOK={MOD(empty) MOD(empty)}[n,-,q] close={MOD(empty)}[n,-,q]');
    end;

    [Test]
    procedure DelayedHost_Error_LinesLast_HostKeyOther()
    begin
        DelayedHostWalks('n:error,LLast,HKey2,close', 'n:error={}[n,-,q] LLast=No{MOD(error)}[n,-,q] HKey2=No{MOD(error) MOD(error)}[n,-,q] close={MOD(error)}[n,-,q]');
    end;

    [Test]
    procedure DelayedHost_Error_LinesLast_Ok()
    begin
        DelayedHostWalks('n:error,LLast,HOK,close', 'n:error={}[n,-,q] LLast=No{MOD(error)}[n,-,q] HOK={MOD(error) MOD(error)}[n,-,q] close={MOD(error)}[n,-,q]');
    end;

    [Test]
    procedure DelayedHost_TestField_LinesLast_HostKeyOther()
    begin
        DelayedHostWalks('n:testfield,LLast,HKey2,close', 'n:testfield={}[n,-,q] LLast=No{MOD(testfield)}[n,-,q] HKey2=No{MOD(testfield) MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure DelayedHost_TestField_LinesLast_Ok()
    begin
        DelayedHostWalks('n:testfield,LLast,HOK,close', 'n:testfield={}[n,-,q] LLast=No{MOD(testfield)}[n,-,q] HOK={MOD(testfield) MOD(testfield)}[n,-,q] close={MOD(testfield)}[n,-,q]');
    end;

    [Test]
    procedure DelayedHost_TestField_QuietTyped_Ok()
    begin
        DelayedHostWalks('n:testfield,q:ok,HOK,close', 'n:testfield={}[n,-,q] q:ok={MOD(testfield)}[n,-,q] HOK={QMOD(ok) MOD(testfield) MOD(testfield)}[n,-,ok] close={MOD(testfield)}[n,-,ok]');
    end;

    [Test]
    procedure Card_TwoLines_LineError_QuietNext()
    begin
        CardWalks('QTwo,q:error,QNext,close', 'q:error={}[n,-,q+q] QNext=No{QMOD(error)}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietNext()
    begin
        CardWalks('QTwo,q:error,LLast,QNext,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QNext=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietNext_TypedAgain()
    begin
        CardWalks('QTwo,q:error,LLast,QNext,q:fine,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QNext=No{}[n,-,q+q] q:fine={}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietLast_TypedAgain()
    begin
        CardWalks('QTwo,q:error,LLast,QLast,q:fine,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QLast=Yes{}[n,-,q+q] q:fine={}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_SecondLineError_LinesLast_QuietFirst_TypedAgain()
    begin
        CardWalks('QTwo,QNext,q:error,LLast,QFirst,q:fine,close', 'QNext=Yes{}[n,-,q+q] q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QFirst=No{}[n,-,q+q] q:fine={}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineTestField_LinesLast_QuietNext()
    begin
        CardWalks('QTwo,q:testfield,LLast,QNext,close', 'q:testfield={}[n,-,q+q] LLast=No{QMOD(testfield)}[n,-,q+q] QNext=No{QMOD(testfield)}[n,-,q+q] close={QMOD(testfield)}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineVeto_LinesLast_QuietNext_Typed()
    begin
        CardWalks('QTwo,q:veto,LLast,QNext,q:fine,close', 'q:veto={}[n,-,q+q] LLast=No{QMOD(veto)}[n,-,q+q] QNext=Yes{}[n,-,q+q] q:fine={}[n,-,q+q] close={QMOD(fine)}[n,-,q+fine]');
    end;

    [Test]
    procedure Document_TwoLines_LineError_QuietNext()
    begin
        DocumentWalks('QTwo,q:error,QNext,close', 'q:error={}[n,-,q+q] QNext=No{QMOD(error)}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietNext()
    begin
        DocumentWalks('QTwo,q:error,LLast,QNext,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QNext=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietNext_TypedAgain()
    begin
        DocumentWalks('QTwo,q:error,LLast,QNext,q:fine,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QNext=No{}[n,-,q+q] q:fine={}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietLast_TypedAgain()
    begin
        DocumentWalks('QTwo,q:error,LLast,QLast,q:fine,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QLast=Yes{}[n,-,q+q] q:fine={}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_SecondLineError_LinesLast_QuietFirst_TypedAgain()
    begin
        DocumentWalks('QTwo,QNext,q:error,LLast,QFirst,q:fine,close', 'QNext=Yes{}[n,-,q+q] q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QFirst=No{}[n,-,q+q] q:fine={}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineTestField_LinesLast_QuietNext()
    begin
        DocumentWalks('QTwo,q:testfield,LLast,QNext,close', 'q:testfield={}[n,-,q+q] LLast=No{QMOD(testfield)}[n,-,q+q] QNext=No{QMOD(testfield)}[n,-,q+q] close={QMOD(testfield)}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineVeto_LinesLast_QuietNext_Typed()
    begin
        DocumentWalks('QTwo,q:veto,LLast,QNext,q:fine,close', 'q:veto={}[n,-,q+q] LLast=No{QMOD(veto)}[n,-,q+q] QNext=Yes{}[n,-,q+q] q:fine={}[n,-,q+q] close={QMOD(fine)}[n,-,q+fine]');
    end;

    [Test]
    procedure Card_TwoLines_LineError_QuietKeyOther()
    begin
        CardWalks('QTwo,q:error,QKey2,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] QKey2=No{QMOD(error)}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineError_QuietFindNext()
    begin
        CardWalks('QTwo,q:error,QFindN,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] QFindN=No{QMOD(error)}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietKeyOwn()
    begin
        CardWalks('QTwo,q:error,LLast,QKey1,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QKey1=Yes{}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietKeyOther()
    begin
        CardWalks('QTwo,q:error,LLast,QKey2,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QKey2=No{}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietKeyMissing_Statement()
    begin
        CardWalks('QTwo,q:error,LLast,QKeyS9,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QKeyS9=TestRowNotFound{}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietRecordOther()
    begin
        CardWalks('QTwo,q:error,LLast,QRec2,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QRec2=No{}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietFindPrevious()
    begin
        CardWalks('QTwo,q:error,LLast,QFindP,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QFindP=No{}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineTestField_LinesLast_QuietKeyOther()
    begin
        CardWalks('QTwo,q:testfield,LLast,QKey2,QRow,q:fine,LLast,close', 'q:testfield={}[n,-,q+q] LLast=No{QMOD(testfield)}[n,-,q+q] QKey2=No{QMOD(testfield)}[n,-,q+q] QRow=testfield{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={QMOD(fine)}[n,-,fine+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineNoError_QuietPrevious()
    begin
        CardWalks('QTwo,q:ok,QPrev,QRow,q:fine,LLast,close', 'q:ok={}[n,-,q+q] QPrev=No{}[n,-,q+q] QRow=ok{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{QMOD(fine)}[n,-,fine+q] close={}[n,-,fine+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineNoError_QuietKeyOwn()
    begin
        CardWalks('QTwo,q:ok,QKey1,QRow,q:fine,LLast,close', 'q:ok={}[n,-,q+q] QKey1=Yes{}[n,-,q+q] QRow=ok{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{QMOD(fine)}[n,-,fine+q] close={}[n,-,fine+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineVeto_QuietPrevious()
    begin
        CardWalks('QTwo,q:veto,QPrev,QRow,q:fine,LLast,close', 'q:veto={}[n,-,q+q] QPrev=No{}[n,-,q+q] QRow=veto{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{QMOD(fine)}[n,-,fine+q] close={}[n,-,fine+q]');
    end;

    [Test]
    procedure Card_TwoLines_SecondLineError_QuietKeyOwn()
    begin
        CardWalks('QTwo,QNext,q:error,QKey2,QRow,q:fine,LLast,close', 'QNext=Yes{}[n,-,q+q] q:error={}[n,-,q+q] QKey2=Yes{QMOD(error)}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_SecondLineError_QuietPrevious()
    begin
        CardWalks('QTwo,QNext,q:error,QPrev,QRow,q:fine,LLast,close', 'QNext=Yes{}[n,-,q+q] q:error={}[n,-,q+q] QPrev=No{QMOD(error)}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_SecondLineError_LinesLast_QuietKeyOther()
    begin
        CardWalks('QTwo,QNext,q:error,LLast,QKey1,QRow,q:fine,LLast,close', 'QNext=Yes{}[n,-,q+q] q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QKey1=No{}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_OneLine_LineError_QuietLast_QuietKeyMissing()
    begin
        CardWalks('q:error,QLast,QKey9,QRow,close', 'q:error={}[n,-,q] QLast=Yes{}[n,-,q] QKey9=No{}[n,-,q] QRow=error{}[n,-,q] close={QMOD(error)}[n,-,q]');
    end;

    [Test]
    procedure Card_OneLine_LineNoError_QuietLast_QuietPrevious()
    begin
        CardWalks('q:ok,QLast,QPrev,QRow,close', 'q:ok={}[n,-,q] QLast=Yes{}[n,-,q] QPrev=No{}[n,-,q] QRow=ok{}[n,-,q] close={QMOD(ok)}[n,-,ok]');
    end;

    [Test]
    procedure Card_TwoLines_LineError_QuietFindFirst()
    begin
        CardWalks('QTwo,q:error,QFind,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] QFind=No{QMOD(error)}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietFindNext()
    begin
        CardWalks('QTwo,q:error,LLast,QFindN,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QFindN=No{}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineTestField_QuietRecordOther()
    begin
        CardWalks('QTwo,q:testfield,QRec2,QRow,q:fine,LLast,close', 'q:testfield={}[n,-,q+q] QRec2=No{QMOD(testfield)}[n,-,q+q] QRow=testfield{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{QMOD(fine)}[n,-,fine+q] close={}[n,-,fine+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineEmpty_QuietKeyMissing_Statement()
    begin
        CardWalks('QTwo,q:empty,QKeyS9,QRow,q:fine,LLast,close', 'q:empty={}[n,-,q+q] QKeyS9=TestRowNotFound{QMOD(empty)}[n,-,q+q] QRow=empty{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{QMOD(fine)}[n,-,fine+q] close={}[n,-,fine+q]');
    end;

    [Test]
    procedure Card_TwoLines_HostError_LinesLast_QuietFindPrevious()
    begin
        CardWalks('QTwo,n:error,LLast,QFindP,QRow,q:fine,LLast,close', 'n:error={}[n,-,q+q] LLast=No{MOD(error)}[n,-,q+q] QFindP=No{}[n,-,q+q] QRow=q{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_HostError_LinesLast_QuietKeyOther()
    begin
        CardWalks('QTwo,n:error,LLast,QKey2,QRow,q:fine,LLast,close', 'n:error={}[n,-,q+q] LLast=No{MOD(error)}[n,-,q+q] QKey2=Yes{}[n,-,q+q] QRow=q{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietFindNext_Statement()
    begin
        CardWalks('QTwo,q:error,LLast,QFindNZS,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QFindNZS={}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineError_QuietFindNext_Statement()
    begin
        CardWalks('QTwo,q:error,QFindNZS,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] QFindNZS={QMOD(error)}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_SecondLineError_QuietFindPrevious_Statement()
    begin
        CardWalks('QTwo,QNext,q:error,QFindPZS,QRow,q:fine,LLast,close', 'QNext=Yes{}[n,-,q+q] q:error={}[n,-,q+q] QFindPZS={QMOD(error)}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineError_QuietLast()
    begin
        CardWalks('QTwo,q:error,QLast,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] QLast=Yes{QMOD(error)}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineNoError_QuietFirst()
    begin
        CardWalks('QTwo,q:ok,QFirst,QRow,q:fine,LLast,close', 'q:ok={}[n,-,q+q] QFirst=Yes{}[n,-,q+q] QRow=ok{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{QMOD(fine)}[n,-,fine+q] close={}[n,-,fine+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietFilterOther()
    begin
        CardWalks('QTwo,q:error,LLast,QF2,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QF2={}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineError_QuietFilterOther()
    begin
        CardWalks('QTwo,q:error,QF2,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] QF2={QMOD(error)}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineTestField_QuietFilterOther()
    begin
        CardWalks('QTwo,q:testfield,QF2,QRow,q:fine,LLast,close', 'q:testfield={}[n,-,q+q] QF2={QMOD(testfield)}[n,-,q+q] QRow=testfield{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{QMOD(fine)}[n,-,fine+q] close={}[n,-,fine+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietAscending()
    begin
        CardWalks('QTwo,q:error,LLast,QFA,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QFA={}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietSortKey()
    begin
        CardWalks('QTwo,q:error,LLast,QFK,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QFK={}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_ThreeLines_SecondLineError_LinesLast_QuietNext()
    begin
        CardWalks('QThree,QNext,q:error,LLast,QNext,QRow,q:fine,LLast,close', 'QNext=Yes{}[n,-,q+q+q] q:error={}[n,-,q+q+q] LLast=No{QMOD(error)}[n,-,q+q+q] QNext=No{}[n,-,q+q+q] QRow=error{}[n,-,q+q+q] q:fine={}[n,-,q+q+q] LLast=No{}[n,-,q+q+q] close={}[n,-,q+q+q]');
    end;

    [Test]
    procedure Card_ThreeLines_SecondLineError_LinesLast_QuietLast()
    begin
        CardWalks('QThree,QNext,q:error,LLast,QLast,QRow,q:fine,LLast,close', 'QNext=Yes{}[n,-,q+q+q] q:error={}[n,-,q+q+q] LLast=No{QMOD(error)}[n,-,q+q+q] QLast=Yes{}[n,-,q+q+q] QRow=error{}[n,-,q+q+q] q:fine={}[n,-,q+q+q] LLast=No{}[n,-,q+q+q] close={}[n,-,q+q+q]');
    end;

    [Test]
    procedure Card_ThreeLines_SecondLineError_LinesLast_QuietFirst()
    begin
        CardWalks('QThree,QNext,q:error,LLast,QFirst,QRow,q:fine,LLast,close', 'QNext=Yes{}[n,-,q+q+q] q:error={}[n,-,q+q+q] LLast=No{QMOD(error)}[n,-,q+q+q] QFirst=No{}[n,-,q+q+q] QRow=error{}[n,-,q+q+q] q:fine={}[n,-,q+q+q] LLast=No{}[n,-,q+q+q] close={}[n,-,q+q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineTestField_QuietNext_TypeNote_LinesLast()
    begin
        CardWalks('QTwo,q:testfield,QNext,n:ok,LLast,close', 'q:testfield={}[n,-,q+q] QNext=No{QMOD(testfield)}[n,-,q+q] n:ok={QMOD(testfield)}[n,-,q+q] LLast=No{MOD(ok)}[ok,-,q+q] close={QMOD(testfield)}[ok,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineTestField_QuietNext_TypeNote_TypedAgain_LinesLast()
    begin
        CardWalks('QTwo,q:testfield,QNext,n:ok,q:fine,LLast,close', 'q:testfield={}[n,-,q+q] QNext=No{QMOD(testfield)}[n,-,q+q] n:ok={QMOD(testfield)}[n,-,q+q] q:fine={MOD(ok)}[ok,-,q+q] LLast=No{QMOD(fine)}[ok,-,fine+q] close={}[ok,-,fine+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineTestField_QuietNext_Ok()
    begin
        CardWalks('QTwo,q:testfield,QNext,HOK,close', 'q:testfield={}[n,-,q+q] QNext=No{QMOD(testfield)}[n,-,q+q] HOK={QMOD(testfield) QMOD(testfield)}[n,-,q+q] close={QMOD(testfield)}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineTestField_QuietKeyOther_TypeNote_LinesLast()
    begin
        CardWalks('QTwo,q:testfield,QKey2,n:ok,LLast,close', 'q:testfield={}[n,-,q+q] QKey2=No{QMOD(testfield)}[n,-,q+q] n:ok={QMOD(testfield)}[n,-,q+q] LLast=No{MOD(ok)}[ok,-,q+q] close={QMOD(testfield)}[ok,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietFilterOther_QuietNext()
    begin
        CardWalks('QTwo,q:error,LLast,QF2,QNext,QRow,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QF2={}[n,-,q+q] QNext=No{}[n,-,q+q] QRow=error{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietFilterOwn_QuietLast()
    begin
        CardWalks('QTwo,q:error,LLast,QF1,QLast,QRow,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QF1={}[n,-,q+q] QLast=Yes{}[n,-,q+q] QRow=error{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineTestField_QuietNext_TypeNote_HostLast()
    begin
        CardWalks('QTwo,q:testfield,QNext,n:fine,HLast,close', 'q:testfield={}[n,-,q+q] QNext=No{QMOD(testfield)}[n,-,q+q] n:fine={QMOD(testfield)}[n,-,q+q] HLast=Yes{MOD(fine)}[fine,-,q+q] close={QMOD(testfield)}[fine,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineTestField_LinesLast_QuietNext_Ok()
    begin
        CardWalks('QTwo,q:testfield,LLast,QNext,HOK,close', 'q:testfield={}[n,-,q+q] LLast=No{QMOD(testfield)}[n,-,q+q] QNext=No{QMOD(testfield)}[n,-,q+q] HOK={QMOD(testfield)}[n,-,q+q] close={QMOD(testfield)}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineError_LinesLast_QuietFilterAll_QuietFirst()
    begin
        CardWalks('QTwo,q:error,LLast,QF0,QFirst,QRow,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QF0={}[n,-,q+q] QFirst=Yes{}[n,-,q+q] QRow=error{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_SecondLineError_LinesLast_QuietFilterOther_QuietLast()
    begin
        CardWalks('QTwo,QNext,q:error,LLast,QF1,QLast,QRow,close', 'QNext=Yes{}[n,-,q+q] q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QF1={}[n,-,q+q] QLast=Yes{}[n,-,q+q] QRow=error{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineTestField_LinesLast_QuietAscending_QuietNext()
    begin
        CardWalks('QTwo,q:testfield,LLast,QFA,QNext,QRow,close', 'q:testfield={}[n,-,q+q] LLast=No{QMOD(testfield)}[n,-,q+q] QFA={QMOD(testfield)}[n,-,q+q] QNext=No{QMOD(testfield)}[n,-,q+q] QRow=testfield{}[n,-,q+q] close={QMOD(testfield)}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineTestField_LinesLast_QuietFilterOther()
    begin
        CardWalks('QTwo,q:testfield,LLast,QF2,QRow,q:fine,LLast,close', 'q:testfield={}[n,-,q+q] LLast=No{QMOD(testfield)}[n,-,q+q] QF2={QMOD(testfield)}[n,-,q+q] QRow=testfield{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={QMOD(fine)}[n,-,fine+q]');
    end;

    [Test]
    procedure Card_TwoLines_HostError_LinesLast_Typed_QuietFindPrevious()
    begin
        CardWalks('QTwo,n:error,LLast,n:fine,QFindP,QRow,q:fine,LLast,close', 'n:error={}[n,-,q+q] LLast=No{MOD(error)}[n,-,q+q] n:fine={}[n,-,q+q] QFindP=No{}[n,-,q+q] QRow=q{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Card_TwoLines_HostTestField_LinesLast_Typed_QuietFindPrevious()
    begin
        CardWalks('QTwo,n:testfield,LLast,n:fine,QFindP,QRow,q:fine,LLast,close', 'n:testfield={}[n,-,q+q] LLast=No{MOD(testfield)}[n,-,q+q] n:fine={}[n,-,q+q] QFindP=No{}[n,-,q+q] QRow=q{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={MOD(fine) QMOD(fine)}[fine,-,fine+q]');
    end;

    [Test]
    procedure Card_TwoLines_LineVeto_QuietFirst()
    begin
        CardWalks('QTwo,q:veto,QFirst,QRow,q:fine,LLast,close', 'q:veto={}[n,-,q+q] QFirst=Yes{}[n,-,q+q] QRow=veto{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{QMOD(fine)}[n,-,fine+q] close={}[n,-,fine+q]');
    end;

    [Test]
    procedure Card_ThreeLines_SecondLineTestField_QuietNext()
    begin
        CardWalks('QThree,QNext,q:testfield,QNext,QRow,q:fine,LLast,close', 'QNext=Yes{}[n,-,q+q+q] q:testfield={}[n,-,q+q+q] QNext=No{QMOD(testfield)}[n,-,q+q+q] QRow=testfield{}[n,-,q+q+q] q:fine={}[n,-,q+q+q] LLast=No{QMOD(fine)}[n,-,q+fine+q] close={}[n,-,q+fine+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineError_QuietKeyOther()
    begin
        DocumentWalks('QTwo,q:error,QKey2,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] QKey2=No{QMOD(error)}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineError_QuietFindNext()
    begin
        DocumentWalks('QTwo,q:error,QFindN,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] QFindN=No{QMOD(error)}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietKeyOwn()
    begin
        DocumentWalks('QTwo,q:error,LLast,QKey1,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QKey1=Yes{}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietKeyOther()
    begin
        DocumentWalks('QTwo,q:error,LLast,QKey2,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QKey2=No{}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietKeyMissing_Statement()
    begin
        DocumentWalks('QTwo,q:error,LLast,QKeyS9,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QKeyS9=TestRowNotFound{}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietRecordOther()
    begin
        DocumentWalks('QTwo,q:error,LLast,QRec2,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QRec2=No{}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietFindPrevious()
    begin
        DocumentWalks('QTwo,q:error,LLast,QFindP,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QFindP=No{}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineTestField_LinesLast_QuietKeyOther()
    begin
        DocumentWalks('QTwo,q:testfield,LLast,QKey2,QRow,q:fine,LLast,close', 'q:testfield={}[n,-,q+q] LLast=No{QMOD(testfield)}[n,-,q+q] QKey2=No{QMOD(testfield)}[n,-,q+q] QRow=testfield{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={QMOD(fine)}[n,-,fine+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineNoError_QuietPrevious()
    begin
        DocumentWalks('QTwo,q:ok,QPrev,QRow,q:fine,LLast,close', 'q:ok={}[n,-,q+q] QPrev=No{}[n,-,q+q] QRow=ok{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{QMOD(fine)}[n,-,fine+q] close={}[n,-,fine+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineNoError_QuietKeyOwn()
    begin
        DocumentWalks('QTwo,q:ok,QKey1,QRow,q:fine,LLast,close', 'q:ok={}[n,-,q+q] QKey1=Yes{}[n,-,q+q] QRow=ok{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{QMOD(fine)}[n,-,fine+q] close={}[n,-,fine+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineVeto_QuietPrevious()
    begin
        DocumentWalks('QTwo,q:veto,QPrev,QRow,q:fine,LLast,close', 'q:veto={}[n,-,q+q] QPrev=No{}[n,-,q+q] QRow=veto{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{QMOD(fine)}[n,-,fine+q] close={}[n,-,fine+q]');
    end;

    [Test]
    procedure Document_TwoLines_SecondLineError_QuietKeyOwn()
    begin
        DocumentWalks('QTwo,QNext,q:error,QKey2,QRow,q:fine,LLast,close', 'QNext=Yes{}[n,-,q+q] q:error={}[n,-,q+q] QKey2=Yes{QMOD(error)}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_SecondLineError_QuietPrevious()
    begin
        DocumentWalks('QTwo,QNext,q:error,QPrev,QRow,q:fine,LLast,close', 'QNext=Yes{}[n,-,q+q] q:error={}[n,-,q+q] QPrev=No{QMOD(error)}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_SecondLineError_LinesLast_QuietKeyOther()
    begin
        DocumentWalks('QTwo,QNext,q:error,LLast,QKey1,QRow,q:fine,LLast,close', 'QNext=Yes{}[n,-,q+q] q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QKey1=No{}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_OneLine_LineError_QuietLast_QuietKeyMissing()
    begin
        DocumentWalks('q:error,QLast,QKey9,QRow,close', 'q:error={}[n,-,q] QLast=Yes{}[n,-,q] QKey9=No{}[n,-,q] QRow=error{}[n,-,q] close={QMOD(error)}[n,-,q]');
    end;

    [Test]
    procedure Document_OneLine_LineNoError_QuietLast_QuietPrevious()
    begin
        DocumentWalks('q:ok,QLast,QPrev,QRow,close', 'q:ok={}[n,-,q] QLast=Yes{}[n,-,q] QPrev=No{}[n,-,q] QRow=ok{}[n,-,q] close={QMOD(ok)}[n,-,ok]');
    end;

    [Test]
    procedure Document_TwoLines_LineError_QuietFindFirst()
    begin
        DocumentWalks('QTwo,q:error,QFind,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] QFind=No{QMOD(error)}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietFindNext()
    begin
        DocumentWalks('QTwo,q:error,LLast,QFindN,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QFindN=No{}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineTestField_QuietRecordOther()
    begin
        DocumentWalks('QTwo,q:testfield,QRec2,QRow,q:fine,LLast,close', 'q:testfield={}[n,-,q+q] QRec2=No{QMOD(testfield)}[n,-,q+q] QRow=testfield{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{QMOD(fine)}[n,-,fine+q] close={}[n,-,fine+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineEmpty_QuietKeyMissing_Statement()
    begin
        DocumentWalks('QTwo,q:empty,QKeyS9,QRow,q:fine,LLast,close', 'q:empty={}[n,-,q+q] QKeyS9=TestRowNotFound{QMOD(empty)}[n,-,q+q] QRow=empty{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{QMOD(fine)}[n,-,fine+q] close={}[n,-,fine+q]');
    end;

    [Test]
    procedure Document_TwoLines_HostError_LinesLast_QuietFindPrevious()
    begin
        DocumentWalks('QTwo,n:error,LLast,QFindP,QRow,q:fine,LLast,close', 'n:error={}[n,-,q+q] LLast=No{MOD(error)}[n,-,q+q] QFindP=No{}[n,-,q+q] QRow=q{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_HostError_LinesLast_QuietKeyOther()
    begin
        DocumentWalks('QTwo,n:error,LLast,QKey2,QRow,q:fine,LLast,close', 'n:error={}[n,-,q+q] LLast=No{MOD(error)}[n,-,q+q] QKey2=Yes{}[n,-,q+q] QRow=q{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietFindNext_Statement()
    begin
        DocumentWalks('QTwo,q:error,LLast,QFindNZS,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QFindNZS={}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineError_QuietFindNext_Statement()
    begin
        DocumentWalks('QTwo,q:error,QFindNZS,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] QFindNZS={QMOD(error)}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_SecondLineError_QuietFindPrevious_Statement()
    begin
        DocumentWalks('QTwo,QNext,q:error,QFindPZS,QRow,q:fine,LLast,close', 'QNext=Yes{}[n,-,q+q] q:error={}[n,-,q+q] QFindPZS={QMOD(error)}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineError_QuietLast()
    begin
        DocumentWalks('QTwo,q:error,QLast,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] QLast=Yes{QMOD(error)}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineNoError_QuietFirst()
    begin
        DocumentWalks('QTwo,q:ok,QFirst,QRow,q:fine,LLast,close', 'q:ok={}[n,-,q+q] QFirst=Yes{}[n,-,q+q] QRow=ok{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{QMOD(fine)}[n,-,fine+q] close={}[n,-,fine+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietFilterOther()
    begin
        DocumentWalks('QTwo,q:error,LLast,QF2,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QF2={}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineError_QuietFilterOther()
    begin
        DocumentWalks('QTwo,q:error,QF2,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] QF2={QMOD(error)}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineTestField_QuietFilterOther()
    begin
        DocumentWalks('QTwo,q:testfield,QF2,QRow,q:fine,LLast,close', 'q:testfield={}[n,-,q+q] QF2={QMOD(testfield)}[n,-,q+q] QRow=testfield{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{QMOD(fine)}[n,-,fine+q] close={}[n,-,fine+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietAscending()
    begin
        DocumentWalks('QTwo,q:error,LLast,QFA,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QFA={}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietSortKey()
    begin
        DocumentWalks('QTwo,q:error,LLast,QFK,QRow,q:fine,LLast,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QFK={}[n,-,q+q] QRow=error{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_ThreeLines_SecondLineError_LinesLast_QuietNext()
    begin
        DocumentWalks('QThree,QNext,q:error,LLast,QNext,QRow,q:fine,LLast,close', 'QNext=Yes{}[n,-,q+q+q] q:error={}[n,-,q+q+q] LLast=No{QMOD(error)}[n,-,q+q+q] QNext=No{}[n,-,q+q+q] QRow=error{}[n,-,q+q+q] q:fine={}[n,-,q+q+q] LLast=No{}[n,-,q+q+q] close={}[n,-,q+q+q]');
    end;

    [Test]
    procedure Document_ThreeLines_SecondLineError_LinesLast_QuietLast()
    begin
        DocumentWalks('QThree,QNext,q:error,LLast,QLast,QRow,q:fine,LLast,close', 'QNext=Yes{}[n,-,q+q+q] q:error={}[n,-,q+q+q] LLast=No{QMOD(error)}[n,-,q+q+q] QLast=Yes{}[n,-,q+q+q] QRow=error{}[n,-,q+q+q] q:fine={}[n,-,q+q+q] LLast=No{}[n,-,q+q+q] close={}[n,-,q+q+q]');
    end;

    [Test]
    procedure Document_ThreeLines_SecondLineError_LinesLast_QuietFirst()
    begin
        DocumentWalks('QThree,QNext,q:error,LLast,QFirst,QRow,q:fine,LLast,close', 'QNext=Yes{}[n,-,q+q+q] q:error={}[n,-,q+q+q] LLast=No{QMOD(error)}[n,-,q+q+q] QFirst=No{}[n,-,q+q+q] QRow=error{}[n,-,q+q+q] q:fine={}[n,-,q+q+q] LLast=No{}[n,-,q+q+q] close={}[n,-,q+q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineTestField_QuietNext_TypeNote_LinesLast()
    begin
        DocumentWalks('QTwo,q:testfield,QNext,n:ok,LLast,close', 'q:testfield={}[n,-,q+q] QNext=No{QMOD(testfield)}[n,-,q+q] n:ok={QMOD(testfield)}[n,-,q+q] LLast=No{MOD(ok)}[ok,-,q+q] close={QMOD(testfield)}[ok,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineTestField_QuietNext_TypeNote_TypedAgain_LinesLast()
    begin
        DocumentWalks('QTwo,q:testfield,QNext,n:ok,q:fine,LLast,close', 'q:testfield={}[n,-,q+q] QNext=No{QMOD(testfield)}[n,-,q+q] n:ok={QMOD(testfield)}[n,-,q+q] q:fine={MOD(ok)}[ok,-,q+q] LLast=No{QMOD(fine)}[ok,-,fine+q] close={}[ok,-,fine+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineTestField_QuietNext_Ok()
    begin
        DocumentWalks('QTwo,q:testfield,QNext,HOK,close', 'q:testfield={}[n,-,q+q] QNext=No{QMOD(testfield)}[n,-,q+q] HOK={QMOD(testfield) QMOD(testfield)}[n,-,q+q] close={QMOD(testfield)}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineTestField_QuietKeyOther_TypeNote_LinesLast()
    begin
        DocumentWalks('QTwo,q:testfield,QKey2,n:ok,LLast,close', 'q:testfield={}[n,-,q+q] QKey2=No{QMOD(testfield)}[n,-,q+q] n:ok={QMOD(testfield)}[n,-,q+q] LLast=No{MOD(ok)}[ok,-,q+q] close={QMOD(testfield)}[ok,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietFilterOther_QuietNext()
    begin
        DocumentWalks('QTwo,q:error,LLast,QF2,QNext,QRow,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QF2={}[n,-,q+q] QNext=No{}[n,-,q+q] QRow=error{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietFilterOwn_QuietLast()
    begin
        DocumentWalks('QTwo,q:error,LLast,QF1,QLast,QRow,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QF1={}[n,-,q+q] QLast=Yes{}[n,-,q+q] QRow=error{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineTestField_QuietNext_TypeNote_HostLast()
    begin
        DocumentWalks('QTwo,q:testfield,QNext,n:fine,HLast,close', 'q:testfield={}[n,-,q+q] QNext=No{QMOD(testfield)}[n,-,q+q] n:fine={QMOD(testfield)}[n,-,q+q] HLast=Yes{MOD(fine)}[fine,-,q+q] close={QMOD(testfield)}[fine,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineTestField_LinesLast_QuietNext_Ok()
    begin
        DocumentWalks('QTwo,q:testfield,LLast,QNext,HOK,close', 'q:testfield={}[n,-,q+q] LLast=No{QMOD(testfield)}[n,-,q+q] QNext=No{QMOD(testfield)}[n,-,q+q] HOK={QMOD(testfield)}[n,-,q+q] close={QMOD(testfield)}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineError_LinesLast_QuietFilterAll_QuietFirst()
    begin
        DocumentWalks('QTwo,q:error,LLast,QF0,QFirst,QRow,close', 'q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QF0={}[n,-,q+q] QFirst=Yes{}[n,-,q+q] QRow=error{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_SecondLineError_LinesLast_QuietFilterOther_QuietLast()
    begin
        DocumentWalks('QTwo,QNext,q:error,LLast,QF1,QLast,QRow,close', 'QNext=Yes{}[n,-,q+q] q:error={}[n,-,q+q] LLast=No{QMOD(error)}[n,-,q+q] QF1={}[n,-,q+q] QLast=Yes{}[n,-,q+q] QRow=error{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineTestField_LinesLast_QuietAscending_QuietNext()
    begin
        DocumentWalks('QTwo,q:testfield,LLast,QFA,QNext,QRow,close', 'q:testfield={}[n,-,q+q] LLast=No{QMOD(testfield)}[n,-,q+q] QFA={QMOD(testfield)}[n,-,q+q] QNext=No{QMOD(testfield)}[n,-,q+q] QRow=testfield{}[n,-,q+q] close={QMOD(testfield)}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineTestField_LinesLast_QuietFilterOther()
    begin
        DocumentWalks('QTwo,q:testfield,LLast,QF2,QRow,q:fine,LLast,close', 'q:testfield={}[n,-,q+q] LLast=No{QMOD(testfield)}[n,-,q+q] QF2={QMOD(testfield)}[n,-,q+q] QRow=testfield{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={QMOD(fine)}[n,-,fine+q]');
    end;

    [Test]
    procedure Document_TwoLines_HostError_LinesLast_Typed_QuietFindPrevious()
    begin
        DocumentWalks('QTwo,n:error,LLast,n:fine,QFindP,QRow,q:fine,LLast,close', 'n:error={}[n,-,q+q] LLast=No{MOD(error)}[n,-,q+q] n:fine={}[n,-,q+q] QFindP=No{}[n,-,q+q] QRow=q{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={}[n,-,q+q]');
    end;

    [Test]
    procedure Document_TwoLines_HostTestField_LinesLast_Typed_QuietFindPrevious()
    begin
        DocumentWalks('QTwo,n:testfield,LLast,n:fine,QFindP,QRow,q:fine,LLast,close', 'n:testfield={}[n,-,q+q] LLast=No{MOD(testfield)}[n,-,q+q] n:fine={}[n,-,q+q] QFindP=No{}[n,-,q+q] QRow=q{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{}[n,-,q+q] close={MOD(fine) QMOD(fine)}[fine,-,fine+q]');
    end;

    [Test]
    procedure Document_TwoLines_LineVeto_QuietFirst()
    begin
        DocumentWalks('QTwo,q:veto,QFirst,QRow,q:fine,LLast,close', 'q:veto={}[n,-,q+q] QFirst=Yes{}[n,-,q+q] QRow=veto{}[n,-,q+q] q:fine={}[n,-,q+q] LLast=No{QMOD(fine)}[n,-,fine+q] close={}[n,-,fine+q]');
    end;

    [Test]
    procedure Document_ThreeLines_SecondLineTestField_QuietNext()
    begin
        DocumentWalks('QThree,QNext,q:testfield,QNext,QRow,q:fine,LLast,close', 'QNext=Yes{}[n,-,q+q+q] q:testfield={}[n,-,q+q+q] QNext=No{QMOD(testfield)}[n,-,q+q+q] QRow=testfield{}[n,-,q+q+q] q:fine={}[n,-,q+q+q] LLast=No{QMOD(fine)}[n,-,q+fine+q] close={}[n,-,q+fine+q]');
    end;

    // Main's answers: a page with a subscriber is a form no cell has, so the rules beside a failed link value do not reach it.
    [Test]
    procedure Subscribed_Error_QuietFirst_HostLast_Ok()
    begin
        SubscribedWalks('n:error,QFirst,HLast,HOK', 'n:error={}[n,-,q] QFirst=Yes{MOD(error)}[n,-,q] HLast=No{}[n,-,q] HOK={}[n,-,q]');
    end;

    [Test]
    procedure Subscribed_Error_QuietFirst_HostLast()
    begin
        SubscribedWalks('n:error,QFirst,HLast,close', 'n:error={}[n,-,q] QFirst=Yes{MOD(error)}[n,-,q] HLast=No{}[n,-,q] close={}[n,-,q]');
    end;

    local procedure CardWalks(Steps: Text; Expected: Text)
    var
        P: TestPage "NFL Steps Card";
        StepName: Text;
        Answer: Text;
        Result: Text;
    begin
        Seed();
        if Steps.StartsWith('QTwo,') then begin
            AddLine(20000);
            Steps := Steps.Substring(6);
        end;
        if Steps.StartsWith('QThree,') then begin
            AddLine(20000);
            AddLine(30000);
            Steps := Steps.Substring(8);
        end;
        P.OpenEdit();
        Log.Take();
        foreach StepName in Steps.Split(',') do begin
            Answer := '';
            if not TryCard(P, StepName, Answer) then
                Answer := GetLastErrorCode();
            Result += StepName + '=' + Answer + '{' + Saves() + '}' + Stored() + ' ';
        end;
        if Result.Trim() <> Expected then
            Error('Expected <%1>, got <%2>', Expected, Result.Trim());
    end;

    [TryFunction]
    local procedure TryCard(var P: TestPage "NFL Steps Card"; StepName: Text; var Answer: Text)
    var
        Head: Record "NFL Head";
        Line: Record "NFL Quiet Line";
    begin
        case true of
            StepName.StartsWith('n:'):
                P.Note.SetValue(StepName.Substring(3));
            StepName.StartsWith('q:'):
                P.Quiet.Descr.SetValue(StepName.Substring(3));
            StepName = 'LLast':
                Answer := Format(P.Lines.Last());
            StepName = 'HKey':
                Answer := Format(P.GoToKey('H1'));
            StepName = 'HKeyS':
                P.GoToKey('H1');
            StepName = 'HKey2':
                Answer := Format(P.GoToKey('H2'));
            StepName = 'HKey2S':
                P.GoToKey('H2');
            StepName = 'HRec':
                begin
                    Head.Get('H1');
                    Answer := Format(P.GoToRecord(Head));
                end;
            StepName = 'HRec2':
                begin
                    Head.Get('H2');
                    Answer := Format(P.GoToRecord(Head));
                end;
            StepName = 'HRec2S':
                begin
                    Head.Get('H2');
                    P.GoToRecord(Head);
                end;
            StepName = 'HFilt':
                P.Filter.SetFilter("Code", 'H1');
            StepName = 'HFiltX':
                P.Filter.SetFilter("Code", 'H2');
            StepName = 'HKeyO':
                P.Filter.SetCurrentKey("Code");
            StepName = 'HAsc':
                P.Filter.Ascending(false);
            StepName = 'HRow':
                Answer := P."Code".Value() + '/' + P.Note.Value();
            StepName = 'HOK':
                P.OK().Invoke();
            StepName = 'HFirst':
                Answer := Format(P.First());
            StepName = 'QLast':
                Answer := Format(P.Quiet.Last());
            StepName = 'QNext':
                Answer := Format(P.Quiet.Next());
            StepName = 'QPrev':
                Answer := Format(P.Quiet.Previous());
            StepName = 'QKey1':
                Answer := Format(P.Quiet.GoToKey('H1', 10000));
            StepName = 'QKey2':
                Answer := Format(P.Quiet.GoToKey('H1', 20000));
            StepName = 'QKey9':
                Answer := Format(P.Quiet.GoToKey('H1', 99));
            StepName = 'QFind':
                Answer := Format(P.Quiet.FindFirstField(P.Quiet.Descr, 'q'));
            StepName = 'QFindN':
                Answer := Format(P.Quiet.FindNextField(P.Quiet.Descr, 'q'));
            StepName = 'QFindP':
                Answer := Format(P.Quiet.FindPreviousField(P.Quiet.Descr, 'q'));
            StepName = 'QKeyS9':
                P.Quiet.GoToKey('H1', 99);
            StepName = 'QRec2':
                begin
                    Line.Get('H1', 20000);
                    Answer := Format(P.Quiet.GoToRecord(Line));
                end;
            StepName = 'QRow':
                Answer := P.Quiet.Descr.Value();
            StepName = 'QFindNZS':
                P.Quiet.FindNextField(P.Quiet.Descr, 'none');
            StepName = 'QFindPZS':
                P.Quiet.FindPreviousField(P.Quiet.Descr, 'none');
            StepName = 'QF0':
                P.Quiet.Filter.SetFilter("Line No.", '');
            StepName = 'QF1':
                P.Quiet.Filter.SetFilter("Line No.", '10000');
            StepName = 'QF2':
                P.Quiet.Filter.SetFilter("Line No.", '20000');
            StepName = 'QFA':
                P.Quiet.Filter.Ascending(false);
            StepName = 'QFK':
                P.Quiet.Filter.SetCurrentKey("Line No.");
            StepName = 'QFirst':
                Answer := Format(P.Quiet.First());
            StepName = 'HNext':
                Answer := Format(P.Next());
            StepName = 'HPrev':
                Answer := Format(P.Previous());
            StepName = 'HLast':
                Answer := Format(P.Last());
            StepName = 'open':
                P.OpenEdit();
            StepName = 'close':
                P.Close();
            else
                Error('no step %1', StepName);
        end;
    end;

    local procedure DocumentWalks(Steps: Text; Expected: Text)
    var
        P: TestPage "NFL Steps Document";
        StepName: Text;
        Answer: Text;
        Result: Text;
    begin
        Seed();
        if Steps.StartsWith('QTwo,') then begin
            AddLine(20000);
            Steps := Steps.Substring(6);
        end;
        if Steps.StartsWith('QThree,') then begin
            AddLine(20000);
            AddLine(30000);
            Steps := Steps.Substring(8);
        end;
        P.OpenEdit();
        Log.Take();
        foreach StepName in Steps.Split(',') do begin
            Answer := '';
            if not TryDocument(P, StepName, Answer) then
                Answer := GetLastErrorCode();
            Result += StepName + '=' + Answer + '{' + Saves() + '}' + Stored() + ' ';
        end;
        if Result.Trim() <> Expected then
            Error('Expected <%1>, got <%2>', Expected, Result.Trim());
    end;

    [TryFunction]
    local procedure TryDocument(var P: TestPage "NFL Steps Document"; StepName: Text; var Answer: Text)
    var
        Head: Record "NFL Head";
        Line: Record "NFL Quiet Line";
    begin
        case true of
            StepName.StartsWith('n:'):
                P.Note.SetValue(StepName.Substring(3));
            StepName.StartsWith('q:'):
                P.Quiet.Descr.SetValue(StepName.Substring(3));
            StepName = 'LLast':
                Answer := Format(P.Lines.Last());
            StepName = 'HKey':
                Answer := Format(P.GoToKey('H1'));
            StepName = 'HKeyS':
                P.GoToKey('H1');
            StepName = 'HKey2':
                Answer := Format(P.GoToKey('H2'));
            StepName = 'HKey2S':
                P.GoToKey('H2');
            StepName = 'HRec':
                begin
                    Head.Get('H1');
                    Answer := Format(P.GoToRecord(Head));
                end;
            StepName = 'HRec2':
                begin
                    Head.Get('H2');
                    Answer := Format(P.GoToRecord(Head));
                end;
            StepName = 'HRec2S':
                begin
                    Head.Get('H2');
                    P.GoToRecord(Head);
                end;
            StepName = 'HFilt':
                P.Filter.SetFilter("Code", 'H1');
            StepName = 'HFiltX':
                P.Filter.SetFilter("Code", 'H2');
            StepName = 'HKeyO':
                P.Filter.SetCurrentKey("Code");
            StepName = 'HAsc':
                P.Filter.Ascending(false);
            StepName = 'HRow':
                Answer := P."Code".Value() + '/' + P.Note.Value();
            StepName = 'HOK':
                P.OK().Invoke();
            StepName = 'HFirst':
                Answer := Format(P.First());
            StepName = 'QLast':
                Answer := Format(P.Quiet.Last());
            StepName = 'QNext':
                Answer := Format(P.Quiet.Next());
            StepName = 'QPrev':
                Answer := Format(P.Quiet.Previous());
            StepName = 'QKey1':
                Answer := Format(P.Quiet.GoToKey('H1', 10000));
            StepName = 'QKey2':
                Answer := Format(P.Quiet.GoToKey('H1', 20000));
            StepName = 'QKey9':
                Answer := Format(P.Quiet.GoToKey('H1', 99));
            StepName = 'QFind':
                Answer := Format(P.Quiet.FindFirstField(P.Quiet.Descr, 'q'));
            StepName = 'QFindN':
                Answer := Format(P.Quiet.FindNextField(P.Quiet.Descr, 'q'));
            StepName = 'QFindP':
                Answer := Format(P.Quiet.FindPreviousField(P.Quiet.Descr, 'q'));
            StepName = 'QKeyS9':
                P.Quiet.GoToKey('H1', 99);
            StepName = 'QRec2':
                begin
                    Line.Get('H1', 20000);
                    Answer := Format(P.Quiet.GoToRecord(Line));
                end;
            StepName = 'QRow':
                Answer := P.Quiet.Descr.Value();
            StepName = 'QFindNZS':
                P.Quiet.FindNextField(P.Quiet.Descr, 'none');
            StepName = 'QFindPZS':
                P.Quiet.FindPreviousField(P.Quiet.Descr, 'none');
            StepName = 'QF0':
                P.Quiet.Filter.SetFilter("Line No.", '');
            StepName = 'QF1':
                P.Quiet.Filter.SetFilter("Line No.", '10000');
            StepName = 'QF2':
                P.Quiet.Filter.SetFilter("Line No.", '20000');
            StepName = 'QFA':
                P.Quiet.Filter.Ascending(false);
            StepName = 'QFK':
                P.Quiet.Filter.SetCurrentKey("Line No.");
            StepName = 'QFirst':
                Answer := Format(P.Quiet.First());
            StepName = 'HNext':
                Answer := Format(P.Next());
            StepName = 'HPrev':
                Answer := Format(P.Previous());
            StepName = 'HLast':
                Answer := Format(P.Last());
            StepName = 'open':
                P.OpenEdit();
            StepName = 'close':
                P.Close();
            else
                Error('no step %1', StepName);
        end;
    end;

    local procedure DelayedWalks(Steps: Text; Expected: Text)
    var
        P: TestPage "NFL Steps Delayed";
        StepName: Text;
        Answer: Text;
        Result: Text;
    begin
        Seed();
        if Steps.StartsWith('QTwo,') then begin
            AddLine(20000);
            Steps := Steps.Substring(6);
        end;
        if Steps.StartsWith('QThree,') then begin
            AddLine(20000);
            AddLine(30000);
            Steps := Steps.Substring(8);
        end;
        P.OpenEdit();
        Log.Take();
        foreach StepName in Steps.Split(',') do begin
            Answer := '';
            if not TryDelayed(P, StepName, Answer) then
                Answer := GetLastErrorCode();
            Result += StepName + '=' + Answer + '{' + Saves() + '}' + Stored() + ' ';
        end;
        if Result.Trim() <> Expected then
            Error('Expected <%1>, got <%2>', Expected, Result.Trim());
    end;

    [TryFunction]
    local procedure TryDelayed(var P: TestPage "NFL Steps Delayed"; StepName: Text; var Answer: Text)
    var
        Head: Record "NFL Head";
        Line: Record "NFL Quiet Line";
    begin
        case true of
            StepName.StartsWith('n:'):
                P.Note.SetValue(StepName.Substring(3));
            StepName.StartsWith('q:'):
                P.Quiet.Descr.SetValue(StepName.Substring(3));
            StepName = 'LLast':
                Answer := Format(P.Lines.Last());
            StepName = 'HKey':
                Answer := Format(P.GoToKey('H1'));
            StepName = 'HKeyS':
                P.GoToKey('H1');
            StepName = 'HKey2':
                Answer := Format(P.GoToKey('H2'));
            StepName = 'HKey2S':
                P.GoToKey('H2');
            StepName = 'HRec':
                begin
                    Head.Get('H1');
                    Answer := Format(P.GoToRecord(Head));
                end;
            StepName = 'HRec2':
                begin
                    Head.Get('H2');
                    Answer := Format(P.GoToRecord(Head));
                end;
            StepName = 'HRec2S':
                begin
                    Head.Get('H2');
                    P.GoToRecord(Head);
                end;
            StepName = 'HFilt':
                P.Filter.SetFilter("Code", 'H1');
            StepName = 'HFiltX':
                P.Filter.SetFilter("Code", 'H2');
            StepName = 'HKeyO':
                P.Filter.SetCurrentKey("Code");
            StepName = 'HAsc':
                P.Filter.Ascending(false);
            StepName = 'HRow':
                Answer := P."Code".Value() + '/' + P.Note.Value();
            StepName = 'HOK':
                P.OK().Invoke();
            StepName = 'HFirst':
                Answer := Format(P.First());
            StepName = 'QLast':
                Answer := Format(P.Quiet.Last());
            StepName = 'QNext':
                Answer := Format(P.Quiet.Next());
            StepName = 'QPrev':
                Answer := Format(P.Quiet.Previous());
            StepName = 'QKey1':
                Answer := Format(P.Quiet.GoToKey('H1', 10000));
            StepName = 'QKey2':
                Answer := Format(P.Quiet.GoToKey('H1', 20000));
            StepName = 'QKey9':
                Answer := Format(P.Quiet.GoToKey('H1', 99));
            StepName = 'QFind':
                Answer := Format(P.Quiet.FindFirstField(P.Quiet.Descr, 'q'));
            StepName = 'QFindN':
                Answer := Format(P.Quiet.FindNextField(P.Quiet.Descr, 'q'));
            StepName = 'QFindP':
                Answer := Format(P.Quiet.FindPreviousField(P.Quiet.Descr, 'q'));
            StepName = 'QKeyS9':
                P.Quiet.GoToKey('H1', 99);
            StepName = 'QRec2':
                begin
                    Line.Get('H1', 20000);
                    Answer := Format(P.Quiet.GoToRecord(Line));
                end;
            StepName = 'QRow':
                Answer := P.Quiet.Descr.Value();
            StepName = 'QFindNZS':
                P.Quiet.FindNextField(P.Quiet.Descr, 'none');
            StepName = 'QFindPZS':
                P.Quiet.FindPreviousField(P.Quiet.Descr, 'none');
            StepName = 'QF0':
                P.Quiet.Filter.SetFilter("Line No.", '');
            StepName = 'QF1':
                P.Quiet.Filter.SetFilter("Line No.", '10000');
            StepName = 'QF2':
                P.Quiet.Filter.SetFilter("Line No.", '20000');
            StepName = 'QFA':
                P.Quiet.Filter.Ascending(false);
            StepName = 'QFK':
                P.Quiet.Filter.SetCurrentKey("Line No.");
            StepName = 'QFirst':
                Answer := Format(P.Quiet.First());
            StepName = 'HNext':
                Answer := Format(P.Next());
            StepName = 'HPrev':
                Answer := Format(P.Previous());
            StepName = 'HLast':
                Answer := Format(P.Last());
            StepName = 'open':
                P.OpenEdit();
            StepName = 'close':
                P.Close();
            else
                Error('no step %1', StepName);
        end;
    end;

    local procedure DelayedHostWalks(Steps: Text; Expected: Text)
    var
        P: TestPage "NFL Steps DelayedHost";
        StepName: Text;
        Answer: Text;
        Result: Text;
    begin
        Seed();
        if Steps.StartsWith('QTwo,') then begin
            AddLine(20000);
            Steps := Steps.Substring(6);
        end;
        if Steps.StartsWith('QThree,') then begin
            AddLine(20000);
            AddLine(30000);
            Steps := Steps.Substring(8);
        end;
        P.OpenEdit();
        Log.Take();
        foreach StepName in Steps.Split(',') do begin
            Answer := '';
            if not TryDelayedHost(P, StepName, Answer) then
                Answer := GetLastErrorCode();
            Result += StepName + '=' + Answer + '{' + Saves() + '}' + Stored() + ' ';
        end;
        if Result.Trim() <> Expected then
            Error('Expected <%1>, got <%2>', Expected, Result.Trim());
    end;

    [TryFunction]
    local procedure TryDelayedHost(var P: TestPage "NFL Steps DelayedHost"; StepName: Text; var Answer: Text)
    var
        Head: Record "NFL Head";
        Line: Record "NFL Quiet Line";
    begin
        case true of
            StepName.StartsWith('n:'):
                P.Note.SetValue(StepName.Substring(3));
            StepName.StartsWith('q:'):
                P.Quiet.Descr.SetValue(StepName.Substring(3));
            StepName = 'LLast':
                Answer := Format(P.Lines.Last());
            StepName = 'HKey':
                Answer := Format(P.GoToKey('H1'));
            StepName = 'HKeyS':
                P.GoToKey('H1');
            StepName = 'HKey2':
                Answer := Format(P.GoToKey('H2'));
            StepName = 'HKey2S':
                P.GoToKey('H2');
            StepName = 'HRec':
                begin
                    Head.Get('H1');
                    Answer := Format(P.GoToRecord(Head));
                end;
            StepName = 'HRec2':
                begin
                    Head.Get('H2');
                    Answer := Format(P.GoToRecord(Head));
                end;
            StepName = 'HRec2S':
                begin
                    Head.Get('H2');
                    P.GoToRecord(Head);
                end;
            StepName = 'HFilt':
                P.Filter.SetFilter("Code", 'H1');
            StepName = 'HFiltX':
                P.Filter.SetFilter("Code", 'H2');
            StepName = 'HKeyO':
                P.Filter.SetCurrentKey("Code");
            StepName = 'HAsc':
                P.Filter.Ascending(false);
            StepName = 'HRow':
                Answer := P."Code".Value() + '/' + P.Note.Value();
            StepName = 'HOK':
                P.OK().Invoke();
            StepName = 'HFirst':
                Answer := Format(P.First());
            StepName = 'QLast':
                Answer := Format(P.Quiet.Last());
            StepName = 'QNext':
                Answer := Format(P.Quiet.Next());
            StepName = 'QPrev':
                Answer := Format(P.Quiet.Previous());
            StepName = 'QKey1':
                Answer := Format(P.Quiet.GoToKey('H1', 10000));
            StepName = 'QKey2':
                Answer := Format(P.Quiet.GoToKey('H1', 20000));
            StepName = 'QKey9':
                Answer := Format(P.Quiet.GoToKey('H1', 99));
            StepName = 'QFind':
                Answer := Format(P.Quiet.FindFirstField(P.Quiet.Descr, 'q'));
            StepName = 'QFindN':
                Answer := Format(P.Quiet.FindNextField(P.Quiet.Descr, 'q'));
            StepName = 'QFindP':
                Answer := Format(P.Quiet.FindPreviousField(P.Quiet.Descr, 'q'));
            StepName = 'QKeyS9':
                P.Quiet.GoToKey('H1', 99);
            StepName = 'QRec2':
                begin
                    Line.Get('H1', 20000);
                    Answer := Format(P.Quiet.GoToRecord(Line));
                end;
            StepName = 'QRow':
                Answer := P.Quiet.Descr.Value();
            StepName = 'QFindNZS':
                P.Quiet.FindNextField(P.Quiet.Descr, 'none');
            StepName = 'QFindPZS':
                P.Quiet.FindPreviousField(P.Quiet.Descr, 'none');
            StepName = 'QF0':
                P.Quiet.Filter.SetFilter("Line No.", '');
            StepName = 'QF1':
                P.Quiet.Filter.SetFilter("Line No.", '10000');
            StepName = 'QF2':
                P.Quiet.Filter.SetFilter("Line No.", '20000');
            StepName = 'QFA':
                P.Quiet.Filter.Ascending(false);
            StepName = 'QFK':
                P.Quiet.Filter.SetCurrentKey("Line No.");
            StepName = 'QFirst':
                Answer := Format(P.Quiet.First());
            StepName = 'HNext':
                Answer := Format(P.Next());
            StepName = 'HPrev':
                Answer := Format(P.Previous());
            StepName = 'HLast':
                Answer := Format(P.Last());
            StepName = 'open':
                P.OpenEdit();
            StepName = 'close':
                P.Close();
            else
                Error('no step %1', StepName);
        end;
    end;

    local procedure SubscribedWalks(Steps: Text; Expected: Text)
    var
        P: TestPage "NFL Steps Subscribed";
        StepName: Text;
        Answer: Text;
        Result: Text;
    begin
        Seed();
        if Steps.StartsWith('QTwo,') then begin
            AddLine(20000);
            Steps := Steps.Substring(6);
        end;
        if Steps.StartsWith('QThree,') then begin
            AddLine(20000);
            AddLine(30000);
            Steps := Steps.Substring(8);
        end;
        P.OpenEdit();
        Log.Take();
        foreach StepName in Steps.Split(',') do begin
            Answer := '';
            if not TrySubscribed(P, StepName, Answer) then
                Answer := GetLastErrorCode();
            Result += StepName + '=' + Answer + '{' + Saves() + '}' + Stored() + ' ';
        end;
        if Result.Trim() <> Expected then
            Error('Expected <%1>, got <%2>', Expected, Result.Trim());
    end;

    [TryFunction]
    local procedure TrySubscribed(var P: TestPage "NFL Steps Subscribed"; StepName: Text; var Answer: Text)
    var
        Head: Record "NFL Head";
        Line: Record "NFL Quiet Line";
    begin
        case true of
            StepName.StartsWith('n:'):
                P.Note.SetValue(StepName.Substring(3));
            StepName.StartsWith('q:'):
                P.Quiet.Descr.SetValue(StepName.Substring(3));
            StepName = 'LLast':
                Answer := Format(P.Lines.Last());
            StepName = 'HKey':
                Answer := Format(P.GoToKey('H1'));
            StepName = 'HKeyS':
                P.GoToKey('H1');
            StepName = 'HKey2':
                Answer := Format(P.GoToKey('H2'));
            StepName = 'HKey2S':
                P.GoToKey('H2');
            StepName = 'HRec':
                begin
                    Head.Get('H1');
                    Answer := Format(P.GoToRecord(Head));
                end;
            StepName = 'HRec2':
                begin
                    Head.Get('H2');
                    Answer := Format(P.GoToRecord(Head));
                end;
            StepName = 'HRec2S':
                begin
                    Head.Get('H2');
                    P.GoToRecord(Head);
                end;
            StepName = 'HFilt':
                P.Filter.SetFilter("Code", 'H1');
            StepName = 'HFiltX':
                P.Filter.SetFilter("Code", 'H2');
            StepName = 'HKeyO':
                P.Filter.SetCurrentKey("Code");
            StepName = 'HAsc':
                P.Filter.Ascending(false);
            StepName = 'HRow':
                Answer := P."Code".Value() + '/' + P.Note.Value();
            StepName = 'HOK':
                P.OK().Invoke();
            StepName = 'HFirst':
                Answer := Format(P.First());
            StepName = 'QLast':
                Answer := Format(P.Quiet.Last());
            StepName = 'QNext':
                Answer := Format(P.Quiet.Next());
            StepName = 'QPrev':
                Answer := Format(P.Quiet.Previous());
            StepName = 'QKey1':
                Answer := Format(P.Quiet.GoToKey('H1', 10000));
            StepName = 'QKey2':
                Answer := Format(P.Quiet.GoToKey('H1', 20000));
            StepName = 'QKey9':
                Answer := Format(P.Quiet.GoToKey('H1', 99));
            StepName = 'QFind':
                Answer := Format(P.Quiet.FindFirstField(P.Quiet.Descr, 'q'));
            StepName = 'QFindN':
                Answer := Format(P.Quiet.FindNextField(P.Quiet.Descr, 'q'));
            StepName = 'QFindP':
                Answer := Format(P.Quiet.FindPreviousField(P.Quiet.Descr, 'q'));
            StepName = 'QKeyS9':
                P.Quiet.GoToKey('H1', 99);
            StepName = 'QRec2':
                begin
                    Line.Get('H1', 20000);
                    Answer := Format(P.Quiet.GoToRecord(Line));
                end;
            StepName = 'QRow':
                Answer := P.Quiet.Descr.Value();
            StepName = 'QFindNZS':
                P.Quiet.FindNextField(P.Quiet.Descr, 'none');
            StepName = 'QFindPZS':
                P.Quiet.FindPreviousField(P.Quiet.Descr, 'none');
            StepName = 'QF0':
                P.Quiet.Filter.SetFilter("Line No.", '');
            StepName = 'QF1':
                P.Quiet.Filter.SetFilter("Line No.", '10000');
            StepName = 'QF2':
                P.Quiet.Filter.SetFilter("Line No.", '20000');
            StepName = 'QFA':
                P.Quiet.Filter.Ascending(false);
            StepName = 'QFK':
                P.Quiet.Filter.SetCurrentKey("Line No.");
            StepName = 'QFirst':
                Answer := Format(P.Quiet.First());
            StepName = 'HNext':
                Answer := Format(P.Next());
            StepName = 'HPrev':
                Answer := Format(P.Previous());
            StepName = 'HLast':
                Answer := Format(P.Last());
            StepName = 'open':
                P.OpenEdit();
            StepName = 'close':
                P.Close();
            else
                Error('no step %1', StepName);
        end;
    end;

    local procedure Saves() Result: Text
    var
        Entry: Text;
    begin
        foreach Entry in Log.Take().Split(' ') do
            if Entry.Contains('MOD(') then
                Result += Entry + ' ';
        Result := Result.Trim();
    end;

    local procedure Stored(): Text
    var
        Head: Record "NFL Head";
        Written: Record "NFL Head";
        Line: Record "NFL Quiet Line";
        Mark: Text;
        Lines: Text;
    begin
        Head.Get('H1');
        if Line.FindSet() then
            repeat
                Lines += '+' + Line.Descr;
            until Line.Next() = 0;
        Mark := '-';
        if Written.Get('H9') then
            Mark := 'H9';
        exit('[' + Head.Note + ',' + Mark + ',' + Lines.Substring(2) + ']');
    end;

    local procedure AddLine(LineNo: Integer)
    var
        Line: Record "NFL Quiet Line";
    begin
        Line."Head Code" := 'H1';
        Line."Line No." := LineNo;
        Line.Descr := 'q';
        Line.Insert();
        Commit();
    end;

    local procedure Seed()
    var
        Head: Record "NFL Head";
        Line: Record "NFL Quiet Line";
        i: Integer;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        for i := 1 to 2 do begin
            Head.Init();
            Head."Code" := 'H' + Format(i);
            Head.Note := 'n';
            Head.Insert();
        end;
        Line."Head Code" := 'H1';
        Line."Line No." := 10000;
        Line.Descr := 'q';
        Line.Insert();
        Commit();
        Log.Reset('error');
    end;
}
