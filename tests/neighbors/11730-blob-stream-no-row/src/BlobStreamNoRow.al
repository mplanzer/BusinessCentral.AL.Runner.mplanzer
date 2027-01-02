// Streams on a Blob across the calls that end what a record and its row share: one test per state of the record and step between
// opening the stream and its use. The 20 values are those of a local BC, first for a value assigned to the Blob, then for one
// written through an OutStream: stream opened before (value, stored), InStream opened before (read, read after a later write),
// CalcFields; after the step (value/Length, stored), written after it (value, stored), written before it (value). '-' is no value.
table 50100 "NB BSN Row"
{
    fields
    {
        field(1; Key1; Integer) { }
        field(2; Info; Text[50]) { }
        field(3; Content; Blob) { }
    }
    keys
    {
        key(PK; Key1) { Clustered = true; }
    }
}

codeunit 50101 "NB BSN Run"
{
    TableNo = "NB BSN Row";

    trigger OnRun()
    var
        OS: OutStream;
    begin
        case Rec.Info of
            'write and fail':
                begin
                    Rec.Content.CreateOutStream(OS);
                    OS.WriteText('run');
                    Error('fails');
                end;
            'failed run':
                Error('fails');
        end;
    end;
}

codeunit 50102 "NB BSN Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Notes: Text;

    [Test]
    procedure NeverInsertedNoKey_NoStep_Temporary()
    begin
        Temporary('fresh', '', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInsertedNoKey_KeyChanged_Temporary()
    begin
        Temporary('fresh', 'key', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInsertedNoKey_FailedInsert_Temporary()
    begin
        Temporary('fresh', 'failed insert', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInsertedNoKey_FailedRun_Temporary()
    begin
        Temporary('fresh', 'failed run', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInsertedNoKey_FailedRunOfVariable_Temporary()
    begin
        Temporary('fresh', 'failed run variable', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInsertedNoKey_FailedRunCaughtByAssertError_Temporary()
    begin
        Temporary('fresh', 'failed run asserterror', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInsertedNoKey_FailedRename_Temporary()
    begin
        Temporary('fresh', 'failed rename', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInsertedNoKey_RecordRefRoundTrip_Temporary()
    begin
        Temporary('fresh', 'recordref', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInserted_NoStep_Temporary()
    begin
        Temporary('never', '', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInserted_KeyChanged_Temporary()
    begin
        Temporary('never', 'key', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInserted_FailedInsert_Temporary()
    begin
        Temporary('never', 'failed insert', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInserted_FailedRun_Temporary()
    begin
        Temporary('never', 'failed run', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInserted_FailedRunOfVariable_Temporary()
    begin
        Temporary('never', 'failed run variable', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInserted_FailedRunCaughtByAssertError_Temporary()
    begin
        Temporary('never', 'failed run asserterror', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInserted_FailedRename_Temporary()
    begin
        Temporary('never', 'failed rename', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInserted_RecordRefRoundTrip_Temporary()
    begin
        Temporary('never', 'recordref', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedAfterValue_NoStep_Temporary()
    begin
        Temporary('deleted after', '', 'late|-|new|late|-|new/3|-|late|-|late|late|-|new|late|-|new/3|-|late|-|late|');
    end;

    [Test]
    procedure DeletedAfterValue_KeyChanged_Temporary()
    begin
        Temporary('deleted after', 'key', '|-|new|new|-|/3|-|late|late|||-|new|new|-|/3|-|late|late||');
    end;

    [Test]
    procedure DeletedAfterValue_FailedInsert_Temporary()
    begin
        Temporary('deleted after', 'failed insert', '|-|new|new|-|/3|-|late|late|||-|new|new|-|/3|-|late|late||');
    end;

    [Test]
    procedure DeletedAfterValue_FailedRun_Temporary()
    begin
        Temporary('deleted after', 'failed run', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedAfterValue_FailedRunOfVariable_Temporary()
    begin
        Temporary('deleted after', 'failed run variable', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedAfterValue_FailedRunCaughtByAssertError_Temporary()
    begin
        Temporary('deleted after', 'failed run asserterror', 'late|-|new|late|-|new/3|-|late|-|late|late|-|new|late|-|new/3|-|late|-|late|');
    end;

    [Test]
    procedure DeletedAfterValue_FailedRename_Temporary()
    begin
        Temporary('deleted after', 'failed rename', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedAfterValue_RecordRefRoundTrip_Temporary()
    begin
        Temporary('deleted after', 'recordref', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedBeforeValue_NoStep_Temporary()
    begin
        Temporary('deleted before', '', 'late|-|new|late|-|new/3|-|late|-|late|late|-|new|late|-|new/3|-|late|-|late|');
    end;

    [Test]
    procedure DeletedBeforeValue_KeyChanged_Temporary()
    begin
        Temporary('deleted before', 'key', '|-|new|new|-|/3|-|late|late|||-|new|new|-|/3|-|late|late||');
    end;

    [Test]
    procedure DeletedBeforeValue_FailedInsert_Temporary()
    begin
        Temporary('deleted before', 'failed insert', '|-|new|new|-|/3|-|late|late|||-|new|new|-|/3|-|late|late||');
    end;

    [Test]
    procedure DeletedBeforeValue_FailedRun_Temporary()
    begin
        Temporary('deleted before', 'failed run', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedBeforeValue_FailedRunOfVariable_Temporary()
    begin
        Temporary('deleted before', 'failed run variable', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedBeforeValue_FailedRunCaughtByAssertError_Temporary()
    begin
        Temporary('deleted before', 'failed run asserterror', 'late|-|new|late|-|new/3|-|late|-|late|late|-|new|late|-|new/3|-|late|-|late|');
    end;

    [Test]
    procedure DeletedBeforeValue_FailedRename_Temporary()
    begin
        Temporary('deleted before', 'failed rename', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedBeforeValue_RecordRefRoundTrip_Temporary()
    begin
        Temporary('deleted before', 'recordref', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedByOther_NoStep_Temporary()
    begin
        Temporary('deleted by other', '', 'late|-|new|late|-|new/3|-|late|-|late|late|-|new|late|-|new/3|-|late|-|late|');
    end;

    [Test]
    procedure DeletedByOther_KeyChanged_Temporary()
    begin
        Temporary('deleted by other', 'key', '|-|new|new|-|/3|-|late|late|||-|new|new|-|/3|-|late|late||');
    end;

    [Test]
    procedure DeletedByOther_FailedInsert_Temporary()
    begin
        Temporary('deleted by other', 'failed insert', '|-|new|new|-|/3|-|late|late|||-|new|new|-|/3|-|late|late||');
    end;

    [Test]
    procedure DeletedByOther_FailedRun_Temporary()
    begin
        Temporary('deleted by other', 'failed run', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedByOther_FailedRunOfVariable_Temporary()
    begin
        Temporary('deleted by other', 'failed run variable', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedByOther_FailedRunCaughtByAssertError_Temporary()
    begin
        Temporary('deleted by other', 'failed run asserterror', 'late|-|new|late|-|new/3|-|late|-|late|late|-|new|late|-|new/3|-|late|-|late|');
    end;

    [Test]
    procedure DeletedByOther_FailedRename_Temporary()
    begin
        Temporary('deleted by other', 'failed rename', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedByOther_RecordRefRoundTrip_Temporary()
    begin
        Temporary('deleted by other', 'recordref', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedEmpty_NoStep_Temporary()
    begin
        Temporary('inserted', '', 'late|-|new|late|late|new/3|-|late|-|late|late|-|new|late|late|new/3|-|late|-|late|');
    end;

    [Test]
    procedure InsertedEmpty_KeyChanged_Temporary()
    begin
        Temporary('inserted', 'key', '|-|new|new|new|/3|-|late|late|||-|new|new|new|/3|-|late|late||');
    end;

    [Test]
    procedure InsertedEmpty_FailedInsert_Temporary()
    begin
        Temporary('inserted', 'failed insert', '|-|new|new|new|/3|-|late|late|||-|new|new|new|/3|-|late|late||');
    end;

    [Test]
    procedure InsertedEmpty_FailedRun_Temporary()
    begin
        Temporary('inserted', 'failed run', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedEmpty_FailedRunOfVariable_Temporary()
    begin
        Temporary('inserted', 'failed run variable', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedEmpty_FailedRunCaughtByAssertError_Temporary()
    begin
        Temporary('inserted', 'failed run asserterror', 'late|-|new|late|late|new/3|-|late|-|late|late|-|new|late|late|new/3|-|late|-|late|');
    end;

    [Test]
    procedure InsertedEmpty_FailedRename_Temporary()
    begin
        Temporary('inserted', 'failed rename', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedEmpty_RecordRefRoundTrip_Temporary()
    begin
        Temporary('inserted', 'recordref', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedWithValue_FailedRun_Temporary()
    begin
        Temporary('inserted value', 'failed run', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedWithValue_FailedRunOfVariable_Temporary()
    begin
        Temporary('inserted value', 'failed run variable', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedWithValue_FailedRename_Temporary()
    begin
        Temporary('inserted value', 'failed rename', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedWithValue_RecordRefRoundTrip_Temporary()
    begin
        Temporary('inserted value', 'recordref', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadAndLoaded_NoStep_Temporary()
    begin
        Temporary('read', '', 'late|late|new|late|new|new/3|new|late|late|late|late|late|new|late|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadAndLoaded_KeyChanged_Temporary()
    begin
        Temporary('read', 'key', 'late|late|new|late|new|new/3|new|late|late|late|late|late|new|late|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadAndLoaded_FailedInsert_Temporary()
    begin
        Temporary('read', 'failed insert', 'late|late|new|late|new|new/3|new|late|late|late|late|late|new|late|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadAndLoaded_FailedRun_Temporary()
    begin
        Temporary('read', 'failed run', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadAndLoaded_FailedRunOfVariable_Temporary()
    begin
        Temporary('read', 'failed run variable', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadAndLoaded_FailedRunCaughtByAssertError_Temporary()
    begin
        Temporary('read', 'failed run asserterror', 'late|late|new|late|new|new/3|new|late|late|late|late|late|new|late|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadAndLoaded_FailedRename_Temporary()
    begin
        Temporary('read', 'failed rename', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadAndLoaded_RecordRefRoundTrip_Temporary()
    begin
        Temporary('read', 'recordref', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadThenFilled_NoStep_Temporary()
    begin
        Temporary('read filled', '', 'late|late|new|late|old|new/3|new|late|late|late|late|late|new|late|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadThenFilled_KeyChanged_Temporary()
    begin
        Temporary('read filled', 'key', 'late|late|new|late|old|new/3|new|late|late|late|late|late|new|late|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadThenFilled_FailedInsert_Temporary()
    begin
        Temporary('read filled', 'failed insert', 'late|late|new|late|old|new/3|new|late|late|late|late|late|new|late|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadThenFilled_FailedRun_Temporary()
    begin
        Temporary('read filled', 'failed run', 'new|new|new|new|old|new/3|new|late|late|late|new|new|new|new|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadThenFilled_FailedRunOfVariable_Temporary()
    begin
        Temporary('read filled', 'failed run variable', 'new|new|new|new|old|new/3|new|late|late|late|new|new|new|new|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadThenFilled_FailedRunCaughtByAssertError_Temporary()
    begin
        Temporary('read filled', 'failed run asserterror', 'late|late|new|late|old|new/3|new|late|late|late|late|late|new|late|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadThenFilled_FailedRename_Temporary()
    begin
        Temporary('read filled', 'failed rename', 'new|new|new|new|old|new/3|new|late|late|late|new|new|new|new|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadThenFilled_RecordRefRoundTrip_Temporary()
    begin
        Temporary('read filled', 'recordref', 'new|new|new|new|old|new/3|new|late|late|late|new|new|new|new|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInsertedNoKey_NoStep()
    begin
        Stored('fresh', '', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInsertedNoKey_KeyChanged()
    begin
        Stored('fresh', 'key', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInsertedNoKey_FailedInsert()
    begin
        Stored('fresh', 'failed insert', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInsertedNoKey_FailedRun()
    begin
        Stored('fresh', 'failed run', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInsertedNoKey_FailedRunOfVariable()
    begin
        Stored('fresh', 'failed run variable', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInsertedNoKey_FailedRunCaughtByAssertError()
    begin
        Stored('fresh', 'failed run asserterror', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInsertedNoKey_FailedRename()
    begin
        Stored('fresh', 'failed rename', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInsertedNoKey_RecordRefRoundTrip()
    begin
        Stored('fresh', 'recordref', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInserted_NoStep()
    begin
        Stored('never', '', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInserted_KeyChanged()
    begin
        Stored('never', 'key', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInserted_FailedInsert()
    begin
        Stored('never', 'failed insert', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInserted_FailedRun()
    begin
        Stored('never', 'failed run', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInserted_FailedRunOfVariable()
    begin
        Stored('never', 'failed run variable', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInserted_FailedRunCaughtByAssertError()
    begin
        Stored('never', 'failed run asserterror', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInserted_FailedRename()
    begin
        Stored('never', 'failed rename', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NeverInserted_RecordRefRoundTrip()
    begin
        Stored('never', 'recordref', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedAfterValue_NoStep()
    begin
        Stored('deleted after', '', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedAfterValue_KeyChanged()
    begin
        Stored('deleted after', 'key', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedAfterValue_FailedInsert()
    begin
        Stored('deleted after', 'failed insert', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedAfterValue_FailedRun()
    begin
        Stored('deleted after', 'failed run', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedAfterValue_FailedRunOfVariable()
    begin
        Stored('deleted after', 'failed run variable', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedAfterValue_FailedRunCaughtByAssertError()
    begin
        Stored('deleted after', 'failed run asserterror', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedAfterValue_FailedRename()
    begin
        Stored('deleted after', 'failed rename', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedAfterValue_RecordRefRoundTrip()
    begin
        Stored('deleted after', 'recordref', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedBeforeValue_NoStep()
    begin
        Stored('deleted before', '', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedBeforeValue_KeyChanged()
    begin
        Stored('deleted before', 'key', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedBeforeValue_FailedInsert()
    begin
        Stored('deleted before', 'failed insert', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedBeforeValue_FailedRun()
    begin
        Stored('deleted before', 'failed run', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedBeforeValue_FailedRunOfVariable()
    begin
        Stored('deleted before', 'failed run variable', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedBeforeValue_FailedRunCaughtByAssertError()
    begin
        Stored('deleted before', 'failed run asserterror', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedBeforeValue_FailedRename()
    begin
        Stored('deleted before', 'failed rename', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedBeforeValue_RecordRefRoundTrip()
    begin
        Stored('deleted before', 'recordref', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedByOther_NoStep()
    begin
        Stored('deleted by other', '', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedByOther_KeyChanged()
    begin
        Stored('deleted by other', 'key', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedByOther_FailedInsert()
    begin
        Stored('deleted by other', 'failed insert', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedByOther_FailedRun()
    begin
        Stored('deleted by other', 'failed run', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedByOther_FailedRunOfVariable()
    begin
        Stored('deleted by other', 'failed run variable', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedByOther_FailedRunCaughtByAssertError()
    begin
        Stored('deleted by other', 'failed run asserterror', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedByOther_FailedRename()
    begin
        Stored('deleted by other', 'failed rename', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure DeletedByOther_RecordRefRoundTrip()
    begin
        Stored('deleted by other', 'recordref', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedEmpty_NoStep()
    begin
        Stored('inserted', '', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedEmpty_KeyChanged()
    begin
        Stored('inserted', 'key', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedEmpty_FailedInsert()
    begin
        Stored('inserted', 'failed insert', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedEmpty_FailedRun()
    begin
        Stored('inserted', 'failed run', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedEmpty_FailedRunOfVariable()
    begin
        Stored('inserted', 'failed run variable', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedEmpty_FailedRunCaughtByAssertError()
    begin
        Stored('inserted', 'failed run asserterror', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedEmpty_FailedRename()
    begin
        Stored('inserted', 'failed rename', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedEmpty_RecordRefRoundTrip()
    begin
        Stored('inserted', 'recordref', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedWithValue_NoStep()
    begin
        Stored('inserted value', '', 'late|late|new|late|new|new/3|new|late|late|late|late|late|new|late|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedWithValue_KeyChanged()
    begin
        Stored('inserted value', 'key', 'late|late|new|late|new|new/3|new|late|late|late|late|late|new|late|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedWithValue_FailedInsert()
    begin
        Stored('inserted value', 'failed insert', 'late|late|new|late|new|new/3|new|late|late|late|late|late|new|late|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedWithValue_FailedRun()
    begin
        Stored('inserted value', 'failed run', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedWithValue_FailedRunOfVariable()
    begin
        Stored('inserted value', 'failed run variable', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedWithValue_FailedRunCaughtByAssertError()
    begin
        Stored('inserted value', 'failed run asserterror', 'late|late|new|late|new|new/3|new|late|late|late|late|late|new|late|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedWithValue_FailedRename()
    begin
        Stored('inserted value', 'failed rename', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedWithValue_RecordRefRoundTrip()
    begin
        Stored('inserted value', 'recordref', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadAndLoaded_NoStep()
    begin
        Stored('read', '', 'late|late|new|late|new|new/3|new|late|late|late|late|late|new|late|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadAndLoaded_KeyChanged()
    begin
        Stored('read', 'key', 'late|late|new|late|new|new/3|new|late|late|late|late|late|new|late|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadAndLoaded_FailedInsert()
    begin
        Stored('read', 'failed insert', 'late|late|new|late|new|new/3|new|late|late|late|late|late|new|late|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadAndLoaded_FailedRun()
    begin
        Stored('read', 'failed run', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadAndLoaded_FailedRunOfVariable()
    begin
        Stored('read', 'failed run variable', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadAndLoaded_FailedRunCaughtByAssertError()
    begin
        Stored('read', 'failed run asserterror', 'late|late|new|late|new|new/3|new|late|late|late|late|late|new|late|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadAndLoaded_FailedRename()
    begin
        Stored('read', 'failed rename', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadAndLoaded_RecordRefRoundTrip()
    begin
        Stored('read', 'recordref', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadThenFilled_NoStep()
    begin
        Stored('read filled', '', 'late|late|new|late|old|new/3|new|late|late|late|late|late|new|late|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadThenFilled_KeyChanged()
    begin
        Stored('read filled', 'key', 'late|late|new|late|old|new/3|new|late|late|late|late|late|new|late|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadThenFilled_FailedInsert()
    begin
        Stored('read filled', 'failed insert', 'late|late|new|late|old|new/3|new|late|late|late|late|late|new|late|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadThenFilled_FailedRun()
    begin
        Stored('read filled', 'failed run', 'new|new|new|new|old|new/3|new|late|late|late|new|new|new|new|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadThenFilled_FailedRunOfVariable()
    begin
        Stored('read filled', 'failed run variable', 'new|new|new|new|old|new/3|new|late|late|late|new|new|new|new|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadThenFilled_FailedRunCaughtByAssertError()
    begin
        Stored('read filled', 'failed run asserterror', 'late|late|new|late|old|new/3|new|late|late|late|late|late|new|late|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadThenFilled_FailedRename()
    begin
        Stored('read filled', 'failed rename', 'new|new|new|new|old|new/3|new|late|late|late|new|new|new|new|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ReadThenFilled_RecordRefRoundTrip()
    begin
        Stored('read filled', 'recordref', 'new|new|new|new|old|new/3|new|late|late|late|new|new|new|new|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedEmpty_KeySame_Temporary()
    begin
        Temporary('inserted', 'key same', 'late|-|new|late|late|new/3|-|late|-|late|late|-|new|late|late|new/3|-|late|-|late|');
    end;

    [Test]
    procedure InsertedEmpty_OtherField_Temporary()
    begin
        Temporary('inserted', 'info', 'late|-|new|late|late|new/3|-|late|-|late|late|-|new|late|late|new/3|-|late|-|late|');
    end;

    [Test]
    procedure Modified_FailedInsert_Temporary()
    begin
        Temporary('modified', 'failed insert', 'late|late|new|late|new|new/3|new|late|late|late|late|late|new|late|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Modified_FailedRun_Temporary()
    begin
        Temporary('modified', 'failed run', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Modified_FailedRename_Temporary()
    begin
        Temporary('modified', 'failed rename', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Modified_RecordRefRoundTrip_Temporary()
    begin
        Temporary('modified', 'recordref', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Got_NoStep_Temporary()
    begin
        Temporary('got', '', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Got_KeyChanged_Temporary()
    begin
        Temporary('got', 'key', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Got_FailedInsert_Temporary()
    begin
        Temporary('got', 'failed insert', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Got_FailedRun_Temporary()
    begin
        Temporary('got', 'failed run', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Got_FailedRename_Temporary()
    begin
        Temporary('got', 'failed rename', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Got_RecordRefRoundTrip_Temporary()
    begin
        Temporary('got', 'recordref', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Got_KeySame_Temporary()
    begin
        Temporary('got', 'key same', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Got_KeyOnly_Temporary()
    begin
        Temporary('got', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Got_OtherField_Temporary()
    begin
        Temporary('got', 'info', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure GotUnloaded_NoStep_Temporary()
    begin
        Temporary('got unloaded', '', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure GotUnloaded_KeyChanged_Temporary()
    begin
        Temporary('got unloaded', 'key', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure GotUnloaded_FailedInsert_Temporary()
    begin
        Temporary('got unloaded', 'failed insert', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure GotUnloaded_FailedRun_Temporary()
    begin
        Temporary('got unloaded', 'failed run', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure GotUnloaded_FailedRename_Temporary()
    begin
        Temporary('got unloaded', 'failed rename', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure GotUnloaded_RecordRefRoundTrip_Temporary()
    begin
        Temporary('got unloaded', 'recordref', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure GotUnloaded_KeySame_Temporary()
    begin
        Temporary('got unloaded', 'key same', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure GotUnloaded_KeyOnly_Temporary()
    begin
        Temporary('got unloaded', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure GotUnloaded_OtherField_Temporary()
    begin
        Temporary('got unloaded', 'info', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ContentFilled_NoStep_Temporary()
    begin
        Temporary('content filled', '', 'late|late|new|late|old|new/3|new|late|late|late|late|late|new|late|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ContentFilled_KeyChanged_Temporary()
    begin
        Temporary('content filled', 'key', 'late|late|new|late|old|new/3|new|late|late|late|late|late|new|late|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ContentFilled_FailedInsert_Temporary()
    begin
        Temporary('content filled', 'failed insert', 'late|late|new|late|old|new/3|new|late|late|late|late|late|new|late|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ContentFilled_FailedRun_Temporary()
    begin
        Temporary('content filled', 'failed run', 'new|new|new|new|old|new/3|new|late|late|late|new|new|new|new|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ContentFilled_FailedRename_Temporary()
    begin
        Temporary('content filled', 'failed rename', 'new|new|new|new|old|new/3|new|late|late|late|new|new|new|new|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ContentFilled_RecordRefRoundTrip_Temporary()
    begin
        Temporary('content filled', 'recordref', 'new|new|new|new|old|new/3|new|late|late|late|new|new|new|new|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ContentFilled_KeySame_Temporary()
    begin
        Temporary('content filled', 'key same', 'late|late|new|late|old|new/3|new|late|late|late|late|late|new|late|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ContentFilled_KeyOnly_Temporary()
    begin
        Temporary('content filled', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ContentFilled_OtherField_Temporary()
    begin
        Temporary('content filled', 'info', 'late|late|new|late|old|new/3|new|late|late|late|late|late|new|late|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Cleared_NoStep_Temporary()
    begin
        Temporary('cleared', '', 'late|-|new|late|late|new/3|-|late|-|late|late|-|new|late|late|new/3|-|late|-|late|');
    end;

    [Test]
    procedure Cleared_KeyChanged_Temporary()
    begin
        Temporary('cleared', 'key', '|-|new|new|new|/3|-|late|late|||-|new|new|new|/3|-|late|late||');
    end;

    [Test]
    procedure Cleared_FailedInsert_Temporary()
    begin
        Temporary('cleared', 'failed insert', '|-|new|new|new|/3|-|late|late|||-|new|new|new|/3|-|late|late||');
    end;

    [Test]
    procedure Cleared_FailedRun_Temporary()
    begin
        Temporary('cleared', 'failed run', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Cleared_FailedRename_Temporary()
    begin
        Temporary('cleared', 'failed rename', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Cleared_RecordRefRoundTrip_Temporary()
    begin
        Temporary('cleared', 'recordref', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Cleared_KeySame_Temporary()
    begin
        Temporary('cleared', 'key same', 'late|-|new|late|late|new/3|-|late|-|late|late|-|new|late|late|new/3|-|late|-|late|');
    end;

    [Test]
    procedure Cleared_OtherField_Temporary()
    begin
        Temporary('cleared', 'info', 'late|-|new|late|late|new/3|-|late|-|late|late|-|new|late|late|new/3|-|late|-|late|');
    end;

    [Test]
    procedure RunFirst_NoStep_Temporary()
    begin
        Temporary('run first', '', 'late|late|new|late|new|new/3|new|late|late|late|late|late|new|late|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirst_KeyChanged_Temporary()
    begin
        Temporary('run first', 'key', 'late|late|new|late|new|new/3|new|late|late|late|late|late|new|late|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirst_FailedInsert_Temporary()
    begin
        Temporary('run first', 'failed insert', 'late|late|new|late|new|new/3|new|late|late|late|late|late|new|late|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirst_FailedRun_Temporary()
    begin
        Temporary('run first', 'failed run', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirst_FailedRename_Temporary()
    begin
        Temporary('run first', 'failed rename', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirst_RecordRefRoundTrip_Temporary()
    begin
        Temporary('run first', 'recordref', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirst_KeySame_Temporary()
    begin
        Temporary('run first', 'key same', 'late|late|new|late|new|new/3|new|late|late|late|late|late|new|late|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirst_OtherField_Temporary()
    begin
        Temporary('run first', 'info', 'late|late|new|late|new|new/3|new|late|late|late|late|late|new|late|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirstEmpty_NoStep_Temporary()
    begin
        Temporary('run first empty', '', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirstEmpty_KeyChanged_Temporary()
    begin
        Temporary('run first empty', 'key', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirstEmpty_FailedInsert_Temporary()
    begin
        Temporary('run first empty', 'failed insert', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirstEmpty_FailedRun_Temporary()
    begin
        Temporary('run first empty', 'failed run', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirstEmpty_FailedRename_Temporary()
    begin
        Temporary('run first empty', 'failed rename', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirstEmpty_RecordRefRoundTrip_Temporary()
    begin
        Temporary('run first empty', 'recordref', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirstEmpty_KeySame_Temporary()
    begin
        Temporary('run first empty', 'key same', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirstEmpty_OtherField_Temporary()
    begin
        Temporary('run first empty', 'info', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure CalculatedAfter_FailedInsert_Temporary()
    begin
        Temporary('calculated after', 'failed insert', 'late|late|new|late|new|new/3|new|late|late|late|late|late|new|late|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure CalculatedAfter_FailedRun_Temporary()
    begin
        Temporary('calculated after', 'failed run', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure CalculatedAfter_FailedRename_Temporary()
    begin
        Temporary('calculated after', 'failed rename', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure CalculatedAfter_RecordRefRoundTrip_Temporary()
    begin
        Temporary('calculated after', 'recordref', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure FilledTwice_NoStep_Temporary()
    begin
        Temporary('filled twice', '', 'late|-|new|late|late|new/3|-|late|-|late|late|-|new|late|late|new/3|-|late|-|late|');
    end;

    [Test]
    procedure FilledTwice_KeyChanged_Temporary()
    begin
        Temporary('filled twice', 'key', '|-|new|new|new|/3|-|late|late|||-|new|new|new|/3|-|late|late||');
    end;

    [Test]
    procedure FilledTwice_FailedInsert_Temporary()
    begin
        Temporary('filled twice', 'failed insert', '|-|new|new|new|/3|-|late|late|||-|new|new|new|/3|-|late|late||');
    end;

    [Test]
    procedure FilledTwice_FailedRun_Temporary()
    begin
        Temporary('filled twice', 'failed run', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure FilledTwice_FailedRename_Temporary()
    begin
        Temporary('filled twice', 'failed rename', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure FilledTwice_RecordRefRoundTrip_Temporary()
    begin
        Temporary('filled twice', 'recordref', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure FilledTwice_KeySame_Temporary()
    begin
        Temporary('filled twice', 'key same', 'late|-|new|late|late|new/3|-|late|-|late|late|-|new|late|late|new/3|-|late|-|late|');
    end;

    [Test]
    procedure FilledTwice_OtherField_Temporary()
    begin
        Temporary('filled twice', 'info', 'late|-|new|late|late|new/3|-|late|-|late|late|-|new|late|late|new/3|-|late|-|late|');
    end;

    [Test]
    procedure InsertedEmpty_KeySame()
    begin
        Stored('inserted', 'key same', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedEmpty_KeyOnly()
    begin
        Stored('inserted', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedEmpty_OtherField()
    begin
        Stored('inserted', 'info', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Modified_NoStep()
    begin
        Stored('modified', '', 'late|late|new|late|new|new/3|new|late|late|late|late|late|new|late|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Modified_KeyChanged()
    begin
        Stored('modified', 'key', 'late|late|new|late|new|new/3|new|late|late|late|late|late|new|late|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Modified_FailedInsert()
    begin
        Stored('modified', 'failed insert', 'late|late|new|late|new|new/3|new|late|late|late|late|late|new|late|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Modified_FailedRun()
    begin
        Stored('modified', 'failed run', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Modified_FailedRename()
    begin
        Stored('modified', 'failed rename', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Modified_RecordRefRoundTrip()
    begin
        Stored('modified', 'recordref', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Modified_KeySame()
    begin
        Stored('modified', 'key same', 'late|late|new|late|new|new/3|new|late|late|late|late|late|new|late|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Modified_KeyOnly()
    begin
        Stored('modified', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Modified_OtherField()
    begin
        Stored('modified', 'info', 'late|late|new|late|new|new/3|new|late|late|late|late|late|new|late|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ModifiedFilled_NoStep()
    begin
        Stored('modified filled', '', 'late|late|new|late|old|new/3|new|late|late|late|late|late|new|late|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ModifiedFilled_KeyChanged()
    begin
        Stored('modified filled', 'key', 'late|late|new|late|old|new/3|new|late|late|late|late|late|new|late|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ModifiedFilled_FailedInsert()
    begin
        Stored('modified filled', 'failed insert', 'late|late|new|late|old|new/3|new|late|late|late|late|late|new|late|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ModifiedFilled_FailedRun()
    begin
        Stored('modified filled', 'failed run', 'new|new|new|new|old|new/3|new|late|late|late|new|new|new|new|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ModifiedFilled_FailedRename()
    begin
        Stored('modified filled', 'failed rename', 'new|new|new|new|old|new/3|new|late|late|late|new|new|new|new|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ModifiedFilled_RecordRefRoundTrip()
    begin
        Stored('modified filled', 'recordref', 'new|new|new|new|old|new/3|new|late|late|late|new|new|new|new|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ModifiedFilled_KeySame()
    begin
        Stored('modified filled', 'key same', 'late|late|new|late|old|new/3|new|late|late|late|late|late|new|late|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ModifiedFilled_KeyOnly()
    begin
        Stored('modified filled', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ModifiedFilled_OtherField()
    begin
        Stored('modified filled', 'info', 'late|late|new|late|old|new/3|new|late|late|late|late|late|new|late|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Got_NoStep()
    begin
        Stored('got', '', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Got_KeyChanged()
    begin
        Stored('got', 'key', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Got_FailedInsert()
    begin
        Stored('got', 'failed insert', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Got_FailedRun()
    begin
        Stored('got', 'failed run', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Got_FailedRename()
    begin
        Stored('got', 'failed rename', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Got_RecordRefRoundTrip()
    begin
        Stored('got', 'recordref', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Got_KeySame()
    begin
        Stored('got', 'key same', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Got_KeyOnly()
    begin
        Stored('got', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Got_OtherField()
    begin
        Stored('got', 'info', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure GotUnloaded_NoStep()
    begin
        Stored('got unloaded', '', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure GotUnloaded_KeyChanged()
    begin
        Stored('got unloaded', 'key', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure GotUnloaded_FailedInsert()
    begin
        Stored('got unloaded', 'failed insert', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure GotUnloaded_FailedRun()
    begin
        Stored('got unloaded', 'failed run', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure GotUnloaded_FailedRename()
    begin
        Stored('got unloaded', 'failed rename', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure GotUnloaded_RecordRefRoundTrip()
    begin
        Stored('got unloaded', 'recordref', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure GotUnloaded_KeySame()
    begin
        Stored('got unloaded', 'key same', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure GotUnloaded_KeyOnly()
    begin
        Stored('got unloaded', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure GotUnloaded_OtherField()
    begin
        Stored('got unloaded', 'info', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ContentFilled_NoStep()
    begin
        Stored('content filled', '', 'late|late|new|late|old|new/3|new|late|late|late|late|late|new|late|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ContentFilled_KeyChanged()
    begin
        Stored('content filled', 'key', 'late|late|new|late|old|new/3|new|late|late|late|late|late|new|late|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ContentFilled_FailedInsert()
    begin
        Stored('content filled', 'failed insert', 'late|late|new|late|old|new/3|new|late|late|late|late|late|new|late|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ContentFilled_FailedRun()
    begin
        Stored('content filled', 'failed run', 'new|new|new|new|old|new/3|new|late|late|late|new|new|new|new|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ContentFilled_FailedRename()
    begin
        Stored('content filled', 'failed rename', 'new|new|new|new|old|new/3|new|late|late|late|new|new|new|new|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ContentFilled_RecordRefRoundTrip()
    begin
        Stored('content filled', 'recordref', 'new|new|new|new|old|new/3|new|late|late|late|new|new|new|new|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ContentFilled_KeySame()
    begin
        Stored('content filled', 'key same', 'late|late|new|late|old|new/3|new|late|late|late|late|late|new|late|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ContentFilled_KeyOnly()
    begin
        Stored('content filled', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ContentFilled_OtherField()
    begin
        Stored('content filled', 'info', 'late|late|new|late|old|new/3|new|late|late|late|late|late|new|late|old|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Cleared_NoStep()
    begin
        Stored('cleared', '', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Cleared_KeyChanged()
    begin
        Stored('cleared', 'key', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Cleared_FailedInsert()
    begin
        Stored('cleared', 'failed insert', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Cleared_FailedRun()
    begin
        Stored('cleared', 'failed run', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Cleared_FailedRename()
    begin
        Stored('cleared', 'failed rename', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Cleared_RecordRefRoundTrip()
    begin
        Stored('cleared', 'recordref', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Cleared_KeySame()
    begin
        Stored('cleared', 'key same', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Cleared_KeyOnly()
    begin
        Stored('cleared', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Cleared_OtherField()
    begin
        Stored('cleared', 'info', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure MovedFirst_NoStep()
    begin
        Stored('moved first', '', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure MovedFirst_KeyChanged()
    begin
        Stored('moved first', 'key', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure MovedFirst_FailedInsert()
    begin
        Stored('moved first', 'failed insert', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure MovedFirst_FailedRun()
    begin
        Stored('moved first', 'failed run', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure MovedFirst_FailedRename()
    begin
        Stored('moved first', 'failed rename', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure MovedFirst_RecordRefRoundTrip()
    begin
        Stored('moved first', 'recordref', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure MovedFirst_KeySame()
    begin
        Stored('moved first', 'key same', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure MovedFirst_KeyOnly()
    begin
        Stored('moved first', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure MovedFirst_OtherField()
    begin
        Stored('moved first', 'info', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirst_NoStep()
    begin
        Stored('run first', '', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirst_KeyChanged()
    begin
        Stored('run first', 'key', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirst_FailedInsert()
    begin
        Stored('run first', 'failed insert', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirst_FailedRun()
    begin
        Stored('run first', 'failed run', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirst_FailedRename()
    begin
        Stored('run first', 'failed rename', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirst_RecordRefRoundTrip()
    begin
        Stored('run first', 'recordref', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirst_KeySame()
    begin
        Stored('run first', 'key same', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirst_KeyOnly()
    begin
        Stored('run first', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirst_OtherField()
    begin
        Stored('run first', 'info', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirstEmpty_NoStep()
    begin
        Stored('run first empty', '', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirstEmpty_KeyChanged()
    begin
        Stored('run first empty', 'key', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirstEmpty_FailedInsert()
    begin
        Stored('run first empty', 'failed insert', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirstEmpty_FailedRun()
    begin
        Stored('run first empty', 'failed run', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirstEmpty_FailedRename()
    begin
        Stored('run first empty', 'failed rename', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirstEmpty_RecordRefRoundTrip()
    begin
        Stored('run first empty', 'recordref', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirstEmpty_KeySame()
    begin
        Stored('run first empty', 'key same', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirstEmpty_KeyOnly()
    begin
        Stored('run first empty', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirstEmpty_OtherField()
    begin
        Stored('run first empty', 'info', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure CalculatedFirst_NoStep()
    begin
        Stored('calculated first', '', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure CalculatedFirst_KeyChanged()
    begin
        Stored('calculated first', 'key', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure CalculatedFirst_FailedInsert()
    begin
        Stored('calculated first', 'failed insert', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure CalculatedFirst_FailedRun()
    begin
        Stored('calculated first', 'failed run', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure CalculatedFirst_FailedRename()
    begin
        Stored('calculated first', 'failed rename', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure CalculatedFirst_RecordRefRoundTrip()
    begin
        Stored('calculated first', 'recordref', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure CalculatedFirst_KeySame()
    begin
        Stored('calculated first', 'key same', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure CalculatedFirst_KeyOnly()
    begin
        Stored('calculated first', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure CalculatedFirst_OtherField()
    begin
        Stored('calculated first', 'info', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure CalculatedAfter_NoStep()
    begin
        Stored('calculated after', '', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure CalculatedAfter_KeyChanged()
    begin
        Stored('calculated after', 'key', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure CalculatedAfter_FailedInsert()
    begin
        Stored('calculated after', 'failed insert', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure CalculatedAfter_FailedRun()
    begin
        Stored('calculated after', 'failed run', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure CalculatedAfter_FailedRename()
    begin
        Stored('calculated after', 'failed rename', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure CalculatedAfter_RecordRefRoundTrip()
    begin
        Stored('calculated after', 'recordref', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure CalculatedAfter_KeySame()
    begin
        Stored('calculated after', 'key same', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure CalculatedAfter_KeyOnly()
    begin
        Stored('calculated after', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure CalculatedAfter_OtherField()
    begin
        Stored('calculated after', 'info', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure FilledTwice_NoStep()
    begin
        Stored('filled twice', '', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure FilledTwice_KeyChanged()
    begin
        Stored('filled twice', 'key', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure FilledTwice_FailedInsert()
    begin
        Stored('filled twice', 'failed insert', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure FilledTwice_FailedRun()
    begin
        Stored('filled twice', 'failed run', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure FilledTwice_FailedRename()
    begin
        Stored('filled twice', 'failed rename', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure FilledTwice_RecordRefRoundTrip()
    begin
        Stored('filled twice', 'recordref', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure FilledTwice_KeySame()
    begin
        Stored('filled twice', 'key same', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure FilledTwice_KeyOnly()
    begin
        Stored('filled twice', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure FilledTwice_OtherField()
    begin
        Stored('filled twice', 'info', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedSecond_NoStep()
    begin
        Stored('inserted second', '', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedSecond_KeyChanged()
    begin
        Stored('inserted second', 'key', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedSecond_FailedInsert()
    begin
        Stored('inserted second', 'failed insert', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedSecond_FailedRun()
    begin
        Stored('inserted second', 'failed run', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedSecond_FailedRename()
    begin
        Stored('inserted second', 'failed rename', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedSecond_RecordRefRoundTrip()
    begin
        Stored('inserted second', 'recordref', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedSecond_KeySame()
    begin
        Stored('inserted second', 'key same', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedSecond_KeyOnly()
    begin
        Stored('inserted second', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedSecond_OtherField()
    begin
        Stored('inserted second', 'info', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure TwoEmptyRows_NoStep()
    begin
        Stored('two empty rows', '', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure TwoEmptyRows_KeyChanged()
    begin
        Stored('two empty rows', 'key', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure TwoEmptyRows_FailedInsert()
    begin
        Stored('two empty rows', 'failed insert', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure TwoEmptyRows_FailedRun()
    begin
        Stored('two empty rows', 'failed run', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure TwoEmptyRows_FailedRename()
    begin
        Stored('two empty rows', 'failed rename', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure TwoEmptyRows_RecordRefRoundTrip()
    begin
        Stored('two empty rows', 'recordref', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure TwoEmptyRows_KeySame()
    begin
        Stored('two empty rows', 'key same', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure TwoEmptyRows_KeyOnly()
    begin
        Stored('two empty rows', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure TwoEmptyRows_OtherField()
    begin
        Stored('two empty rows', 'info', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ModifiedEmpty_NoStep_Temporary()
    begin
        Temporary('modified empty', '', 'late|-|new|late|late|new/3|-|late|-|late|late|-|new|late|late|new/3|-|late|-|late|');
    end;

    [Test]
    procedure ModifiedEmpty_KeyChanged_Temporary()
    begin
        Temporary('modified empty', 'key', '|-|new|new|new|/3|-|late|late|||-|new|new|new|/3|-|late|late||');
    end;

    [Test]
    procedure ModifiedEmpty_FailedInsert_Temporary()
    begin
        Temporary('modified empty', 'failed insert', '|-|new|new|new|/3|-|late|late|||-|new|new|new|/3|-|late|late||');
    end;

    [Test]
    procedure ModifiedEmpty_FailedRun_Temporary()
    begin
        Temporary('modified empty', 'failed run', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ModifiedEmpty_FailedRename_Temporary()
    begin
        Temporary('modified empty', 'failed rename', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ModifiedEmpty_RecordRefRoundTrip_Temporary()
    begin
        Temporary('modified empty', 'recordref', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ModifiedEmpty_KeySame_Temporary()
    begin
        Temporary('modified empty', 'key same', 'late|-|new|late|late|new/3|-|late|-|late|late|-|new|late|late|new/3|-|late|-|late|');
    end;

    [Test]
    procedure ModifiedEmpty_OtherField_Temporary()
    begin
        Temporary('modified empty', 'info', 'late|-|new|late|late|new/3|-|late|-|late|late|-|new|late|late|new/3|-|late|-|late|');
    end;

    [Test]
    procedure NotFilled_NoStep_Temporary()
    begin
        Temporary('not filled', '', 'late|-||late|late|-/0|-|late|-|late|late|-||late|late|-/0|-|late|-|late|');
    end;

    [Test]
    procedure NotFilled_FailedRun_Temporary()
    begin
        Temporary('not filled', 'failed run', '-|-|||-|-/0|-|late|late|late|-|-|||-|-/0|-|late|late|late|');
    end;

    [Test]
    procedure NotFilled_FailedRename_Temporary()
    begin
        Temporary('not filled', 'failed rename', '-|-|||-|-/0|-|late|late|late|-|-|||-|-/0|-|late|late|late|');
    end;

    [Test]
    procedure NotFilled_RecordRefRoundTrip_Temporary()
    begin
        Temporary('not filled', 'recordref', '-|-|||-|-/0|-|late|late|late|-|-|||-|-/0|-|late|late|late|');
    end;

    [Test]
    procedure NotFilled_KeySame_Temporary()
    begin
        Temporary('not filled', 'key same', 'late|-||late|late|-/0|-|late|-|late|late|-||late|late|-/0|-|late|-|late|');
    end;

    [Test]
    procedure NotFilled_OtherField_Temporary()
    begin
        Temporary('not filled', 'info', 'late|-||late|late|-/0|-|late|-|late|late|-||late|late|-/0|-|late|-|late|');
    end;

    [Test]
    procedure NotFilledNoRow_NoStep_Temporary()
    begin
        Temporary('not filled no row', '', 'late|late||late|-|-/0|-|late|late|late|late|late||late|-|-/0|-|late|late|late|');
    end;

    [Test]
    procedure NotFilledNoRow_KeyChanged_Temporary()
    begin
        Temporary('not filled no row', 'key', 'late|late||late|-|-/0|-|late|late|late|late|late||late|-|-/0|-|late|late|late|');
    end;

    [Test]
    procedure NotFilledNoRow_FailedInsert_Temporary()
    begin
        Temporary('not filled no row', 'failed insert', 'late|late||late|-|-/0|-|late|late|late|late|late||late|-|-/0|-|late|late|late|');
    end;

    [Test]
    procedure NotFilledNoRow_FailedRun_Temporary()
    begin
        Temporary('not filled no row', 'failed run', '-|-|||-|-/0|-|late|late|late|-|-|||-|-/0|-|late|late|late|');
    end;

    [Test]
    procedure NotFilledNoRow_FailedRename_Temporary()
    begin
        Temporary('not filled no row', 'failed rename', '-|-|||-|-/0|-|late|late|late|-|-|||-|-/0|-|late|late|late|');
    end;

    [Test]
    procedure NotFilledNoRow_RecordRefRoundTrip_Temporary()
    begin
        Temporary('not filled no row', 'recordref', '-|-|||-|-/0|-|late|late|late|-|-|||-|-/0|-|late|late|late|');
    end;

    [Test]
    procedure NotFilledNoRow_KeySame_Temporary()
    begin
        Temporary('not filled no row', 'key same', 'late|late||late|-|-/0|-|late|late|late|late|late||late|-|-/0|-|late|late|late|');
    end;

    [Test]
    procedure NotFilledNoRow_KeyOnly_Temporary()
    begin
        Temporary('not filled no row', 'key only', 'late|late||late|-|-/0|-|late|late|late|late|late||late|-|-/0|-|late|late|late|');
    end;

    [Test]
    procedure NotFilledNoRow_OtherField_Temporary()
    begin
        Temporary('not filled no row', 'info', 'late|late||late|-|-/0|-|late|late|late|late|late||late|-|-/0|-|late|late|late|');
    end;

    [Test]
    procedure Init_NoStep_Temporary()
    begin
        Temporary('init', '', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Init_KeyChanged_Temporary()
    begin
        Temporary('init', 'key', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Init_FailedInsert_Temporary()
    begin
        Temporary('init', 'failed insert', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Init_FailedRun_Temporary()
    begin
        Temporary('init', 'failed run', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Init_FailedRename_Temporary()
    begin
        Temporary('init', 'failed rename', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Init_RecordRefRoundTrip_Temporary()
    begin
        Temporary('init', 'recordref', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Init_KeySame_Temporary()
    begin
        Temporary('init', 'key same', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Init_KeyOnly_Temporary()
    begin
        Temporary('init', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Init_OtherField_Temporary()
    begin
        Temporary('init', 'info', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedAgain_NoStep_Temporary()
    begin
        Temporary('inserted again', '', 'late|-|new|late|late|new/3|-|late|-|late|late|-|new|late|late|new/3|-|late|-|late|');
    end;

    [Test]
    procedure InsertedAgain_KeyChanged_Temporary()
    begin
        Temporary('inserted again', 'key', '|-|new|new|new|/3|-|late|late|||-|new|new|new|/3|-|late|late||');
    end;

    [Test]
    procedure InsertedAgain_FailedInsert_Temporary()
    begin
        Temporary('inserted again', 'failed insert', '|-|new|new|new|/3|-|late|late|||-|new|new|new|/3|-|late|late||');
    end;

    [Test]
    procedure InsertedAgain_FailedRun_Temporary()
    begin
        Temporary('inserted again', 'failed run', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedAgain_FailedRename_Temporary()
    begin
        Temporary('inserted again', 'failed rename', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedAgain_RecordRefRoundTrip_Temporary()
    begin
        Temporary('inserted again', 'recordref', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedAgain_KeySame_Temporary()
    begin
        Temporary('inserted again', 'key same', 'late|-|new|late|late|new/3|-|late|-|late|late|-|new|late|late|new/3|-|late|-|late|');
    end;

    [Test]
    procedure InsertedAgain_OtherField_Temporary()
    begin
        Temporary('inserted again', 'info', 'late|-|new|late|late|new/3|-|late|-|late|late|-|new|late|late|new/3|-|late|-|late|');
    end;

    [Test]
    procedure Renamed_NoStep_Temporary()
    begin
        Temporary('renamed', '', 'late|late||late|new|-/0|-|late|late|late|late|late||late|new|-/0|-|late|late|late|');
    end;

    [Test]
    procedure Renamed_KeyChanged_Temporary()
    begin
        Temporary('renamed', 'key', 'late|late||late|new|-/0|-|late|late|late|late|late||late|new|-/0|-|late|late|late|');
    end;

    [Test]
    procedure Renamed_FailedInsert_Temporary()
    begin
        Temporary('renamed', 'failed insert', 'late|late||late|new|-/0|-|late|late|late|late|late||late|new|-/0|-|late|late|late|');
    end;

    [Test]
    procedure Renamed_FailedRun_Temporary()
    begin
        Temporary('renamed', 'failed run', '-|-|||new|-/0|-|late|late|late|-|-|||new|-/0|-|late|late|late|');
    end;

    [Test]
    procedure Renamed_FailedRename_Temporary()
    begin
        Temporary('renamed', 'failed rename', '-|-|||new|-/0|-|late|late|late|-|-|||new|-/0|-|late|late|late|');
    end;

    [Test]
    procedure Renamed_RecordRefRoundTrip_Temporary()
    begin
        Temporary('renamed', 'recordref', '-|-|||new|-/0|-|late|late|late|-|-|||new|-/0|-|late|late|late|');
    end;

    [Test]
    procedure Renamed_KeySame_Temporary()
    begin
        Temporary('renamed', 'key same', 'late|late||late|new|-/0|-|late|late|late|late|late||late|new|-/0|-|late|late|late|');
    end;

    [Test]
    procedure Renamed_KeyOnly_Temporary()
    begin
        Temporary('renamed', 'key only', 'late|late||late|-|-/0|-|late|late|late|late|late||late|-|-/0|-|late|late|late|');
    end;

    [Test]
    procedure Renamed_OtherField_Temporary()
    begin
        Temporary('renamed', 'info', 'late|late||late|new|-/0|-|late|late|late|late|late||late|new|-/0|-|late|late|late|');
    end;

    [Test]
    procedure RenamedEmpty_KeyOnly_Temporary()
    begin
        Temporary('renamed empty', 'key only', '|-|new|new|-|/3|-|late|late|||-|new|new|-|/3|-|late|late||');
    end;

    [Test]
    procedure Copied_NoStep_Temporary()
    begin
        Temporary('copied', '', 'late|late|new|late|new|new/3|new|late|late|late|late|late|new|late|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Copied_KeyChanged_Temporary()
    begin
        Temporary('copied', 'key', 'late|late|new|late|new|new/3|new|late|late|late|late|late|new|late|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Copied_FailedInsert_Temporary()
    begin
        Temporary('copied', 'failed insert', 'late|late|new|late|new|new/3|new|late|late|late|late|late|new|late|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Copied_FailedRun_Temporary()
    begin
        Temporary('copied', 'failed run', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Copied_FailedRename_Temporary()
    begin
        Temporary('copied', 'failed rename', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Copied_RecordRefRoundTrip_Temporary()
    begin
        Temporary('copied', 'recordref', 'new|new|new|new|new|new/3|new|late|late|late|new|new|new|new|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Copied_KeySame_Temporary()
    begin
        Temporary('copied', 'key same', 'late|late|new|late|new|new/3|new|late|late|late|late|late|new|late|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Copied_KeyOnly_Temporary()
    begin
        Temporary('copied', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Copied_OtherField_Temporary()
    begin
        Temporary('copied', 'info', 'late|late|new|late|new|new/3|new|late|late|late|late|late|new|late|new|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWrites_NoStep_Temporary()
    begin
        Temporary('run that writes', '', 'late|late|new|late|run|new/3|new|late|late|late|late|late|new|late|run|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWrites_KeyChanged_Temporary()
    begin
        Temporary('run that writes', 'key', 'late|late|new|late|run|new/3|new|late|late|late|late|late|new|late|run|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWrites_FailedInsert_Temporary()
    begin
        Temporary('run that writes', 'failed insert', 'late|late|new|late|run|new/3|new|late|late|late|late|late|new|late|run|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWrites_FailedRun_Temporary()
    begin
        Temporary('run that writes', 'failed run', 'new|new|new|new|run|new/3|new|late|late|late|new|new|new|new|run|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWrites_FailedRename_Temporary()
    begin
        Temporary('run that writes', 'failed rename', 'new|new|new|new|run|new/3|new|late|late|late|new|new|new|new|run|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWrites_RecordRefRoundTrip_Temporary()
    begin
        Temporary('run that writes', 'recordref', 'new|new|new|new|run|new/3|new|late|late|late|new|new|new|new|run|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWrites_KeySame_Temporary()
    begin
        Temporary('run that writes', 'key same', 'late|late|new|late|run|new/3|new|late|late|late|late|late|new|late|run|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWrites_OtherField_Temporary()
    begin
        Temporary('run that writes', 'info', 'late|late|new|late|run|new/3|new|late|late|late|late|late|new|late|run|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWritesNoRow_NoStep_Temporary()
    begin
        Temporary('run that writes no row', '', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWritesNoRow_KeyChanged_Temporary()
    begin
        Temporary('run that writes no row', 'key', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWritesNoRow_FailedInsert_Temporary()
    begin
        Temporary('run that writes no row', 'failed insert', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWritesNoRow_FailedRun_Temporary()
    begin
        Temporary('run that writes no row', 'failed run', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWritesNoRow_FailedRename_Temporary()
    begin
        Temporary('run that writes no row', 'failed rename', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWritesNoRow_RecordRefRoundTrip_Temporary()
    begin
        Temporary('run that writes no row', 'recordref', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWritesNoRow_KeySame_Temporary()
    begin
        Temporary('run that writes no row', 'key same', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWritesNoRow_KeyOnly_Temporary()
    begin
        Temporary('run that writes no row', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWritesNoRow_OtherField_Temporary()
    begin
        Temporary('run that writes no row', 'info', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Longer_NoStep_Temporary()
    begin
        Temporary('longer', '', 'lateer value|-|longer value|lateer value|lateer value|longer value/12|-|lateer value|-|lateer value|lateer value|-|longer value|lateer value|lateer value|longer value/12|-|lateer value|-|lateer value|');
    end;

    [Test]
    procedure Longer_KeyChanged_Temporary()
    begin
        Temporary('longer', 'key', '|-|longer value|longer value|longer value|/12|-|late|late|||-|longer value|longer value|longer value|/12|-|late|late||');
    end;

    [Test]
    procedure Longer_FailedInsert_Temporary()
    begin
        Temporary('longer', 'failed insert', '|-|longer value|longer value|longer value|/12|-|late|late|||-|longer value|longer value|longer value|/12|-|late|late||');
    end;

    [Test]
    procedure Longer_FailedRun_Temporary()
    begin
        Temporary('longer', 'failed run', 'longer value|longer value|longer value|longer value|longer value|longer value/12|longer value|lateer value|lateer value|lateer value|longer value|longer value|longer value|longer value|longer value|longer value/12|longer value|lateer value|lateer value|lateer value|');
    end;

    [Test]
    procedure Longer_FailedRename_Temporary()
    begin
        Temporary('longer', 'failed rename', 'longer value|longer value|longer value|longer value|longer value|longer value/12|longer value|lateer value|lateer value|lateer value|longer value|longer value|longer value|longer value|longer value|longer value/12|longer value|lateer value|lateer value|lateer value|');
    end;

    [Test]
    procedure Longer_RecordRefRoundTrip_Temporary()
    begin
        Temporary('longer', 'recordref', 'longer value|longer value|longer value|longer value|longer value|longer value/12|longer value|lateer value|lateer value|lateer value|longer value|longer value|longer value|longer value|longer value|longer value/12|longer value|lateer value|lateer value|lateer value|');
    end;

    [Test]
    procedure Longer_KeySame_Temporary()
    begin
        Temporary('longer', 'key same', 'lateer value|-|longer value|lateer value|lateer value|longer value/12|-|lateer value|-|lateer value|lateer value|-|longer value|lateer value|lateer value|longer value/12|-|lateer value|-|lateer value|');
    end;

    [Test]
    procedure Longer_OtherField_Temporary()
    begin
        Temporary('longer', 'info', 'lateer value|-|longer value|lateer value|lateer value|longer value/12|-|lateer value|-|lateer value|lateer value|-|longer value|lateer value|lateer value|longer value/12|-|lateer value|-|lateer value|');
    end;

    [Test]
    procedure ModifiedEmpty_NoStep()
    begin
        Stored('modified empty', '', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ModifiedEmpty_KeyChanged()
    begin
        Stored('modified empty', 'key', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ModifiedEmpty_FailedInsert()
    begin
        Stored('modified empty', 'failed insert', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ModifiedEmpty_FailedRun()
    begin
        Stored('modified empty', 'failed run', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ModifiedEmpty_FailedRename()
    begin
        Stored('modified empty', 'failed rename', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ModifiedEmpty_RecordRefRoundTrip()
    begin
        Stored('modified empty', 'recordref', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ModifiedEmpty_KeySame()
    begin
        Stored('modified empty', 'key same', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ModifiedEmpty_KeyOnly()
    begin
        Stored('modified empty', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ModifiedEmpty_OtherField()
    begin
        Stored('modified empty', 'info', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ModifiedByOther_NoStep()
    begin
        Stored('modified by other', '', 'late|late|new|late|other|new/3|new|late|late|late|late|late|new|late|other|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ModifiedByOther_KeyChanged()
    begin
        Stored('modified by other', 'key', 'late|late|new|late|other|new/3|new|late|late|late|late|late|new|late|other|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ModifiedByOther_FailedInsert()
    begin
        Stored('modified by other', 'failed insert', 'late|late|new|late|other|new/3|new|late|late|late|late|late|new|late|other|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ModifiedByOther_FailedRun()
    begin
        Stored('modified by other', 'failed run', 'new|new|new|new|other|new/3|new|late|late|late|new|new|new|new|other|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ModifiedByOther_RecordRefRoundTrip()
    begin
        Stored('modified by other', 'recordref', 'new|new|new|new|other|new/3|new|late|late|late|new|new|new|new|other|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ModifiedByOther_KeySame()
    begin
        Stored('modified by other', 'key same', 'late|late|new|late|other|new/3|new|late|late|late|late|late|new|late|other|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ModifiedByOther_KeyOnly()
    begin
        Stored('modified by other', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure ModifiedByOther_OtherField()
    begin
        Stored('modified by other', 'info', 'late|late|new|late|other|new/3|new|late|late|late|late|late|new|late|other|new/3|new|late|late|late|');
    end;

    [Test]
    procedure NotFilled_NoStep()
    begin
        Stored('not filled', '', 'late|late||late|late|-/0|-|late|late|late|late|late||late|late|-/0|-|late|late|late|');
    end;

    [Test]
    procedure NotFilled_KeyChanged()
    begin
        Stored('not filled', 'key', 'late|late||late|late|-/0|-|late|late|late|late|late||late|late|-/0|-|late|late|late|');
    end;

    [Test]
    procedure NotFilled_FailedInsert()
    begin
        Stored('not filled', 'failed insert', 'late|late||late|late|-/0|-|late|late|late|late|late||late|late|-/0|-|late|late|late|');
    end;

    [Test]
    procedure NotFilled_FailedRun()
    begin
        Stored('not filled', 'failed run', '-|-|||late|-/0|-|late|late|late|-|-|||late|-/0|-|late|late|late|');
    end;

    [Test]
    procedure NotFilled_FailedRename()
    begin
        Stored('not filled', 'failed rename', '-|-|||late|-/0|-|late|late|late|-|-|||late|-/0|-|late|late|late|');
    end;

    [Test]
    procedure NotFilled_RecordRefRoundTrip()
    begin
        Stored('not filled', 'recordref', '-|-|||late|-/0|-|late|late|late|-|-|||late|-/0|-|late|late|late|');
    end;

    [Test]
    procedure NotFilled_KeySame()
    begin
        Stored('not filled', 'key same', 'late|late||late|late|-/0|-|late|late|late|late|late||late|late|-/0|-|late|late|late|');
    end;

    [Test]
    procedure NotFilled_KeyOnly()
    begin
        Stored('not filled', 'key only', 'late|late||late|-|-/0|-|late|late|late|late|late||late|-|-/0|-|late|late|late|');
    end;

    [Test]
    procedure NotFilled_OtherField()
    begin
        Stored('not filled', 'info', 'late|late||late|late|-/0|-|late|late|late|late|late||late|late|-/0|-|late|late|late|');
    end;

    [Test]
    procedure NotFilledNoRow_NoStep()
    begin
        Stored('not filled no row', '', 'late|late||late|-|-/0|-|late|late|late|late|late||late|-|-/0|-|late|late|late|');
    end;

    [Test]
    procedure NotFilledNoRow_KeyChanged()
    begin
        Stored('not filled no row', 'key', 'late|late||late|-|-/0|-|late|late|late|late|late||late|-|-/0|-|late|late|late|');
    end;

    [Test]
    procedure NotFilledNoRow_FailedInsert()
    begin
        Stored('not filled no row', 'failed insert', 'late|late||late|late|-/0|-|late|late|late|late|late||late|late|-/0|-|late|late|late|');
    end;

    [Test]
    procedure NotFilledNoRow_FailedRun()
    begin
        Stored('not filled no row', 'failed run', '-|-|||-|-/0|-|late|late|late|-|-|||-|-/0|-|late|late|late|');
    end;

    [Test]
    procedure NotFilledNoRow_FailedRename()
    begin
        Stored('not filled no row', 'failed rename', '-|-|||-|-/0|-|late|late|late|-|-|||-|-/0|-|late|late|late|');
    end;

    [Test]
    procedure NotFilledNoRow_RecordRefRoundTrip()
    begin
        Stored('not filled no row', 'recordref', '-|-|||-|-/0|-|late|late|late|-|-|||-|-/0|-|late|late|late|');
    end;

    [Test]
    procedure NotFilledNoRow_KeySame()
    begin
        Stored('not filled no row', 'key same', 'late|late||late|-|-/0|-|late|late|late|late|late||late|-|-/0|-|late|late|late|');
    end;

    [Test]
    procedure NotFilledNoRow_KeyOnly()
    begin
        Stored('not filled no row', 'key only', 'late|late||late|-|-/0|-|late|late|late|late|late||late|-|-/0|-|late|late|late|');
    end;

    [Test]
    procedure NotFilledNoRow_OtherField()
    begin
        Stored('not filled no row', 'info', 'late|late||late|-|-/0|-|late|late|late|late|late||late|-|-/0|-|late|late|late|');
    end;

    [Test]
    procedure Init_NoStep()
    begin
        Stored('init', '', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Init_KeyChanged()
    begin
        Stored('init', 'key', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Init_FailedInsert()
    begin
        Stored('init', 'failed insert', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Init_FailedRun()
    begin
        Stored('init', 'failed run', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Init_FailedRename()
    begin
        Stored('init', 'failed rename', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Init_RecordRefRoundTrip()
    begin
        Stored('init', 'recordref', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Init_KeySame()
    begin
        Stored('init', 'key same', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Init_KeyOnly()
    begin
        Stored('init', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Init_OtherField()
    begin
        Stored('init', 'info', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedAgain_NoStep()
    begin
        Stored('inserted again', '', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedAgain_KeyChanged()
    begin
        Stored('inserted again', 'key', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedAgain_FailedInsert()
    begin
        Stored('inserted again', 'failed insert', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedAgain_FailedRun()
    begin
        Stored('inserted again', 'failed run', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedAgain_FailedRename()
    begin
        Stored('inserted again', 'failed rename', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedAgain_RecordRefRoundTrip()
    begin
        Stored('inserted again', 'recordref', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedAgain_KeySame()
    begin
        Stored('inserted again', 'key same', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedAgain_KeyOnly()
    begin
        Stored('inserted again', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure InsertedAgain_OtherField()
    begin
        Stored('inserted again', 'info', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Renamed_NoStep()
    begin
        Stored('renamed', '', 'late|late||late|new|-/0|-|late|late|late|late|late||late|new|-/0|-|late|late|late|');
    end;

    [Test]
    procedure Renamed_KeyChanged()
    begin
        Stored('renamed', 'key', 'late|late||late|new|-/0|-|late|late|late|late|late||late|new|-/0|-|late|late|late|');
    end;

    [Test]
    procedure Renamed_FailedInsert()
    begin
        Stored('renamed', 'failed insert', 'late|late||late|new|-/0|-|late|late|late|late|late||late|new|-/0|-|late|late|late|');
    end;

    [Test]
    procedure Renamed_FailedRun()
    begin
        Stored('renamed', 'failed run', '-|-|||new|-/0|-|late|late|late|-|-|||new|-/0|-|late|late|late|');
    end;

    [Test]
    procedure Renamed_FailedRename()
    begin
        Stored('renamed', 'failed rename', '-|-|||new|-/0|-|late|late|late|-|-|||new|-/0|-|late|late|late|');
    end;

    [Test]
    procedure Renamed_RecordRefRoundTrip()
    begin
        Stored('renamed', 'recordref', '-|-|||new|-/0|-|late|late|late|-|-|||new|-/0|-|late|late|late|');
    end;

    [Test]
    procedure Renamed_KeySame()
    begin
        Stored('renamed', 'key same', 'late|late||late|new|-/0|-|late|late|late|late|late||late|new|-/0|-|late|late|late|');
    end;

    [Test]
    procedure Renamed_KeyOnly()
    begin
        Stored('renamed', 'key only', 'late|late||late|-|-/0|-|late|late|late|late|late||late|-|-/0|-|late|late|late|');
    end;

    [Test]
    procedure Renamed_OtherField()
    begin
        Stored('renamed', 'info', 'late|late||late|new|-/0|-|late|late|late|late|late||late|new|-/0|-|late|late|late|');
    end;

    [Test]
    procedure RenamedEmpty_NoStep()
    begin
        Stored('renamed empty', '', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RenamedEmpty_KeyChanged()
    begin
        Stored('renamed empty', 'key', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RenamedEmpty_FailedInsert()
    begin
        Stored('renamed empty', 'failed insert', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RenamedEmpty_FailedRun()
    begin
        Stored('renamed empty', 'failed run', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RenamedEmpty_FailedRename()
    begin
        Stored('renamed empty', 'failed rename', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RenamedEmpty_RecordRefRoundTrip()
    begin
        Stored('renamed empty', 'recordref', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RenamedEmpty_KeySame()
    begin
        Stored('renamed empty', 'key same', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RenamedEmpty_KeyOnly()
    begin
        Stored('renamed empty', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RenamedEmpty_OtherField()
    begin
        Stored('renamed empty', 'info', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Copied_NoStep()
    begin
        Stored('copied', '', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Copied_KeyChanged()
    begin
        Stored('copied', 'key', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Copied_FailedInsert()
    begin
        Stored('copied', 'failed insert', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Copied_FailedRun()
    begin
        Stored('copied', 'failed run', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Copied_FailedRename()
    begin
        Stored('copied', 'failed rename', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Copied_RecordRefRoundTrip()
    begin
        Stored('copied', 'recordref', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Copied_KeySame()
    begin
        Stored('copied', 'key same', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Copied_KeyOnly()
    begin
        Stored('copied', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Copied_OtherField()
    begin
        Stored('copied', 'info', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWrites_NoStep()
    begin
        Stored('run that writes', '', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWrites_KeyChanged()
    begin
        Stored('run that writes', 'key', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWrites_FailedInsert()
    begin
        Stored('run that writes', 'failed insert', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWrites_FailedRun()
    begin
        Stored('run that writes', 'failed run', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWrites_FailedRename()
    begin
        Stored('run that writes', 'failed rename', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWrites_RecordRefRoundTrip()
    begin
        Stored('run that writes', 'recordref', 'new|new|new|new|late|new/3|new|late|late|late|new|new|new|new|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWrites_KeySame()
    begin
        Stored('run that writes', 'key same', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWrites_KeyOnly()
    begin
        Stored('run that writes', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWrites_OtherField()
    begin
        Stored('run that writes', 'info', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWritesNoRow_NoStep()
    begin
        Stored('run that writes no row', '', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWritesNoRow_KeyChanged()
    begin
        Stored('run that writes no row', 'key', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWritesNoRow_FailedInsert()
    begin
        Stored('run that writes no row', 'failed insert', 'late|late|new|late|late|new/3|new|late|late|late|late|late|new|late|late|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWritesNoRow_FailedRun()
    begin
        Stored('run that writes no row', 'failed run', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWritesNoRow_FailedRename()
    begin
        Stored('run that writes no row', 'failed rename', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWritesNoRow_RecordRefRoundTrip()
    begin
        Stored('run that writes no row', 'recordref', 'new|new|new|new|-|new/3|new|late|late|late|new|new|new|new|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWritesNoRow_KeySame()
    begin
        Stored('run that writes no row', 'key same', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWritesNoRow_KeyOnly()
    begin
        Stored('run that writes no row', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWritesNoRow_OtherField()
    begin
        Stored('run that writes no row', 'info', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure Longer_NoStep()
    begin
        Stored('longer', '', 'lateer value|lateer value|longer value|lateer value|lateer value|longer value/12|longer value|lateer value|lateer value|lateer value|lateer value|lateer value|longer value|lateer value|lateer value|longer value/12|longer value|lateer value|lateer value|lateer value|');
    end;

    [Test]
    procedure Longer_KeyChanged()
    begin
        Stored('longer', 'key', 'lateer value|lateer value|longer value|lateer value|lateer value|longer value/12|longer value|lateer value|lateer value|lateer value|lateer value|lateer value|longer value|lateer value|lateer value|longer value/12|longer value|lateer value|lateer value|lateer value|');
    end;

    [Test]
    procedure Longer_FailedInsert()
    begin
        Stored('longer', 'failed insert', 'lateer value|lateer value|longer value|lateer value|lateer value|longer value/12|longer value|lateer value|lateer value|lateer value|lateer value|lateer value|longer value|lateer value|lateer value|longer value/12|longer value|lateer value|lateer value|lateer value|');
    end;

    [Test]
    procedure Longer_FailedRun()
    begin
        Stored('longer', 'failed run', 'longer value|longer value|longer value|longer value|lateer value|longer value/12|longer value|lateer value|lateer value|lateer value|longer value|longer value|longer value|longer value|lateer value|longer value/12|longer value|lateer value|lateer value|lateer value|');
    end;

    [Test]
    procedure Longer_FailedRename()
    begin
        Stored('longer', 'failed rename', 'longer value|longer value|longer value|longer value|lateer value|longer value/12|longer value|lateer value|lateer value|lateer value|longer value|longer value|longer value|longer value|lateer value|longer value/12|longer value|lateer value|lateer value|lateer value|');
    end;

    [Test]
    procedure Longer_RecordRefRoundTrip()
    begin
        Stored('longer', 'recordref', 'longer value|longer value|longer value|longer value|lateer value|longer value/12|longer value|lateer value|lateer value|lateer value|longer value|longer value|longer value|longer value|lateer value|longer value/12|longer value|lateer value|lateer value|lateer value|');
    end;

    [Test]
    procedure Longer_KeySame()
    begin
        Stored('longer', 'key same', 'lateer value|lateer value|longer value|lateer value|lateer value|longer value/12|longer value|lateer value|lateer value|lateer value|lateer value|lateer value|longer value|lateer value|lateer value|longer value/12|longer value|lateer value|lateer value|lateer value|');
    end;

    [Test]
    procedure Longer_KeyOnly()
    begin
        Stored('longer', 'key only', 'lateer value|lateer value|longer value|lateer value|-|longer value/12|longer value|lateer value|lateer value|lateer value|lateer value|lateer value|longer value|lateer value|-|longer value/12|longer value|lateer value|lateer value|lateer value|');
    end;

    [Test]
    procedure Longer_OtherField()
    begin
        Stored('longer', 'info', 'lateer value|lateer value|longer value|lateer value|lateer value|longer value/12|longer value|lateer value|lateer value|lateer value|lateer value|lateer value|longer value|lateer value|lateer value|longer value/12|longer value|lateer value|lateer value|lateer value|');
    end;

    [Test]
    procedure RunFirst_KeyOnly_Temporary()
    begin
        Temporary('run first', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunFirstEmpty_KeyOnly_Temporary()
    begin
        Temporary('run first empty', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    [Test]
    procedure RunThatWrites_KeyOnly_Temporary()
    begin
        Temporary('run that writes', 'key only', 'late|late|new|late|-|new/3|new|late|late|late|late|late|new|late|-|new/3|new|late|late|late|');
    end;

    local procedure Temporary(State: Text; Step: Text; Expected: Text)
    var
        Row: Record "NB BSN Row" temporary;
    begin
        Notes := '';
        Cells(Row, State, Step, 'assigned');
        Cells(Row, State, Step, 'written');
        if Notes <> Expected then
            Error('expected %1, was %2', Expected, Notes);
    end;

    local procedure Stored(State: Text; Step: Text; Expected: Text)
    var
        Row: Record "NB BSN Row";
    begin
        Notes := '';
        Cells(Row, State, Step, 'assigned');
        Cells(Row, State, Step, 'written');
        if Notes <> Expected then
            Error('expected %1, was %2', Expected, Notes);
    end;

    local procedure Note(Value: Text)
    begin
        Notes += Value + '|';
    end;

    local procedure Cells(var Row: Record "NB BSN Row"; State: Text; Step: Text; Fill: Text)
    var
        OS: OutStream;
        IS: InStream;
        Part: Text;
    begin
        Prepare(Row, State, Fill);
        Row.Content.CreateOutStream(OS);
        DoStep(Row, Step);
        OS.WriteText('late');
        Note(ValueOf(Row));
        Row.Key1 := 3;
        Row.Insert();
        Row.Get(3);
        Row.CalcFields(Content);
        Note(ValueOf(Row));

        Prepare(Row, State, Fill);
        Row.Content.CreateInStream(IS);
        DoStep(Row, Step);
        IS.ReadText(Part);
        Note(Part);

        Prepare(Row, State, Fill);
        Row.Content.CreateInStream(IS);
        DoStep(Row, Step);
        WriteInto(Row, 'late');
        Clear(Part);
        IS.ReadText(Part);
        Note(Part);
        Row.CalcFields(Content);
        Note(ValueOf(Row));
        Prepare(Row, State, Fill);
        DoStep(Row, Step);
        Note(ValueOf(Row) + '/' + Format(Row.Content.Length()));
        Prepare(Row, State, Fill);
        DoStep(Row, Step);
        Row.Key1 := 3;
        if Row.Insert() then;
        Row.Get(3);
        Row.CalcFields(Content);
        Note(ValueOf(Row));
        Prepare(Row, State, Fill);
        DoStep(Row, Step);
        WriteInto(Row, 'late');
        Note(ValueOf(Row));
        Row.Key1 := 3;
        if Row.Insert() then;
        Row.Get(3);
        Row.CalcFields(Content);
        Note(ValueOf(Row));
        Prepare(Row, State, Fill);
        Row.Content.CreateOutStream(OS);
        OS.WriteText('late');
        DoStep(Row, Step);
        Note(ValueOf(Row));
    end;

    local procedure Prepare(var Row: Record "NB BSN Row"; State: Text; Fill: Text)
    var
        Source: Record "NB BSN Row" temporary;
    begin
        Row.Reset();
        Row.DeleteAll();
        Clear(Row);
        if State <> 'fresh' then
            Row.Key1 := 1;
        if State.StartsWith('deleted') or (State = 'inserted') then
            Row.Insert();
        if State.StartsWith('read') then begin
            if State = 'read' then
                WriteInto(Row, 'new')
            else
                WriteInto(Row, 'old');
            Row.Insert();
            Row.Get(1);
            Row.CalcFields(Content);
            if State = 'read' then
                exit;
        end;
        if State = 'deleted before' then
            Row.Delete();
        if PrepareMore(Row, State, Fill) then
            exit;
        if Fill = 'assigned' then begin
            WriteInto(Source, 'new');
            Row.Content := Source.Content;
        end else
            WriteInto(Row, 'new');
        case State of
            'deleted after':
                Row.Delete();
            'inserted value':
                Row.Insert();
            'deleted by other':
                DeleteByOther(Row);
        end;
    end;

    local procedure OccupyKey2(var Row: Record "NB BSN Row")
    var
        Other: Record "NB BSN Row";
        OtherTemporary: Record "NB BSN Row" temporary;
    begin
        if Row.IsTemporary() then begin
            OtherTemporary.Copy(Row, true);
            Clear(OtherTemporary.Content);
            OtherTemporary.Key1 := 2;
            OtherTemporary.Insert();
            exit;
        end;
        Other.Key1 := 2;
        Other.Insert();
    end;

    local procedure DeleteRow(var Row: Record "NB BSN Row")
    var
        Other: Record "NB BSN Row";
        OtherTemporary: Record "NB BSN Row" temporary;
    begin
        if Row.IsTemporary() then begin
            OtherTemporary.Copy(Row, true);
            if OtherTemporary.Delete() then;
            exit;
        end;
        if Other.Get(Row.Key1) then
            Other.Delete();
    end;

    local procedure DeleteByOther(var Row: Record "NB BSN Row")
    var
        Other: Record "NB BSN Row";
        OtherTemporary: Record "NB BSN Row" temporary;
    begin
        if Row.IsTemporary() then begin
            OtherTemporary.Copy(Row, true);
            OtherTemporary.Delete();
            exit;
        end;
        Other.Get(Row.Key1);
        Other.Delete();
    end;

    local procedure PrepareMore(var Row: Record "NB BSN Row"; State: Text; Fill: Text): Boolean
    begin
        case State of
            'modified':
                begin
                    Row.Insert();
                    FillWith(Row, Fill, 'new');
                    Row.Modify();
                end;
            'modified empty':
                begin
                    Row.Insert();
                    Row.Modify();
                    FillWith(Row, Fill, 'new');
                end;
            'modified by other':
                begin
                    Row.Insert();
                    FillWith(Row, Fill, 'new');
                    ModifyByOther(Row);
                end;
            'not filled':
                Row.Insert();
            'not filled no row':
                ;
            'init':
                begin
                    Row.Insert();
                    Row.Init();
                    FillWith(Row, Fill, 'new');
                end;
            'inserted again':
                begin
                    Row.Insert();
                    Row.Delete();
                    Row.Insert();
                    FillWith(Row, Fill, 'new');
                end;
            'renamed':
                begin
                    Row.Key1 := 5;
                    Row.Insert();
                    FillWith(Row, Fill, 'new');
                    Row.Rename(1);
                end;
            'renamed empty':
                begin
                    Row.Key1 := 5;
                    Row.Insert();
                    Row.Rename(1);
                    FillWith(Row, Fill, 'new');
                end;
            'copied':
                begin
                    Row.Insert();
                    FillWith(Row, Fill, 'new');
                    CopyBack(Row);
                end;
            'run that writes':
                begin
                    Row.Insert();
                    FillWith(Row, Fill, 'new');
                    Row.Info := 'write and fail';
                    Commit();
                    if Codeunit.Run(Codeunit::"NB BSN Run", Row) then
                        Error('Codeunit.Run must fail');
                end;
            'run that writes no row':
                begin
                    FillWith(Row, Fill, 'new');
                    Row.Info := 'write and fail';
                    Commit();
                    if Codeunit.Run(Codeunit::"NB BSN Run", Row) then
                        Error('Codeunit.Run must fail');
                end;
            'longer':
                begin
                    Row.Insert();
                    FillWith(Row, Fill, 'longer value');
                end;
            'modified filled':
                begin
                    Row.Insert();
                    FillWith(Row, Fill, 'old');
                    Row.Modify();
                    FillWith(Row, Fill, 'new');
                end;
            'got':
                begin
                    Row.Insert();
                    Row.Get(1);
                    Row.CalcFields(Content);
                    FillWith(Row, Fill, 'new');
                end;
            'got unloaded':
                begin
                    Row.Insert();
                    Row.Get(1);
                    FillWith(Row, Fill, 'new');
                end;
            'content filled':
                begin
                    FillWith(Row, Fill, 'old');
                    Row.Insert();
                    FillWith(Row, Fill, 'new');
                end;
            'cleared':
                begin
                    Row.Insert();
                    Clear(Row.Content);
                    FillWith(Row, Fill, 'new');
                end;
            'moved first':
                begin
                    Row.Insert();
                    Row.Key1 := 2;
                    Row.Key1 := 1;
                    FillWith(Row, Fill, 'new');
                end;
            'run first':
                begin
                    Row.Insert();
                    FillWith(Row, Fill, 'new');
                    DoStep(Row, 'failed run');
                end;
            'run first empty':
                begin
                    Row.Insert();
                    DoStep(Row, 'failed run');
                    FillWith(Row, Fill, 'new');
                end;
            'calculated first':
                begin
                    Row.Insert();
                    Row.CalcFields(Content);
                    FillWith(Row, Fill, 'new');
                end;
            'calculated after':
                begin
                    Row.Insert();
                    FillWith(Row, Fill, 'new');
                    Row.CalcFields(Content);
                end;
            'filled twice':
                begin
                    Row.Insert();
                    FillWith(Row, Fill, 'old');
                    FillWith(Row, Fill, 'new');
                end;
            'inserted second':
                begin
                    Row.Insert();
                    FillWith(Row, Fill, 'new');
                    Row.Key1 := 4;
                    Row.Insert();
                    Row.Key1 := 1;
                end;
            'two empty rows':
                begin
                    Row.Key1 := 4;
                    Row.Insert();
                    Row.Key1 := 1;
                    Row.Insert();
                    FillWith(Row, Fill, 'new');
                end;
            'deleted all':
                begin
                    Row.Insert();
                    FillWith(Row, Fill, 'new');
                    Row.DeleteAll();
                end;
            else
                exit(false);
        end;
        exit(true);
    end;

    local procedure ModifyByOther(var Row: Record "NB BSN Row")
    var
        Other: Record "NB BSN Row";
        OtherTemporary: Record "NB BSN Row" temporary;
    begin
        if Row.IsTemporary() then begin
            OtherTemporary.Copy(Row, true);
            OtherTemporary.Get(1);
            WriteInto(OtherTemporary, 'other');
            OtherTemporary.Modify();
            exit;
        end;
        Other.Get(1);
        WriteInto(Other, 'other');
        Other.Modify();
    end;

    local procedure CopyBack(var Row: Record "NB BSN Row")
    var
        OtherTemporary: Record "NB BSN Row" temporary;
    begin
        OtherTemporary := Row;
        Row := OtherTemporary;
    end;

    local procedure FillWith(var Row: Record "NB BSN Row"; Fill: Text; Value: Text)
    var
        Source: Record "NB BSN Row" temporary;
    begin
        if Fill = 'written' then begin
            WriteInto(Row, Value);
            exit;
        end;
        WriteInto(Source, Value);
        Row.Content := Source.Content;
    end;

    local procedure DoStep(var Row: Record "NB BSN Row"; Step: Text)
    var
        Other: Record "NB BSN Row";
        OtherTemporary: Record "NB BSN Row" temporary;
        Ref: RecordRef;
        KeyField: FieldRef;
        BlobRun: Codeunit "NB BSN Run";
        Position: Text;
    begin
        case Step of
            'key':
                begin
                    Row.Key1 := 2;
                    Row.Key1 := 1;
                end;
            'key same':
                Row.Key1 := Row.Key1;
            'key only':
                Row.Key1 := 2;
            'info':
                Row.Info := 'x';
            'failed find':
                begin
                    Row.SetRange(Key1, 99);
                    if Row.FindFirst() then
                        Error('FindFirst must fail');
                    Row.SetRange(Key1);
                end;
            'validate':
                begin
                    Row.Validate(Key1, 2);
                    Row.Validate(Key1, 1);
                end;
            'evaluate':
                begin
                    Evaluate(Row.Key1, '2');
                    Evaluate(Row.Key1, '1');
                end;
            'position':
                begin
                    Position := Row.GetPosition(false);
                    Other.Key1 := 2;
                    Row.SetPosition(Other.GetPosition(false));
                    Row.SetPosition(Position);
                end;
            'failed insert':
                begin
                    if Row.IsTemporary() then begin
                        OtherTemporary.Copy(Row, true);
                        Clear(OtherTemporary.Content);
                        if OtherTemporary.Insert() then;
                    end else begin
                        Other.Key1 := Row.Key1;
                        if Other.Insert() then;
                    end;
                    if Row.Insert() then
                        Error('Insert must fail');
                end;
            'failed run':
                begin
                    Row.Info := 'failed run';
                    Commit();
                    if Codeunit.Run(Codeunit::"NB BSN Run", Row) then
                        Error('Codeunit.Run must fail');
                end;
            'failed run variable':
                begin
                    Row.Info := 'failed run';
                    Commit();
                    if BlobRun.Run(Row) then
                        Error('Codeunit.Run must fail');
                end;
            'failed run asserterror':
                begin
                    Row.Info := 'failed run';
                    Commit();
                    asserterror Codeunit.Run(Codeunit::"NB BSN Run", Row);
                end;
            'failed rename used':
                begin
                    Commit();
                    if Row.Rename(2) then
                        Error('Rename must fail');
                end;
            'failed modify':
                begin
                    Row.Info := 'x';
                    DeleteRow(Row);
                    if Row.Modify() then
                        Error('Modify must fail');
                end;
            'failed delete':
                begin
                    DeleteRow(Row);
                    if Row.Delete() then
                        Error('Delete must fail');
                end;
            'failed get':
                if Row.Get(7) then
                    Error('Get must fail');
            'caught error':
                begin
                    Commit();
                    asserterror Error('x');
                end;
            'successful run':
                begin
                    Row.Info := 'successful run';
                    Commit();
                    if not Codeunit.Run(Codeunit::"NB BSN Run", Row) then
                        Error('Codeunit.Run must succeed');
                end;
            'failed rename':
                begin
                    OccupyKey2(Row);
                    Commit();
                    asserterror Row.Rename(2);
                end;
            'recordref':
                begin
                    Ref.GetTable(Row);
                    Ref.SetTable(Row);
                end;
            'fieldref':
                begin
                    Ref.GetTable(Row);
                    KeyField := Ref.Field(1);
                    KeyField.Validate(2);
                    KeyField.Validate(1);
                    Ref.SetTable(Row);
                end;
        end;
    end;

    local procedure WriteInto(var Row: Record "NB BSN Row"; Value: Text)
    var
        OS: OutStream;
    begin
        Row.Content.CreateOutStream(OS);
        OS.WriteText(Value);
    end;

    local procedure ValueOf(var Row: Record "NB BSN Row") Value: Text
    var
        IS: InStream;
    begin
        if not Row.Content.HasValue() then
            exit('-');
        Row.Content.CreateInStream(IS);
        IS.ReadText(Value);
    end;
}
