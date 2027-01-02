// A temporary record that left its row's Blob (another key, or its Insert failed): copies of it by 14 routes and what is done with them
// (L), and streams opened before (S) or after (T, U) it left, or between two steps (V, N, Q), used after the record went on. Hand*: without a look at the rows.
// G, M, P: ways to leave and fill loops; I, Y: what an Insert or a Modify after that stores. Z: two streams in turns. The last eight tests are refused, here and on main.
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
codeunit 50128 "NB BLC RunW" { TableNo = "NB BLC Row"; trigger OnRun() var O: OutStream; begin Clear(Rec.Data); Rec.Data.CreateOutStream(O); O.WriteText('xyz'); Error('x'); end; }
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
    Subtype = Test; TestPermissions = Disabled;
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
    procedure M_Tmp_New_RunW_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC RunW", R) then; R2.Key1 := 5; R2.Data := R.Data; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_New_RunW_Validate()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC RunW", R) then; R2.Key1 := 5; R2.Validate(Data, R.Data); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_New_RunW_FieldRef()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC RunW", R) then; R2.Key1 := 5; A.GetTable(R); F := A.Field(2); B.GetTable(R2); G := B.Field(2); G.Value := F.Value; B.SetTable(R2); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_New_RunW_Transfer()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC RunW", R) then; R2.Key1 := 5; R2.TransferFields(R); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_New_RunW_Record()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC RunW", R) then; R2.Key1 := 5; R2 := R; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_New_Run_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R2.Key1 := 5; R2.Data := R.Data; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_New_Run_Validate()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R2.Key1 := 5; R2.Validate(Data, R.Data); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_New_Run_FieldRef()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R2.Key1 := 5; A.GetTable(R); F := A.Field(2); B.GetTable(R2); G := B.Field(2); G.Value := F.Value; B.SetTable(R2); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_New_Run_Transfer()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R2.Key1 := 5; R2.TransferFields(R); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_New_Run_Record()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R2.Key1 := 5; R2 := R; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_New_Rename_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); if R.Rename(9) then; R2.Key1 := 5; R2.Data := R.Data; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_New_Rename_Validate()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); if R.Rename(9) then; R2.Key1 := 5; R2.Validate(Data, R.Data); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_New_Rename_FieldRef()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); if R.Rename(9) then; R2.Key1 := 5; A.GetTable(R); F := A.Field(2); B.GetTable(R2); G := B.Field(2); G.Value := F.Value; B.SetTable(R2); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_New_Rename_Transfer()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); if R.Rename(9) then; R2.Key1 := 5; R2.TransferFields(R); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_New_Rename_Record()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); if R.Rename(9) then; R2.Key1 := 5; R2 := R; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_New_RoundTrip_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); A.GetTable(R); A.SetTable(R); R2.Key1 := 5; R2.Data := R.Data; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_New_RoundTrip_Validate()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); A.GetTable(R); A.SetTable(R); R2.Key1 := 5; R2.Validate(Data, R.Data); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_New_RoundTrip_FieldRef()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); A.GetTable(R); A.SetTable(R); R2.Key1 := 5; A.GetTable(R); F := A.Field(2); B.GetTable(R2); G := B.Field(2); G.Value := F.Value; B.SetTable(R2); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_New_RoundTrip_Transfer()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); A.GetTable(R); A.SetTable(R); R2.Key1 := 5; R2.TransferFields(R); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_New_RoundTrip_Record()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); A.GetTable(R); A.SetTable(R); R2.Key1 := 5; R2 := R; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_New_Key_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 5; R2.Data := R.Data; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_New_Key_Validate()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 5; R2.Validate(Data, R.Data); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_New_Key_FieldRef()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 5; A.GetTable(R); F := A.Field(2); B.GetTable(R2); G := B.Field(2); G.Value := F.Value; B.SetTable(R2); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_New_Key_Transfer()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 5; R2.TransferFields(R); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_New_Key_Record()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 5; R2 := R; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_New_None_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');  R2.Key1 := 5; R2.Data := R.Data; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_New_None_Validate()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');  R2.Key1 := 5; R2.Validate(Data, R.Data); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_New_None_FieldRef()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');  R2.Key1 := 5; A.GetTable(R); F := A.Field(2); B.GetTable(R2); G := B.Field(2); G.Value := F.Value; B.SetTable(R2); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_New_None_Transfer()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');  R2.Key1 := 5; R2.TransferFields(R); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_New_None_Record()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc');  R2.Key1 := 5; R2 := R; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_RunW_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC RunW", R) then; R2.Key1 := 5; R2.Data := R.Data; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_RunW_Validate()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC RunW", R) then; R2.Key1 := 5; R2.Validate(Data, R.Data); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_RunW_FieldRef()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC RunW", R) then; R2.Key1 := 5; A.GetTable(R); F := A.Field(2); B.GetTable(R2); G := B.Field(2); G.Value := F.Value; B.SetTable(R2); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_RunW_Transfer()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC RunW", R) then; R2.Key1 := 5; R2.TransferFields(R); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_RunW_Record()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC RunW", R) then; R2.Key1 := 5; R2 := R; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_Run_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R2.Key1 := 5; R2.Data := R.Data; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_Run_Validate()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R2.Key1 := 5; R2.Validate(Data, R.Data); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_Run_FieldRef()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R2.Key1 := 5; A.GetTable(R); F := A.Field(2); B.GetTable(R2); G := B.Field(2); G.Value := F.Value; B.SetTable(R2); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_Run_Transfer()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R2.Key1 := 5; R2.TransferFields(R); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_Run_Record()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R2.Key1 := 5; R2 := R; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_Rename_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Rename(9) then; R2.Key1 := 5; R2.Data := R.Data; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('0', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_Rename_Validate()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Rename(9) then; R2.Key1 := 5; R2.Validate(Data, R.Data); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('0', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_Rename_FieldRef()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Rename(9) then; R2.Key1 := 5; A.GetTable(R); F := A.Field(2); B.GetTable(R2); G := B.Field(2); G.Value := F.Value; B.SetTable(R2); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('0', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_Rename_Transfer()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Rename(9) then; R2.Key1 := 5; R2.TransferFields(R); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('0', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_Rename_Record()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Rename(9) then; R2.Key1 := 5; R2 := R; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('0', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_RoundTrip_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); A.GetTable(R); A.SetTable(R); R2.Key1 := 5; R2.Data := R.Data; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_RoundTrip_Validate()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); A.GetTable(R); A.SetTable(R); R2.Key1 := 5; R2.Validate(Data, R.Data); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_RoundTrip_FieldRef()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); A.GetTable(R); A.SetTable(R); R2.Key1 := 5; A.GetTable(R); F := A.Field(2); B.GetTable(R2); G := B.Field(2); G.Value := F.Value; B.SetTable(R2); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_RoundTrip_Transfer()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); A.GetTable(R); A.SetTable(R); R2.Key1 := 5; R2.TransferFields(R); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_RoundTrip_Record()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); A.GetTable(R); A.SetTable(R); R2.Key1 := 5; R2 := R; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_Key_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 5; R2.Data := R.Data; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('0', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_Key_Validate()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 5; R2.Validate(Data, R.Data); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('0', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_Key_FieldRef()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 5; A.GetTable(R); F := A.Field(2); B.GetTable(R2); G := B.Field(2); G.Value := F.Value; B.SetTable(R2); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('0', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_Key_Transfer()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 5; R2.TransferFields(R); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('0', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_Key_Record()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 5; R2 := R; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_None_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');  R2.Key1 := 5; R2.Data := R.Data; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_None_Validate()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');  R2.Key1 := 5; R2.Validate(Data, R.Data); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_None_FieldRef()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');  R2.Key1 := 5; A.GetTable(R); F := A.Field(2); B.GetTable(R2); G := B.Field(2); G.Value := F.Value; B.SetTable(R2); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_None_Transfer()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');  R2.Key1 := 5; R2.TransferFields(R); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Tmp_Ins_None_Record()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');  R2.Key1 := 5; R2 := R; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_RunW_Assign()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC RunW", R) then; R2.Key1 := 5; R2.Data := R.Data; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_RunW_Validate()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC RunW", R) then; R2.Key1 := 5; R2.Validate(Data, R.Data); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_RunW_FieldRef()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC RunW", R) then; R2.Key1 := 5; A.GetTable(R); F := A.Field(2); B.GetTable(R2); G := B.Field(2); G.Value := F.Value; B.SetTable(R2); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_RunW_Transfer()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC RunW", R) then; R2.Key1 := 5; R2.TransferFields(R); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_RunW_Record()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC RunW", R) then; R2.Key1 := 5; R2 := R; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_Run_Assign()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R2.Key1 := 5; R2.Data := R.Data; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_Run_Validate()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R2.Key1 := 5; R2.Validate(Data, R.Data); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_Run_FieldRef()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R2.Key1 := 5; A.GetTable(R); F := A.Field(2); B.GetTable(R2); G := B.Field(2); G.Value := F.Value; B.SetTable(R2); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_Run_Transfer()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R2.Key1 := 5; R2.TransferFields(R); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_Run_Record()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R2.Key1 := 5; R2 := R; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_Rename_Assign()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); if R.Rename(9) then; R2.Key1 := 5; R2.Data := R.Data; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_Rename_Validate()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); if R.Rename(9) then; R2.Key1 := 5; R2.Validate(Data, R.Data); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_Rename_FieldRef()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); if R.Rename(9) then; R2.Key1 := 5; A.GetTable(R); F := A.Field(2); B.GetTable(R2); G := B.Field(2); G.Value := F.Value; B.SetTable(R2); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_Rename_Transfer()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); if R.Rename(9) then; R2.Key1 := 5; R2.TransferFields(R); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_Rename_Record()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); if R.Rename(9) then; R2.Key1 := 5; R2 := R; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_RoundTrip_Assign()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); A.GetTable(R); A.SetTable(R); R2.Key1 := 5; R2.Data := R.Data; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_RoundTrip_Validate()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); A.GetTable(R); A.SetTable(R); R2.Key1 := 5; R2.Validate(Data, R.Data); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_RoundTrip_FieldRef()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); A.GetTable(R); A.SetTable(R); R2.Key1 := 5; A.GetTable(R); F := A.Field(2); B.GetTable(R2); G := B.Field(2); G.Value := F.Value; B.SetTable(R2); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_RoundTrip_Transfer()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); A.GetTable(R); A.SetTable(R); R2.Key1 := 5; R2.TransferFields(R); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_RoundTrip_Record()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); A.GetTable(R); A.SetTable(R); R2.Key1 := 5; R2 := R; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_Key_Assign()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 5; R2.Data := R.Data; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_Key_Validate()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 5; R2.Validate(Data, R.Data); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_Key_FieldRef()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 5; A.GetTable(R); F := A.Field(2); B.GetTable(R2); G := B.Field(2); G.Value := F.Value; B.SetTable(R2); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_Key_Transfer()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 5; R2.TransferFields(R); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_Key_Record()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 5; R2 := R; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_None_Assign()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc');  R2.Key1 := 5; R2.Data := R.Data; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_None_Validate()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc');  R2.Key1 := 5; R2.Validate(Data, R.Data); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_None_FieldRef()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc');  R2.Key1 := 5; A.GetTable(R); F := A.Field(2); B.GetTable(R2); G := B.Field(2); G.Value := F.Value; B.SetTable(R2); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_None_Transfer()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc');  R2.Key1 := 5; R2.TransferFields(R); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_New_None_Record()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; Lib.Fill(R, 'W', 'abc');  R2.Key1 := 5; R2 := R; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_Ins_RunW_Assign()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC RunW", R) then; R2.Key1 := 5; R2.Data := R.Data; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_Ins_RunW_Validate()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC RunW", R) then; R2.Key1 := 5; R2.Validate(Data, R.Data); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_Ins_RunW_FieldRef()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC RunW", R) then; R2.Key1 := 5; A.GetTable(R); F := A.Field(2); B.GetTable(R2); G := B.Field(2); G.Value := F.Value; B.SetTable(R2); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_Ins_RunW_Transfer()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC RunW", R) then; R2.Key1 := 5; R2.TransferFields(R); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_Ins_RunW_Record()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC RunW", R) then; R2.Key1 := 5; R2 := R; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_Ins_Run_Assign()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R2.Key1 := 5; R2.Data := R.Data; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_Ins_Run_Validate()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R2.Key1 := 5; R2.Validate(Data, R.Data); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_Ins_Run_FieldRef()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R2.Key1 := 5; A.GetTable(R); F := A.Field(2); B.GetTable(R2); G := B.Field(2); G.Value := F.Value; B.SetTable(R2); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_Ins_Run_Transfer()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R2.Key1 := 5; R2.TransferFields(R); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_Ins_Run_Record()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R2.Key1 := 5; R2 := R; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_Ins_Rename_Assign()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Rename(9) then; R2.Key1 := 5; R2.Data := R.Data; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('0', Res);
    end;

    [Test]
    procedure M_Db_Ins_Rename_Validate()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Rename(9) then; R2.Key1 := 5; R2.Validate(Data, R.Data); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('0', Res);
    end;

    [Test]
    procedure M_Db_Ins_Rename_FieldRef()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Rename(9) then; R2.Key1 := 5; A.GetTable(R); F := A.Field(2); B.GetTable(R2); G := B.Field(2); G.Value := F.Value; B.SetTable(R2); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('0', Res);
    end;

    [Test]
    procedure M_Db_Ins_Rename_Transfer()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Rename(9) then; R2.Key1 := 5; R2.TransferFields(R); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('0', Res);
    end;

    [Test]
    procedure M_Db_Ins_Rename_Record()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Rename(9) then; R2.Key1 := 5; R2 := R; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('0', Res);
    end;

    [Test]
    procedure M_Db_Ins_RoundTrip_Assign()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); A.GetTable(R); A.SetTable(R); R2.Key1 := 5; R2.Data := R.Data; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_Ins_RoundTrip_Validate()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); A.GetTable(R); A.SetTable(R); R2.Key1 := 5; R2.Validate(Data, R.Data); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_Ins_RoundTrip_FieldRef()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); A.GetTable(R); A.SetTable(R); R2.Key1 := 5; A.GetTable(R); F := A.Field(2); B.GetTable(R2); G := B.Field(2); G.Value := F.Value; B.SetTable(R2); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_Ins_RoundTrip_Transfer()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); A.GetTable(R); A.SetTable(R); R2.Key1 := 5; R2.TransferFields(R); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_Ins_RoundTrip_Record()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); A.GetTable(R); A.SetTable(R); R2.Key1 := 5; R2 := R; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_Ins_Key_Assign()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 5; R2.Data := R.Data; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_Ins_Key_Validate()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 5; R2.Validate(Data, R.Data); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_Ins_Key_FieldRef()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 5; A.GetTable(R); F := A.Field(2); B.GetTable(R2); G := B.Field(2); G.Value := F.Value; B.SetTable(R2); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_Ins_Key_Transfer()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 5; R2.TransferFields(R); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_Ins_Key_Record()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2.Key1 := 5; R2 := R; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_Ins_None_Assign()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');  R2.Key1 := 5; R2.Data := R.Data; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_Ins_None_Validate()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');  R2.Key1 := 5; R2.Validate(Data, R.Data); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_Ins_None_FieldRef()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');  R2.Key1 := 5; A.GetTable(R); F := A.Field(2); B.GetTable(R2); G := B.Field(2); G.Value := F.Value; B.SetTable(R2); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_Ins_None_Transfer()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');  R2.Key1 := 5; R2.TransferFields(R); Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure M_Db_Ins_None_Record()
    var R, R2, Src: Record "NB BLC Row"; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.DeleteAll(); R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');  R2.Key1 := 5; R2 := R; Res := Format(R2.Data.Length()) + ' '; R2.Data.CreateInStream(I); I.ReadText(X); Res += X;
        Lib.Expect('3 abc', Res);
    end;

    [Test]
    procedure N_Back_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X;
        Lib.Expect('abc', Res);
    end;

    [Test]
    procedure N_Back_Assign_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateOutStream(O); R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('Q'); Res := Lib.InHand(R);
        Lib.Expect('xyz[3]', Res);
    end;

    [Test]
    procedure N_Back_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateOutStream(O); R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res := Lib.InHand(R);
        Lib.Expect('xyz[3]', Res);
    end;

    [Test]
    procedure N_Back_Assign_Out0()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateOutStream(O); R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText(''); Res := Lib.InHand(R);
        Lib.Expect('xyz[3]', Res);
    end;

    [Test]
    procedure N_Back_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X;
        Lib.Expect('abc', Res);
    end;

    [Test]
    procedure N_Back_None_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data);  I.ReadText(X); Res := X;
        Lib.Expect('abc', Res);
    end;

    [Test]
    procedure N_Back_None_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateOutStream(O); R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data);  O.WriteText('Q'); Res := Lib.InHand(R);
        Lib.Expect('abc[3]', Res);
    end;

    [Test]
    procedure N_Back_None_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateOutStream(O); R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data);  O.WriteText('0123456'); Res := Lib.InHand(R);
        Lib.Expect('abc[3]', Res);
    end;

    [Test]
    procedure N_Back_None_Out0()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateOutStream(O); R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data);  O.WriteText(''); Res := Lib.InHand(R);
        Lib.Expect('abc[3]', Res);
    end;

    [Test]
    procedure N_Back0_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); R.Key1 := 2; R.Key1 := 1; Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X;
        Lib.Expect('abc', Res);
    end;

    [Test]
    procedure N_Back0_Assign_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateOutStream(O); R.Key1 := 2; R.Key1 := 1; Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('Q'); Res := Lib.InHand(R);
        Lib.Expect('xyz[3]', Res);
    end;

    [Test]
    procedure N_Back0_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateOutStream(O); R.Key1 := 2; R.Key1 := 1; Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res := Lib.InHand(R);
        Lib.Expect('xyz[3]', Res);
    end;

    [Test]
    procedure N_Back0_Assign_Out0()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateOutStream(O); R.Key1 := 2; R.Key1 := 1; Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText(''); Res := Lib.InHand(R);
        Lib.Expect('xyz[3]', Res);
    end;

    [Test]
    procedure N_Back0_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); R.Key1 := 2; R.Key1 := 1; Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X;
        Lib.Expect('abc', Res);
    end;

    [Test]
    procedure N_Back0_None_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); R.Key1 := 2; R.Key1 := 1;  I.ReadText(X); Res := X;
        Lib.Expect('abc', Res);
    end;

    [Test]
    procedure N_Back0_None_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateOutStream(O); R.Key1 := 2; R.Key1 := 1;  O.WriteText('Q'); Res := Lib.InHand(R);
        Lib.Expect('[3]', Res);
    end;

    [Test]
    procedure N_Back0_None_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateOutStream(O); R.Key1 := 2; R.Key1 := 1;  O.WriteText('0123456'); Res := Lib.InHand(R);
        Lib.Expect('[3]', Res);
    end;

    [Test]
    procedure N_Back0_None_Out0()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateOutStream(O); R.Key1 := 2; R.Key1 := 1;  O.WriteText(''); Res := Lib.InHand(R);
        Lib.Expect('[3]', Res);
    end;

    [Test]
    procedure N_NoRow_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); R.Key1 := 2; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X;
        Lib.Expect('abc', Res);
    end;

    [Test]
    procedure N_NoRow_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); R.Key1 := 2; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X;
        Lib.Expect('abc', Res);
    end;

    [Test]
    procedure N_NoRow_None_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateInStream(I); R.Key1 := 2; R.CalcFields(Data);  I.ReadText(X); Res := X;
        Lib.Expect('abc', Res);
    end;

    [Test]
    procedure G_Key_GetCalc_Before_0()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateOutStream(O); R.Key1 := 2; R.Get(1); R.CalcFields(Data); O.WriteText(''); Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc[3] | abc[3]', Res);
    end;

    [Test]
    procedure G_FailIns_GetCalc_Before_0()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Data.CreateOutStream(O); if not R.Insert() then R.Key1 := 2; R.Get(1); R.CalcFields(Data); O.WriteText(''); Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc[3] | abc[3]', Res);
    end;

    [Test]
    procedure G_FailIns_GetCalc_After_1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Get(1); R.CalcFields(Data); O.WriteText('Q'); Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc[3] | abc[3]', Res);
    end;

    [Test]
    procedure G_FailIns_GetCalc_After_7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Get(1); R.CalcFields(Data); O.WriteText('0123456'); Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc[3] | abc[3]', Res);
    end;

    [Test]
    procedure G_FailIns_GetCalc_After_0()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Get(1); R.CalcFields(Data); O.WriteText(''); Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc[3] | abc[3]', Res);
    end;

    [Test]
    procedure P_ClearWriteIns()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        for K := 1 to 3 do begin R.Key1 := K; Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('x' + Format(K)); R.Insert(); end; for K := 1 to 3 do Res += Lib.Row(R, K) + ' | ';
        Lib.Expect('x1[2] | x2[2] | x3[2] |', Res);
    end;

    [Test]
    procedure P_InitInsWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        for K := 1 to 3 do begin R.Init(); R.Key1 := K; R.Insert(); R.Data.CreateOutStream(O); O.WriteText('x' + Format(K)); end; for K := 1 to 3 do Res += Lib.Row(R, K) + ' | ';
        Lib.Expect('x1[2] | x2[2] | x3[2] |', Res);
    end;

    [Test]
    procedure I_None_Ins_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2;  R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | none | -', Res);
    end;

    [Test]
    procedure I_None_Ins_Write()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2;  R.Insert(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | none | Q[1]', Res);
    end;

    [Test]
    procedure I_None_Ins_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2;  R.Insert(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | none | Q[1]', Res);
    end;

    [Test]
    procedure I_None_Ins_OldStream()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2;  R.Data.CreateOutStream(O); R.Insert(); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | none | Q[1]', Res);
    end;

    [Test]
    procedure I_None_Clear_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2; Clear(R.Data); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | none | -', Res);
    end;

    [Test]
    procedure I_None_Clear_Write()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2; Clear(R.Data); R.Insert(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | none | Q[1]', Res);
    end;

    [Test]
    procedure I_None_Clear_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2; Clear(R.Data); R.Insert(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | none | Q[1]', Res);
    end;

    [Test]
    procedure I_None_Clear_OldStream()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2; Clear(R.Data); R.Data.CreateOutStream(O); R.Insert(); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | none | Q[1]', Res);
    end;

    [Test]
    procedure I_None_Empty_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2; Lib.Write(R, ''); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | none | -', Res);
    end;

    [Test]
    procedure I_None_Empty_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2; Lib.Write(R, ''); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | none | -', Res);
    end;

    [Test]
    procedure I_None_ClearOpen_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2; Clear(R.Data); R.Data.CreateOutStream(O2); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | none | -', Res);
    end;

    [Test]
    procedure I_None_ClearOpen_Write()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2; Clear(R.Data); R.Data.CreateOutStream(O2); R.Insert(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | none | Q[1]', Res);
    end;

    [Test]
    procedure I_None_ClearOpen_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2; Clear(R.Data); R.Data.CreateOutStream(O2); R.Insert(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | none | Q[1]', Res);
    end;

    [Test]
    procedure I_None_ClearOpen_OldStream()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2; Clear(R.Data); R.Data.CreateOutStream(O2); R.Insert(); O2.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | none | Q[1]', Res);
    end;

    [Test]
    procedure I_None_WriteClear_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2; Lib.Write(R, 'ab'); Clear(R.Data); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | none | -', Res);
    end;

    [Test]
    procedure I_None_WriteClear_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2; Lib.Write(R, 'ab'); Clear(R.Data); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | none | -', Res);
    end;

    [Test]
    procedure I_None_AssignEmpty_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2; R.Data := Src.Data; R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | none | -', Res);
    end;

    [Test]
    procedure I_None_AssignEmpty_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2; R.Data := Src.Data; R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | none | -', Res);
    end;

    [Test]
    procedure I_None_Init_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2; R.Init(); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | none | -', Res);
    end;

    [Test]
    procedure I_None_Init_Write()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2; R.Init(); R.Insert(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | none | Q[1]', Res);
    end;

    [Test]
    procedure I_None_Init_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2; R.Init(); R.Insert(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | none | Q[1]', Res);
    end;

    [Test]
    procedure I_None_Init_OldStream()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2; R.Init(); R.Data.CreateOutStream(O); R.Insert(); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | none | Q[1]', Res);
    end;

    [Test]
    procedure I_None_Calc_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2; R.CalcFields(Data); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | none | -', Res);
    end;

    [Test]
    procedure I_None_Calc_Write()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2; R.CalcFields(Data); R.Insert(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | none | Q[1]', Res);
    end;

    [Test]
    procedure I_None_Calc_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2; R.CalcFields(Data); R.Insert(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | none | Q[1]', Res);
    end;

    [Test]
    procedure I_None_Calc_OldStream()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2; R.CalcFields(Data); R.Data.CreateOutStream(O); R.Insert(); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | none | Q[1]', Res);
    end;

    [Test]
    procedure I_None_CopyClear_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2; R2 := R; Clear(R2.Data); R.Copy(R2, false); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | none | -', Res);
    end;

    [Test]
    procedure I_None_CopyClear_Write()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2; R2 := R; Clear(R2.Data); R.Copy(R2, false); R.Insert(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | none | Q[1]', Res);
    end;

    [Test]
    procedure I_None_CopyClear_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2; R2 := R; Clear(R2.Data); R.Copy(R2, false); R.Insert(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | none | Q[1]', Res);
    end;

    [Test]
    procedure I_None_CopyClear_OldStream()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 2; R2 := R; Clear(R2.Data); R.Copy(R2, false); R.Data.CreateOutStream(O); R.Insert(); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | none | Q[1]', Res);
    end;

    [Test]
    procedure I_Key_Ins_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2;  R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('[3] | abc[3] | -', Res);
    end;

    [Test]
    procedure I_Key_AssignEmpty_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data := Src.Data; R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure I_Key_AssignEmpty_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data := Src.Data; R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure I_Key_Init_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Init(); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure I_Key_Init_Write()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Init(); R.Insert(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | Q[1]', Res);
    end;

    [Test]
    procedure I_Key_Init_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Init(); R.Insert(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | Q[1]', Res);
    end;

    [Test]
    procedure I_Key_Init_OldStream()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Init(); R.Data.CreateOutStream(O); R.Insert(); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | Q[1]', Res);
    end;

    [Test]
    procedure I_Key_Calc_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.CalcFields(Data); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure I_Key_Calc_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.CalcFields(Data); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure I_Key_CopyClear_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; Clear(R2.Data); R.Copy(R2, false); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure I_Key_CopyClear_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R2 := R; Clear(R2.Data); R.Copy(R2, false); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailIns_Ins_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2;  R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('[3] | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailIns_Ins_OldStream()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2;  R.Data.CreateOutStream(O); R.Insert(); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | Q[1]', Res);
    end;

    [Test]
    procedure I_FailIns_Clear_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Clear(R.Data); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailIns_Clear_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Clear(R.Data); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailIns_Empty_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.Write(R, ''); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailIns_Empty_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.Write(R, ''); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailIns_ClearOpen_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Clear(R.Data); R.Data.CreateOutStream(O2); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailIns_ClearOpen_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Clear(R.Data); R.Data.CreateOutStream(O2); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailIns_WriteClear_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.Write(R, 'ab'); Clear(R.Data); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailIns_WriteClear_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.Write(R, 'ab'); Clear(R.Data); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailIns_AssignEmpty_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data := Src.Data; R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailIns_AssignEmpty_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data := Src.Data; R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailIns_Init_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Init(); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailIns_Init_Write()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Init(); R.Insert(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | Q[1]', Res);
    end;

    [Test]
    procedure I_FailIns_Init_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Init(); R.Insert(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | Q[1]', Res);
    end;

    [Test]
    procedure I_FailIns_Init_OldStream()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Init(); R.Data.CreateOutStream(O); R.Insert(); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | Q[1]', Res);
    end;

    [Test]
    procedure I_FailIns_Calc_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.CalcFields(Data); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailIns_Calc_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.CalcFields(Data); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailIns_CopyClear_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2 := R; Clear(R2.Data); R.Copy(R2, false); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailIns_CopyClear_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R2 := R; Clear(R2.Data); R.Copy(R2, false); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure I_Filled_Ins_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2;  R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('abc[3] | abc[3] | abc[3]', Res);
    end;

    [Test]
    procedure I_Filled_Ins_OldStream()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2;  R.Data.CreateOutStream(O); R.Insert(); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Qbc[3] | abc[3] | Qbc[3]', Res);
    end;

    [Test]
    procedure I_Filled_Clear_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; Clear(R.Data); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure I_Filled_Clear_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; Clear(R.Data); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure I_Filled_Empty_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; Lib.Write(R, ''); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('abc[3] | abc[3] | abc[3]', Res);
    end;

    [Test]
    procedure I_Filled_Empty_Write()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; Lib.Write(R, ''); R.Insert(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Qbc[3] | abc[3] | abc[3]', Res);
    end;

    [Test]
    procedure I_Filled_Empty_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; Lib.Write(R, ''); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | abc[3]', Res);
    end;

    [Test]
    procedure I_Filled_Empty_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; Lib.Write(R, ''); R.Insert(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | abc[3]', Res);
    end;

    [Test]
    procedure I_Filled_ClearOpen_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; Clear(R.Data); R.Data.CreateOutStream(O2); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure I_Filled_ClearOpen_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; Clear(R.Data); R.Data.CreateOutStream(O2); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure I_Filled_WriteClear_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; Lib.Write(R, 'ab'); Clear(R.Data); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure I_Filled_WriteClear_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; Lib.Write(R, 'ab'); Clear(R.Data); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure I_Filled_AssignEmpty_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data := Src.Data; R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure I_Filled_AssignEmpty_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data := Src.Data; R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure I_Filled_Init_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Init(); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure I_Filled_Init_Write()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Init(); R.Insert(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | Q[1]', Res);
    end;

    [Test]
    procedure I_Filled_Init_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Init(); R.Insert(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | Q[1]', Res);
    end;

    [Test]
    procedure I_Filled_Init_OldStream()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Init(); R.Data.CreateOutStream(O); R.Insert(); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | Q[1]', Res);
    end;

    [Test]
    procedure I_Filled_CopyClear_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R2 := R; Clear(R2.Data); R.Copy(R2, false); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure I_Filled_CopyClear_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R2 := R; Clear(R2.Data); R.Copy(R2, false); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailRun_Ins_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2;  R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('abc[3] | abc[3] | abc[3]', Res);
    end;

    [Test]
    procedure I_FailRun_Ins_Write()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2;  R.Insert(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Qbc[3] | abc[3] | abc[3]', Res);
    end;

    [Test]
    procedure I_FailRun_Ins_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2;  R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | abc[3]', Res);
    end;

    [Test]
    procedure I_FailRun_Ins_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2;  R.Insert(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | abc[3]', Res);
    end;

    [Test]
    procedure I_FailRun_AssignEmpty_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data := Src.Data; R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailRun_AssignEmpty_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data := Src.Data; R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailRun_Init_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Init(); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailRun_Init_Write()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Init(); R.Insert(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | Q[1]', Res);
    end;

    [Test]
    procedure I_FailRun_Init_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Init(); R.Insert(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | Q[1]', Res);
    end;

    [Test]
    procedure I_FailRun_Init_OldStream()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Init(); R.Data.CreateOutStream(O); R.Insert(); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | Q[1]', Res);
    end;

    [Test]
    procedure I_FailRun_Calc_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.CalcFields(Data); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailRun_Calc_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.CalcFields(Data); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailRun_CopyClear_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R2 := R; Clear(R2.Data); R.Copy(R2, false); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailRun_CopyClear_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R2 := R; Clear(R2.Data); R.Copy(R2, false); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure I_EmptyKey_Ins_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Key1 := 2;  R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | - | -', Res);
    end;

    [Test]
    procedure I_EmptyKey_Ins_OldStream()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Key1 := 2;  R.Data.CreateOutStream(O); R.Insert(); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | - | Q[1]', Res);
    end;

    [Test]
    procedure I_EmptyKey_Clear_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Key1 := 2; Clear(R.Data); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | - | -', Res);
    end;

    [Test]
    procedure I_EmptyKey_Clear_OldStream()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Key1 := 2; Clear(R.Data); R.Data.CreateOutStream(O); R.Insert(); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | - | Q[1]', Res);
    end;

    [Test]
    procedure I_EmptyKey_ClearOpen_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Key1 := 2; Clear(R.Data); R.Data.CreateOutStream(O2); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | - | -', Res);
    end;

    [Test]
    procedure I_EmptyKey_ClearOpen_Write()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Key1 := 2; Clear(R.Data); R.Data.CreateOutStream(O2); R.Insert(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | - | Q[1]', Res);
    end;

    [Test]
    procedure I_EmptyKey_ClearOpen_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Key1 := 2; Clear(R.Data); R.Data.CreateOutStream(O2); R.Insert(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | - | Q[1]', Res);
    end;

    [Test]
    procedure I_EmptyKey_ClearOpen_OldStream()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Key1 := 2; Clear(R.Data); R.Data.CreateOutStream(O2); R.Insert(); O2.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | - | Q[1]', Res);
    end;

    [Test]
    procedure I_EmptyKey_WriteClear_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Key1 := 2; Lib.Write(R, 'ab'); Clear(R.Data); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | - | -', Res);
    end;

    [Test]
    procedure I_EmptyKey_WriteClear_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Key1 := 2; Lib.Write(R, 'ab'); Clear(R.Data); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | - | -', Res);
    end;

    [Test]
    procedure I_EmptyKey_AssignEmpty_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Key1 := 2; R.Data := Src.Data; R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | - | -', Res);
    end;

    [Test]
    procedure I_EmptyKey_AssignEmpty_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Key1 := 2; R.Data := Src.Data; R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | - | -', Res);
    end;

    [Test]
    procedure I_EmptyKey_Init_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Key1 := 2; R.Init(); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | - | -', Res);
    end;

    [Test]
    procedure I_EmptyKey_Init_Write()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Key1 := 2; R.Init(); R.Insert(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | - | Q[1]', Res);
    end;

    [Test]
    procedure I_EmptyKey_Init_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Key1 := 2; R.Init(); R.Insert(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | - | Q[1]', Res);
    end;

    [Test]
    procedure I_EmptyKey_Init_OldStream()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Key1 := 2; R.Init(); R.Data.CreateOutStream(O); R.Insert(); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | - | Q[1]', Res);
    end;

    [Test]
    procedure I_EmptyKey_Calc_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Key1 := 2; R.CalcFields(Data); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | - | -', Res);
    end;

    [Test]
    procedure I_EmptyKey_Calc_OldStream()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Key1 := 2; R.CalcFields(Data); R.Data.CreateOutStream(O); R.Insert(); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | - | Q[1]', Res);
    end;

    [Test]
    procedure I_EmptyKey_CopyClear_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Key1 := 2; R2 := R; Clear(R2.Data); R.Copy(R2, false); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | - | -', Res);
    end;

    [Test]
    procedure I_EmptyKey_CopyClear_Write()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Key1 := 2; R2 := R; Clear(R2.Data); R.Copy(R2, false); R.Insert(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | - | Q[1]', Res);
    end;

    [Test]
    procedure I_EmptyKey_CopyClear_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Key1 := 2; R2 := R; Clear(R2.Data); R.Copy(R2, false); R.Insert(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | - | Q[1]', Res);
    end;

    [Test]
    procedure I_EmptyKey_CopyClear_OldStream()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); R.Key1 := 2; R2 := R; Clear(R2.Data); R.Copy(R2, false); R.Data.CreateOutStream(O); R.Insert(); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | - | Q[1]', Res);
    end;

    [Test]
    procedure Q_Key_Back_Left_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Back_Left_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Back_Left_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; R.CalcFields(Data); Clear(R.Data); I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ - | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Back_Calcd_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Back_Calcd_Assign_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Zyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Back_Calcd_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Back_Calcd_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Back_Calcd_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateInStream(I); Clear(R.Data); I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ - | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Back_Calcd_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Back_Calcd_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Calc_Left_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateInStream(I); R.CalcFields(Data); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Calc_Left_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateInStream(I); R.CalcFields(Data); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Calc_Left_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateInStream(I); R.CalcFields(Data); Clear(R.Data); I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ - | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Calc_Calcd_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.CalcFields(Data); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Calc_Calcd_Assign_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.CalcFields(Data); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Zyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Calc_Calcd_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.CalcFields(Data); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Calc_Calcd_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.CalcFields(Data); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Calc_Calcd_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.CalcFields(Data); R.Data.CreateInStream(I); Clear(R.Data); I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ - | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Calc_Calcd_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.CalcFields(Data); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Calc_Calcd_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.CalcFields(Data); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Back0_Left_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Back0_Left_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Back0_Left_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; Clear(R.Data); I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ - | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_BackWr_Left_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; Lib.Write(R, 'pq'); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_BackWr_Left_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; Lib.Write(R, 'pq'); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('pq / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_BackWr_Left_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; Lib.Write(R, 'pq'); Clear(R.Data); I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ - | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_BackWr_Calcd_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_BackWr_Calcd_Assign_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Zyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_BackWr_Calcd_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_BackWr_Calcd_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('pq / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_BackWr_Calcd_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateInStream(I); Clear(R.Data); I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ - | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_BackWr_Calcd_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_BackWr_Calcd_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Back_Left_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Back_Left_Assign_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Zyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Back_Left_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Back_Left_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Back_Left_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Back_Left_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Back_Left_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; R.CalcFields(Data); Clear(R.Data); I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ - | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Back_Left_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Back_Left_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Back_Calcd_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Back_Calcd_Assign_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Zyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Back_Calcd_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Back_Calcd_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Back_Calcd_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Back_Calcd_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Back_Calcd_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateInStream(I); Clear(R.Data); I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ - | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Back_Calcd_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Back_Calcd_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Calc_Left_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateInStream(I); R.CalcFields(Data); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Calc_Left_Assign_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Zyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Calc_Left_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Calc_Left_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateInStream(I); R.CalcFields(Data); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Calc_Left_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Calc_Left_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Calc_Left_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateInStream(I); R.CalcFields(Data); Clear(R.Data); I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ - | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Calc_Left_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Calc_Left_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Calc_Calcd_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.CalcFields(Data); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Calc_Calcd_Assign_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.CalcFields(Data); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Zyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Calc_Calcd_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.CalcFields(Data); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Calc_Calcd_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.CalcFields(Data); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Calc_Calcd_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.CalcFields(Data); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Calc_Calcd_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.CalcFields(Data); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Calc_Calcd_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.CalcFields(Data); R.Data.CreateInStream(I); Clear(R.Data); I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ - | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Calc_Calcd_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.CalcFields(Data); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Calc_Calcd_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.CalcFields(Data); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Back0_Left_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Back0_Left_Assign_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Zyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Back0_Left_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Back0_Left_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Back0_Left_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Back0_Left_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Back0_Left_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; Clear(R.Data); I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ - | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Back0_Left_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Back0_Left_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Wr_Left_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateInStream(I); Lib.Write(R, 'pq'); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Wr_Left_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateInStream(I); Lib.Write(R, 'pq'); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('pq / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Wr_Left_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); Lib.Write(R, 'pq'); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Wr_Left_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); Lib.Write(R, 'pq'); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Wr_Left_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateInStream(I); Lib.Write(R, 'pq'); Clear(R.Data); I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ - | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Wr_Left_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); Lib.Write(R, 'pq'); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Wr_Left_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); Lib.Write(R, 'pq'); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Wr_Calcd_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Wr_Calcd_Assign_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Zyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Wr_Calcd_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Wr_Calcd_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('pq / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Wr_Calcd_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Wr_Calcd_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Wr_Calcd_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateInStream(I); Clear(R.Data); I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ - | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Wr_Calcd_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_Wr_Calcd_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_BackWr_Left_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; Lib.Write(R, 'pq'); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_BackWr_Left_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; Lib.Write(R, 'pq'); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('pq / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_BackWr_Left_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Lib.Write(R, 'pq'); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_BackWr_Left_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Lib.Write(R, 'pq'); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_BackWr_Left_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; Lib.Write(R, 'pq'); Clear(R.Data); I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ - | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_BackWr_Left_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Lib.Write(R, 'pq'); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_BackWr_Left_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Lib.Write(R, 'pq'); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_BackWr_Calcd_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_BackWr_Calcd_Assign_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Zyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_BackWr_Calcd_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_BackWr_Calcd_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('pq / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_BackWr_Calcd_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_BackWr_Calcd_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_BackWr_Calcd_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateInStream(I); Clear(R.Data); I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ - | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_BackWr_Calcd_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailIns_BackWr_Calcd_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Back_Left_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Back_Left_Assign_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Zyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Back_Left_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Back_Left_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Back_Left_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Back_Left_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Back_Left_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Back_Left_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Back_Calcd_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Back_Calcd_Assign_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Zyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Back_Calcd_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Back_Calcd_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Back_Calcd_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Back_Calcd_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Back_Calcd_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Back_Calcd_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Calc_Left_Assign_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Zyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Calc_Left_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Calc_Left_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Calc_Left_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Calc_Left_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Calc_Left_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Back0_Left_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Back0_Left_Assign_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Zyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Back0_Left_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Back0_Left_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Back0_Left_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Back0_Left_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Back0_Left_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Back0_Left_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Wr_Left_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateOutStream(O); Lib.Write(R, 'pq'); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Wr_Left_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateOutStream(O); Lib.Write(R, 'pq'); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Wr_Left_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateOutStream(O); Lib.Write(R, 'pq'); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Wr_Left_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateOutStream(O); Lib.Write(R, 'pq'); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Wr_Calcd_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Wr_Calcd_Assign_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Zyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Wr_Calcd_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Wr_Calcd_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('pqc / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Wr_Calcd_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Wr_Calcd_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Wr_Calcd_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateInStream(I); Clear(R.Data); I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ - | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Wr_Calcd_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_Wr_Calcd_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_BackWr_Left_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Lib.Write(R, 'pq'); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_BackWr_Left_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Lib.Write(R, 'pq'); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_BackWr_Left_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Lib.Write(R, 'pq'); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_BackWr_Left_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Lib.Write(R, 'pq'); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_BackWr_Calcd_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_BackWr_Calcd_Assign_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Zyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_BackWr_Calcd_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_BackWr_Calcd_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('pqc / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_BackWr_Calcd_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_BackWr_Calcd_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_BackWr_Calcd_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateInStream(I); Clear(R.Data); I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ - | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_BackWr_Calcd_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Filled_BackWr_Calcd_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; Lib.Fill(R, 'W', 'abc'); R.Insert(); R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Back_Left_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Back_Left_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Back_Left_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; R.CalcFields(Data); Clear(R.Data); I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ - | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Back_Calcd_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Back_Calcd_Assign_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Zyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Back_Calcd_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Back_Calcd_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Back_Calcd_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateInStream(I); Clear(R.Data); I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ - | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Back_Calcd_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Back_Calcd_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Calc_Left_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateInStream(I); R.CalcFields(Data); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Calc_Left_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateInStream(I); R.CalcFields(Data); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Calc_Left_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateInStream(I); R.CalcFields(Data); Clear(R.Data); I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ - | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Calc_Calcd_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.CalcFields(Data); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Calc_Calcd_Assign_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.CalcFields(Data); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Zyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Calc_Calcd_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.CalcFields(Data); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Calc_Calcd_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.CalcFields(Data); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Calc_Calcd_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.CalcFields(Data); R.Data.CreateInStream(I); Clear(R.Data); I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ - | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Calc_Calcd_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.CalcFields(Data); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Calc_Calcd_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.CalcFields(Data); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Back0_Left_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Back0_Left_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('abc / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Back0_Left_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; Clear(R.Data); I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ - | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_BackWr_Left_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; Lib.Write(R, 'pq'); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_BackWr_Left_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; Lib.Write(R, 'pq'); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('pqc / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_BackWr_Left_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateInStream(I); R.Key1 := 1; Lib.Write(R, 'pq'); Clear(R.Data); I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ - | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_BackWr_Calcd_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_BackWr_Calcd_Assign_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Zyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_BackWr_Calcd_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_BackWr_Calcd_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('pqc / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_BackWr_Calcd_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateInStream(I); Clear(R.Data); I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ - | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_BackWr_Calcd_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_BackWr_Calcd_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Z_Run0_Two()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Data.CreateOutStream(O); O.WriteText('x'); R.Data.CreateOutStream(O2); O2.WriteText('y'); O.WriteText('z');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('yzc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Z_FailIns0_Two()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then; R.Data.CreateOutStream(O); O.WriteText('x'); R.Data.CreateOutStream(O2); O2.WriteText('y'); O.WriteText('z');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('yz[2] | abc[3] | none', Res);
    end;

    [Test]
    procedure Z_FailInsKey_Two()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then; R.Key1 := 2; R.Data.CreateOutStream(O); O.WriteText('x'); R.Data.CreateOutStream(O2); O2.WriteText('y'); O.WriteText('z');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('yz[2] | abc[3] | none', Res);
    end;

    [Test]
    procedure Z_Ref_Two()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); A.GetTable(R); A.SetTable(R); R.Data.CreateOutStream(O); O.WriteText('x'); R.Data.CreateOutStream(O2); O2.WriteText('y'); O.WriteText('z');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('yzc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Z_RunEmpty_Two()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Data.CreateOutStream(O); O.WriteText('x'); R.Data.CreateOutStream(O2); O2.WriteText('y'); O.WriteText('z');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('yz[2] | - | none', Res);
    end;

    [Test]
    procedure Y_Key_Assign_Insert_New()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(Src, 'pq'); R.Data := Src.Data; R.Insert(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Qq[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_Key_Assign_Insert_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(Src, 'pq'); R.Data := Src.Data; R.Insert(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_Key_Assign_Insert_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(Src, 'pq'); R.Data := Src.Data; R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_Key_Assign_InsertModify_New()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(Src, 'pq'); R.Data := Src.Data; R.Insert(); R.Modify(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Qq[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_Key_Assign_InsertModify_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(Src, 'pq'); R.Data := Src.Data; R.Insert(); R.Modify(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_Key_Assign_InsertModify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(Src, 'pq'); R.Data := Src.Data; R.Insert(); R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_Key_Calc_Insert_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.CalcFields(Data); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure Y_Key_Calc_InsertModify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.CalcFields(Data); R.Insert(); R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure Y_FailInsKey_Txt_Insert_New()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then; R.Key1 := 2; Lib.Write(R, 'pq'); R.Insert(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Qq[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_FailInsKey_Txt_Insert_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then; R.Key1 := 2; Lib.Write(R, 'pq'); R.Insert(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_FailInsKey_Txt_Insert_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then; R.Key1 := 2; Lib.Write(R, 'pq'); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_FailInsKey_Txt_InsertModify_New()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then; R.Key1 := 2; Lib.Write(R, 'pq'); R.Insert(); R.Modify(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Qq[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_FailInsKey_Txt_InsertModify_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then; R.Key1 := 2; Lib.Write(R, 'pq'); R.Insert(); R.Modify(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_FailInsKey_Txt_InsertModify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then; R.Key1 := 2; Lib.Write(R, 'pq'); R.Insert(); R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_FailInsKey_ClearTxt_Insert_New()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then; R.Key1 := 2; Clear(R.Data); Lib.Write(R, 'pq'); R.Insert(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Qq[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_FailInsKey_ClearTxt_Insert_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then; R.Key1 := 2; Clear(R.Data); Lib.Write(R, 'pq'); R.Insert(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_FailInsKey_ClearTxt_Insert_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then; R.Key1 := 2; Clear(R.Data); Lib.Write(R, 'pq'); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_FailInsKey_ClearTxt_InsertModify_New()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then; R.Key1 := 2; Clear(R.Data); Lib.Write(R, 'pq'); R.Insert(); R.Modify(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Qq[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_FailInsKey_ClearTxt_InsertModify_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then; R.Key1 := 2; Clear(R.Data); Lib.Write(R, 'pq'); R.Insert(); R.Modify(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_FailInsKey_ClearTxt_InsertModify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then; R.Key1 := 2; Clear(R.Data); Lib.Write(R, 'pq'); R.Insert(); R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_FailInsKey_Assign_Insert_New()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then; R.Key1 := 2; Lib.Write(Src, 'pq'); R.Data := Src.Data; R.Insert(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Qq[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_FailInsKey_Assign_Insert_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then; R.Key1 := 2; Lib.Write(Src, 'pq'); R.Data := Src.Data; R.Insert(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_FailInsKey_Assign_Insert_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then; R.Key1 := 2; Lib.Write(Src, 'pq'); R.Data := Src.Data; R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_FailInsKey_Assign_InsertModify_New()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then; R.Key1 := 2; Lib.Write(Src, 'pq'); R.Data := Src.Data; R.Insert(); R.Modify(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Qq[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_FailInsKey_Assign_InsertModify_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then; R.Key1 := 2; Lib.Write(Src, 'pq'); R.Data := Src.Data; R.Insert(); R.Modify(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_FailInsKey_Assign_InsertModify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then; R.Key1 := 2; Lib.Write(Src, 'pq'); R.Data := Src.Data; R.Insert(); R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_FailInsKey_Calc_Insert_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then; R.Key1 := 2; R.CalcFields(Data); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure Y_FailInsKey_Calc_InsertModify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then; R.Key1 := 2; R.CalcFields(Data); R.Insert(); R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure Y_RunKey_None_Insert_New()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2;  R.Insert(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Qbc[3] | abc[3] | abc[3]', Res);
    end;

    [Test]
    procedure Y_RunKey_None_Insert_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2;  R.Insert(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | abc[3]', Res);
    end;

    [Test]
    procedure Y_RunKey_None_Insert_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2;  R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | abc[3]', Res);
    end;

    [Test]
    procedure Y_RunKey_None_InsertModify_New()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2;  R.Insert(); R.Modify(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Qbc[3] | abc[3] | abc[3]', Res);
    end;

    [Test]
    procedure Y_RunKey_None_InsertModify_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2;  R.Insert(); R.Modify(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | abc[3]', Res);
    end;

    [Test]
    procedure Y_RunKey_None_InsertModify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2;  R.Insert(); R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | abc[3]', Res);
    end;

    [Test]
    procedure Y_RunKey_Assign_Insert_New()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Lib.Write(Src, 'pq'); R.Data := Src.Data; R.Insert(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Qq[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_RunKey_Assign_Insert_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Lib.Write(Src, 'pq'); R.Data := Src.Data; R.Insert(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_RunKey_Assign_Insert_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Lib.Write(Src, 'pq'); R.Data := Src.Data; R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_RunKey_Assign_InsertModify_New()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Lib.Write(Src, 'pq'); R.Data := Src.Data; R.Insert(); R.Modify(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Qq[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_RunKey_Assign_InsertModify_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Lib.Write(Src, 'pq'); R.Data := Src.Data; R.Insert(); R.Modify(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_RunKey_Assign_InsertModify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Lib.Write(Src, 'pq'); R.Data := Src.Data; R.Insert(); R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_RunKey_Calc_Insert_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.CalcFields(Data); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure Y_RunKey_Calc_InsertModify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.CalcFields(Data); R.Insert(); R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure Y_Run0_None_Modify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then;  R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | none', Res);
    end;

    [Test]
    procedure Y_Run0_Txt_Modify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; Lib.Write(R, 'pq'); R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | pqc[3] | none', Res);
    end;

    [Test]
    procedure Y_Run0_ClearTxt_Modify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; Clear(R.Data); Lib.Write(R, 'pq'); R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | pq[2] | none', Res);
    end;

    [Test]
    procedure Y_Run0_Assign_Modify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; Lib.Write(Src, 'pq'); R.Data := Src.Data; R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | pq[2] | none', Res);
    end;

    [Test]
    procedure Y_Run0_Calc_Modify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.CalcFields(Data); R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | none', Res);
    end;

    [Test]
    procedure Y_FailIns0_None_Modify_New()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then;  R.Modify(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | none', Res);
    end;

    [Test]
    procedure Y_FailIns0_None_Modify_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then;  R.Modify(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | none', Res);
    end;

    [Test]
    procedure Y_FailIns0_None_Modify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then;  R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | none', Res);
    end;

    [Test]
    procedure Y_FailIns0_Txt_Modify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then; Lib.Write(R, 'pq'); R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | pq[2] | none', Res);
    end;

    [Test]
    procedure Y_FailIns0_ClearTxt_Modify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then; Clear(R.Data); Lib.Write(R, 'pq'); R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | pq[2] | none', Res);
    end;

    [Test]
    procedure Y_FailIns0_Assign_Modify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then; Lib.Write(Src, 'pq'); R.Data := Src.Data; R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | pq[2] | none', Res);
    end;

    [Test]
    procedure Y_FailIns0_Calc_Modify_New()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then; R.CalcFields(Data); R.Modify(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Qbc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Y_FailIns0_Calc_Modify_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then; R.CalcFields(Data); R.Modify(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | none', Res);
    end;

    [Test]
    procedure Y_FailIns0_Calc_Modify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if R.Insert() then; R.CalcFields(Data); R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | none', Res);
    end;

    [Test]
    procedure Y_Part_None_Modify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Write(Src, 'abc'); R.Data := Src.Data; R.CalcFields(Data);  R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zzc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Y_Part_Txt_Modify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Write(Src, 'abc'); R.Data := Src.Data; R.CalcFields(Data); Lib.Write(R, 'pq'); R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zzc[3] | pqc[3] | none', Res);
    end;

    [Test]
    procedure Y_Part_ClearTxt_Modify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Write(Src, 'abc'); R.Data := Src.Data; R.CalcFields(Data); Clear(R.Data); Lib.Write(R, 'pq'); R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zzc[3] | pq[2] | none', Res);
    end;

    [Test]
    procedure Y_Part_Assign_Modify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Write(Src, 'abc'); R.Data := Src.Data; R.CalcFields(Data); Lib.Write(Src, 'pq'); R.Data := Src.Data; R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zzc[3] | pqc[3] | none', Res);
    end;

    [Test]
    procedure Y_Part_Calc_Modify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Write(Src, 'abc'); R.Data := Src.Data; R.CalcFields(Data); R.CalcFields(Data); R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zzc[3] | abc[3] | none', Res);
    end;

    [Test]
    procedure Y_Ref_None_Modify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); A.GetTable(R); A.SetTable(R);  R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | none', Res);
    end;

    [Test]
    procedure Y_Ref_Txt_Modify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); A.GetTable(R); A.SetTable(R); Lib.Write(R, 'pq'); R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | pqc[3] | none', Res);
    end;

    [Test]
    procedure Y_Ref_ClearTxt_Modify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); A.GetTable(R); A.SetTable(R); Clear(R.Data); Lib.Write(R, 'pq'); R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | pq[2] | none', Res);
    end;

    [Test]
    procedure Y_Ref_Assign_Modify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); A.GetTable(R); A.SetTable(R); Lib.Write(Src, 'pq'); R.Data := Src.Data; R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | pq[2] | none', Res);
    end;

    [Test]
    procedure Y_Ref_Calc_Modify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); A.GetTable(R); A.SetTable(R); R.CalcFields(Data); R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | none', Res);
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
    procedure I_Key_Ins_OldStream()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2;  R.Data.CreateOutStream(O); R.Insert(); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | Q[1]', Res);
    end;

    [Test]
    procedure I_Key_Clear_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Clear(R.Data); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure I_Key_Clear_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Clear(R.Data); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure I_Key_Empty_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(R, ''); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure I_Key_Empty_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(R, ''); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure I_Key_ClearOpen_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Clear(R.Data); R.Data.CreateOutStream(O2); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure I_Key_ClearOpen_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Clear(R.Data); R.Data.CreateOutStream(O2); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure I_Key_WriteClear_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(R, 'ab'); Clear(R.Data); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure I_Key_WriteClear_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(R, 'ab'); Clear(R.Data); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailRun_Clear_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Clear(R.Data); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailRun_Clear_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Clear(R.Data); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailRun_Empty_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Lib.Write(R, ''); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('abc[3] | abc[3] | abc[3]', Res);
    end;

    [Test]
    procedure I_FailRun_Empty_Write()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Lib.Write(R, ''); R.Insert(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Qbc[3] | abc[3] | abc[3]', Res);
    end;

    [Test]
    procedure I_FailRun_Empty_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Lib.Write(R, ''); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | abc[3]', Res);
    end;

    [Test]
    procedure I_FailRun_Empty_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Lib.Write(R, ''); R.Insert(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | abc[3]', Res);
    end;

    [Test]
    procedure I_FailRun_ClearOpen_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Clear(R.Data); R.Data.CreateOutStream(O2); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailRun_ClearOpen_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Clear(R.Data); R.Data.CreateOutStream(O2); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailRun_WriteClear_None()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Lib.Write(R, 'ab'); Clear(R.Data); R.Insert(); 
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('- | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailRun_WriteClear_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Lib.Write(R, 'ab'); Clear(R.Data); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | -', Res);
    end;

    [Test]
    procedure Q_Key_Back_Left_Assign_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Zyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Back_Left_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Back_Left_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Back_Left_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Back_Left_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Back_Left_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Back_Calcd_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Back_Calcd_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Calc_Left_Assign_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Zyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Calc_Left_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Calc_Left_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Calc_Left_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Calc_Left_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Calc_Left_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Calc_Calcd_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.CalcFields(Data); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Calc_Calcd_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.CalcFields(Data); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Back0_Left_Assign_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Zyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Back0_Left_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Back0_Left_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Back0_Left_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Back0_Left_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Back0_Left_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Wr_Left_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateInStream(I); Lib.Write(R, 'pq'); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Wr_Left_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateInStream(I); Lib.Write(R, 'pq'); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('pq / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Wr_Left_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateInStream(I); Lib.Write(R, 'pq'); Clear(R.Data); I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ - | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Wr_Left_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); Lib.Write(R, 'pq'); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Wr_Left_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); Lib.Write(R, 'pq'); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Wr_Calcd_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Wr_Calcd_Assign_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Zyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Wr_Calcd_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Wr_Calcd_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('pq / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Wr_Calcd_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Wr_Calcd_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Wr_Calcd_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateInStream(I); Clear(R.Data); I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ - | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Wr_Calcd_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_Wr_Calcd_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_BackWr_Left_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Lib.Write(R, 'pq'); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_BackWr_Left_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Lib.Write(R, 'pq'); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_BackWr_Calcd_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_Key_BackWr_Calcd_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Back_Left_Assign_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Zyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Back_Left_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Back_Left_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Back_Left_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Back_Left_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Back_Left_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; R.CalcFields(Data); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Back_Calcd_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Back_Calcd_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Key1 := 1; R.CalcFields(Data); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Calc_Left_Assign_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Zyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Calc_Left_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Calc_Left_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Calc_Left_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Calc_Left_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Calc_Left_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateOutStream(O); R.CalcFields(Data); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Calc_Calcd_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.CalcFields(Data); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Calc_Calcd_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.CalcFields(Data); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Back0_Left_Assign_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Zyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Back0_Left_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Back0_Left_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Back0_Left_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Back0_Left_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Back0_Left_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Wr_Left_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateInStream(I); Lib.Write(R, 'pq'); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Wr_Left_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateInStream(I); Lib.Write(R, 'pq'); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('pqc / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Wr_Left_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateInStream(I); Lib.Write(R, 'pq'); Clear(R.Data); I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ - | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Wr_Left_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateOutStream(O); Lib.Write(R, 'pq'); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Wr_Left_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateOutStream(O); Lib.Write(R, 'pq'); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Wr_Calcd_Assign_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R.Data := Src.Data; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Wr_Calcd_Assign_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Zyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Wr_Calcd_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Wr_Calcd_Rec_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateInStream(I); Lib.Write(Src, 'xyz'); R := Src; I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('pqc / xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Wr_Calcd_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Wr_Calcd_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Wr_Calcd_Clear_In()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateInStream(I); Clear(R.Data); I.ReadText(X); Res := X + ' / '; Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('/ - | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Wr_Calcd_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_Wr_Calcd_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_BackWr_Left_Clear_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Lib.Write(R, 'pq'); Clear(R.Data); O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('Z[1] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_BackWr_Left_Clear_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Lib.Write(R, 'pq'); Clear(R.Data); O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_BackWr_Calcd_Rec_Out1()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('Z'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Q_FailRun_BackWr_Calcd_Rec_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; R.Key1 := 1; Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); Lib.Write(Src, 'xyz'); R := Src; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('xyz[3] | abc[3]', Res);
    end;

    [Test]
    procedure Y_Key_Txt_Insert_New()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(R, 'pq'); R.Insert(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Qq[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_Key_Txt_Insert_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(R, 'pq'); R.Insert(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_Key_Txt_Insert_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(R, 'pq'); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_Key_Txt_InsertModify_New()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(R, 'pq'); R.Insert(); R.Modify(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Qq[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_Key_Txt_InsertModify_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(R, 'pq'); R.Insert(); R.Modify(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_Key_Txt_InsertModify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(R, 'pq'); R.Insert(); R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_Key_ClearTxt_Insert_New()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Clear(R.Data); Lib.Write(R, 'pq'); R.Insert(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Qq[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_Key_ClearTxt_Insert_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Clear(R.Data); Lib.Write(R, 'pq'); R.Insert(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_Key_ClearTxt_Insert_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Clear(R.Data); Lib.Write(R, 'pq'); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_Key_ClearTxt_InsertModify_New()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Clear(R.Data); Lib.Write(R, 'pq'); R.Insert(); R.Modify(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Qq[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_Key_ClearTxt_InsertModify_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Clear(R.Data); Lib.Write(R, 'pq'); R.Insert(); R.Modify(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_Key_ClearTxt_InsertModify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Clear(R.Data); Lib.Write(R, 'pq'); R.Insert(); R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_RunKey_Txt_Insert_New()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Lib.Write(R, 'pq'); R.Insert(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Qqc[3] | abc[3] | pqc[3]', Res);
    end;

    [Test]
    procedure Y_RunKey_Txt_Insert_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Lib.Write(R, 'pq'); R.Insert(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | pqc[3]', Res);
    end;

    [Test]
    procedure Y_RunKey_Txt_Insert_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Lib.Write(R, 'pq'); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | pqc[3]', Res);
    end;

    [Test]
    procedure Y_RunKey_Txt_InsertModify_New()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Lib.Write(R, 'pq'); R.Insert(); R.Modify(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Qqc[3] | abc[3] | pqc[3]', Res);
    end;

    [Test]
    procedure Y_RunKey_Txt_InsertModify_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Lib.Write(R, 'pq'); R.Insert(); R.Modify(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | pqc[3]', Res);
    end;

    [Test]
    procedure Y_RunKey_Txt_InsertModify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Lib.Write(R, 'pq'); R.Insert(); R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | pqc[3]', Res);
    end;

    [Test]
    procedure Y_RunKey_ClearTxt_Insert_New()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Clear(R.Data); Lib.Write(R, 'pq'); R.Insert(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Qq[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_RunKey_ClearTxt_Insert_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Clear(R.Data); Lib.Write(R, 'pq'); R.Insert(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_RunKey_ClearTxt_Insert_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Clear(R.Data); Lib.Write(R, 'pq'); R.Insert(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_RunKey_ClearTxt_InsertModify_New()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Clear(R.Data); Lib.Write(R, 'pq'); R.Insert(); R.Modify(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Qq[2] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_RunKey_ClearTxt_InsertModify_ClearWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Clear(R.Data); Lib.Write(R, 'pq'); R.Insert(); R.Modify(); Clear(R.Data); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | pq[2]', Res);
    end;

    [Test]
    procedure Y_RunKey_ClearTxt_InsertModify_Assign()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc');Commit(); if Codeunit.Run(Codeunit::"NB BLC Fail", R) then; R.Key1 := 2; Clear(R.Data); Lib.Write(R, 'pq'); R.Insert(); R.Modify(); Lib.Write(Src, 'zz'); R.Data := Src.Data;
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('zz[2] | abc[3] | pq[2]', Res);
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

    [Test]
    procedure T_InsKey_W_Get_Out()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); if R.Get(1) then; O.WriteText('late'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('[3] | abc[3]', Res);
    end;

    [Test]
    procedure P_ClearInsWrite()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O, O2: OutStream; A, B: RecordRef; F, G: FieldRef; K: Integer;
    begin
        for K := 1 to 3 do begin R.Key1 := K; Clear(R.Data); R.Insert(); R.Data.CreateOutStream(O); O.WriteText('x' + Format(K)); end; for K := 1 to 3 do Res += Lib.Row(R, K) + ' | ';
        Lib.Expect('x1[2] | - | - |', Res);
    end;

    [Test]
    procedure I_Key_Clear_Write()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Clear(R.Data); R.Insert(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | -', Res);
    end;

    [Test]
    procedure I_Key_Empty_Write()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Lib.Write(R, ''); R.Insert(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | -', Res);
    end;

    [Test]
    procedure I_FailIns_Calc_Write()
    var R, R2, Src: Record "NB BLC Row" temporary; Res: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); if not R.Insert() then R.Key1 := 2; R.CalcFields(Data); R.Insert(); R.Data.CreateOutStream(O); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('Q[1] | abc[3] | -', Res);
    end;

    [Test]
    procedure Q_Key_BackWr_Left_Assign_Out7()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; I: InStream; O: OutStream;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); R.Key1 := 1; Lib.Write(R, 'pq'); Lib.Write(Src, 'xyz'); R.Data := Src.Data; O.WriteText('0123456'); Res += Lib.InHand(R) + ' | ' + Lib.Row(R, 1);
        Lib.Expect('0123456[7] | abc[3]', Res);
    end;

    [Test]
    procedure Z_Key_Two()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; R.Data.CreateOutStream(O); O.WriteText('x'); R.Data.CreateOutStream(O2); O2.WriteText('y'); O.WriteText('z');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('yz[2] | abc[3] | none', Res);
    end;

    [Test]
    procedure Y_Key_ClearTxt_Insert_Old()
    var R, R2, Src: Record "NB BLC Row" temporary; Res, X: Text; O, O2: OutStream; A: RecordRef;
    begin
        R.Key1 := 1; R.Insert(); Lib.Fill(R, 'W', 'abc'); R.Key1 := 2; Clear(R.Data); Lib.Write(R, 'pq'); R.Data.CreateOutStream(O); O.WriteText('x'); R.Insert(); O.WriteText('Q');
        Res := Lib.InHand(R) + ' | ' + Lib.Row(R, 1) + ' | ' + Lib.Row(R, 2);
        Lib.Expect('xQ[2] | abc[3] | xq[2]', Res);
    end;

}
