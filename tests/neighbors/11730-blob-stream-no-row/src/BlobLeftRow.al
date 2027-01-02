// Who holds the Blob of the row: a temporary record inserted with an empty Blob (or never inserted, or deleted since), a value put into
// it, then a copy of the record, a TransferFields, another variable on the same rows, or a write after the record left the row.
// The expected values are those of a local BC 28.5 (the Blob in hand | row 1 | row 2, '-' no value, [n] the Length).
// Corpus PR 3304 holds the same families (codeunit "REC Blob Left Row Tests").
table 50110 "NB BLR Row"
{
    fields { field(1; Key1; Integer) { } field(2; Data; Blob) { } field(3; Info; Text[30]) { } }
    keys { key(PK; Key1) { } }
    procedure TabProc(R: Record "NB BLR Row" temporary; St: Text; var Res: Text)
    var L: Codeunit "NB BLR Lib";
    begin
        L.Steps(R, St, Res);
    end;
}
table 50111 "NB BLR NoBlob" { fields { field(1; Key1; Integer) { } field(3; Info; Text[30]) { } } keys { key(PK; Key1) { } } }
page 50112 "NB BLR Page"
{
    SourceTable = "NB BLR Row";
    SourceTableTemporary = true;
    procedure Proc(R: Record "NB BLR Row" temporary; St: Text; var Res: Text)
    var L: Codeunit "NB BLR Lib";
    begin
        L.Steps(R, St, Res);
    end;
}
report 50113 "NB BLR Report"
{
    procedure Proc(R: Record "NB BLR Row" temporary; St: Text; var Res: Text)
    var L: Codeunit "NB BLR Lib";
    begin
        L.Steps(R, St, Res);
    end;
}
codeunit 50114 "NB BLR Fail" { TableNo = "NB BLR Row"; trigger OnRun() begin Error('x'); end; }
codeunit 50115 "NB BLR Lib"
{
    procedure Expect(Expected: Text; Actual: Text)
    begin
        if DelChr(Actual, '<>') <> Expected then
            Error('expected %1, was %2', Expected, Actual);
    end;

    procedure Fill(var R: Record "NB BLR Row" temporary; F: Text; V: Text)
    var O: Record "NB BLR Row" temporary;
    begin
        if F = 'A' then begin Write(O, V); R.Data := O.Data; end else Write(R, V);
    end;
    procedure Write(var R: Record "NB BLR Row" temporary; V: Text)
    var S: OutStream;
    begin
        R.Data.CreateOutStream(S, TextEncoding::UTF8); S.WriteText(V);
    end;
    procedure InHand(var R: Record "NB BLR Row" temporary): Text
    var S: InStream; T: Text;
    begin
        if not R.Data.HasValue() then exit('-');
        R.Data.CreateInStream(S, TextEncoding::UTF8); S.ReadText(T);
        exit(StrSubstNo('%1[%2]', T, R.Data.Length()));
    end;
    procedure Row(var R: Record "NB BLR Row" temporary; K: Integer): Text
    begin
        if not R.Get(K) then exit('none');
        R.CalcFields(Data); exit(InHand(R));
    end;
    procedure Steps(var R: Record "NB BLR Row" temporary; St: Text; var Res: Text)
    begin
        case St of
            'key': R.Key1 := 2;
            'ins': if R.Insert() then Res += 'inserted ';
            'ins2': begin if R.Insert() then Res += 'inserted '; if not R.Insert() then Res += 'failed '; end;
            'run': if not Codeunit.Run(Codeunit::"NB BLR Fail", R) then Res += 'failed ';
            'keyrun': begin R.Key1 := 2; if not Codeunit.Run(Codeunit::"NB BLR Fail", R) then; end;
        end;
        Res += InHand(R);
        if St = 'key' then begin if R.Insert() then; end;
        Res += ' | ' + Row(R, 1) + ' | ' + Row(R, 2);
    end;
    [NonDebuggable]
    procedure Attr(R: Record "NB BLR Row" temporary; St: Text; var Res: Text)
    begin
        Steps(R, St, Res);
    end;
    procedure Plain(R: Record "NB BLR Row" temporary; St: Text; var Res: Text)
    begin
        Steps(R, St, Res);
    end;
    [TryFunction]
    procedure Try(R: Record "NB BLR Row" temporary; St: Text; var Res: Text)
    begin
        Steps(R, St, Res);
    end;
}
codeunit 50116 "NB BLR Tests"
{
    Subtype = Test;
    var Lib: Codeunit "NB BLR Lib";

    [Test]
    procedure Copy_Ins_W_Attr_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        Lib.Attr(R, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Plain_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        Lib.Plain(R, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Try_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        if Lib.Try(R, 'none', Res) then;
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Table_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        R2.TabProc(R, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Page_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        P.Proc(R, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Report_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Report "NB BLR Report";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        P.Proc(R, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_PageRec_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Assign_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        R2 := R; Lib.Steps(R2, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Duplicate_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_OwnAfterAttr_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; D: Text;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        Lib.Attr(R, 'key', D); Lib.Steps(R, 'none', Res);
        Lib.Expect('abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Attr_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        Lib.Attr(R, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Plain_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        Lib.Plain(R, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Try_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        if Lib.Try(R, 'key', Res) then;
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Table_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        R2.TabProc(R, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Page_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        P.Proc(R, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Report_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Report "NB BLR Report";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        P.Proc(R, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Ins_W_PageRec_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Assign_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        R2 := R; Lib.Steps(R2, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Duplicate_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Ins_W_OwnAfterAttr_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; D: Text;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        Lib.Attr(R, 'key', D); Lib.Steps(R, 'key', Res);
        Lib.Expect('[3] | abc[3] | -', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Attr_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        Lib.Attr(R, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Plain_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        Lib.Plain(R, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Try_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        if Lib.Try(R, 'ins', Res) then;
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Table_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        R2.TabProc(R, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Page_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        P.Proc(R, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Report_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Report "NB BLR Report";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        P.Proc(R, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_PageRec_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Assign_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        R2 := R; Lib.Steps(R2, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Duplicate_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_OwnAfterAttr_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; D: Text;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        Lib.Attr(R, 'key', D); Lib.Steps(R, 'ins', Res);
        Lib.Expect('[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Attr_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        Lib.Attr(R, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Plain_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        Lib.Plain(R, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Try_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        if Lib.Try(R, 'ins2', Res) then;
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Table_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        R2.TabProc(R, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Page_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        P.Proc(R, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Report_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Report "NB BLR Report";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        P.Proc(R, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_PageRec_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Assign_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        R2 := R; Lib.Steps(R2, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Duplicate_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_OwnAfterAttr_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; D: Text;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        Lib.Attr(R, 'key', D); Lib.Steps(R, 'ins2', Res);
        Lib.Expect('failed [3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Attr_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        Lib.Attr(R, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Plain_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        Lib.Plain(R, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Try_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        if Lib.Try(R, 'run', Res) then;
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Table_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        R2.TabProc(R, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Page_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        P.Proc(R, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Report_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Report "NB BLR Report";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        P.Proc(R, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_PageRec_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Assign_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        R2 := R; Lib.Steps(R2, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_Duplicate_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_W_OwnAfterAttr_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; D: Text;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        Lib.Attr(R, 'key', D); Lib.Steps(R, 'run', Res);
        Lib.Expect('failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Attr_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        Lib.Attr(R, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Plain_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        Lib.Plain(R, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Try_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        if Lib.Try(R, 'none', Res) then;
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Table_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        R2.TabProc(R, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Page_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        P.Proc(R, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Report_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Report "NB BLR Report";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        P.Proc(R, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_PageRec_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Assign_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        R2 := R; Lib.Steps(R2, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Duplicate_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Attr_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        Lib.Attr(R, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Plain_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        Lib.Plain(R, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Try_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        if Lib.Try(R, 'key', Res) then;
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Table_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        R2.TabProc(R, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Page_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        P.Proc(R, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Report_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Report "NB BLR Report";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        P.Proc(R, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Ins_A_PageRec_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Assign_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        R2 := R; Lib.Steps(R2, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Duplicate_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Attr_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        Lib.Attr(R, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Plain_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        Lib.Plain(R, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Try_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        if Lib.Try(R, 'ins', Res) then;
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Table_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        R2.TabProc(R, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Page_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        P.Proc(R, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Report_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Report "NB BLR Report";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        P.Proc(R, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_PageRec_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Assign_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        R2 := R; Lib.Steps(R2, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Duplicate_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Attr_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        Lib.Attr(R, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Plain_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        Lib.Plain(R, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Try_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        if Lib.Try(R, 'ins2', Res) then;
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Table_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        R2.TabProc(R, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Page_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        P.Proc(R, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Report_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Report "NB BLR Report";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        P.Proc(R, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_PageRec_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Assign_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        R2 := R; Lib.Steps(R2, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Duplicate_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Attr_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        Lib.Attr(R, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Plain_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        Lib.Plain(R, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Try_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        if Lib.Try(R, 'run', Res) then;
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Table_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        R2.TabProc(R, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Page_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        P.Proc(R, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Report_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Report "NB BLR Report";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        P.Proc(R, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_PageRec_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Assign_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        R2 := R; Lib.Steps(R2, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Ins_A_Duplicate_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Never_W_Attr_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        Lib.Attr(R, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Never_W_Plain_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        Lib.Plain(R, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Never_W_Page_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        P.Proc(R, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Never_W_PageRec_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Never_W_Assign_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        R2 := R; Lib.Steps(R2, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Never_W_Duplicate_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Never_W_OwnAfterAttr_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; D: Text;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        Lib.Attr(R, 'key', D); Lib.Steps(R, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Never_W_Attr_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        Lib.Attr(R, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Never_W_Plain_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        Lib.Plain(R, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Never_W_Page_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        P.Proc(R, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Never_W_PageRec_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Never_W_Assign_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        R2 := R; Lib.Steps(R2, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Never_W_Duplicate_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Never_W_OwnAfterAttr_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; D: Text;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        Lib.Attr(R, 'key', D); Lib.Steps(R, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Never_W_Attr_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        Lib.Attr(R, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Never_W_Plain_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        Lib.Plain(R, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Never_W_Page_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        P.Proc(R, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Never_W_PageRec_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Never_W_Assign_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        R2 := R; Lib.Steps(R2, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Never_W_Duplicate_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Never_W_OwnAfterAttr_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; D: Text;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        Lib.Attr(R, 'key', D); Lib.Steps(R, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Never_W_Attr_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        Lib.Attr(R, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Never_W_Plain_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        Lib.Plain(R, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Never_W_Page_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        P.Proc(R, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Never_W_PageRec_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Never_W_Assign_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        R2 := R; Lib.Steps(R2, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Never_W_Duplicate_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Never_W_OwnAfterAttr_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; D: Text;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        Lib.Attr(R, 'key', D); Lib.Steps(R, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Never_W_Attr_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        Lib.Attr(R, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Never_W_Plain_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        Lib.Plain(R, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Never_W_Page_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        P.Proc(R, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Never_W_PageRec_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Never_W_Assign_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        R2 := R; Lib.Steps(R2, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Never_W_Duplicate_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Never_W_OwnAfterAttr_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; D: Text;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        Lib.Attr(R, 'key', D); Lib.Steps(R, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Never_A_Attr_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        Lib.Attr(R, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Never_A_Plain_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        Lib.Plain(R, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Never_A_Page_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        P.Proc(R, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Never_A_PageRec_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Never_A_Assign_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        R2 := R; Lib.Steps(R2, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Never_A_Duplicate_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Never_A_OwnAfterAttr_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; D: Text;
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        Lib.Attr(R, 'key', D); Lib.Steps(R, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Never_A_Attr_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        Lib.Attr(R, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Never_A_Plain_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        Lib.Plain(R, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Never_A_Page_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        P.Proc(R, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Never_A_PageRec_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Never_A_Assign_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        R2 := R; Lib.Steps(R2, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Never_A_Duplicate_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Never_A_OwnAfterAttr_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; D: Text;
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        Lib.Attr(R, 'key', D); Lib.Steps(R, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Never_A_Attr_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        Lib.Attr(R, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Never_A_Plain_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        Lib.Plain(R, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Never_A_Page_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        P.Proc(R, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Never_A_PageRec_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Never_A_Assign_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        R2 := R; Lib.Steps(R2, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Never_A_Duplicate_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Never_A_OwnAfterAttr_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; D: Text;
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        Lib.Attr(R, 'key', D); Lib.Steps(R, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Never_A_Attr_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        Lib.Attr(R, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Never_A_Plain_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        Lib.Plain(R, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Never_A_Page_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        P.Proc(R, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Never_A_PageRec_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Never_A_Assign_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        R2 := R; Lib.Steps(R2, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Never_A_Duplicate_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Never_A_OwnAfterAttr_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; D: Text;
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        Lib.Attr(R, 'key', D); Lib.Steps(R, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Never_A_Attr_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        Lib.Attr(R, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Never_A_Plain_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        Lib.Plain(R, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Never_A_Page_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        P.Proc(R, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Never_A_PageRec_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Never_A_Assign_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        R2 := R; Lib.Steps(R2, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Never_A_Duplicate_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Never_A_OwnAfterAttr_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; D: Text;
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        Lib.Attr(R, 'key', D); Lib.Steps(R, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Del_W_Attr_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        Lib.Attr(R, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Del_W_Plain_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        Lib.Plain(R, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Del_W_Page_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        P.Proc(R, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Del_W_PageRec_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Del_W_Assign_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        R2 := R; Lib.Steps(R2, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Del_W_Duplicate_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Del_W_OwnAfterAttr_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; D: Text;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        Lib.Attr(R, 'key', D); Lib.Steps(R, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Del_W_Attr_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        Lib.Attr(R, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Del_W_Plain_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        Lib.Plain(R, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Del_W_Page_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        P.Proc(R, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Del_W_PageRec_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Del_W_Assign_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        R2 := R; Lib.Steps(R2, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Del_W_Duplicate_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Del_W_OwnAfterAttr_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; D: Text;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        Lib.Attr(R, 'key', D); Lib.Steps(R, 'key', Res);
        Lib.Expect('[3] | none | -', Res);
    end;

    [Test]
    procedure Copy_Del_W_Attr_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        Lib.Attr(R, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Del_W_Plain_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        Lib.Plain(R, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Del_W_Page_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        P.Proc(R, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Del_W_PageRec_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Del_W_Assign_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        R2 := R; Lib.Steps(R2, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Del_W_Duplicate_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Del_W_Attr_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        Lib.Attr(R, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Del_W_Plain_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        Lib.Plain(R, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Del_W_Page_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        P.Proc(R, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Del_W_PageRec_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Del_W_Assign_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        R2 := R; Lib.Steps(R2, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Del_W_Duplicate_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Del_W_Attr_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        Lib.Attr(R, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Del_W_Plain_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        Lib.Plain(R, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Del_W_Page_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        P.Proc(R, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Del_W_PageRec_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Del_W_Assign_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        R2 := R; Lib.Steps(R2, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Del_W_Duplicate_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Del_W_OwnAfterAttr_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; D: Text;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        Lib.Attr(R, 'key', D); Lib.Steps(R, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Del_A_Attr_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        Lib.Attr(R, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Del_A_Plain_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        Lib.Plain(R, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Del_A_Page_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        P.Proc(R, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Del_A_PageRec_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Del_A_Assign_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        R2 := R; Lib.Steps(R2, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Del_A_Duplicate_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Del_A_OwnAfterAttr_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; D: Text;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        Lib.Attr(R, 'key', D); Lib.Steps(R, 'none', Res);
        Lib.Expect('abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Del_A_Attr_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        Lib.Attr(R, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Del_A_Plain_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        Lib.Plain(R, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Del_A_Page_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        P.Proc(R, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Del_A_PageRec_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Del_A_Assign_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        R2 := R; Lib.Steps(R2, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Del_A_Duplicate_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'key', Res);
        Lib.Expect('abc[3] | none | abc[3]', Res);
    end;

    [Test]
    procedure Copy_Del_A_OwnAfterAttr_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; D: Text;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        Lib.Attr(R, 'key', D); Lib.Steps(R, 'key', Res);
        Lib.Expect('[3] | none | -', Res);
    end;

    [Test]
    procedure Copy_Del_A_Attr_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        Lib.Attr(R, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Del_A_Plain_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        Lib.Plain(R, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Del_A_Page_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        P.Proc(R, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Del_A_PageRec_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Del_A_Assign_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        R2 := R; Lib.Steps(R2, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Del_A_Duplicate_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'ins', Res);
        Lib.Expect('inserted abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Del_A_Attr_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        Lib.Attr(R, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Del_A_Plain_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        Lib.Plain(R, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Del_A_Page_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        P.Proc(R, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Del_A_PageRec_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Del_A_Assign_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        R2 := R; Lib.Steps(R2, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Del_A_Duplicate_ins2()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'ins2', Res);
        Lib.Expect('inserted failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Copy_Del_A_Attr_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        Lib.Attr(R, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Del_A_Plain_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        Lib.Plain(R, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Del_A_Page_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        P.Proc(R, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Del_A_PageRec_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; P: Page "NB BLR Page";
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        P.SetRecord(R); P.GetRecord(R2); Lib.Steps(R2, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Del_A_Assign_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        R2 := R; Lib.Steps(R2, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Del_A_Duplicate_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Steps(R2, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Copy_Del_A_OwnAfterAttr_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; D: Text;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        Lib.Attr(R, 'key', D); Lib.Steps(R, 'run', Res);
        Lib.Expect('failed abc[3] | none | none', Res);
    end;

    [Test]
    procedure Transfer_Ins_W_NoBlob()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; N: Record "NB BLR NoBlob";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        N.Key1 := 2; R.TransferFields(N); Res := Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('[3] inserted | abc[3] | -', Res);
    end;

    [Test]
    procedure Transfer_Ins_W_NoBlobSameKey()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; N: Record "NB BLR NoBlob";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        N.Key1 := 1; R.TransferFields(N); Res := Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Transfer_Ins_W_NoBlobNoKey()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; N: Record "NB BLR NoBlob";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        N.Key1 := 2; R.TransferFields(N, false); Res := Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Transfer_Ins_W_Same()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        Src.Key1 := 2; R.TransferFields(Src); Res := Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- inserted | abc[3] | -', Res);
    end;

    [Test]
    procedure Transfer_Ins_W_SameValue()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        Src.Key1 := 2; Lib.Write(Src, 'zz'); R.TransferFields(Src); Res := Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] inserted | abc[3] | zz[2]', Res);
    end;

    [Test]
    procedure Transfer_Ins_W_SameNoKey()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        Src.Key1 := 2; Lib.Write(Src, 'zz'); R.TransferFields(Src, false); Res := Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | none', Res);
    end;

    [Test]
    procedure Transfer_Ins_W_Stream()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; N: Record "NB BLR NoBlob"; I: InStream; X: Text;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');
        R.Data.CreateInStream(I); N.Key1 := 2; R.TransferFields(N); I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('abc [3] inserted | abc[3] | -', Res);
    end;

    [Test]
    procedure Transfer_Never_W_NoBlob()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; N: Record "NB BLR NoBlob";
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        N.Key1 := 2; R.TransferFields(N); Res := Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('abc[3] inserted | none | abc[3]', Res);
    end;

    [Test]
    procedure Transfer_Never_W_NoBlobSameKey()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; N: Record "NB BLR NoBlob";
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        N.Key1 := 1; R.TransferFields(N); Res := Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('abc[3] inserted | abc[3] | none', Res);
    end;

    [Test]
    procedure Transfer_Never_W_NoBlobNoKey()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; N: Record "NB BLR NoBlob";
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        N.Key1 := 2; R.TransferFields(N, false); Res := Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('abc[3] inserted | abc[3] | none', Res);
    end;

    [Test]
    procedure Transfer_Never_W_Same()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        Src.Key1 := 2; R.TransferFields(Src); Res := Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- inserted | none | -', Res);
    end;

    [Test]
    procedure Transfer_Never_W_SameValue()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        Src.Key1 := 2; Lib.Write(Src, 'zz'); R.TransferFields(Src); Res := Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] inserted | none | zz[2]', Res);
    end;

    [Test]
    procedure Transfer_Never_W_SameNoKey()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        Src.Key1 := 2; Lib.Write(Src, 'zz'); R.TransferFields(Src, false); Res := Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] inserted | zz[2] | none', Res);
    end;

    [Test]
    procedure Transfer_Never_W_Stream()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; N: Record "NB BLR NoBlob"; I: InStream; X: Text;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');
        R.Data.CreateInStream(I); N.Key1 := 2; R.TransferFields(N); I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('abc abc[3] inserted | none | abc[3]', Res);
    end;

    [Test]
    procedure Transfer_Never_A_NoBlob()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; N: Record "NB BLR NoBlob";
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        N.Key1 := 2; R.TransferFields(N); Res := Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('abc[3] inserted | none | abc[3]', Res);
    end;

    [Test]
    procedure Transfer_Never_A_NoBlobSameKey()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; N: Record "NB BLR NoBlob";
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        N.Key1 := 1; R.TransferFields(N); Res := Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('abc[3] inserted | abc[3] | none', Res);
    end;

    [Test]
    procedure Transfer_Never_A_NoBlobNoKey()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; N: Record "NB BLR NoBlob";
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        N.Key1 := 2; R.TransferFields(N, false); Res := Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('abc[3] inserted | abc[3] | none', Res);
    end;

    [Test]
    procedure Transfer_Never_A_Same()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        Src.Key1 := 2; R.TransferFields(Src); Res := Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- inserted | none | -', Res);
    end;

    [Test]
    procedure Transfer_Never_A_SameValue()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        Src.Key1 := 2; Lib.Write(Src, 'zz'); R.TransferFields(Src); Res := Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] inserted | none | zz[2]', Res);
    end;

    [Test]
    procedure Transfer_Never_A_SameNoKey()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        Src.Key1 := 2; Lib.Write(Src, 'zz'); R.TransferFields(Src, false); Res := Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] inserted | zz[2] | none', Res);
    end;

    [Test]
    procedure Transfer_Never_A_Stream()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; N: Record "NB BLR NoBlob"; I: InStream; X: Text;
    begin
        R.Key1 := 1; Lib.Fill(R, 'A', 'abc');
        R.Data.CreateInStream(I); N.Key1 := 2; R.TransferFields(N); I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('abc abc[3] inserted | none | abc[3]', Res);
    end;

    [Test]
    procedure Transfer_Del_W_NoBlob()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; N: Record "NB BLR NoBlob";
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        N.Key1 := 2; R.TransferFields(N); Res := Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('[3] inserted | none | -', Res);
    end;

    [Test]
    procedure Transfer_Del_W_Same()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        Src.Key1 := 2; R.TransferFields(Src); Res := Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- inserted | none | -', Res);
    end;

    [Test]
    procedure Transfer_Del_W_SameValue()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        Src.Key1 := 2; Lib.Write(Src, 'zz'); R.TransferFields(Src); Res := Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] inserted | none | zz[2]', Res);
    end;

    [Test]
    procedure Transfer_Del_W_SameNoKey()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        Src.Key1 := 2; Lib.Write(Src, 'zz'); R.TransferFields(Src, false); Res := Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] inserted | zz[2] | none', Res);
    end;

    [Test]
    procedure Transfer_Del_W_Stream()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; N: Record "NB BLR NoBlob"; I: InStream; X: Text;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc');
        R.Data.CreateInStream(I); N.Key1 := 2; R.TransferFields(N); I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('abc [3] inserted | none | -', Res);
    end;

    [Test]
    procedure Transfer_Del_A_NoBlob()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; N: Record "NB BLR NoBlob";
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        N.Key1 := 2; R.TransferFields(N); Res := Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('[3] inserted | none | -', Res);
    end;

    [Test]
    procedure Transfer_Del_A_Same()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        Src.Key1 := 2; R.TransferFields(Src); Res := Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- inserted | none | -', Res);
    end;

    [Test]
    procedure Transfer_Del_A_SameValue()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        Src.Key1 := 2; Lib.Write(Src, 'zz'); R.TransferFields(Src); Res := Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] inserted | none | zz[2]', Res);
    end;

    [Test]
    procedure Transfer_Del_A_SameNoKey()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        Src.Key1 := 2; Lib.Write(Src, 'zz'); R.TransferFields(Src, false); Res := Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] inserted | zz[2] | none', Res);
    end;

    [Test]
    procedure Transfer_Del_A_Stream()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; N: Record "NB BLR NoBlob"; I: InStream; X: Text;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc');
        R.Data.CreateInStream(I); N.Key1 := 2; R.TransferFields(N); I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R); if R.Insert() then Res += ' inserted'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('abc [3] inserted | none | -', Res);
    end;

    [Test]
    procedure Other_W_Mod_Before_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); Lib.Fill(R2, 'W', 'other'); R2.Modify(); Lib.Fill(R, 'W', 'abc');
        Lib.Steps(R, 'none', Res);
        Lib.Expect('abc[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_W_Mod_Before_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); Lib.Fill(R2, 'W', 'other'); R2.Modify(); Lib.Fill(R, 'W', 'abc');
        Lib.Steps(R, 'key', Res);
        Lib.Expect('[3] | other[5] | -', Res);
    end;

    [Test]
    procedure Other_W_Mod_Before_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); Lib.Fill(R2, 'W', 'other'); R2.Modify(); Lib.Fill(R, 'W', 'abc');
        Lib.Steps(R, 'ins', Res);
        Lib.Expect('[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_W_Mod_Before_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); Lib.Fill(R2, 'W', 'other'); R2.Modify(); Lib.Fill(R, 'W', 'abc');
        Lib.Steps(R, 'run', Res);
        Lib.Expect('failed abc[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_W_ModA_After_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); R2.Get(1); Lib.Fill(R2, 'A', 'other'); R2.Modify();
        Lib.Steps(R, 'none', Res);
        Lib.Expect('abc[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_W_ModA_After_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); R2.Get(1); Lib.Fill(R2, 'A', 'other'); R2.Modify();
        Lib.Steps(R, 'key', Res);
        Lib.Expect('[3] | other[5] | -', Res);
    end;

    [Test]
    procedure Other_W_ModA_After_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); R2.Get(1); Lib.Fill(R2, 'A', 'other'); R2.Modify();
        Lib.Steps(R, 'ins', Res);
        Lib.Expect('[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_W_ModA_After_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); R2.Get(1); Lib.Fill(R2, 'A', 'other'); R2.Modify();
        Lib.Steps(R, 'run', Res);
        Lib.Expect('failed abc[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_W_ModA_Before_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); Lib.Fill(R2, 'A', 'other'); R2.Modify(); Lib.Fill(R, 'W', 'abc');
        Lib.Steps(R, 'none', Res);
        Lib.Expect('abc[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_W_ModA_Before_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); Lib.Fill(R2, 'A', 'other'); R2.Modify(); Lib.Fill(R, 'W', 'abc');
        Lib.Steps(R, 'key', Res);
        Lib.Expect('[3] | other[5] | -', Res);
    end;

    [Test]
    procedure Other_W_ModA_Before_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); Lib.Fill(R2, 'A', 'other'); R2.Modify(); Lib.Fill(R, 'W', 'abc');
        Lib.Steps(R, 'ins', Res);
        Lib.Expect('[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_W_ModA_Before_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); Lib.Fill(R2, 'A', 'other'); R2.Modify(); Lib.Fill(R, 'W', 'abc');
        Lib.Steps(R, 'run', Res);
        Lib.Expect('failed abc[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_W_ModInfo_After_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); R2.Get(1); R2.Info := 'i'; R2.Modify();
        Lib.Steps(R, 'none', Res);
        Lib.Expect('abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Other_W_ModInfo_After_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); R2.Get(1); R2.Info := 'i'; R2.Modify();
        Lib.Steps(R, 'run', Res);
        Lib.Expect('failed abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Other_W_DelIns_Before_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); R2.Delete(); Clear(R2.Data); Lib.Write(R2, 'other'); R2.Insert(); Lib.Fill(R, 'W', 'abc');
        Lib.Steps(R, 'none', Res);
        Lib.Expect('abc[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_W_DelIns_Before_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); R2.Delete(); Clear(R2.Data); Lib.Write(R2, 'other'); R2.Insert(); Lib.Fill(R, 'W', 'abc');
        Lib.Steps(R, 'key', Res);
        Lib.Expect('[3] | other[5] | -', Res);
    end;

    [Test]
    procedure Other_W_DelIns_Before_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); R2.Delete(); Clear(R2.Data); Lib.Write(R2, 'other'); R2.Insert(); Lib.Fill(R, 'W', 'abc');
        Lib.Steps(R, 'ins', Res);
        Lib.Expect('[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_W_DelIns_Before_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); R2.Delete(); Clear(R2.Data); Lib.Write(R2, 'other'); R2.Insert(); Lib.Fill(R, 'W', 'abc');
        Lib.Steps(R, 'run', Res);
        Lib.Expect('failed abc[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_W_DelInsEmpty_Before_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); R2.Delete(); Clear(R2.Data); R2.Insert(); Lib.Fill(R, 'W', 'abc');
        Lib.Steps(R, 'none', Res);
        Lib.Expect('abc[3] | - | none', Res);
    end;

    [Test]
    procedure Other_W_DelInsEmpty_Before_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); R2.Delete(); Clear(R2.Data); R2.Insert(); Lib.Fill(R, 'W', 'abc');
        Lib.Steps(R, 'key', Res);
        Lib.Expect('[3] | - | -', Res);
    end;

    [Test]
    procedure Other_W_DelInsEmpty_Before_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); R2.Delete(); Clear(R2.Data); R2.Insert(); Lib.Fill(R, 'W', 'abc');
        Lib.Steps(R, 'ins', Res);
        Lib.Expect('[3] | - | none', Res);
    end;

    [Test]
    procedure Other_W_DelInsEmpty_Before_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); R2.Delete(); Clear(R2.Data); R2.Insert(); Lib.Fill(R, 'W', 'abc');
        Lib.Steps(R, 'run', Res);
        Lib.Expect('failed abc[3] | - | none', Res);
    end;

    [Test]
    procedure Write_Ins_W_FailIns_Write_Empty()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; Lib.Write(R, ''); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Write_Del_W_Key_Write_Empty()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(R, ''); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Write_Del_W_FailIns_Write_Empty()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; Lib.Write(R, ''); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Write_Ins_W_FailIns_ClearWrite_Empty()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; Clear(R.Data); Lib.Write(R, ''); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Write_Del_W_Key_ClearWrite_Empty()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Clear(R.Data); Lib.Write(R, ''); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Write_Del_W_FailIns_ClearWrite_Empty()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; Clear(R.Data); Lib.Write(R, ''); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Write_Ins_W_FailIns_Write_Short()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; Lib.Write(R, 'Z'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Write_Del_W_Key_Write_Short()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(R, 'Z'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Write_Del_W_FailIns_Write_Short()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; Lib.Write(R, 'Z'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Write_Ins_W_FailIns_ClearWrite_Short()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; Clear(R.Data); Lib.Write(R, 'Z'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Write_Del_W_Key_ClearWrite_Short()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Clear(R.Data); Lib.Write(R, 'Z'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Write_Del_W_FailIns_ClearWrite_Short()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; Clear(R.Data); Lib.Write(R, 'Z'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Write_Ins_W_FailIns_Write_Long()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; Lib.Write(R, '0123456'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] | 0123456[7]', Res);
    end;

    [Test]
    procedure Write_Del_W_Key_Write_Long()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(R, '0123456'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] | 0123456[7]', Res);
    end;

    [Test]
    procedure Write_Del_W_FailIns_Write_Long()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; Lib.Write(R, '0123456'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] | 0123456[7]', Res);
    end;

    [Test]
    procedure Write_Ins_W_FailIns_ClearWrite_Long()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; Clear(R.Data); Lib.Write(R, '0123456'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] | 0123456[7]', Res);
    end;

    [Test]
    procedure Write_Del_W_Key_ClearWrite_Long()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Clear(R.Data); Lib.Write(R, '0123456'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] | 0123456[7]', Res);
    end;

    [Test]
    procedure Write_Del_W_FailIns_ClearWrite_Long()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; Clear(R.Data); Lib.Write(R, '0123456'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] | 0123456[7]', Res);
    end;

    [Test]
    procedure Other_A_Mod_After_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); R2.Get(1); Lib.Fill(R2, 'W', 'other'); R2.Modify();
        Lib.Steps(R, 'none', Res);
        Lib.Expect('abc[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_A_Mod_After_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); R2.Get(1); Lib.Fill(R2, 'W', 'other'); R2.Modify();
        Lib.Steps(R, 'key', Res);
        Lib.Expect('[3] | other[5] | -', Res);
    end;

    [Test]
    procedure Other_A_Mod_After_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); R2.Get(1); Lib.Fill(R2, 'W', 'other'); R2.Modify();
        Lib.Steps(R, 'ins', Res);
        Lib.Expect('[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_A_Mod_After_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); R2.Get(1); Lib.Fill(R2, 'W', 'other'); R2.Modify();
        Lib.Steps(R, 'run', Res);
        Lib.Expect('failed abc[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_A_Mod_Before_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); Lib.Fill(R2, 'W', 'other'); R2.Modify(); Lib.Fill(R, 'A', 'abc');
        Lib.Steps(R, 'none', Res);
        Lib.Expect('abc[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_A_Mod_Before_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); Lib.Fill(R2, 'W', 'other'); R2.Modify(); Lib.Fill(R, 'A', 'abc');
        Lib.Steps(R, 'key', Res);
        Lib.Expect('[3] | other[5] | -', Res);
    end;

    [Test]
    procedure Other_A_Mod_Before_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); Lib.Fill(R2, 'W', 'other'); R2.Modify(); Lib.Fill(R, 'A', 'abc');
        Lib.Steps(R, 'ins', Res);
        Lib.Expect('[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_A_Mod_Before_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); Lib.Fill(R2, 'W', 'other'); R2.Modify(); Lib.Fill(R, 'A', 'abc');
        Lib.Steps(R, 'run', Res);
        Lib.Expect('failed abc[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_A_ModA_After_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); R2.Get(1); Lib.Fill(R2, 'A', 'other'); R2.Modify();
        Lib.Steps(R, 'none', Res);
        Lib.Expect('abc[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_A_ModA_After_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); R2.Get(1); Lib.Fill(R2, 'A', 'other'); R2.Modify();
        Lib.Steps(R, 'key', Res);
        Lib.Expect('[3] | other[5] | -', Res);
    end;

    [Test]
    procedure Other_A_ModA_After_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); R2.Get(1); Lib.Fill(R2, 'A', 'other'); R2.Modify();
        Lib.Steps(R, 'ins', Res);
        Lib.Expect('[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_A_ModA_After_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); R2.Get(1); Lib.Fill(R2, 'A', 'other'); R2.Modify();
        Lib.Steps(R, 'run', Res);
        Lib.Expect('failed abc[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_A_ModA_Before_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); Lib.Fill(R2, 'A', 'other'); R2.Modify(); Lib.Fill(R, 'A', 'abc');
        Lib.Steps(R, 'none', Res);
        Lib.Expect('abc[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_A_ModA_Before_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); Lib.Fill(R2, 'A', 'other'); R2.Modify(); Lib.Fill(R, 'A', 'abc');
        Lib.Steps(R, 'key', Res);
        Lib.Expect('[3] | other[5] | -', Res);
    end;

    [Test]
    procedure Other_A_ModA_Before_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); Lib.Fill(R2, 'A', 'other'); R2.Modify(); Lib.Fill(R, 'A', 'abc');
        Lib.Steps(R, 'ins', Res);
        Lib.Expect('[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_A_ModA_Before_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); Lib.Fill(R2, 'A', 'other'); R2.Modify(); Lib.Fill(R, 'A', 'abc');
        Lib.Steps(R, 'run', Res);
        Lib.Expect('failed abc[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_A_DelIns_After_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); R2.Get(1); R2.Delete(); Clear(R2.Data); Lib.Write(R2, 'other'); R2.Insert();
        Lib.Steps(R, 'none', Res);
        Lib.Expect('abc[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_A_DelIns_After_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); R2.Get(1); R2.Delete(); Clear(R2.Data); Lib.Write(R2, 'other'); R2.Insert();
        Lib.Steps(R, 'key', Res);
        Lib.Expect('[3] | other[5] | -', Res);
    end;

    [Test]
    procedure Other_A_DelIns_After_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); R2.Get(1); R2.Delete(); Clear(R2.Data); Lib.Write(R2, 'other'); R2.Insert();
        Lib.Steps(R, 'ins', Res);
        Lib.Expect('[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_A_DelIns_After_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); R2.Get(1); R2.Delete(); Clear(R2.Data); Lib.Write(R2, 'other'); R2.Insert();
        Lib.Steps(R, 'run', Res);
        Lib.Expect('failed abc[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_A_DelIns_Before_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); R2.Delete(); Clear(R2.Data); Lib.Write(R2, 'other'); R2.Insert(); Lib.Fill(R, 'A', 'abc');
        Lib.Steps(R, 'none', Res);
        Lib.Expect('abc[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_A_DelIns_Before_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); R2.Delete(); Clear(R2.Data); Lib.Write(R2, 'other'); R2.Insert(); Lib.Fill(R, 'A', 'abc');
        Lib.Steps(R, 'key', Res);
        Lib.Expect('[3] | other[5] | -', Res);
    end;

    [Test]
    procedure Other_A_DelIns_Before_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); R2.Delete(); Clear(R2.Data); Lib.Write(R2, 'other'); R2.Insert(); Lib.Fill(R, 'A', 'abc');
        Lib.Steps(R, 'ins', Res);
        Lib.Expect('[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_A_DelIns_Before_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); R2.Delete(); Clear(R2.Data); Lib.Write(R2, 'other'); R2.Insert(); Lib.Fill(R, 'A', 'abc');
        Lib.Steps(R, 'run', Res);
        Lib.Expect('failed abc[3] | other[5] | none', Res);
    end;

    [Test]
    procedure Other_A_DelInsEmpty_After_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); R2.Get(1); R2.Delete(); Clear(R2.Data); R2.Insert();
        Lib.Steps(R, 'none', Res);
        Lib.Expect('abc[3] | - | none', Res);
    end;

    [Test]
    procedure Other_A_DelInsEmpty_After_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); R2.Get(1); R2.Delete(); Clear(R2.Data); R2.Insert();
        Lib.Steps(R, 'key', Res);
        Lib.Expect('[3] | - | -', Res);
    end;

    [Test]
    procedure Other_A_DelInsEmpty_After_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); R2.Get(1); R2.Delete(); Clear(R2.Data); R2.Insert();
        Lib.Steps(R, 'ins', Res);
        Lib.Expect('[3] | - | none', Res);
    end;

    [Test]
    procedure Other_A_DelInsEmpty_After_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); R2.Get(1); R2.Delete(); Clear(R2.Data); R2.Insert();
        Lib.Steps(R, 'run', Res);
        Lib.Expect('failed abc[3] | - | none', Res);
    end;

    [Test]
    procedure Other_A_DelInsEmpty_Before_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); R2.Delete(); Clear(R2.Data); R2.Insert(); Lib.Fill(R, 'A', 'abc');
        Lib.Steps(R, 'none', Res);
        Lib.Expect('abc[3] | - | none', Res);
    end;

    [Test]
    procedure Other_A_DelInsEmpty_Before_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); R2.Delete(); Clear(R2.Data); R2.Insert(); Lib.Fill(R, 'A', 'abc');
        Lib.Steps(R, 'key', Res);
        Lib.Expect('[3] | - | -', Res);
    end;

    [Test]
    procedure Other_A_DelInsEmpty_Before_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); R2.Delete(); Clear(R2.Data); R2.Insert(); Lib.Fill(R, 'A', 'abc');
        Lib.Steps(R, 'ins', Res);
        Lib.Expect('[3] | - | none', Res);
    end;

    [Test]
    procedure Other_A_DelInsEmpty_Before_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R2.Copy(R, true); R2.Get(1); R2.Delete(); Clear(R2.Data); R2.Insert(); Lib.Fill(R, 'A', 'abc');
        Lib.Steps(R, 'run', Res);
        Lib.Expect('failed abc[3] | - | none', Res);
    end;

    [Test]
    procedure Other_A_Clear_After_none()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); R2.Get(1); Clear(R2.Data); R2.Modify();
        Lib.Steps(R, 'none', Res);
        Lib.Expect('abc[3] | - | none', Res);
    end;

    [Test]
    procedure Other_A_Clear_After_key()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); R2.Get(1); Clear(R2.Data); R2.Modify();
        Lib.Steps(R, 'key', Res);
        Lib.Expect('[3] | - | -', Res);
    end;

    [Test]
    procedure Other_A_Clear_After_ins()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); R2.Get(1); Clear(R2.Data); R2.Modify();
        Lib.Steps(R, 'ins', Res);
        Lib.Expect('[3] | - | none', Res);
    end;

    [Test]
    procedure Other_A_Clear_After_run()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); R2.Get(1); Clear(R2.Data); R2.Modify();
        Lib.Steps(R, 'run', Res);
        Lib.Expect('failed abc[3] | - | none', Res);
    end;

    [Test]
    procedure Write_Ins_A_Key_Write_Empty()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R.Key1 := 2; Lib.Write(R, ''); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Write_Ins_A_FailIns_Write_Empty()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; Lib.Write(R, ''); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Write_Del_A_Key_Write_Empty()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc'); R.Key1 := 2; Lib.Write(R, ''); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Write_Del_A_FailIns_Write_Empty()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; Lib.Write(R, ''); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Write_Ins_A_Key_ClearWrite_Empty()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R.Key1 := 2; Clear(R.Data); Lib.Write(R, ''); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Write_Ins_A_FailIns_ClearWrite_Empty()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; Clear(R.Data); Lib.Write(R, ''); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Write_Del_A_Key_ClearWrite_Empty()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc'); R.Key1 := 2; Clear(R.Data); Lib.Write(R, ''); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Write_Del_A_FailIns_ClearWrite_Empty()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; Clear(R.Data); Lib.Write(R, ''); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Write_Ins_A_Key_Write_Short()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R.Key1 := 2; Lib.Write(R, 'Z'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Write_Ins_A_FailIns_Write_Short()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; Lib.Write(R, 'Z'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Write_Del_A_Key_Write_Short()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc'); R.Key1 := 2; Lib.Write(R, 'Z'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Write_Del_A_FailIns_Write_Short()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; Lib.Write(R, 'Z'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Write_Ins_A_Key_ClearWrite_Short()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R.Key1 := 2; Clear(R.Data); Lib.Write(R, 'Z'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Write_Ins_A_FailIns_ClearWrite_Short()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; Clear(R.Data); Lib.Write(R, 'Z'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Write_Del_A_Key_ClearWrite_Short()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc'); R.Key1 := 2; Clear(R.Data); Lib.Write(R, 'Z'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Write_Del_A_FailIns_ClearWrite_Short()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; Clear(R.Data); Lib.Write(R, 'Z'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Write_Ins_A_Key_Write_Long()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R.Key1 := 2; Lib.Write(R, '0123456'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] | 0123456[7]', Res);
    end;

    [Test]
    procedure Write_Ins_A_FailIns_Write_Long()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; Lib.Write(R, '0123456'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] | 0123456[7]', Res);
    end;

    [Test]
    procedure Write_Del_A_Key_Write_Long()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc'); R.Key1 := 2; Lib.Write(R, '0123456'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] | 0123456[7]', Res);
    end;

    [Test]
    procedure Write_Del_A_FailIns_Write_Long()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; Lib.Write(R, '0123456'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] | 0123456[7]', Res);
    end;

    [Test]
    procedure Write_Ins_A_Key_ClearWrite_Long()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R.Key1 := 2; Clear(R.Data); Lib.Write(R, '0123456'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] | 0123456[7]', Res);
    end;

    [Test]
    procedure Write_Ins_A_FailIns_ClearWrite_Long()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; Clear(R.Data); Lib.Write(R, '0123456'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] | 0123456[7]', Res);
    end;

    [Test]
    procedure Write_Del_A_Key_ClearWrite_Long()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc'); R.Key1 := 2; Clear(R.Data); Lib.Write(R, '0123456'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] | 0123456[7]', Res);
    end;

    [Test]
    procedure Write_Del_A_FailIns_ClearWrite_Long()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; Clear(R.Data); Lib.Write(R, '0123456'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] | 0123456[7]', Res);
    end;

    [Test]
    procedure Open_Ins_W_Key_CalcOpen()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.CalcFields(Data); R.Data.CreateOutStream(O);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Open_Ins_W_FailIns_Open()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[3] | -', Res);
    end;

    [Test]
    procedure Open_Ins_W_FailIns_OpenTwice()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Data.CreateOutStream(O2);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[3] | -', Res);
    end;

    [Test]
    procedure Open_Ins_W_FailIns_WriteTextNone()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); O.WriteText();
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[2] | [2]', Res);
    end;

    [Test]
    procedure Open_Ins_W_FailIns_WriteEmpty()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); O.Write('');
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[1] | [1]', Res);
    end;

    [Test]
    procedure Open_Ins_W_FailIns_EmptyThenText()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); O.WriteText(''); O.WriteText('Z');
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Open_Ins_W_FailIns_CopyEmpty()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); B.Data.CreateInStream(I); CopyStream(O, I);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Open_Ins_W_FailIns_TwoStreams()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Data.CreateOutStream(O2); O2.WriteText('Z');
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Open_Ins_W_FailIns_CalcOpen()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.CalcFields(Data); R.Data.CreateOutStream(O);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Open_Ins_A_Key_Open()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[3] | -', Res);
    end;

    [Test]
    procedure Open_Ins_A_Key_OpenTwice()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Data.CreateOutStream(O2);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[3] | -', Res);
    end;

    [Test]
    procedure Open_Ins_A_Key_WriteTextNone()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); O.WriteText();
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[2] | [2]', Res);
    end;

    [Test]
    procedure Open_Ins_A_Key_WriteEmpty()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); O.Write('');
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[1] | [1]', Res);
    end;

    [Test]
    procedure Open_Ins_A_Key_EmptyThenText()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); O.WriteText(''); O.WriteText('Z');
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Open_Ins_A_Key_CopyEmpty()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); B.Data.CreateInStream(I); CopyStream(O, I);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Open_Ins_A_Key_TwoStreams()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Data.CreateOutStream(O2); O2.WriteText('Z');
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Open_Ins_A_Key_CalcOpen()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R.Key1 := 2; R.CalcFields(Data); R.Data.CreateOutStream(O);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Open_Ins_A_FailIns_Open()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[3] | -', Res);
    end;

    [Test]
    procedure Open_Ins_A_FailIns_OpenTwice()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Data.CreateOutStream(O2);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[3] | -', Res);
    end;

    [Test]
    procedure Open_Ins_A_FailIns_WriteTextNone()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); O.WriteText();
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[2] | [2]', Res);
    end;

    [Test]
    procedure Open_Ins_A_FailIns_WriteEmpty()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); O.Write('');
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[1] | [1]', Res);
    end;

    [Test]
    procedure Open_Ins_A_FailIns_EmptyThenText()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); O.WriteText(''); O.WriteText('Z');
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Open_Ins_A_FailIns_CopyEmpty()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); B.Data.CreateInStream(I); CopyStream(O, I);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Open_Ins_A_FailIns_TwoStreams()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Data.CreateOutStream(O2); O2.WriteText('Z');
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Open_Ins_A_FailIns_CalcOpen()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.CalcFields(Data); R.Data.CreateOutStream(O);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Open_Del_W_Key_Open()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[3] | -', Res);
    end;

    [Test]
    procedure Open_Del_W_Key_OpenTwice()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Data.CreateOutStream(O2);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[3] | -', Res);
    end;

    [Test]
    procedure Open_Del_W_Key_WriteTextNone()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); O.WriteText();
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[2] | [2]', Res);
    end;

    [Test]
    procedure Open_Del_W_Key_WriteEmpty()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); O.Write('');
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[1] | [1]', Res);
    end;

    [Test]
    procedure Open_Del_W_Key_EmptyThenText()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); O.WriteText(''); O.WriteText('Z');
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Open_Del_W_Key_CopyEmpty()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); B.Data.CreateInStream(I); CopyStream(O, I);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Open_Del_W_Key_TwoStreams()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Data.CreateOutStream(O2); O2.WriteText('Z');
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Open_Del_W_Key_CalcOpen()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.CalcFields(Data); R.Data.CreateOutStream(O);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Open_Del_W_FailIns_Open()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[3] | -', Res);
    end;

    [Test]
    procedure Open_Del_W_FailIns_OpenTwice()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Data.CreateOutStream(O2);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[3] | -', Res);
    end;

    [Test]
    procedure Open_Del_W_FailIns_WriteTextNone()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); O.WriteText();
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[2] | [2]', Res);
    end;

    [Test]
    procedure Open_Del_W_FailIns_WriteEmpty()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); O.Write('');
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[1] | [1]', Res);
    end;

    [Test]
    procedure Open_Del_W_FailIns_EmptyThenText()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); O.WriteText(''); O.WriteText('Z');
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Open_Del_W_FailIns_CopyEmpty()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); B.Data.CreateInStream(I); CopyStream(O, I);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Open_Del_W_FailIns_TwoStreams()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Data.CreateOutStream(O2); O2.WriteText('Z');
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Open_Del_W_FailIns_CalcOpen()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'W', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.CalcFields(Data); R.Data.CreateOutStream(O);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Open_Del_A_Key_Open()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[3] | -', Res);
    end;

    [Test]
    procedure Open_Del_A_Key_OpenTwice()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Data.CreateOutStream(O2);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[3] | -', Res);
    end;

    [Test]
    procedure Open_Del_A_Key_WriteTextNone()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); O.WriteText();
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[2] | [2]', Res);
    end;

    [Test]
    procedure Open_Del_A_Key_WriteEmpty()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); O.Write('');
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[1] | [1]', Res);
    end;

    [Test]
    procedure Open_Del_A_Key_EmptyThenText()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); O.WriteText(''); O.WriteText('Z');
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Open_Del_A_Key_CopyEmpty()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); B.Data.CreateInStream(I); CopyStream(O, I);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Open_Del_A_Key_TwoStreams()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Data.CreateOutStream(O2); O2.WriteText('Z');
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Open_Del_A_Key_CalcOpen()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc'); R.Key1 := 2; R.CalcFields(Data); R.Data.CreateOutStream(O);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Open_Del_A_FailIns_Open()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[3] | -', Res);
    end;

    [Test]
    procedure Open_Del_A_FailIns_OpenTwice()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Data.CreateOutStream(O2);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[3] | -', Res);
    end;

    [Test]
    procedure Open_Del_A_FailIns_WriteTextNone()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); O.WriteText();
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[2] | [2]', Res);
    end;

    [Test]
    procedure Open_Del_A_FailIns_WriteEmpty()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); O.Write('');
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[1] | [1]', Res);
    end;

    [Test]
    procedure Open_Del_A_FailIns_EmptyThenText()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); O.WriteText(''); O.WriteText('Z');
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Open_Del_A_FailIns_CopyEmpty()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); B.Data.CreateInStream(I); CopyStream(O, I);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Open_Del_A_FailIns_TwoStreams()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Data.CreateOutStream(O2); O2.WriteText('Z');
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Open_Del_A_FailIns_CalcOpen()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); R.Delete(); Lib.Fill(R, 'A', 'abc'); R2.Copy(R, true); if R2.Insert() then; if not R.Insert() then R.Key1 := 2; R.CalcFields(Data); R.Data.CreateOutStream(O);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Write_Ins_W_Key_Write_Empty()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(R, ''); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Write_Ins_W_Key_ClearWrite_Empty()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Clear(R.Data); Lib.Write(R, ''); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Write_Ins_W_Key_Write_Short()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(R, 'Z'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Write_Ins_W_Key_ClearWrite_Short()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Clear(R.Data); Lib.Write(R, 'Z'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Write_Ins_W_Key_Write_Long()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(R, '0123456'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] | 0123456[7]', Res);
    end;

    [Test]
    procedure Write_Ins_W_Key_ClearWrite_Long()
    var R, R2, Src: Record "NB BLR Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Clear(R.Data); Lib.Write(R, '0123456'); Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] | 0123456[7]', Res);
    end;

    [Test]
    procedure Open_Ins_W_Key_Open()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[3] | -', Res);
    end;

    [Test]
    procedure Open_Ins_W_Key_OpenTwice()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Data.CreateOutStream(O2);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[3] | -', Res);
    end;

    [Test]
    procedure Open_Ins_W_Key_WriteTextNone()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); O.WriteText();
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[2] | [2]', Res);
    end;

    [Test]
    procedure Open_Ins_W_Key_WriteEmpty()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); O.Write('');
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('[1] | [1]', Res);
    end;

    [Test]
    procedure Open_Ins_W_Key_EmptyThenText()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); O.WriteText(''); O.WriteText('Z');
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

    [Test]
    procedure Open_Ins_W_Key_CopyEmpty()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); B.Data.CreateInStream(I); CopyStream(O, I);
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | -', Res);
    end;

    [Test]
    procedure Open_Ins_W_Key_TwoStreams()
    var R, R2: Record "NB BLR Row" temporary; Res: Text; O, O2: OutStream; I: InStream; B: Record "NB BLR Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Data.CreateOutStream(O2); O2.WriteText('Z');
        Res := Lib.InHand(R); R.Insert(); Res += ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | Z[1]', Res);
    end;

}
