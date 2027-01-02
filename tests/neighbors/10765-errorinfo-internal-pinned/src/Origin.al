// What a collected Internal ErrorInfo holds beside its Message: TestField with and without a value, each property given alone,
// the same for a Client one, FieldError, and a collection inside a page trigger and an event subscriber.
page 78664 "EIN Card"
{
    PageType = Card;
    SourceTable = "EIN Row";

    layout { area(Content) { field(Shown; Shown) { ApplicationArea = All; } } }
    actions { area(Processing) { action(Go) { ApplicationArea = All; trigger OnAction() begin Shown := Shapes.Shape(Shapes.Collect(Shapes.Build(0, true)).Message); end; } } }

    var
        Shapes: Codeunit "EIN Shapes";
        Shown: Text;
}

codeunit 78665 "EIN Publisher"
{
    SingleInstance = true;

    var
        Seen: Text;

    procedure Get(): Text
    begin
        exit(Seen);
    end;

    [IntegrationEvent(false, false)]
    procedure OnGo()
    begin
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"EIN Publisher", OnGo, '', false, false)]
    local procedure CollectOnGo()
    var
        Shapes: Codeunit "EIN Shapes";
    begin
        Seen := Shapes.Shape(Shapes.Collect(Shapes.Build(0, true)).Message);
    end;
}

codeunit 78666 "EIN Origin"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        S: Codeunit "EIN Shapes";

    local procedure Check(Actual: Text; Expected: Text)
    begin
        if Actual <> Expected then
            Error('expected [%1] but was [%2]', Expected, Actual);
    end;

    // 0 nothing, 1 DetailedMessage, 2 TableId, 3 FieldNo, 4 TableId and FieldNo, 5 RecordId of another row, 6 SystemId, 7 PageNo.
    local procedure Make(Internal: Boolean; What: Integer) EI: ErrorInfo
    var
        Other: Record "EIN Row";
    begin
        EI.Message('message');
        EI.Collectible(true);
        if Internal then
            EI.ErrorType(ErrorType::Internal);
        Other."No." := 9;
        case What of
            1:
                EI.DetailedMessage('detail');
            2:
                EI.TableId(18);
            3:
                EI.FieldNo(9);
            4:
                begin
                    EI.TableId(18);
                    EI.FieldNo(9);
                end;
            5:
                EI.RecordId(Other.RecordId);
            6:
                EI.SystemId('{6F9619FF-8B86-D011-B42D-00C04FC964FF}');
            7:
                EI.PageNo(22);
        end;
    end;

    local procedure Show(EI: ErrorInfo): Text
    var
        Message: Text;
    begin
        Message := EI.Message;
        if StrPos(Message, 'Correlation ID: ') > 0 then
            Message := S.Shape(Message);
        exit(Message + '|' + EI.DetailedMessage + '|' + Format(EI.TableId) + '|' + Format(EI.FieldNo) + '|' + Format(EI.PageNo) + '|' + Format(EI.RecordId) + '|' + Format(EI.SystemId));
    end;

    // 0 TestField, 1 TestField with a value, 2 FieldError.
    [ErrorBehavior(ErrorBehavior::Collect)]
    local procedure Collected(Way: Integer; EI: ErrorInfo): Text
    var
        Row: Record "EIN Row";
    begin
        Row."No." := 1;
        case Way of
            0:
                Row.TestField("Text", EI);
            1:
                Row.TestField("Text", 'x', EI);
            2:
                Row.FieldError("Text", EI);
        end;
        exit(Show(GetCollectedErrors(true).Get(1)));
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    local procedure FieldErrorAndLeave(EI: ErrorInfo)
    var
        Row: Record "EIN Row";
    begin
        Row."No." := 1;
        Row.FieldError("Text", EI);
    end;

    [Test]
    procedure Internal_TestField_Nothing()
    begin
        Check(Collected(0, Make(true, 0)), 'LF empty|Text must have a value in EIN Row: No.=1. It cannot be zero or empty.|78660|2|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Internal_TestField_DetailedMessage()
    begin
        Check(Collected(0, Make(true, 1)), 'LF empty|detail|78660|2|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Internal_TestField_TableId()
    begin
        Check(Collected(0, Make(true, 2)), 'LF empty|Text must have a value in EIN Row: No.=1. It cannot be zero or empty.|18|2|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Internal_TestField_FieldNo()
    begin
        Check(Collected(0, Make(true, 3)), 'LF empty|Text must have a value in EIN Row: No.=1. It cannot be zero or empty.|78660|9|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Internal_TestField_TableIdAndFieldNo()
    begin
        Check(Collected(0, Make(true, 4)), 'LF empty|Text must have a value in EIN Row: No.=1. It cannot be zero or empty.|18|9|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Internal_TestField_RecordId()
    begin
        Check(Collected(0, Make(true, 5)), 'LF empty|Text must have a value in EIN Row: No.=1. It cannot be zero or empty.|78660|2|0|EIN Row: 9|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Internal_TestField_SystemId()
    begin
        Check(Collected(0, Make(true, 6)), 'LF empty|Text must have a value in EIN Row: No.=1. It cannot be zero or empty.|78660|2|0|EIN Row: 1|{6F9619FF-8B86-D011-B42D-00C04FC964FF}');
    end;

    [Test]
    procedure Internal_TestField_PageNo()
    begin
        Check(Collected(0, Make(true, 7)), 'LF empty|Text must have a value in EIN Row: No.=1. It cannot be zero or empty.|78660|2|22|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Internal_TestFieldValue_Nothing()
    begin
        Check(Collected(1, Make(true, 0)), 'LF empty|Text must be equal to ''x''  in EIN Row: No.=1. Current value is ''''.|78660|2|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Internal_TestFieldValue_DetailedMessage()
    begin
        Check(Collected(1, Make(true, 1)), 'LF empty|detail|78660|2|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Internal_TestFieldValue_TableId()
    begin
        Check(Collected(1, Make(true, 2)), 'LF empty|Text must be equal to ''x''  in EIN Row: No.=1. Current value is ''''.|18|2|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Internal_TestFieldValue_FieldNo()
    begin
        Check(Collected(1, Make(true, 3)), 'LF empty|Text must be equal to ''x''  in EIN Row: No.=1. Current value is ''''.|78660|9|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Internal_TestFieldValue_TableIdAndFieldNo()
    begin
        Check(Collected(1, Make(true, 4)), 'LF empty|Text must be equal to ''x''  in EIN Row: No.=1. Current value is ''''.|18|9|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Internal_TestFieldValue_RecordId()
    begin
        Check(Collected(1, Make(true, 5)), 'LF empty|Text must be equal to ''x''  in EIN Row: No.=1. Current value is ''''.|78660|2|0|EIN Row: 9|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Internal_TestFieldValue_SystemId()
    begin
        Check(Collected(1, Make(true, 6)), 'LF empty|Text must be equal to ''x''  in EIN Row: No.=1. Current value is ''''.|78660|2|0|EIN Row: 1|{6F9619FF-8B86-D011-B42D-00C04FC964FF}');
    end;

    [Test]
    procedure Internal_TestFieldValue_PageNo()
    begin
        Check(Collected(1, Make(true, 7)), 'LF empty|Text must be equal to ''x''  in EIN Row: No.=1. Current value is ''''.|78660|2|22|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Internal_FieldError_Nothing()
    begin
        Check(Collected(2, Make(true, 0)), 'Text message in EIN Row No.=''1''.||78660|2|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Internal_FieldError_DetailedMessage()
    begin
        Check(Collected(2, Make(true, 1)), 'Text message in EIN Row No.=''1''.|detail|78660|2|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Internal_FieldError_TableId()
    begin
        Check(Collected(2, Make(true, 2)), 'Text message in EIN Row No.=''1''.||18|2|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Internal_FieldError_FieldNo()
    begin
        Check(Collected(2, Make(true, 3)), 'Text message in EIN Row No.=''1''.||78660|9|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Internal_FieldError_TableIdAndFieldNo()
    begin
        Check(Collected(2, Make(true, 4)), 'Text message in EIN Row No.=''1''.||18|9|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Internal_FieldError_RecordId()
    begin
        Check(Collected(2, Make(true, 5)), 'Text message in EIN Row No.=''1''.||78660|2|0|EIN Row: 9|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Internal_FieldError_SystemId()
    begin
        Check(Collected(2, Make(true, 6)), 'Text message in EIN Row No.=''1''.||78660|2|0|EIN Row: 1|{6F9619FF-8B86-D011-B42D-00C04FC964FF}');
    end;

    [Test]
    procedure Internal_FieldError_PageNo()
    begin
        Check(Collected(2, Make(true, 7)), 'Text message in EIN Row No.=''1''.||78660|2|22|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Client_TestField_Nothing()
    begin
        Check(Collected(0, Make(false, 0)), 'message|Text must have a value in EIN Row: No.=1. It cannot be zero or empty.|78660|2|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Client_TestField_DetailedMessage()
    begin
        Check(Collected(0, Make(false, 1)), 'message|detail|78660|2|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Client_TestField_TableId()
    begin
        Check(Collected(0, Make(false, 2)), 'message|Text must have a value in EIN Row: No.=1. It cannot be zero or empty.|18|2|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Client_TestField_FieldNo()
    begin
        Check(Collected(0, Make(false, 3)), 'message|Text must have a value in EIN Row: No.=1. It cannot be zero or empty.|78660|9|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Client_TestField_TableIdAndFieldNo()
    begin
        Check(Collected(0, Make(false, 4)), 'message|Text must have a value in EIN Row: No.=1. It cannot be zero or empty.|18|9|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Client_TestField_RecordId()
    begin
        Check(Collected(0, Make(false, 5)), 'message|Text must have a value in EIN Row: No.=1. It cannot be zero or empty.|78660|2|0|EIN Row: 9|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Client_TestField_SystemId()
    begin
        Check(Collected(0, Make(false, 6)), 'message|Text must have a value in EIN Row: No.=1. It cannot be zero or empty.|78660|2|0|EIN Row: 1|{6F9619FF-8B86-D011-B42D-00C04FC964FF}');
    end;

    [Test]
    procedure Client_TestField_PageNo()
    begin
        Check(Collected(0, Make(false, 7)), 'message|Text must have a value in EIN Row: No.=1. It cannot be zero or empty.|78660|2|22|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Client_TestFieldValue_Nothing()
    begin
        Check(Collected(1, Make(false, 0)), 'message|Text must be equal to ''x''  in EIN Row: No.=1. Current value is ''''.|78660|2|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Client_TestFieldValue_DetailedMessage()
    begin
        Check(Collected(1, Make(false, 1)), 'message|detail|78660|2|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Client_TestFieldValue_TableId()
    begin
        Check(Collected(1, Make(false, 2)), 'message|Text must be equal to ''x''  in EIN Row: No.=1. Current value is ''''.|18|2|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Client_TestFieldValue_FieldNo()
    begin
        Check(Collected(1, Make(false, 3)), 'message|Text must be equal to ''x''  in EIN Row: No.=1. Current value is ''''.|78660|9|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Client_TestFieldValue_TableIdAndFieldNo()
    begin
        Check(Collected(1, Make(false, 4)), 'message|Text must be equal to ''x''  in EIN Row: No.=1. Current value is ''''.|18|9|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Client_TestFieldValue_RecordId()
    begin
        Check(Collected(1, Make(false, 5)), 'message|Text must be equal to ''x''  in EIN Row: No.=1. Current value is ''''.|78660|2|0|EIN Row: 9|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Client_TestFieldValue_SystemId()
    begin
        Check(Collected(1, Make(false, 6)), 'message|Text must be equal to ''x''  in EIN Row: No.=1. Current value is ''''.|78660|2|0|EIN Row: 1|{6F9619FF-8B86-D011-B42D-00C04FC964FF}');
    end;

    [Test]
    procedure Client_TestFieldValue_PageNo()
    begin
        Check(Collected(1, Make(false, 7)), 'message|Text must be equal to ''x''  in EIN Row: No.=1. Current value is ''''.|78660|2|22|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Client_FieldError_Nothing()
    begin
        Check(Collected(2, Make(false, 0)), 'Text message in EIN Row No.=''1''.||78660|2|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Client_FieldError_DetailedMessage()
    begin
        Check(Collected(2, Make(false, 1)), 'Text message in EIN Row No.=''1''.|detail|78660|2|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Client_FieldError_TableId()
    begin
        Check(Collected(2, Make(false, 2)), 'Text message in EIN Row No.=''1''.||18|2|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Client_FieldError_FieldNo()
    begin
        Check(Collected(2, Make(false, 3)), 'Text message in EIN Row No.=''1''.||78660|9|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Client_FieldError_TableIdAndFieldNo()
    begin
        Check(Collected(2, Make(false, 4)), 'Text message in EIN Row No.=''1''.||18|9|0|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Client_FieldError_RecordId()
    begin
        Check(Collected(2, Make(false, 5)), 'Text message in EIN Row No.=''1''.||78660|2|0|EIN Row: 9|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Client_FieldError_SystemId()
    begin
        Check(Collected(2, Make(false, 6)), 'Text message in EIN Row No.=''1''.||78660|2|0|EIN Row: 1|{6F9619FF-8B86-D011-B42D-00C04FC964FF}');
    end;

    [Test]
    procedure Client_FieldError_PageNo()
    begin
        Check(Collected(2, Make(false, 7)), 'Text message in EIN Row No.=''1''.||78660|2|22|EIN Row: 1|{00000000-0000-0000-0000-000000000000}');
    end;

    [Test]
    procedure Internal_FieldError_EndOfScope()
    begin
        asserterror FieldErrorAndLeave(Make(true, 0));
        Check(GetLastErrorText(), 'Text message in EIN Row No.=''1''.');
    end;

    [Test]
    procedure PageAction_Collected()
    var
        Row: Record "EIN Row";
        Card: TestPage "EIN Card";
    begin
        if not Row.Get(1) then begin
            Row."No." := 1;
            Row.Insert();
        end;
        Card.OpenEdit();
        Card.First();
        Card.Go.Invoke();
        Check(Card.Shown.Value, 'LF empty');
    end;

    [Test]
    procedure EventSubscriber_Collected()
    var
        Publisher: Codeunit "EIN Publisher";
    begin
        Publisher.OnGo();
        Check(Publisher.Get(), 'LF empty');
    end;

    [Test]
    procedure SystemId_TextInLowerCase()
    var
        EI: ErrorInfo;
    begin
        EI.SystemId('{6f9619ff-8b86-d011-b42d-00c04fc964ff}');
        Check(Format(EI.SystemId), '{6F9619FF-8B86-D011-B42D-00C04FC964FF}');
    end;

    [Test]
    procedure SystemId_TextWithoutBraces()
    var
        EI: ErrorInfo;
    begin
        EI.SystemId('6F9619FF-8B86-D011-B42D-00C04FC964FF');
        Check(Format(EI.SystemId), '{6F9619FF-8B86-D011-B42D-00C04FC964FF}');
    end;

    [Test]
    procedure SystemId_TextVariable()
    var
        EI: ErrorInfo;
        T: Text;
    begin
        T := '{6F9619FF-8B86-D011-B42D-00C04FC964FF}';
        EI.SystemId(T);
        Check(Format(EI.SystemId), T);
    end;

    [Test]
    procedure SystemId_NoGuid()
    var
        EI: ErrorInfo;
    begin
        asserterror EI.SystemId('{x}');
        Check(GetLastErrorCode(), 'InvalidGuidFormat');
    end;

    [TryFunction]
    local procedure TryError(var EI: ErrorInfo)
    begin
        Error(EI);
    end;

    [Test]
    procedure Internal_Raised_DataClassification()
    var
        EI: ErrorInfo;
    begin
        EI := Make(true, 0);
        EI.Collectible(false);
        EI.DataClassification(DataClassification::SystemMetadata);
        if TryError(EI) then;
        Check(Format(EI.DataClassification), 'CustomerContent');
    end;

    [Test]
    procedure Internal_RaisedCollectibleNoScope_DataClassification()
    var
        EI: ErrorInfo;
    begin
        EI := Make(true, 0);
        EI.DataClassification(DataClassification::SystemMetadata);
        if TryError(EI) then;
        Check(Format(EI.DataClassification), 'CustomerContent');
    end;
}
