// The neighbors of al-runner issue 11954. Every expected value is BC's, measured on a local BC of the 28 series.
table 50100 "OWC Row"
{
    TableType = Temporary;
    fields { field(1; Id; Integer) { } field(2; Data; Blob) { } }
    keys { key(PK; Id) { } }
}
codeunit 50100 "OWC Lib"
{
    procedure Default(): Integer begin exit(-1); end;
    procedure Utf8(): Integer begin exit(1); end;
    procedure Utf16(): Integer begin exit(2); end;
    procedure Windows(): Integer begin exit(3); end;

    procedure Run(Name: Text; Encoding: Integer): Text
    var
        Row: Record "OWC Row";
        Out: OutStream;
        N: Integer;
    begin
        case Encoding of
            -1: Row.Data.CreateOutStream(Out);
            1: Row.Data.CreateOutStream(Out, TextEncoding::UTF8);
            2: Row.Data.CreateOutStream(Out, TextEncoding::UTF16);
            3: Row.Data.CreateOutStream(Out, TextEncoding::Windows);
        end;
        ClearLastError();
        if not TryOp(Name, Out, N) then
            exit(GetLastErrorText() + '|' + HexOf(Row));
        exit(Format(N, 0, 9) + ':' + HexOf(Row));
    end;

    [TryFunction]
    local procedure TryOp(Name: Text; var Out: OutStream; var N: Integer)
    var
        V: Text; Va: Variant; Ch: Char; Chs: array[3] of Char; De: Decimal; Du: Duration; Gu: Guid;
    begin
        case Name of
            'Char_Ascii_Default': begin Ch := 97; N := Out.Write(Ch); end;
            'Char_Ascii_Utf16': begin Ch := 97; N := Out.Write(Ch); end;
            'Char_Latin_Windows': begin Ch := 233; N := Out.Write(Ch); end;
            'Char_Latin_Default_Length1': begin Ch := 233; N := Out.Write(Ch, 1); end;
            'Char_Ascii_Utf8_Length1': begin Ch := 97; N := Out.Write(Ch, 1); end;
            'Char_Default_Length0_Used': begin Ch := 97; N := Out.Write(Ch, 0); end;
            'Variant_Integer_Length4': begin Va := 258; N := Out.Write(Va, 4); end;
            'Variant_Text_Length': begin Va := 'abc'; N := Out.Write(Va, 2); end;
            'Variant_Decimal': begin De := 1.5; Va := De; N := Out.Write(Va); end;
            'Date_NoLength': begin N := Out.Write(20240305D); end;
            'Time_NoLength': begin N := Out.Write(123456T); end;
            'Integer_Statement_OwnLength': begin Out.Write(258, 4); N := 4; end;
            'Text_ZeroByIndex_EndsTheText': begin V := 'abcd'; V[2] := 0; N := Out.Write(V); end;
            'WriteText_Half_Utf8': begin N := Out.WriteText(Half()); end;
            'WriteText_Zero_Inside': begin N := Out.WriteText(Zero()); end;
            'Char_Latin_Utf8': begin Ch := 233; N := Out.Write(Ch); end;
            'Char_Ascii_Utf8': begin Ch := 97; N := Out.Write(Ch); end;
            'Char_Latin_Utf8_Length1': begin Ch := 233; N := Out.Write(Ch, 1); end;
            'Char_Latin_Utf16_Length1': begin Ch := 233; N := Out.Write(Ch, 1); end;
            'Char_Latin_Windows_Length1': begin Ch := 233; N := Out.Write(Ch, 1); end;
            'Char_Half_Default': begin Ch := 55357; N := Out.Write(Ch); end;
            'Char_Half_Utf16': begin Ch := 55357; N := Out.Write(Ch); end;
            'Char_Utf8_Length0_Used': begin Ch := 97; N := Out.Write(Ch, 0); end;
            'Char_Utf8_Length2_Statement': begin Ch := 97; Out.Write(Ch, 2); end;
            'Char_Default_Length2_Statement': begin Ch := 97; Out.Write(Ch, 2); end;
            'Char_Default_LengthNegative': begin Ch := 97; N := Out.Write(Ch, -1); end;
            'Char_OfText_Utf8': begin V := 'aéb'; N := Out.Write(V[2]); end;
            'Char_OfFunction_Utf8': begin N := Out.Write(GetChar()); end;
            'Char_Array_Utf8': begin Chs[2] := 233; N := Out.Write(Chs[2]); end;
            'Char_ThreeWrites_Utf8': begin Ch := 97; N := Out.Write(Ch); N += Out.Write(Ch, 1); N += Out.Write('b'); end;
            'Variant_Char_Default': begin Ch := 97; Va := Ch; N := Out.Write(Va); end;
            'Variant_Char_Utf8_Length1': begin Ch := 97; Va := Ch; N := Out.Write(Va, 1); end;
            'Variant_Char_Windows_Statement': begin Ch := 97; Va := Ch; Out.Write(Va); end;
            'Variant_Char_OfFunction': begin N := Out.Write(GetVariant()); end;
            'Date_Length4': begin N := Out.Write(20240305D, 4); end;
            'Time_Length4_Default': begin N := Out.Write(123456T, 4); end;
            'DateTime_Length8': begin N := Out.Write(CreateDateTime(20240305D, 123456T), 8); end;
            'DateTime_NoLength_Utf8': begin N := Out.Write(CreateDateTime(20240305D, 123456T)); end;
            'DateTime_NoLength_Default': begin N := Out.Write(CreateDateTime(20240305D, 123456T)); end;
            'Duration_NoLength_Default': begin Du := 1000; N := Out.Write(Du); end;
            'Duration_Length8': begin Du := 1000; N := Out.Write(Du, 8); end;
            'Variant_Duration_Length8': begin Du := 1000; Va := Du; N := Out.Write(Va, 8); end;
            'Date_Length3_Used': begin N := Out.Write(20240305D, 3); end;
            'Integer_LengthNegative': begin N := Out.Write(258, -1); end;
            'Guid_LengthNegative': begin Gu := '{03020100-0504-0706-0809-0A0B0C0D0E0F}'; N := Out.Write(Gu, -1); end;
            'Integer_Length2_Statement_Default': begin Out.Write(258, 2); end;
            'Integer_LengthNegative_Statement_Default': begin Out.Write(258, -1); end;
            'Text_Zero_Inside_Utf8': begin N := Out.Write(Zero()); end;
            'Text_Zero_Last_Default': begin N := Out.Write(CopyStr(Zero(), 1, 3)); end;
            'Text_Half_Utf8': begin N := Out.Write(Half()); end;
            'Text_Half_Default': begin N := Out.Write(Half()); end;
            'Text_Half_Windows_Length2': begin N := Out.Write(Half(), 2); end;
            'Text_Accent_Windows': begin N := Out.Write(Accent()); end;
            'Text_Accent_Default_Length2': begin N := Out.Write(Accent(), 2); end;
            'WriteText_Half_Default': begin N := Out.WriteText(Half()); end;
            'Char_Accent_Windows': begin Ch := 769; N := Out.Write(Ch); end;
            'DateTime_Undefined': begin N := Out.Write(0DT); end;
            'Date_Length4_Statement': begin Out.Write(20240305D, 4); N := 4; end;
            'Integer_Length2_Statement_Utf8': begin Out.Write(258, 2); end;
            'Boolean_Length2_Statement_Default': begin Out.Write(true, 2); end;
            'WriteText_Half_Windows_Length2': begin N := Out.WriteText(Half(), 2); end;
            'Text_Greek_Windows': begin V := 'aα'; N := Out.Write(V); end;
        end;
    end;

    local procedure HexOf(var Row: Record "OWC Row") Result: Text
    var
        InS: InStream;
        B: Byte;
        Digits: Text;
    begin
        if not Row.Data.HasValue() then
            exit('');
        Digits := '0123456789ABCDEF';
        Row.Data.CreateInStream(InS);
        while not InS.EOS() do begin
            InS.Read(B);
            Result += CopyStr(Digits, (B div 16) + 1, 1) + CopyStr(Digits, (B mod 16) + 1, 1);
        end;
    end;

    local procedure GetChar(): Char begin exit(233); end;
    local procedure GetVariant() R: Variant var Ch: Char; begin Ch := 233; R := Ch; end;
    local procedure Half() V: Text begin V := 'abc'; V[2] := 55357; end;
    local procedure Accent() V: Text begin V := 'abc'; V[2] := 769; end;
    local procedure Zero(): Text
    var
        B: TextBuilder;
    begin
        B.Append('ab');
        B.Length(4);
        B.Append('cd');
        exit(B.ToText());
    end;
}
