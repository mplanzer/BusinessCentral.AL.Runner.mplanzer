// A temporary record that left its row's Blob (another key, or its Insert failed): copies of it by 14 routes and what is done with them
// (L), and streams opened before (S) or after (T, U) it left, or between two steps (V), used after the record went on. Hand*: without a look at the rows.
// The expected values are those of a local BC 28.5 (the Blob in hand | row 1 | row 2, '-' no value, [n] the Length, ins: inserted).
// Corpus PR 3304 holds the same families (codeunit "REC Blob Left Row Tests", Blob_LeftRow_*).
table 50120 "NB BLC Row"
{
    fields { field(1; Key1; Integer) { } field(2; Data; Blob) { } field(3; Info; Text[30]) { } }
    keys { key(PK; Key1) { } }
    procedure TabProc(R: Record "NB BLC Row" temporary; St: Text; var Res: Text)
    var L: Codeunit "NB BLC Lib";
    begin
        L.Steps(R, St, Res);
    end;
}
table 50121 "NB BLC NoBlob" { fields { field(1; Key1; Integer) { } field(3; Info; Text[30]) { } } keys { key(PK; Key1) { } } }
page 50122 "NB BLC Page"
{
    SourceTable = "NB BLC Row";
    SourceTableTemporary = true;
    procedure Proc(R: Record "NB BLC Row" temporary; St: Text; var Res: Text)
    var L: Codeunit "NB BLC Lib";
    begin
        L.Steps(R, St, Res);
    end;
}
report 50123 "NB BLC Report"
{
    procedure Proc(R: Record "NB BLC Row" temporary; St: Text; var Res: Text)
    var L: Codeunit "NB BLC Lib";
    begin
        L.Steps(R, St, Res);
    end;
}
codeunit 50124 "NB BLC Fail" { TableNo = "NB BLC Row"; trigger OnRun() begin Error('x'); end; }
codeunit 50125 "NB BLC Lib"
{
    procedure Expect(Expected: Text; Actual: Text)
    begin
        if DelChr(Actual, '<>') <> Expected then
            Error('expected %1, was %2', Expected, Actual);
    end;

    procedure Next(var C: Record "NB BLC Row" temporary; St: Text; var Res: Text)
    var O: OutStream; B: Record "NB BLC Row" temporary; I: InStream;
    begin
        case St of
            'calc': C.CalcFields(Data);
            'open': C.Data.CreateOutStream(O);
            'empty': Write(C, '');
            'short': Write(C, 'Z');
            'long': Write(C, '0123456');
            'clear': Clear(C.Data);
            'clearwrite': begin Clear(C.Data); Write(C, 'Z'); end;
            'assign': begin Write(B, 'zz'); C.Data := B.Data; end;
            'key': C.Key1 := 3;
        end;
        Res += InHand(C) + StrSubstNo(' %1', C.Data.HasValue());
        if C.Insert() then Res += ' ins';
        Res += ' | ' + Row(C, 1) + ' | ' + Row(C, 2) + ' | ' + Row(C, 3);
    end;
    procedure PlainN(C: Record "NB BLC Row" temporary; St: Text; var Res: Text) begin Next(C, St, Res); end;
    [NonDebuggable]
    procedure AttrN(C: Record "NB BLC Row" temporary; St: Text; var Res: Text) begin Next(C, St, Res); end;
    procedure Fill(var R: Record "NB BLC Row" temporary; F: Text; V: Text)
    var O: Record "NB BLC Row" temporary;
    begin
        if F = 'A' then begin Write(O, V); R.Data := O.Data; end else Write(R, V);
    end;
    procedure Write(var R: Record "NB BLC Row" temporary; V: Text)
    var S: OutStream;
    begin
        R.Data.CreateOutStream(S, TextEncoding::UTF8); S.WriteText(V);
    end;
    procedure InHand(var R: Record "NB BLC Row" temporary): Text
    var S: InStream; T: Text;
    begin
        if not R.Data.HasValue() then exit('-');
        R.Data.CreateInStream(S, TextEncoding::UTF8); S.ReadText(T);
        exit(StrSubstNo('%1[%2]', T, R.Data.Length()));
    end;
    procedure Row(var R: Record "NB BLC Row" temporary; K: Integer): Text
    begin
        if not R.Get(K) then exit('none');
        R.CalcFields(Data); exit(InHand(R));
    end;
    procedure Steps(var R: Record "NB BLC Row" temporary; St: Text; var Res: Text)
    begin
        case St of
            'key': R.Key1 := 2;
            'ins': if R.Insert() then Res += 'inserted ';
            'ins2': begin if R.Insert() then Res += 'inserted '; if not R.Insert() then Res += 'failed '; end;
            'run': if not Codeunit.Run(Codeunit::"NB BLC Fail", R) then Res += 'failed ';
            'keyrun': begin R.Key1 := 2; if not Codeunit.Run(Codeunit::"NB BLC Fail", R) then; end;
        end;
        Res += InHand(R);
        if St = 'key' then begin if R.Insert() then; end;
        Res += ' | ' + Row(R, 1) + ' | ' + Row(R, 2);
    end;
    [NonDebuggable]
    procedure Attr(R: Record "NB BLC Row" temporary; St: Text; var Res: Text)
    begin
        Steps(R, St, Res);
    end;
    procedure Plain(R: Record "NB BLC Row" temporary; St: Text; var Res: Text)
    begin
        Steps(R, St, Res);
    end;
    [TryFunction]
    procedure Try(R: Record "NB BLC Row" temporary; St: Text; var Res: Text)
    begin
        Steps(R, St, Res);
    end;
}
codeunit 50127 "NB BLC Hand"
{
    procedure Next(var C: Record "NB BLC Row" temporary; St: Text; var Res: Text)
    var O: OutStream; B: Record "NB BLC Row" temporary; I: InStream;
    begin
        case St of
            'calc': C.CalcFields(Data);
            'open': C.Data.CreateOutStream(O);
            'empty': Write(C, '');
            'short': Write(C, 'Z');
            'long': Write(C, '0123456');
            'clear': Clear(C.Data);
            'clearwrite': begin Clear(C.Data); Write(C, 'Z'); end;
            'assign': begin Write(B, 'zz'); C.Data := B.Data; end;
            'key': C.Key1 := 3;
        end;
        Res += InHand(C) + StrSubstNo(' %1', C.Data.HasValue());
    end;
    procedure PlainN(C: Record "NB BLC Row" temporary; St: Text; var Res: Text) begin Next(C, St, Res); end;
    [NonDebuggable]
    procedure AttrN(C: Record "NB BLC Row" temporary; St: Text; var Res: Text) begin Next(C, St, Res); end;
    procedure Fill(var R: Record "NB BLC Row" temporary; F: Text; V: Text)
    var O: Record "NB BLC Row" temporary;
    begin
        if F = 'A' then begin Write(O, V); R.Data := O.Data; end else Write(R, V);
    end;
    procedure Write(var R: Record "NB BLC Row" temporary; V: Text)
    var S: OutStream;
    begin
        R.Data.CreateOutStream(S, TextEncoding::UTF8); S.WriteText(V);
    end;
    procedure InHand(var R: Record "NB BLC Row" temporary): Text
    var S: InStream; T: Text;
    begin
        if not R.Data.HasValue() then exit('-');
        R.Data.CreateInStream(S, TextEncoding::UTF8); S.ReadText(T);
        exit(StrSubstNo('%1[%2]', T, R.Data.Length()));
    end;
    procedure Row(var R: Record "NB BLC Row" temporary; K: Integer): Text
    begin
        if not R.Get(K) then exit('none');
        R.CalcFields(Data); exit(InHand(R));
    end;
    procedure Steps(var R: Record "NB BLC Row" temporary; St: Text; var Res: Text)
    begin
        case St of
            'key': R.Key1 := 2;
            'ins': if R.Insert() then Res += 'inserted ';
            'ins2': begin if R.Insert() then Res += 'inserted '; if not R.Insert() then Res += 'failed '; end;
            'run': if not Codeunit.Run(Codeunit::"NB BLC Fail", R) then Res += 'failed ';
            'keyrun': begin R.Key1 := 2; if not Codeunit.Run(Codeunit::"NB BLC Fail", R) then; end;
        end;
        Res += InHand(R);
        if St = 'key' then begin if R.Insert() then; end;
        Res += ' | ' + Row(R, 1) + ' | ' + Row(R, 2);
    end;
    [NonDebuggable]
    procedure Attr(R: Record "NB BLC Row" temporary; St: Text; var Res: Text)
    begin
        Steps(R, St, Res);
    end;
    procedure Plain(R: Record "NB BLC Row" temporary; St: Text; var Res: Text)
    begin
        Steps(R, St, Res);
    end;
    [TryFunction]
    procedure Try(R: Record "NB BLC Row" temporary; St: Text; var Res: Text)
    begin
        Steps(R, St, Res);
    end;
}

codeunit 50126 "NB BLC Tests"
{
    Subtype = Test;
    var Lib: Codeunit "NB BLC Lib"; Hand: Codeunit "NB BLC Hand";


    [Test]
    procedure L_InsKey_W_Own_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Next(R, 'none', Res);
        Lib.Expect('[3] Yes ins | abc[3] | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Own_calc()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Next(R, 'calc', Res);
        Lib.Expect('- No ins | abc[3] | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Own_assign()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Next(R, 'assign', Res);
        Lib.Expect('zz[2] Yes ins | abc[3] | zz[2] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Own_key()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Next(R, 'key', Res);
        Lib.Expect('[3] Yes ins | abc[3] | none | -', Res);
    end;

    [Test]
    procedure L_InsKey_W_Assign_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; Lib.Next(R2, 'none', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Assign_calc()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; Lib.Next(R2, 'calc', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Assign_open()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; Lib.Next(R2, 'open', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Assign_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; Lib.Next(R2, 'empty', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Assign_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; Lib.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Assign_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; Lib.Next(R2, 'long', Res);
        Lib.Expect('0123456[7] Yes ins | none | 0123456[7] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Assign_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; Lib.Next(R2, 'clear', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Assign_clearwrite()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; Lib.Next(R2, 'clearwrite', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Assign_assign()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; Lib.Next(R2, 'assign', Res);
        Lib.Expect('zz[2] Yes ins | none | zz[2] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Assign_key()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; Lib.Next(R2, 'key', Res);
        Lib.Expect('[3] Yes ins | none | none | -', Res);
    end;

    [Test]
    procedure L_InsKey_W_AssignTwice_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; C: Record "NB BLC Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; C := R2; Lib.Next(C, 'none', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_AssignTwice_calc()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; C: Record "NB BLC Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; C := R2; Lib.Next(C, 'calc', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_AssignTwice_open()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; C: Record "NB BLC Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; C := R2; Lib.Next(C, 'open', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_AssignTwice_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; C: Record "NB BLC Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; C := R2; Lib.Next(C, 'empty', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_AssignTwice_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; C: Record "NB BLC Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; C := R2; Lib.Next(C, 'short', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_AssignTwice_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; C: Record "NB BLC Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; C := R2; Lib.Next(C, 'long', Res);
        Lib.Expect('0123456[7] Yes ins | none | 0123456[7] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_AssignTwice_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; C: Record "NB BLC Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; C := R2; Lib.Next(C, 'clear', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_AssignTwice_clearwrite()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; C: Record "NB BLC Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; C := R2; Lib.Next(C, 'clearwrite', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_AssignTwice_assign()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; C: Record "NB BLC Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; C := R2; Lib.Next(C, 'assign', Res);
        Lib.Expect('zz[2] Yes ins | none | zz[2] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_AssignTwice_key()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; C: Record "NB BLC Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; C := R2; Lib.Next(C, 'key', Res);
        Lib.Expect('[3] Yes ins | none | none | -', Res);
    end;

    [Test]
    procedure L_InsKey_W_Plain_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.PlainN(R, 'none', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Plain_calc()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.PlainN(R, 'calc', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Plain_open()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.PlainN(R, 'open', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Plain_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.PlainN(R, 'empty', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Plain_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.PlainN(R, 'short', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Plain_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.PlainN(R, 'long', Res);
        Lib.Expect('0123456[7] Yes ins | none | 0123456[7] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Plain_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.PlainN(R, 'clear', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Plain_clearwrite()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.PlainN(R, 'clearwrite', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Plain_assign()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.PlainN(R, 'assign', Res);
        Lib.Expect('zz[2] Yes ins | none | zz[2] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Plain_key()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.PlainN(R, 'key', Res);
        Lib.Expect('[3] Yes ins | none | none | -', Res);
    end;

    [Test]
    procedure L_InsKey_W_Attr_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.AttrN(R, 'none', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Attr_calc()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.AttrN(R, 'calc', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Attr_open()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.AttrN(R, 'open', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Attr_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.AttrN(R, 'empty', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Attr_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.AttrN(R, 'short', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Attr_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.AttrN(R, 'long', Res);
        Lib.Expect('0123456[7] Yes ins | none | 0123456[7] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Attr_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.AttrN(R, 'clear', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Attr_clearwrite()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.AttrN(R, 'clearwrite', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Attr_assign()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.AttrN(R, 'assign', Res);
        Lib.Expect('zz[2] Yes ins | none | zz[2] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Attr_key()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.AttrN(R, 'key', Res);
        Lib.Expect('[3] Yes ins | none | none | -', Res);
    end;

    [Test]
    procedure L_InsKey_W_Copy_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Copy(R); Lib.Next(R2, 'none', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Copy_calc()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Copy(R); Lib.Next(R2, 'calc', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Copy_open()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Copy(R); Lib.Next(R2, 'open', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Copy_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Copy(R); Lib.Next(R2, 'empty', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Copy_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Copy(R); Lib.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Copy_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Copy(R); Lib.Next(R2, 'long', Res);
        Lib.Expect('0123456[7] Yes ins | none | 0123456[7] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Copy_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Copy(R); Lib.Next(R2, 'clear', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Copy_clearwrite()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Copy(R); Lib.Next(R2, 'clearwrite', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Copy_assign()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Copy(R); Lib.Next(R2, 'assign', Res);
        Lib.Expect('zz[2] Yes ins | none | zz[2] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Copy_key()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Copy(R); Lib.Next(R2, 'key', Res);
        Lib.Expect('[3] Yes ins | none | none | -', Res);
    end;

    [Test]
    procedure L_InsKey_W_CopyShare_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Copy(R, true); Lib.Next(R2, 'none', Res);
        Lib.Expect('[3] Yes ins | abc[3] | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_CopyShare_calc()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Copy(R, true); Lib.Next(R2, 'calc', Res);
        Lib.Expect('- No ins | abc[3] | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_CopyShare_open()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Copy(R, true); Lib.Next(R2, 'open', Res);
        Lib.Expect('[3] Yes ins | abc[3] | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_CopyShare_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Copy(R, true); Lib.Next(R2, 'empty', Res);
        Lib.Expect('- No ins | abc[3] | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_CopyShare_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Copy(R, true); Lib.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes ins | abc[3] | Z[1] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_CopyShare_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Copy(R, true); Lib.Next(R2, 'long', Res);
        Lib.Expect('0123456[7] Yes ins | abc[3] | 0123456[7] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_CopyShare_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Copy(R, true); Lib.Next(R2, 'clear', Res);
        Lib.Expect('- No ins | abc[3] | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_CopyShare_clearwrite()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Copy(R, true); Lib.Next(R2, 'clearwrite', Res);
        Lib.Expect('Z[1] Yes ins | abc[3] | Z[1] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_CopyShare_assign()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Copy(R, true); Lib.Next(R2, 'assign', Res);
        Lib.Expect('zz[2] Yes ins | abc[3] | zz[2] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_CopyShare_key()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Copy(R, true); Lib.Next(R2, 'key', Res);
        Lib.Expect('[3] Yes ins | abc[3] | none | -', Res);
    end;

    [Test]
    procedure L_InsKey_W_Variant_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; V: Variant;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; V := R; R2 := V; Lib.Next(R2, 'none', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Variant_calc()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; V: Variant;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; V := R; R2 := V; Lib.Next(R2, 'calc', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Variant_open()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; V: Variant;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; V := R; R2 := V; Lib.Next(R2, 'open', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Variant_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; V: Variant;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; V := R; R2 := V; Lib.Next(R2, 'empty', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Variant_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; V: Variant;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; V := R; R2 := V; Lib.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Variant_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; V: Variant;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; V := R; R2 := V; Lib.Next(R2, 'long', Res);
        Lib.Expect('0123456[7] Yes ins | none | 0123456[7] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Variant_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; V: Variant;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; V := R; R2 := V; Lib.Next(R2, 'clear', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Variant_clearwrite()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; V: Variant;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; V := R; R2 := V; Lib.Next(R2, 'clearwrite', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Variant_assign()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; V: Variant;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; V := R; R2 := V; Lib.Next(R2, 'assign', Res);
        Lib.Expect('zz[2] Yes ins | none | zz[2] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Variant_key()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; V: Variant;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; V := R; R2 := V; Lib.Next(R2, 'key', Res);
        Lib.Expect('[3] Yes ins | none | none | -', Res);
    end;

    [Test]
    procedure L_InsKey_W_GetSetTable_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); A.SetTable(R2); Lib.Next(R2, 'none', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_GetSetTable_calc()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); A.SetTable(R2); Lib.Next(R2, 'calc', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_GetSetTable_open()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); A.SetTable(R2); Lib.Next(R2, 'open', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_GetSetTable_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); A.SetTable(R2); Lib.Next(R2, 'empty', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_GetSetTable_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); A.SetTable(R2); Lib.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_GetSetTable_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); A.SetTable(R2); Lib.Next(R2, 'long', Res);
        Lib.Expect('0123456[7] Yes ins | none | 0123456[7] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_GetSetTable_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); A.SetTable(R2); Lib.Next(R2, 'clear', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_GetSetTable_clearwrite()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); A.SetTable(R2); Lib.Next(R2, 'clearwrite', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_GetSetTable_assign()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); A.SetTable(R2); Lib.Next(R2, 'assign', Res);
        Lib.Expect('zz[2] Yes ins | none | zz[2] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_GetSetTable_key()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); A.SetTable(R2); Lib.Next(R2, 'key', Res);
        Lib.Expect('[3] Yes ins | none | none | -', Res);
    end;

    [Test]
    procedure L_InsKey_W_Duplicate_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Next(R2, 'none', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Duplicate_calc()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Next(R2, 'calc', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Duplicate_open()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Next(R2, 'open', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Duplicate_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Next(R2, 'empty', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Duplicate_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Duplicate_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Next(R2, 'long', Res);
        Lib.Expect('0123456[7] Yes ins | none | 0123456[7] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Duplicate_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Next(R2, 'clear', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Duplicate_clearwrite()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Next(R2, 'clearwrite', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Duplicate_assign()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Next(R2, 'assign', Res);
        Lib.Expect('zz[2] Yes ins | none | zz[2] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Duplicate_key()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Next(R2, 'key', Res);
        Lib.Expect('[3] Yes ins | none | none | -', Res);
    end;

    [Test]
    procedure L_InsKey_W_PageRec_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; P: Page "NB BLC Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; P.SetRecord(R); P.GetRecord(R2); Lib.Next(R2, 'none', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_PageRec_calc()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; P: Page "NB BLC Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; P.SetRecord(R); P.GetRecord(R2); Lib.Next(R2, 'calc', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_PageRec_open()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; P: Page "NB BLC Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; P.SetRecord(R); P.GetRecord(R2); Lib.Next(R2, 'open', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_PageRec_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; P: Page "NB BLC Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; P.SetRecord(R); P.GetRecord(R2); Lib.Next(R2, 'empty', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_PageRec_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; P: Page "NB BLC Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; P.SetRecord(R); P.GetRecord(R2); Lib.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_PageRec_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; P: Page "NB BLC Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; P.SetRecord(R); P.GetRecord(R2); Lib.Next(R2, 'long', Res);
        Lib.Expect('0123456[7] Yes ins | none | 0123456[7] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_PageRec_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; P: Page "NB BLC Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; P.SetRecord(R); P.GetRecord(R2); Lib.Next(R2, 'clear', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_PageRec_clearwrite()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; P: Page "NB BLC Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; P.SetRecord(R); P.GetRecord(R2); Lib.Next(R2, 'clearwrite', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_PageRec_assign()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; P: Page "NB BLC Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; P.SetRecord(R); P.GetRecord(R2); Lib.Next(R2, 'assign', Res);
        Lib.Expect('zz[2] Yes ins | none | zz[2] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_PageRec_key()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; P: Page "NB BLC Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; P.SetRecord(R); P.GetRecord(R2); Lib.Next(R2, 'key', Res);
        Lib.Expect('[3] Yes ins | none | none | -', Res);
    end;

    [Test]
    procedure L_InsKey_W_Transfer_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.TransferFields(R); Lib.Next(R2, 'none', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Transfer_calc()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.TransferFields(R); Lib.Next(R2, 'calc', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Transfer_open()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.TransferFields(R); Lib.Next(R2, 'open', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Transfer_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.TransferFields(R); Lib.Next(R2, 'empty', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Transfer_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.TransferFields(R); Lib.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Transfer_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.TransferFields(R); Lib.Next(R2, 'long', Res);
        Lib.Expect('0123456[7] Yes ins | none | 0123456[7] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Transfer_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.TransferFields(R); Lib.Next(R2, 'clear', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Transfer_clearwrite()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.TransferFields(R); Lib.Next(R2, 'clearwrite', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Transfer_assign()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.TransferFields(R); Lib.Next(R2, 'assign', Res);
        Lib.Expect('zz[2] Yes ins | none | zz[2] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Transfer_key()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.TransferFields(R); Lib.Next(R2, 'key', Res);
        Lib.Expect('- No ins | none | none | -', Res);
    end;

    [Test]
    procedure L_InsKey_W_Field_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 2; R2.Data := R.Data; Lib.Next(R2, 'none', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Field_calc()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 2; R2.Data := R.Data; Lib.Next(R2, 'calc', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Field_open()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 2; R2.Data := R.Data; Lib.Next(R2, 'open', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Field_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 2; R2.Data := R.Data; Lib.Next(R2, 'empty', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Field_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 2; R2.Data := R.Data; Lib.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Field_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 2; R2.Data := R.Data; Lib.Next(R2, 'long', Res);
        Lib.Expect('0123456[7] Yes ins | none | 0123456[7] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Field_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 2; R2.Data := R.Data; Lib.Next(R2, 'clear', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Field_clearwrite()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 2; R2.Data := R.Data; Lib.Next(R2, 'clearwrite', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Field_assign()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 2; R2.Data := R.Data; Lib.Next(R2, 'assign', Res);
        Lib.Expect('zz[2] Yes ins | none | zz[2] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Field_key()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 2; R2.Data := R.Data; Lib.Next(R2, 'key', Res);
        Lib.Expect('- No ins | none | none | -', Res);
    end;

    [Test]
    procedure L_InsKey_W_Stored_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; D: Record "NB BLC Row";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; D := R; R2 := D; Lib.Next(R2, 'none', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Stored_calc()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; D: Record "NB BLC Row";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; D := R; R2 := D; Lib.Next(R2, 'calc', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Stored_open()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; D: Record "NB BLC Row";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; D := R; R2 := D; Lib.Next(R2, 'open', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Stored_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; D: Record "NB BLC Row";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; D := R; R2 := D; Lib.Next(R2, 'empty', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Stored_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; D: Record "NB BLC Row";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; D := R; R2 := D; Lib.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Stored_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; D: Record "NB BLC Row";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; D := R; R2 := D; Lib.Next(R2, 'long', Res);
        Lib.Expect('0123456[7] Yes ins | none | 0123456[7] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Stored_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; D: Record "NB BLC Row";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; D := R; R2 := D; Lib.Next(R2, 'clear', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Stored_clearwrite()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; D: Record "NB BLC Row";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; D := R; R2 := D; Lib.Next(R2, 'clearwrite', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Stored_assign()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; D: Record "NB BLC Row";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; D := R; R2 := D; Lib.Next(R2, 'assign', Res);
        Lib.Expect('zz[2] Yes ins | none | zz[2] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Stored_key()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; D: Record "NB BLC Row";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; D := R; R2 := D; Lib.Next(R2, 'key', Res);
        Lib.Expect('[3] Yes ins | none | none | -', Res);
    end;

    [Test]
    procedure L_FailIns_W_Own_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.Next(R, 'none', Res);
        Lib.Expect('[3] Yes ins | abc[3] | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Own_calc()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.Next(R, 'calc', Res);
        Lib.Expect('- No ins | abc[3] | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Own_open()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.Next(R, 'open', Res);
        Lib.Expect('[3] Yes ins | abc[3] | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Own_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.Next(R, 'empty', Res);
        Lib.Expect('- No ins | abc[3] | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Own_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.Next(R, 'short', Res);
        Lib.Expect('Z[1] Yes ins | abc[3] | Z[1] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Own_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.Next(R, 'long', Res);
        Lib.Expect('0123456[7] Yes ins | abc[3] | 0123456[7] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Own_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.Next(R, 'clear', Res);
        Lib.Expect('- No ins | abc[3] | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Own_clearwrite()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.Next(R, 'clearwrite', Res);
        Lib.Expect('Z[1] Yes ins | abc[3] | Z[1] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Own_assign()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.Next(R, 'assign', Res);
        Lib.Expect('zz[2] Yes ins | abc[3] | zz[2] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Own_key()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.Next(R, 'key', Res);
        Lib.Expect('[3] Yes ins | abc[3] | none | -', Res);
    end;

    [Test]
    procedure L_FailIns_W_Assign_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2 := R; Lib.Next(R2, 'none', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Assign_calc()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2 := R; Lib.Next(R2, 'calc', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Assign_open()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2 := R; Lib.Next(R2, 'open', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Assign_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2 := R; Lib.Next(R2, 'empty', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Assign_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2 := R; Lib.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Assign_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2 := R; Lib.Next(R2, 'long', Res);
        Lib.Expect('0123456[7] Yes ins | none | 0123456[7] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Assign_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2 := R; Lib.Next(R2, 'clear', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Assign_clearwrite()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2 := R; Lib.Next(R2, 'clearwrite', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Assign_assign()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2 := R; Lib.Next(R2, 'assign', Res);
        Lib.Expect('zz[2] Yes ins | none | zz[2] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Assign_key()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2 := R; Lib.Next(R2, 'key', Res);
        Lib.Expect('[3] Yes ins | none | none | -', Res);
    end;

    [Test]
    procedure L_FailIns_W_AssignTwice_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; C: Record "NB BLC Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2 := R; C := R2; Lib.Next(C, 'none', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_AssignTwice_calc()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; C: Record "NB BLC Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2 := R; C := R2; Lib.Next(C, 'calc', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_AssignTwice_open()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; C: Record "NB BLC Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2 := R; C := R2; Lib.Next(C, 'open', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_AssignTwice_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; C: Record "NB BLC Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2 := R; C := R2; Lib.Next(C, 'empty', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_AssignTwice_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; C: Record "NB BLC Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2 := R; C := R2; Lib.Next(C, 'short', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_AssignTwice_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; C: Record "NB BLC Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2 := R; C := R2; Lib.Next(C, 'long', Res);
        Lib.Expect('0123456[7] Yes ins | none | 0123456[7] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_AssignTwice_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; C: Record "NB BLC Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2 := R; C := R2; Lib.Next(C, 'clear', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_AssignTwice_clearwrite()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; C: Record "NB BLC Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2 := R; C := R2; Lib.Next(C, 'clearwrite', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_AssignTwice_assign()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; C: Record "NB BLC Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2 := R; C := R2; Lib.Next(C, 'assign', Res);
        Lib.Expect('zz[2] Yes ins | none | zz[2] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_AssignTwice_key()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; C: Record "NB BLC Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2 := R; C := R2; Lib.Next(C, 'key', Res);
        Lib.Expect('[3] Yes ins | none | none | -', Res);
    end;

    [Test]
    procedure L_FailIns_W_Plain_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.PlainN(R, 'none', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Plain_calc()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.PlainN(R, 'calc', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Plain_open()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.PlainN(R, 'open', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Plain_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.PlainN(R, 'empty', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Plain_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.PlainN(R, 'short', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Plain_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.PlainN(R, 'long', Res);
        Lib.Expect('0123456[7] Yes ins | none | 0123456[7] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Plain_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.PlainN(R, 'clear', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Plain_clearwrite()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.PlainN(R, 'clearwrite', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Plain_assign()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.PlainN(R, 'assign', Res);
        Lib.Expect('zz[2] Yes ins | none | zz[2] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Plain_key()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.PlainN(R, 'key', Res);
        Lib.Expect('[3] Yes ins | none | none | -', Res);
    end;

    [Test]
    procedure L_FailIns_W_Attr_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.AttrN(R, 'none', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Attr_calc()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.AttrN(R, 'calc', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Attr_open()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.AttrN(R, 'open', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Attr_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.AttrN(R, 'empty', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Attr_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.AttrN(R, 'short', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Attr_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.AttrN(R, 'long', Res);
        Lib.Expect('0123456[7] Yes ins | none | 0123456[7] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Attr_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.AttrN(R, 'clear', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Attr_clearwrite()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.AttrN(R, 'clearwrite', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Attr_assign()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.AttrN(R, 'assign', Res);
        Lib.Expect('zz[2] Yes ins | none | zz[2] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Attr_key()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.AttrN(R, 'key', Res);
        Lib.Expect('[3] Yes ins | none | none | -', Res);
    end;

    [Test]
    procedure L_FailIns_W_Copy_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Copy(R); Lib.Next(R2, 'none', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Copy_calc()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Copy(R); Lib.Next(R2, 'calc', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Copy_open()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Copy(R); Lib.Next(R2, 'open', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Copy_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Copy(R); Lib.Next(R2, 'empty', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Copy_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Copy(R); Lib.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Copy_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Copy(R); Lib.Next(R2, 'long', Res);
        Lib.Expect('0123456[7] Yes ins | none | 0123456[7] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Copy_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Copy(R); Lib.Next(R2, 'clear', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Copy_clearwrite()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Copy(R); Lib.Next(R2, 'clearwrite', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Copy_assign()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Copy(R); Lib.Next(R2, 'assign', Res);
        Lib.Expect('zz[2] Yes ins | none | zz[2] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Copy_key()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Copy(R); Lib.Next(R2, 'key', Res);
        Lib.Expect('[3] Yes ins | none | none | -', Res);
    end;

    [Test]
    procedure L_FailIns_W_CopyShare_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Copy(R, true); Lib.Next(R2, 'none', Res);
        Lib.Expect('[3] Yes ins | abc[3] | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_CopyShare_calc()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Copy(R, true); Lib.Next(R2, 'calc', Res);
        Lib.Expect('- No ins | abc[3] | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_CopyShare_open()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Copy(R, true); Lib.Next(R2, 'open', Res);
        Lib.Expect('[3] Yes ins | abc[3] | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_CopyShare_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Copy(R, true); Lib.Next(R2, 'empty', Res);
        Lib.Expect('- No ins | abc[3] | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_CopyShare_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Copy(R, true); Lib.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes ins | abc[3] | Z[1] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_CopyShare_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Copy(R, true); Lib.Next(R2, 'long', Res);
        Lib.Expect('0123456[7] Yes ins | abc[3] | 0123456[7] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_CopyShare_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Copy(R, true); Lib.Next(R2, 'clear', Res);
        Lib.Expect('- No ins | abc[3] | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_CopyShare_clearwrite()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Copy(R, true); Lib.Next(R2, 'clearwrite', Res);
        Lib.Expect('Z[1] Yes ins | abc[3] | Z[1] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_CopyShare_assign()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Copy(R, true); Lib.Next(R2, 'assign', Res);
        Lib.Expect('zz[2] Yes ins | abc[3] | zz[2] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_CopyShare_key()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Copy(R, true); Lib.Next(R2, 'key', Res);
        Lib.Expect('[3] Yes ins | abc[3] | none | -', Res);
    end;

    [Test]
    procedure L_FailIns_W_Variant_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; V: Variant;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; V := R; R2 := V; Lib.Next(R2, 'none', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Variant_calc()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; V: Variant;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; V := R; R2 := V; Lib.Next(R2, 'calc', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Variant_open()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; V: Variant;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; V := R; R2 := V; Lib.Next(R2, 'open', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Variant_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; V: Variant;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; V := R; R2 := V; Lib.Next(R2, 'empty', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Variant_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; V: Variant;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; V := R; R2 := V; Lib.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Variant_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; V: Variant;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; V := R; R2 := V; Lib.Next(R2, 'long', Res);
        Lib.Expect('0123456[7] Yes ins | none | 0123456[7] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Variant_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; V: Variant;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; V := R; R2 := V; Lib.Next(R2, 'clear', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Variant_clearwrite()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; V: Variant;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; V := R; R2 := V; Lib.Next(R2, 'clearwrite', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Variant_assign()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; V: Variant;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; V := R; R2 := V; Lib.Next(R2, 'assign', Res);
        Lib.Expect('zz[2] Yes ins | none | zz[2] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Variant_key()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; V: Variant;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; V := R; R2 := V; Lib.Next(R2, 'key', Res);
        Lib.Expect('[3] Yes ins | none | none | -', Res);
    end;

    [Test]
    procedure L_FailIns_W_GetSetTable_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; A.GetTable(R); A.SetTable(R2); Lib.Next(R2, 'none', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_GetSetTable_calc()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; A.GetTable(R); A.SetTable(R2); Lib.Next(R2, 'calc', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_GetSetTable_open()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; A.GetTable(R); A.SetTable(R2); Lib.Next(R2, 'open', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_GetSetTable_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; A.GetTable(R); A.SetTable(R2); Lib.Next(R2, 'empty', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_GetSetTable_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; A.GetTable(R); A.SetTable(R2); Lib.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_GetSetTable_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; A.GetTable(R); A.SetTable(R2); Lib.Next(R2, 'long', Res);
        Lib.Expect('0123456[7] Yes ins | none | 0123456[7] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_GetSetTable_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; A.GetTable(R); A.SetTable(R2); Lib.Next(R2, 'clear', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_GetSetTable_clearwrite()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; A.GetTable(R); A.SetTable(R2); Lib.Next(R2, 'clearwrite', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_GetSetTable_assign()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; A.GetTable(R); A.SetTable(R2); Lib.Next(R2, 'assign', Res);
        Lib.Expect('zz[2] Yes ins | none | zz[2] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_GetSetTable_key()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; A.GetTable(R); A.SetTable(R2); Lib.Next(R2, 'key', Res);
        Lib.Expect('[3] Yes ins | none | none | -', Res);
    end;

    [Test]
    procedure L_FailIns_W_Duplicate_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Next(R2, 'none', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Duplicate_calc()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Next(R2, 'calc', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Duplicate_open()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Next(R2, 'open', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Duplicate_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Next(R2, 'empty', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Duplicate_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Duplicate_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Next(R2, 'long', Res);
        Lib.Expect('0123456[7] Yes ins | none | 0123456[7] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Duplicate_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Next(R2, 'clear', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Duplicate_clearwrite()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Next(R2, 'clearwrite', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Duplicate_assign()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Next(R2, 'assign', Res);
        Lib.Expect('zz[2] Yes ins | none | zz[2] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Duplicate_key()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Lib.Next(R2, 'key', Res);
        Lib.Expect('[3] Yes ins | none | none | -', Res);
    end;

    [Test]
    procedure L_FailIns_W_PageRec_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; P: Page "NB BLC Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; P.SetRecord(R); P.GetRecord(R2); Lib.Next(R2, 'none', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_PageRec_calc()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; P: Page "NB BLC Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; P.SetRecord(R); P.GetRecord(R2); Lib.Next(R2, 'calc', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_PageRec_open()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; P: Page "NB BLC Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; P.SetRecord(R); P.GetRecord(R2); Lib.Next(R2, 'open', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_PageRec_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; P: Page "NB BLC Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; P.SetRecord(R); P.GetRecord(R2); Lib.Next(R2, 'empty', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_PageRec_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; P: Page "NB BLC Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; P.SetRecord(R); P.GetRecord(R2); Lib.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_PageRec_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; P: Page "NB BLC Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; P.SetRecord(R); P.GetRecord(R2); Lib.Next(R2, 'long', Res);
        Lib.Expect('0123456[7] Yes ins | none | 0123456[7] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_PageRec_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; P: Page "NB BLC Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; P.SetRecord(R); P.GetRecord(R2); Lib.Next(R2, 'clear', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_PageRec_clearwrite()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; P: Page "NB BLC Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; P.SetRecord(R); P.GetRecord(R2); Lib.Next(R2, 'clearwrite', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_PageRec_assign()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; P: Page "NB BLC Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; P.SetRecord(R); P.GetRecord(R2); Lib.Next(R2, 'assign', Res);
        Lib.Expect('zz[2] Yes ins | none | zz[2] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_PageRec_key()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; P: Page "NB BLC Page";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; P.SetRecord(R); P.GetRecord(R2); Lib.Next(R2, 'key', Res);
        Lib.Expect('[3] Yes ins | none | none | -', Res);
    end;

    [Test]
    procedure L_FailIns_W_Transfer_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.TransferFields(R); Lib.Next(R2, 'none', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Transfer_calc()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.TransferFields(R); Lib.Next(R2, 'calc', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Transfer_open()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.TransferFields(R); Lib.Next(R2, 'open', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Transfer_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.TransferFields(R); Lib.Next(R2, 'empty', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Transfer_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.TransferFields(R); Lib.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Transfer_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.TransferFields(R); Lib.Next(R2, 'long', Res);
        Lib.Expect('0123456[7] Yes ins | none | 0123456[7] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Transfer_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.TransferFields(R); Lib.Next(R2, 'clear', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Transfer_clearwrite()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.TransferFields(R); Lib.Next(R2, 'clearwrite', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Transfer_assign()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.TransferFields(R); Lib.Next(R2, 'assign', Res);
        Lib.Expect('zz[2] Yes ins | none | zz[2] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Transfer_key()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.TransferFields(R); Lib.Next(R2, 'key', Res);
        Lib.Expect('- No ins | none | none | -', Res);
    end;

    [Test]
    procedure L_FailIns_W_Field_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Key1 := 2; R2.Data := R.Data; Lib.Next(R2, 'none', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Field_calc()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Key1 := 2; R2.Data := R.Data; Lib.Next(R2, 'calc', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Field_open()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Key1 := 2; R2.Data := R.Data; Lib.Next(R2, 'open', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Field_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Key1 := 2; R2.Data := R.Data; Lib.Next(R2, 'empty', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Field_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Key1 := 2; R2.Data := R.Data; Lib.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Field_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Key1 := 2; R2.Data := R.Data; Lib.Next(R2, 'long', Res);
        Lib.Expect('0123456[7] Yes ins | none | 0123456[7] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Field_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Key1 := 2; R2.Data := R.Data; Lib.Next(R2, 'clear', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Field_clearwrite()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Key1 := 2; R2.Data := R.Data; Lib.Next(R2, 'clearwrite', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Field_assign()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Key1 := 2; R2.Data := R.Data; Lib.Next(R2, 'assign', Res);
        Lib.Expect('zz[2] Yes ins | none | zz[2] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Field_key()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2.Key1 := 2; R2.Data := R.Data; Lib.Next(R2, 'key', Res);
        Lib.Expect('- No ins | none | none | -', Res);
    end;

    [Test]
    procedure L_FailIns_W_Stored_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; D: Record "NB BLC Row";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; D := R; R2 := D; Lib.Next(R2, 'none', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Stored_calc()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; D: Record "NB BLC Row";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; D := R; R2 := D; Lib.Next(R2, 'calc', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Stored_open()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; D: Record "NB BLC Row";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; D := R; R2 := D; Lib.Next(R2, 'open', Res);
        Lib.Expect('[3] Yes ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Stored_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; D: Record "NB BLC Row";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; D := R; R2 := D; Lib.Next(R2, 'empty', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Stored_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; D: Record "NB BLC Row";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; D := R; R2 := D; Lib.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Stored_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; D: Record "NB BLC Row";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; D := R; R2 := D; Lib.Next(R2, 'long', Res);
        Lib.Expect('0123456[7] Yes ins | none | 0123456[7] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Stored_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; D: Record "NB BLC Row";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; D := R; R2 := D; Lib.Next(R2, 'clear', Res);
        Lib.Expect('- No ins | none | - | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Stored_clearwrite()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; D: Record "NB BLC Row";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; D := R; R2 := D; Lib.Next(R2, 'clearwrite', Res);
        Lib.Expect('Z[1] Yes ins | none | Z[1] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Stored_assign()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; D: Record "NB BLC Row";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; D := R; R2 := D; Lib.Next(R2, 'assign', Res);
        Lib.Expect('zz[2] Yes ins | none | zz[2] | none', Res);
    end;

    [Test]
    procedure L_FailIns_W_Stored_key()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; D: Record "NB BLC Row";
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; D := R; R2 := D; Lib.Next(R2, 'key', Res);
        Lib.Expect('[3] Yes ins | none | none | -', Res);
    end;

    [Test]
    procedure S_InsKey_W_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); R.Key1 := 2; Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure S_InsKey_W_Init_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); R.Key1 := 2; R.Init(); I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc - | abc[3]', Res);
    end;

    [Test]
    procedure S_InsKey_W_ClearRec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); R.Key1 := 2; Clear(R); I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc - | abc[3]', Res);
    end;

    [Test]
    procedure S_InsKey_W_Calc_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc abc[3] | abc[3]', Res);
    end;

    [Test]
    procedure S_InsKey_W_Calc_Out()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateOutStream(O); R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); O.WriteText('late'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc[3] | late[4]', Res);
    end;

    [Test]
    procedure S_InsKey_W_RecAssign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); R.Key1 := 2; Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure S_InsKey_W_TransferRec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); R.Key1 := 2; Lib.Write(Src, 'xyz'); R.TransferFields(Src); I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure S_FailIns_W_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); if not R.Insert() then R.Key1 := 2; Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure S_FailIns_W_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); if not R.Insert() then R.Key1 := 2; Clear(R.Data); I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc - | abc[3]', Res);
    end;

    [Test]
    procedure S_FailIns_W_ClearWrite_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); if not R.Insert() then R.Key1 := 2; Clear(R.Data); Lib.Write(R, 'xyz'); I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure S_FailIns_W_Init_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); if not R.Insert() then R.Key1 := 2; R.Init(); I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc - | abc[3]', Res);
    end;

    [Test]
    procedure S_FailIns_W_ClearRec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); if not R.Insert() then R.Key1 := 2; Clear(R); I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc - | abc[3]', Res);
    end;

    [Test]
    procedure S_FailIns_W_Calc_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); if not R.Insert() then R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc abc[3] | abc[3]', Res);
    end;

    [Test]
    procedure S_FailIns_W_Calc_Out()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateOutStream(O); if not R.Insert() then R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); O.WriteText('late'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc[3] | late[4]', Res);
    end;

    [Test]
    procedure S_FailIns_W_RecAssign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); if not R.Insert() then R.Key1 := 2; Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure S_FailIns_W_TransferRec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); if not R.Insert() then R.Key1 := 2; Lib.Write(Src, 'xyz'); R.TransferFields(Src); I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure T_InsKey_W_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure T_InsKey_W_Init_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateInStream(I); R.Init(); I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('- | abc[3]', Res);
    end;

    [Test]
    procedure T_InsKey_W_ClearRec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateInStream(I); Clear(R); I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('- | abc[3]', Res);
    end;

    [Test]
    procedure T_InsKey_W_Calc_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; R.CalcFields(Data); I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc abc[3] | abc[3]', Res);
    end;

    [Test]
    procedure T_InsKey_W_RecAssign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure T_InsKey_W_TransferRec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R.TransferFields(Src); I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure T_FailIns_W_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure T_FailIns_W_Assign_Out()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('late'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('late[4] | abc[3]', Res);
    end;

    [Test]
    procedure T_FailIns_W_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateInStream(I); Clear(R.Data); I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('- | abc[3]', Res);
    end;

    [Test]
    procedure T_FailIns_W_Clear_Out()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('late'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('late[4] | abc[3]', Res);
    end;

    [Test]
    procedure T_FailIns_W_ClearWrite_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateInStream(I); Clear(R.Data); Lib.Write(R, 'xyz'); I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure T_FailIns_W_Init_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateInStream(I); R.Init(); I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('- | abc[3]', Res);
    end;

    [Test]
    procedure T_FailIns_W_Init_Out()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Init(); O.WriteText('late'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('- | abc[3]', Res);
    end;

    [Test]
    procedure T_FailIns_W_ClearRec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateInStream(I); Clear(R); I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('- | abc[3]', Res);
    end;

    [Test]
    procedure T_FailIns_W_ClearRec_Out()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); Clear(R); O.WriteText('late'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('- | abc[3]', Res);
    end;

    [Test]
    procedure T_FailIns_W_Calc_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; R.CalcFields(Data); I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc abc[3] | abc[3]', Res);
    end;

    [Test]
    procedure T_FailIns_W_Calc_Out()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); O.WriteText('late'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('late[4] | abc[3]', Res);
    end;

    [Test]
    procedure T_FailIns_W_RecAssign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure T_FailIns_W_RecAssign_Out()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('late'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure T_FailIns_W_TransferRec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R.TransferFields(Src); I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure T_FailIns_W_TransferRec_Out()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.TransferFields(Src); O.WriteText('late'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure U_FailIns_Calc_empty()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); O.WriteText('');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- ins | abc[3] | -', Res);
    end;

    [Test]
    procedure U_FailIns_Calc_short()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); O.WriteText('Z');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] ins | abc[3] | Z[1]', Res);
    end;

    [Test]
    procedure U_FailIns_Calc_long()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); O.WriteText('0123456');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] ins | abc[3] | 0123456[7]', Res);
    end;

    [Test]
    procedure U_FailIns_Calc_two()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); O.WriteText('Z'); O.WriteText('Y');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('ZY[2] ins | abc[3] | ZY[2]', Res);
    end;

    [Test]
    procedure U_FailIns_KeyCalc_empty()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); O.WriteText('');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure U_FailIns_KeyCalc_short()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); O.WriteText('Z');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Zbc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure U_FailIns_KeyCalc_long()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); O.WriteText('0123456');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] | abc[3] | none', Res);
    end;

    [Test]
    procedure U_FailIns_KeyCalc_two()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); O.WriteText('Z'); O.WriteText('Y');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('ZYc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure U_FailIns_KeyBack_empty()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; O.WriteText('');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | none', Res);
    end;

    [Test]
    procedure U_FailIns_KeyBack_short()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; O.WriteText('Z');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | abc[3] | none', Res);
    end;

    [Test]
    procedure U_FailIns_KeyBack_long()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; O.WriteText('0123456');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] | abc[3] | none', Res);
    end;

    [Test]
    procedure U_FailIns_KeyBack_two()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; O.WriteText('Z'); O.WriteText('Y');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('ZY[2] | abc[3] | none', Res);
    end;

    [Test]
    procedure U_FailIns_Insert_empty()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Insert(); O.WriteText('');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure U_FailIns_Insert_short()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Insert(); O.WriteText('Z');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | abc[3] | Z[1]', Res);
    end;

    [Test]
    procedure U_FailIns_Insert_long()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Insert(); O.WriteText('0123456');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] | abc[3] | 0123456[7]', Res);
    end;

    [Test]
    procedure U_FailIns_Insert_two()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Insert(); O.WriteText('Z'); O.WriteText('Y');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('ZY[2] | abc[3] | ZY[2]', Res);
    end;

    [Test]
    procedure U_FailIns_Read_empty()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); if R.Data.HasValue() then; R.Data.CreateInStream(I); I.ReadText(X); O.WriteText('');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- ins | abc[3] | -', Res);
    end;

    [Test]
    procedure U_FailIns_Read_short()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); if R.Data.HasValue() then; R.Data.CreateInStream(I); I.ReadText(X); O.WriteText('Z');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] ins | abc[3] | Z[1]', Res);
    end;

    [Test]
    procedure U_FailIns_Read_long()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); if R.Data.HasValue() then; R.Data.CreateInStream(I); I.ReadText(X); O.WriteText('0123456');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] ins | abc[3] | 0123456[7]', Res);
    end;

    [Test]
    procedure U_FailIns_Read_two()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); if R.Data.HasValue() then; R.Data.CreateInStream(I); I.ReadText(X); O.WriteText('Z'); O.WriteText('Y');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('ZY[2] ins | abc[3] | ZY[2]', Res);
    end;

    [Test]
    procedure U_FailIns_KeyAgain_empty()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 3; O.WriteText('');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- ins | abc[3] | none', Res);
    end;

    [Test]
    procedure U_FailIns_KeyAgain_short()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 3; O.WriteText('Z');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] ins | abc[3] | none', Res);
    end;

    [Test]
    procedure U_FailIns_KeyAgain_long()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 3; O.WriteText('0123456');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] ins | abc[3] | none', Res);
    end;

    [Test]
    procedure U_FailIns_KeyAgain_two()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 3; O.WriteText('Z'); O.WriteText('Y');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('ZY[2] ins | abc[3] | none', Res);
    end;

    [Test]
    procedure U_FailIns_Second_empty()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Data.CreateOutStream(O2); O.WriteText('');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- ins | abc[3] | -', Res);
    end;

    [Test]
    procedure U_FailIns_Second_short()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Data.CreateOutStream(O2); O.WriteText('Z');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] ins | abc[3] | Z[1]', Res);
    end;

    [Test]
    procedure U_FailIns_Second_long()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Data.CreateOutStream(O2); O.WriteText('0123456');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] ins | abc[3] | 0123456[7]', Res);
    end;

    [Test]
    procedure U_FailIns_Second_two()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Data.CreateOutStream(O2); O.WriteText('Z'); O.WriteText('Y');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('ZY[2] ins | abc[3] | ZY[2]', Res);
    end;

    [Test]
    procedure U_FailIns_WriteSecond_empty()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Data.CreateOutStream(O2); O2.WriteText('zz'); O.WriteText('');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] ins | abc[3] | zz[2]', Res);
    end;

    [Test]
    procedure U_FailIns_CopyBack_empty()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R2 := R; R := R2; O.WriteText('');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('[3] ins | abc[3] | -', Res);
    end;

    [Test]
    procedure U_FailIns_CopyBack_short()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R2 := R; R := R2; O.WriteText('Z');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('[3] ins | abc[3] | -', Res);
    end;

    [Test]
    procedure U_FailIns_CopyBack_long()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R2 := R; R := R2; O.WriteText('0123456');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('[3] ins | abc[3] | -', Res);
    end;

    [Test]
    procedure U_FailIns_CopyBack_two()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R2 := R; R := R2; O.WriteText('Z'); O.WriteText('Y');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('[3] ins | abc[3] | -', Res);
    end;

    [Test]
    procedure U_FailIns_ClearOld_empty()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- ins | abc[3] | -', Res);
    end;

    [Test]
    procedure U_FailIns_ClearOld_short()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('Z');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] ins | abc[3] | Z[1]', Res);
    end;

    [Test]
    procedure U_FailIns_ClearOld_long()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('0123456');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] ins | abc[3] | 0123456[7]', Res);
    end;

    [Test]
    procedure U_FailIns_ClearOld_two()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('Z'); O.WriteText('Y');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('ZY[2] ins | abc[3] | ZY[2]', Res);
    end;

    [Test]
    procedure U_FailIns_ClearWrite_empty()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); Clear(R.Data); Lib.Write(R, 'xyz'); O.WriteText('');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('xyz[3] ins | abc[3] | xyz[3]', Res);
    end;

    [Test]
    procedure V_RoundTrip_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); A.SetTable(R); R.Data.CreateOutStream(O2); O2.WriteText('');
        Res := Format(R.Data.Length());
        Lib.Expect('0', Res);
    end;

    [Test]
    procedure V_RoundTrip_empty_Rows()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); A.SetTable(R); R.Data.CreateOutStream(O2); O2.WriteText('');
        Res := Format(R.Data.Length()); Res += ' | ' + Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0 | - | abc[3]', Res);
    end;

    [Test]
    procedure V_RoundTrip_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); A.SetTable(R); R.Data.CreateOutStream(O2); O2.WriteText('Z');
        Res := Format(R.Data.Length());
        Lib.Expect('1', Res);
    end;

    [Test]
    procedure V_RoundTrip_short_Rows()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); A.SetTable(R); R.Data.CreateOutStream(O2); O2.WriteText('Z');
        Res := Format(R.Data.Length()); Res += ' | ' + Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('1 | Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure V_RoundTrip_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); A.SetTable(R); R.Data.CreateOutStream(O2); O2.WriteText('0123456');
        Res := Format(R.Data.Length());
        Lib.Expect('7', Res);
    end;

    [Test]
    procedure V_RoundTrip_long_Rows()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); A.SetTable(R); R.Data.CreateOutStream(O2); O2.WriteText('0123456');
        Res := Format(R.Data.Length()); Res += ' | ' + Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('7 | 0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure V_RoundTrip_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); A.SetTable(R); Clear(R.Data);
        Res := Format(R.Data.Length());
        Lib.Expect('0', Res);
    end;

    [Test]
    procedure V_RoundTrip_clear_Rows()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); A.SetTable(R); Clear(R.Data);
        Res := Format(R.Data.Length()); Res += ' | ' + Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0 | - | abc[3]', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Own_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; Hand.Next(R, 'none', Res);
        Lib.Expect('[3] Yes', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Assign_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; Hand.Next(R2, 'none', Res);
        Lib.Expect('[3] Yes', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Assign_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; Hand.Next(R2, 'empty', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Assign_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; Hand.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Assign_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; Hand.Next(R2, 'clear', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_AssignTwice_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; C: Record "NB BLC Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; C := R2; Hand.Next(C, 'none', Res);
        Lib.Expect('[3] Yes', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_AssignTwice_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; C: Record "NB BLC Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; C := R2; Hand.Next(C, 'empty', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_AssignTwice_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; C: Record "NB BLC Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; C := R2; Hand.Next(C, 'short', Res);
        Lib.Expect('Z[1] Yes', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_AssignTwice_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; C: Record "NB BLC Row" temporary;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; C := R2; Hand.Next(C, 'clear', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Plain_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; Hand.PlainN(R, 'none', Res);
        Lib.Expect('[3] Yes', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Plain_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; Hand.PlainN(R, 'empty', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Plain_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; Hand.PlainN(R, 'short', Res);
        Lib.Expect('Z[1] Yes', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Plain_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; Hand.PlainN(R, 'clear', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Attr_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; Hand.AttrN(R, 'none', Res);
        Lib.Expect('[3] Yes', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Attr_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; Hand.AttrN(R, 'empty', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Attr_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; Hand.AttrN(R, 'short', Res);
        Lib.Expect('Z[1] Yes', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Attr_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; Hand.AttrN(R, 'clear', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Copy_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Copy(R); Hand.Next(R2, 'none', Res);
        Lib.Expect('[3] Yes', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Copy_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Copy(R); Hand.Next(R2, 'empty', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Copy_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Copy(R); Hand.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Copy_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Copy(R); Hand.Next(R2, 'clear', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_CopyShare_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Copy(R, true); Hand.Next(R2, 'none', Res);
        Lib.Expect('[3] Yes', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_CopyShare_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Copy(R, true); Hand.Next(R2, 'empty', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_CopyShare_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Copy(R, true); Hand.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_CopyShare_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Copy(R, true); Hand.Next(R2, 'clear', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Variant_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; V: Variant;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; V := R; R2 := V; Hand.Next(R2, 'none', Res);
        Lib.Expect('[3] Yes', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Variant_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; V: Variant;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; V := R; R2 := V; Hand.Next(R2, 'empty', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Variant_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; V: Variant;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; V := R; R2 := V; Hand.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Variant_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; V: Variant;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; V := R; R2 := V; Hand.Next(R2, 'clear', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_GetSetTable_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); A.SetTable(R2); Hand.Next(R2, 'none', Res);
        Lib.Expect('[3] Yes', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_GetSetTable_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); A.SetTable(R2); Hand.Next(R2, 'empty', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_GetSetTable_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); A.SetTable(R2); Hand.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_GetSetTable_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); A.SetTable(R2); Hand.Next(R2, 'clear', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Duplicate_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Hand.Next(R2, 'none', Res);
        Lib.Expect('[3] Yes', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Duplicate_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Hand.Next(R2, 'empty', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Duplicate_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Hand.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Duplicate_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; A, B: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; A.GetTable(R); B := A.Duplicate(); B.SetTable(R2); Hand.Next(R2, 'clear', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_PageRec_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; P: Page "NB BLC Page";
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; P.SetRecord(R); P.GetRecord(R2); Hand.Next(R2, 'none', Res);
        Lib.Expect('[3] Yes', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_PageRec_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; P: Page "NB BLC Page";
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; P.SetRecord(R); P.GetRecord(R2); Hand.Next(R2, 'empty', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_PageRec_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; P: Page "NB BLC Page";
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; P.SetRecord(R); P.GetRecord(R2); Hand.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_PageRec_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; P: Page "NB BLC Page";
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; P.SetRecord(R); P.GetRecord(R2); Hand.Next(R2, 'clear', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Transfer_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.TransferFields(R); Hand.Next(R2, 'none', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Transfer_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.TransferFields(R); Hand.Next(R2, 'empty', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Transfer_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.TransferFields(R); Hand.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Transfer_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.TransferFields(R); Hand.Next(R2, 'clear', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Field_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 2; R2.Data := R.Data; Hand.Next(R2, 'none', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Field_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 2; R2.Data := R.Data; Hand.Next(R2, 'empty', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Field_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 2; R2.Data := R.Data; Hand.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Field_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 2; R2.Data := R.Data; Hand.Next(R2, 'clear', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Stored_none()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; D: Record "NB BLC Row";
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; D := R; R2 := D; Hand.Next(R2, 'none', Res);
        Lib.Expect('[3] Yes', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Stored_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; D: Record "NB BLC Row";
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; D := R; R2 := D; Hand.Next(R2, 'empty', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Stored_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; D: Record "NB BLC Row";
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; D := R; R2 := D; Hand.Next(R2, 'short', Res);
        Lib.Expect('Z[1] Yes', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Stored_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; D: Record "NB BLC Row";
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; D := R; R2 := D; Hand.Next(R2, 'clear', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandS_InsKey_W_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); R.Key1 := 2; Hand.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' '; 
        Lib.Expect('abc', Res);
    end;

    [Test]
    procedure HandS_InsKey_W_Init_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); R.Key1 := 2; R.Init(); I.ReadText(X); Res := X + ' '; 
        Lib.Expect('abc', Res);
    end;

    [Test]
    procedure HandS_InsKey_W_ClearRec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); R.Key1 := 2; Clear(R); I.ReadText(X); Res := X + ' '; 
        Lib.Expect('abc', Res);
    end;

    [Test]
    procedure HandS_InsKey_W_Get_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); R.Key1 := 2; if R.Get(1) then; I.ReadText(X); Res := X + ' '; 
        Lib.Expect('abc', Res);
    end;

    [Test]
    procedure HandS_InsKey_W_Calc_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); I.ReadText(X); Res := X + ' '; 
        Lib.Expect('abc', Res);
    end;

    [Test]
    procedure HandS_InsKey_W_RecAssign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); R.Key1 := 2; Hand.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' '; 
        Lib.Expect('abc', Res);
    end;

    [Test]
    procedure HandS_InsKey_W_TransferRec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); R.Key1 := 2; Hand.Write(Src, 'xyz'); R.TransferFields(Src); I.ReadText(X); Res := X + ' '; 
        Lib.Expect('abc', Res);
    end;

    [Test]
    procedure HandS_FailIns_W_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); if not R.Insert() then R.Key1 := 2; Hand.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' '; 
        Lib.Expect('abc', Res);
    end;

    [Test]
    procedure HandS_FailIns_W_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); if not R.Insert() then R.Key1 := 2; Clear(R.Data); I.ReadText(X); Res := X + ' '; 
        Lib.Expect('abc', Res);
    end;

    [Test]
    procedure HandS_FailIns_W_ClearWrite_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); if not R.Insert() then R.Key1 := 2; Clear(R.Data); Hand.Write(R, 'xyz'); I.ReadText(X); Res := X + ' '; 
        Lib.Expect('abc', Res);
    end;

    [Test]
    procedure HandS_FailIns_W_Init_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); if not R.Insert() then R.Key1 := 2; R.Init(); I.ReadText(X); Res := X + ' '; 
        Lib.Expect('abc', Res);
    end;

    [Test]
    procedure HandS_FailIns_W_ClearRec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); if not R.Insert() then R.Key1 := 2; Clear(R); I.ReadText(X); Res := X + ' '; 
        Lib.Expect('abc', Res);
    end;

    [Test]
    procedure HandS_FailIns_W_Get_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); if not R.Insert() then R.Key1 := 2; if R.Get(1) then; I.ReadText(X); Res := X + ' '; 
        Lib.Expect('abc', Res);
    end;

    [Test]
    procedure HandS_FailIns_W_Calc_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); if not R.Insert() then R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); I.ReadText(X); Res := X + ' '; 
        Lib.Expect('abc', Res);
    end;

    [Test]
    procedure HandS_FailIns_W_RecAssign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); if not R.Insert() then R.Key1 := 2; Hand.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' '; 
        Lib.Expect('abc', Res);
    end;

    [Test]
    procedure HandS_FailIns_W_TransferRec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); if not R.Insert() then R.Key1 := 2; Hand.Write(Src, 'xyz'); R.TransferFields(Src); I.ReadText(X); Res := X + ' '; 
        Lib.Expect('abc', Res);
    end;

    [Test]
    procedure L_InsKey_W_Own_open()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Next(R, 'open', Res);
        Lib.Expect('[3] Yes ins | abc[3] | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Own_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Next(R, 'empty', Res);
        Lib.Expect('- No ins | abc[3] | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Own_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Next(R, 'short', Res);
        Lib.Expect('Z[1] Yes ins | abc[3] | Z[1] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Own_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Next(R, 'long', Res);
        Lib.Expect('0123456[7] Yes ins | abc[3] | 0123456[7] | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Own_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Next(R, 'clear', Res);
        Lib.Expect('- No ins | abc[3] | - | none', Res);
    end;

    [Test]
    procedure L_InsKey_W_Own_clearwrite()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Next(R, 'clearwrite', Res);
        Lib.Expect('Z[1] Yes ins | abc[3] | Z[1] | none', Res);
    end;

    [Test]
    procedure S_InsKey_W_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); R.Key1 := 2; Clear(R.Data); I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc - | abc[3]', Res);
    end;

    [Test]
    procedure S_InsKey_W_ClearWrite_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); R.Key1 := 2; Clear(R.Data); Lib.Write(R, 'xyz'); I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure T_InsKey_W_Assign_Out()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('late'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('late[4] | abc[3]', Res);
    end;

    [Test]
    procedure T_InsKey_W_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateInStream(I); Clear(R.Data); I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('- | abc[3]', Res);
    end;

    [Test]
    procedure T_InsKey_W_Clear_Out()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('late'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('late[4] | abc[3]', Res);
    end;

    [Test]
    procedure T_InsKey_W_ClearWrite_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateInStream(I); Clear(R.Data); Lib.Write(R, 'xyz'); I.ReadText(X); Res := X + ' '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure T_InsKey_W_Init_Out()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Init(); O.WriteText('late'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('- | abc[3]', Res);
    end;

    [Test]
    procedure T_InsKey_W_ClearRec_Out()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); Clear(R); O.WriteText('late'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('- | abc[3]', Res);
    end;

    [Test]
    procedure T_InsKey_W_Calc_Out()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); O.WriteText('late'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('late[4] | abc[3]', Res);
    end;

    [Test]
    procedure T_InsKey_W_RecAssign_Out()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('late'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure T_InsKey_W_TransferRec_Out()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.TransferFields(Src); O.WriteText('late'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure U_InsKey_Calc_empty()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); O.WriteText('');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- ins | abc[3] | -', Res);
    end;

    [Test]
    procedure U_InsKey_Calc_short()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); O.WriteText('Z');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] ins | abc[3] | Z[1]', Res);
    end;

    [Test]
    procedure U_InsKey_Calc_long()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); O.WriteText('0123456');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] ins | abc[3] | 0123456[7]', Res);
    end;

    [Test]
    procedure U_InsKey_Calc_two()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); O.WriteText('Z'); O.WriteText('Y');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('ZY[2] ins | abc[3] | ZY[2]', Res);
    end;

    [Test]
    procedure U_InsKey_KeyCalc_empty()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); O.WriteText('');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('abc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure U_InsKey_KeyCalc_short()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); O.WriteText('Z');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Zbc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure U_InsKey_KeyCalc_long()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); O.WriteText('0123456');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] | abc[3] | none', Res);
    end;

    [Test]
    procedure U_InsKey_KeyCalc_two()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); O.WriteText('Z'); O.WriteText('Y');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('ZYc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure U_InsKey_KeyBack_empty()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; O.WriteText('');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | none', Res);
    end;

    [Test]
    procedure U_InsKey_KeyBack_short()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; O.WriteText('Z');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | abc[3] | none', Res);
    end;

    [Test]
    procedure U_InsKey_KeyBack_long()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; O.WriteText('0123456');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] | abc[3] | none', Res);
    end;

    [Test]
    procedure U_InsKey_KeyBack_two()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; O.WriteText('Z'); O.WriteText('Y');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('ZY[2] | abc[3] | none', Res);
    end;

    [Test]
    procedure U_InsKey_Insert_empty()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Insert(); O.WriteText('');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure U_InsKey_Insert_short()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Insert(); O.WriteText('Z');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] | abc[3] | Z[1]', Res);
    end;

    [Test]
    procedure U_InsKey_Insert_long()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Insert(); O.WriteText('0123456');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] | abc[3] | 0123456[7]', Res);
    end;

    [Test]
    procedure U_InsKey_Insert_two()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Insert(); O.WriteText('Z'); O.WriteText('Y');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('ZY[2] | abc[3] | ZY[2]', Res);
    end;

    [Test]
    procedure U_InsKey_Read_empty()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); if R.Data.HasValue() then; R.Data.CreateInStream(I); I.ReadText(X); O.WriteText('');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- ins | abc[3] | -', Res);
    end;

    [Test]
    procedure U_InsKey_Read_short()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); if R.Data.HasValue() then; R.Data.CreateInStream(I); I.ReadText(X); O.WriteText('Z');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] ins | abc[3] | Z[1]', Res);
    end;

    [Test]
    procedure U_InsKey_Read_long()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); if R.Data.HasValue() then; R.Data.CreateInStream(I); I.ReadText(X); O.WriteText('0123456');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] ins | abc[3] | 0123456[7]', Res);
    end;

    [Test]
    procedure U_InsKey_Read_two()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); if R.Data.HasValue() then; R.Data.CreateInStream(I); I.ReadText(X); O.WriteText('Z'); O.WriteText('Y');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('ZY[2] ins | abc[3] | ZY[2]', Res);
    end;

    [Test]
    procedure U_InsKey_KeyAgain_empty()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 3; O.WriteText('');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- ins | abc[3] | none', Res);
    end;

    [Test]
    procedure U_InsKey_KeyAgain_short()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 3; O.WriteText('Z');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] ins | abc[3] | none', Res);
    end;

    [Test]
    procedure U_InsKey_KeyAgain_long()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 3; O.WriteText('0123456');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] ins | abc[3] | none', Res);
    end;

    [Test]
    procedure U_InsKey_KeyAgain_two()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 3; O.WriteText('Z'); O.WriteText('Y');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('ZY[2] ins | abc[3] | none', Res);
    end;

    [Test]
    procedure U_InsKey_Second_empty()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Data.CreateOutStream(O2); O.WriteText('');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- ins | abc[3] | -', Res);
    end;

    [Test]
    procedure U_InsKey_Second_short()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Data.CreateOutStream(O2); O.WriteText('Z');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] ins | abc[3] | Z[1]', Res);
    end;

    [Test]
    procedure U_InsKey_Second_long()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Data.CreateOutStream(O2); O.WriteText('0123456');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] ins | abc[3] | 0123456[7]', Res);
    end;

    [Test]
    procedure U_InsKey_Second_two()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Data.CreateOutStream(O2); O.WriteText('Z'); O.WriteText('Y');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('ZY[2] ins | abc[3] | ZY[2]', Res);
    end;

    [Test]
    procedure U_InsKey_CopyBack_empty()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R2 := R; R := R2; O.WriteText('');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('[3] ins | abc[3] | -', Res);
    end;

    [Test]
    procedure U_InsKey_CopyBack_short()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R2 := R; R := R2; O.WriteText('Z');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('[3] ins | abc[3] | -', Res);
    end;

    [Test]
    procedure U_InsKey_CopyBack_long()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R2 := R; R := R2; O.WriteText('0123456');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('[3] ins | abc[3] | -', Res);
    end;

    [Test]
    procedure U_InsKey_CopyBack_two()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R2 := R; R := R2; O.WriteText('Z'); O.WriteText('Y');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('[3] ins | abc[3] | -', Res);
    end;

    [Test]
    procedure U_InsKey_ClearOld_empty()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- ins | abc[3] | -', Res);
    end;

    [Test]
    procedure U_InsKey_ClearOld_short()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('Z');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Z[1] ins | abc[3] | Z[1]', Res);
    end;

    [Test]
    procedure U_InsKey_ClearOld_long()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('0123456');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('0123456[7] ins | abc[3] | 0123456[7]', Res);
    end;

    [Test]
    procedure U_InsKey_ClearOld_two()
    var R, R2: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('Z'); O.WriteText('Y');
        Res := Lib.InHand(R); if R.Insert() then Res += ' ins'; Res += ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('ZY[2] ins | abc[3] | ZY[2]', Res);
    end;

    [Test]
    procedure V_Run_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Data.CreateOutStream(O2); O2.WriteText('');
        Res := Format(R.Data.Length());
        Lib.Expect('0', Res);
    end;

    [Test]
    procedure V_Run_empty_Rows()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Data.CreateOutStream(O2); O2.WriteText('');
        Res := Format(R.Data.Length()); Res += ' | ' + Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0 | - | abc[3]', Res);
    end;

    [Test]
    procedure V_Run_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Data.CreateOutStream(O2); O2.WriteText('Z');
        Res := Format(R.Data.Length());
        Lib.Expect('1', Res);
    end;

    [Test]
    procedure V_Run_short_Rows()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Data.CreateOutStream(O2); O2.WriteText('Z');
        Res := Format(R.Data.Length()); Res += ' | ' + Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('1 | Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure V_Run_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Data.CreateOutStream(O2); O2.WriteText('0123456');
        Res := Format(R.Data.Length());
        Lib.Expect('7', Res);
    end;

    [Test]
    procedure V_Run_long_Rows()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Data.CreateOutStream(O2); O2.WriteText('0123456');
        Res := Format(R.Data.Length()); Res += ' | ' + Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('7 | 0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure V_Run_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; Clear(R.Data);
        Res := Format(R.Data.Length());
        Lib.Expect('0', Res);
    end;

    [Test]
    procedure V_Run_clear_Rows()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; Clear(R.Data);
        Res := Format(R.Data.Length()); Res += ' | ' + Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0 | - | abc[3]', Res);
    end;

    [Test]
    procedure V_RunOpen_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Data.CreateOutStream(O2); O2.WriteText('Z');
        Res := Format(R.Data.Length());
        Lib.Expect('1', Res);
    end;

    [Test]
    procedure V_RunOpen_short_Rows()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Data.CreateOutStream(O2); O2.WriteText('Z');
        Res := Format(R.Data.Length()); Res += ' | ' + Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('1 | Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure V_RunOpen_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Data.CreateOutStream(O2); O2.WriteText('0123456');
        Res := Format(R.Data.Length());
        Lib.Expect('7', Res);
    end;

    [Test]
    procedure V_RunOpen_long_Rows()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Data.CreateOutStream(O2); O2.WriteText('0123456');
        Res := Format(R.Data.Length()); Res += ' | ' + Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('7 | 0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure V_RunOpen_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; Clear(R.Data);
        Res := Format(R.Data.Length());
        Lib.Expect('0', Res);
    end;

    [Test]
    procedure V_RunOpen_clear_Rows()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; Clear(R.Data);
        Res := Format(R.Data.Length()); Res += ' | ' + Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0 | - | abc[3]', Res);
    end;

    [Test]
    procedure V_Key_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Key1 := 3; R.Data.CreateOutStream(O2); O2.WriteText('');
        Res := Format(R.Data.Length());
        Lib.Expect('0', Res);
    end;

    [Test]
    procedure V_Key_empty_Rows()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Key1 := 3; R.Data.CreateOutStream(O2); O2.WriteText('');
        Res := Format(R.Data.Length()); Res += ' | ' + Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0 | - | abc[3]', Res);
    end;

    [Test]
    procedure V_Key_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Key1 := 3; R.Data.CreateOutStream(O2); O2.WriteText('Z');
        Res := Format(R.Data.Length());
        Lib.Expect('1', Res);
    end;

    [Test]
    procedure V_Key_short_Rows()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Key1 := 3; R.Data.CreateOutStream(O2); O2.WriteText('Z');
        Res := Format(R.Data.Length()); Res += ' | ' + Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('1 | Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure V_Key_long()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Key1 := 3; R.Data.CreateOutStream(O2); O2.WriteText('0123456');
        Res := Format(R.Data.Length());
        Lib.Expect('7', Res);
    end;

    [Test]
    procedure V_Key_long_Rows()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Key1 := 3; R.Data.CreateOutStream(O2); O2.WriteText('0123456');
        Res := Format(R.Data.Length()); Res += ' | ' + Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('7 | 0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure V_Key_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Key1 := 3; Clear(R.Data);
        Res := Format(R.Data.Length());
        Lib.Expect('0', Res);
    end;

    [Test]
    procedure V_Key_clear_Rows()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Key1 := 3; Clear(R.Data);
        Res := Format(R.Data.Length()); Res += ' | ' + Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0 | - | abc[3]', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Own_empty()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; Hand.Next(R, 'empty', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Own_short()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; Hand.Next(R, 'short', Res);
        Lib.Expect('Z[1] Yes', Res);
    end;

    [Test]
    procedure HandL_InsKey_W_Own_clear()
    var R, R2: Record "NB BLC Row" temporary; Res: Text; 
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Key1 := 2; Hand.Next(R, 'clear', Res);
        Lib.Expect('- No', Res);
    end;

    [Test]
    procedure HandS_InsKey_W_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); R.Key1 := 2; Clear(R.Data); I.ReadText(X); Res := X + ' '; 
        Lib.Expect('abc', Res);
    end;

    [Test]
    procedure HandS_InsKey_W_ClearWrite_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Hand.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); R.Key1 := 2; Clear(R.Data); Hand.Write(R, 'xyz'); I.ReadText(X); Res := X + ' '; 
        Lib.Expect('abc', Res);
    end;

}
