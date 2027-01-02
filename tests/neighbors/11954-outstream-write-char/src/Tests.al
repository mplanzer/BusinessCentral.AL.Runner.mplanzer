// The neighbors of al-runner issue 11954. Every expected value is BC's, measured on a local BC of the 28 series.
codeunit 50101 "OWC Same"
{
    Subtype = Test;

    [Test]
    procedure Char_Ascii_Default()
    begin
        Check('Char_Ascii_Default', Lib.Default(), '1:61');
    end;

    [Test]
    procedure Char_Ascii_Utf16()
    begin
        Check('Char_Ascii_Utf16', Lib.Utf16(), '2:6100');
    end;

    [Test]
    procedure Char_Latin_Windows()
    begin
        Check('Char_Latin_Windows', Lib.Windows(), '1:E9');
    end;

    [Test]
    procedure Char_Latin_Default_Length1()
    begin
        Check('Char_Latin_Default_Length1', Lib.Default(), '1:82');
    end;

    [Test]
    procedure Char_Ascii_Utf8_Length1()
    begin
        Check('Char_Ascii_Utf8_Length1', Lib.Utf8(), '2:6100');
    end;

    [Test]
    procedure Char_Default_Length0_Used()
    begin
        Check('Char_Default_Length0_Used', Lib.Default(), 'An invalid length 0 was specified in stream function. 1 was expected.|');
    end;

    [Test]
    procedure Variant_Integer_Length4()
    begin
        Check('Variant_Integer_Length4', Lib.Utf8(), '4:02010000');
    end;

    [Test]
    procedure Variant_Text_Length()
    begin
        Check('Variant_Text_Length', Lib.Default(), '3:616200');
    end;

    [Test]
    procedure Variant_Decimal()
    begin
        Check('Variant_Decimal', Lib.Default(), '12:400000000000000000150000');
    end;

    [Test]
    procedure Date_NoLength()
    begin
        Check('Date_NoLength', Lib.Utf8(), '4:E78F1600');
    end;

    [Test]
    procedure Time_NoLength()
    begin
        Check('Time_NoLength', Lib.Utf8(), '4:8129B302');
    end;

    [Test]
    procedure Integer_Statement_OwnLength()
    begin
        Check('Integer_Statement_OwnLength', Lib.Utf8(), '4:02010000');
    end;

    [Test]
    procedure Text_ZeroByIndex_EndsTheText()
    begin
        Check('Text_ZeroByIndex_EndsTheText', Lib.Utf8(), '2:6100');
    end;

    [Test]
    procedure WriteText_Half_Utf8()
    begin
        Check('WriteText_Half_Utf8', Lib.Utf8(), '5:61EFBFBD63');
    end;

    [Test]
    procedure WriteText_Zero_Inside()
    begin
        Check('WriteText_Zero_Inside', Lib.Utf8(), '6:616200006364');
    end;

    local procedure Check(Name: Text; Encoding: Integer; Expected: Text)
    var
        Got: Text;
    begin
        Got := Lib.Run(Name, Encoding);
        if Got <> Expected then
            Error('expected %1, got %2', Expected, Got);
    end;

    var
        Lib: Codeunit "OWC Lib";
}
codeunit 50102 "OWC Changed"
{
    Subtype = Test;

    [Test]
    procedure Char_Latin_Utf8()
    begin
        Check('Char_Latin_Utf8', Lib.Utf8(), '2:E900');
    end;

    [Test]
    procedure Char_Ascii_Utf8()
    begin
        Check('Char_Ascii_Utf8', Lib.Utf8(), '2:6100');
    end;

    [Test]
    procedure Char_Latin_Utf8_Length1()
    begin
        Check('Char_Latin_Utf8_Length1', Lib.Utf8(), '2:E900');
    end;

    [Test]
    procedure Char_Latin_Utf16_Length1()
    begin
        Check('Char_Latin_Utf16_Length1', Lib.Utf16(), '2:E900');
    end;

    [Test]
    procedure Char_Latin_Windows_Length1()
    begin
        Check('Char_Latin_Windows_Length1', Lib.Windows(), '1:E9');
    end;

    [Test]
    procedure Char_Half_Default()
    begin
        Check('Char_Half_Default', Lib.Default(), '1:3F');
    end;

    [Test]
    procedure Char_Half_Utf16()
    begin
        Check('Char_Half_Utf16', Lib.Utf16(), '2:3DD8');
    end;

    [Test]
    procedure Char_Utf8_Length0_Used()
    begin
        Check('Char_Utf8_Length0_Used', Lib.Utf8(), 'An invalid length 0 was specified in stream function. 1 was expected.|');
    end;

    [Test]
    procedure Char_Utf8_Length2_Statement()
    begin
        Check('Char_Utf8_Length2_Statement', Lib.Utf8(), 'An invalid length 2 was specified in stream function. 1 was expected.|');
    end;

    [Test]
    procedure Char_Default_Length2_Statement()
    begin
        Check('Char_Default_Length2_Statement', Lib.Default(), 'An invalid length 2 was specified in stream function. 1 was expected.|');
    end;

    [Test]
    procedure Char_Default_LengthNegative()
    begin
        Check('Char_Default_LengthNegative', Lib.Default(), 'An invalid length -1 was specified in stream function. 1 was expected.|');
    end;

    [Test]
    procedure Char_OfText_Utf8()
    begin
        Check('Char_OfText_Utf8', Lib.Utf8(), '2:E900');
    end;

    [Test]
    procedure Char_OfFunction_Utf8()
    begin
        Check('Char_OfFunction_Utf8', Lib.Utf8(), '2:E900');
    end;

    [Test]
    procedure Char_Array_Utf8()
    begin
        Check('Char_Array_Utf8', Lib.Utf8(), '2:E900');
    end;

    [Test]
    procedure Char_ThreeWrites_Utf8()
    begin
        Check('Char_ThreeWrites_Utf8', Lib.Utf8(), '6:610061006200');
    end;

    [Test]
    procedure Variant_Char_Default()
    begin
        Check('Variant_Char_Default', Lib.Default(), 'The type Char is not supported.|');
    end;

    [Test]
    procedure Variant_Char_Utf8_Length1()
    begin
        Check('Variant_Char_Utf8_Length1', Lib.Utf8(), 'The type Char is not supported.|');
    end;

    [Test]
    procedure Variant_Char_Windows_Statement()
    begin
        Check('Variant_Char_Windows_Statement', Lib.Windows(), 'The type Char is not supported.|');
    end;

    [Test]
    procedure Variant_Char_OfFunction()
    begin
        Check('Variant_Char_OfFunction', Lib.Utf16(), 'The type Char is not supported.|');
    end;

    [Test]
    procedure Date_Length4()
    begin
        Check('Date_Length4', Lib.Utf8(), '4:E78F1600');
    end;

    [Test]
    procedure Time_Length4_Default()
    begin
        Check('Time_Length4_Default', Lib.Default(), '4:8129B302');
    end;

    [Test]
    procedure DateTime_Length8()
    begin
        Check('DateTime_Length8', Lib.Windows(), '8:817DA07D183A0000');
    end;

    [Test]
    procedure DateTime_NoLength_Utf8()
    begin
        Check('DateTime_NoLength_Utf8', Lib.Utf8(), '8:817DA07D183A0000');
    end;

    [Test]
    procedure DateTime_NoLength_Default()
    begin
        Check('DateTime_NoLength_Default', Lib.Default(), '8:817DA07D183A0000');
    end;

    [Test]
    procedure DateTime_Undefined()
    begin
        Check('DateTime_Undefined', Lib.Default(), '8:0000000000000000');
    end;

    [Test]
    procedure Duration_NoLength_Default()
    begin
        Check('Duration_NoLength_Default', Lib.Default(), '8:E803000000000000');
    end;

    [Test]
    procedure Duration_Length8()
    begin
        Check('Duration_Length8', Lib.Utf16(), '8:E803000000000000');
    end;

    [Test]
    procedure Variant_Duration_Length8()
    begin
        Check('Variant_Duration_Length8', Lib.Utf8(), '8:E803000000000000');
    end;

    [Test]
    procedure Date_Length3_Used()
    begin
        Check('Date_Length3_Used', Lib.Utf8(), 'An invalid length 3 was specified in stream function. 4 was expected.|');
    end;

    [Test]
    procedure Integer_LengthNegative()
    begin
        Check('Integer_LengthNegative', Lib.Utf8(), 'An invalid length -1 was specified in stream function. 4 was expected.|');
    end;

    [Test]
    procedure Guid_LengthNegative()
    begin
        Check('Guid_LengthNegative', Lib.Default(), 'An invalid length -1 was specified in stream function. 16 was expected.|');
    end;

    [Test]
    procedure Integer_Length2_Statement_Default()
    begin
        Check('Integer_Length2_Statement_Default', Lib.Default(), 'An invalid length 2 was specified in stream function. 4 was expected.|');
    end;

    [Test]
    procedure Integer_LengthNegative_Statement_Default()
    begin
        Check('Integer_LengthNegative_Statement_Default', Lib.Default(), 'An invalid length -1 was specified in stream function. 4 was expected.|');
    end;

    [Test]
    procedure Text_Zero_Inside_Utf8()
    begin
        Check('Text_Zero_Inside_Utf8', Lib.Utf8(), '7:61620000636400');
    end;

    [Test]
    procedure Text_Zero_Last_Default()
    begin
        Check('Text_Zero_Last_Default', Lib.Default(), '4:61620000');
    end;

    [Test]
    procedure Text_Half_Utf8()
    begin
        Check('Text_Half_Utf8', Lib.Utf8(), '6:61EFBFBD6300');
    end;

    [Test]
    procedure Text_Half_Default()
    begin
        Check('Text_Half_Default', Lib.Default(), '4:613F6300');
    end;

    [Test]
    procedure Text_Half_Windows_Length2()
    begin
        Check('Text_Half_Windows_Length2', Lib.Windows(), '3:613F00');
    end;

    [Test]
    procedure Text_Accent_Windows()
    begin
        Check('Text_Accent_Windows', Lib.Windows(), '4:61B46300');
    end;

    [Test]
    procedure Text_Accent_Default_Length2()
    begin
        Check('Text_Accent_Default_Length2', Lib.Default(), '3:61D600');
    end;

    [Test]
    procedure WriteText_Half_Default()
    begin
        Check('WriteText_Half_Default', Lib.Default(), '3:613F63');
    end;

    local procedure Check(Name: Text; Encoding: Integer; Expected: Text)
    var
        Got: Text;
    begin
        Got := Lib.Run(Name, Encoding);
        if Got <> Expected then
            Error('expected %1, got %2', Expected, Got);
    end;

    var
        Lib: Codeunit "OWC Lib";
}
codeunit 50103 "OWC Refused"
{
    Subtype = Test;

    [Test]
    procedure Char_Accent_Windows()
    begin
        Check('Char_Accent_Windows', Lib.Windows(), '1:B4');
    end;

    [Test]
    procedure DateTime_Undefined_Utf8()
    begin
        Check('DateTime_Undefined', Lib.Utf8(), '8:0000000000000000');
    end;

    [Test]
    procedure Date_Length4_Statement()
    begin
        Check('Date_Length4_Statement', Lib.Utf8(), '4:E78F1600');
    end;

    [Test]
    procedure Integer_Length2_Statement_Utf8()
    begin
        Check('Integer_Length2_Statement_Utf8', Lib.Utf8(), 'An invalid length 2 was specified in stream function. 4 was expected.|');
    end;

    [Test]
    procedure Boolean_Length2_Statement_Default()
    begin
        Check('Boolean_Length2_Statement_Default', Lib.Default(), 'An invalid length 2 was specified in stream function. 4 was expected.|');
    end;

    [Test]
    procedure WriteText_Half_Windows_Length2()
    begin
        Check('WriteText_Half_Windows_Length2', Lib.Windows(), '2:613F');
    end;

    [Test]
    procedure Text_Greek_Windows()
    begin
        Check('Text_Greek_Windows', Lib.Windows(), '3:616100');
    end;

    local procedure Check(Name: Text; Encoding: Integer; Expected: Text)
    var
        Got: Text;
    begin
        Got := Lib.Run(Name, Encoding);
        if Got <> Expected then
            Error('expected %1, got %2', Expected, Got);
    end;

    var
        Lib: Codeunit "OWC Lib";
}
