// Neighbors of the cells corpus PR 2879 measured (al-runner issue 10765): `<Number>` in a format string with a length, an Option
// field in a Variant under Danish and German, and a text into FieldRef.Validate and FieldRef.Value of an Option or Enum field.
// "NBR Text Served" holds measured cells, "NBR Text Kept" the shapes beside them, which keep the answer of main.
table 50100 "NBR Text Row"
{
    fields
    {
        field(1; K; Integer) { }
        field(2; Capt; Option)
        {
            OptionMembers = " ",Open,Closed;
            OptionCaption = ' ,Open Cap,Closed Cap';
        }
        field(3; Plain; Option)
        {
            OptionMembers = " ",Open,Closed;
        }
        field(4; Size; Option)
        {
            OptionMembers = Small,Medium,Large;
            OptionCaption = 'Small Cap,Medium Cap,Large Cap';
        }
        field(5; Kind; Enum "NBR Text Kind") { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

enum 50101 "NBR Text Kind"
{
    value(0; First) { Caption = 'First Cap'; }
    value(7; Seventh) { Caption = 'Seventh Cap'; }
    value(8; Step) { Caption = 'Stufe 1'; }
    value(9; Size) { Caption = 'Größe'; }
    value(10; Pre) { Caption = 'Pre-Order'; }
}

codeunit 50102 "NBR Text Helper"
{
    procedure Shown(V: Variant): Text
    begin
        exit(Format(V));
    end;

    procedure ShownNumber(V: Variant): Text
    begin
        exit(Format(V, 0, '<Number,5>') + '|');
    end;

    procedure ShownInLength(V: Variant): Text
    begin
        exit(Format(V, 5));
    end;

    procedure IsEqual(Expected: Text; Actual: Text)
    begin
        if Expected <> Actual then
            Error('expected [%1], got [%2]', Expected, Actual);
    end;

    procedure ErrorIs(Expected: Text; Code: Text)
    begin
        IsEqual(Expected + '|' + Code, GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    procedure Fill()
    var
        R: Record "NBR Text Row";
        i: Integer;
    begin
        R.DeleteAll();
        for i := 0 to 2 do begin
            R.K := i;
            R.Capt := i;
            R.Plain := i;
            R.Size := i;
            if i > 0 then
                R.Kind := R.Kind::Seventh;
            R.Insert();
        end;
    end;
}

codeunit 50103 "NBR Text Served"
{
    Subtype = Test;

    var
        H: Codeunit "NBR Text Helper";

    [Test]
    procedure Number_ZeroWidth()
    var
        O: Option Zero,One,Two;
    begin
        O := O::Two;
        H.IsEqual('2', Format(O, 0, '<Number,0>'));
    end;

    [Test]
    procedure Number_NegativeLength()
    var
        O: Option Zero,One,Two;
    begin
        O := -12;
        H.IsEqual('-1', Format(O, -2, '<Number>'));
    end;

    [Test]
    procedure Number_WidthCut()
    var
        O: Option Zero,One,Two;
    begin
        O := O::Two;
        H.IsEqual('2  ', Format(O, 3, '<Number,5>'));
    end;

    [Test]
    procedure Number_WidthPadded()
    var
        O: Option Zero,One,Two;
    begin
        O := O::Two;
        H.IsEqual('2      ', Format(O, 7, '<Number,5>'));
    end;

    [Test]
    procedure Number_BehindText()
    var
        O: Option Zero,One,Two;
    begin
        O := O::Two;
        H.IsEqual('x2 ', Format(O, 3, 'x<Number>'));
    end;

    [Test]
    procedure Variant_Danish_Format1()
    var
        R: Record "NBR Text Row";
        V: Variant;
        S: Text;
    begin
        R.Capt := R.Capt::Closed;
        V := R.Capt;
        GlobalLanguage(1030);
        S := Format(V, 0, 1);
        GlobalLanguage(1033);
        H.IsEqual('Closed Cap', S);
    end;

    [Test]
    procedure Variant_German_Text()
    var
        R: Record "NBR Text Row";
        V: Variant;
        S: Text;
    begin
        R.Capt := R.Capt::Closed;
        V := R.Capt;
        GlobalLanguage(1031);
        S := Format(V, 0, '<Text>');
        GlobalLanguage(1033);
        H.IsEqual('Closed Cap', S);
    end;

    [Test]
    procedure Validate_TwoBlanks()
    var
        R: Record "NBR Text Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        R.Init();
        RR.GetTable(R);
        FR := RR.Field(2);
        asserterror FR.Validate('  ');
        H.ErrorIs('The value "  " can''t be evaluated into type Option.', 'Evaluate:Format');
    end;

    [Test]
    procedure Validate_BlankBeforeName()
    var
        R: Record "NBR Text Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        R.Init();
        RR.GetTable(R);
        FR := RR.Field(3);
        asserterror FR.Validate(' Open');
        H.ErrorIs('The value " Open" can''t be evaluated into type Option.', 'Evaluate:Format');
    end;

    [Test]
    procedure Validate_EnumNegative()
    var
        R: Record "NBR Text Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        R.Init();
        RR.GetTable(R);
        FR := RR.Field(5);
        FR.Validate('-1');
        H.IsEqual('-1', Format(FR.Value, 0, 2));
    end;

    [Test]
    procedure Assign_OptionNegative()
    var
        R: Record "NBR Text Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        R.Init();
        RR.GetTable(R);
        FR := RR.Field(2);
        FR.Value := '-1';
        H.IsEqual('-1', Format(FR.Value, 0, 2));
    end;

    [Test]
    procedure Validate_German_Name()
    var
        R: Record "NBR Text Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        R.Init();
        RR.GetTable(R);
        FR := RR.Field(2);
        GlobalLanguage(1031);
        asserterror FR.Validate('Closed');
        GlobalLanguage(1033);
        H.ErrorIs('Der Wert „Closed“ kann nicht in Typ Option ausgewertet werden.', 'Evaluate:Format');
    end;

    [Test]
    procedure Validate_German_EnumCaption()
    var
        R: Record "NBR Text Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        R.Init();
        RR.GetTable(R);
        FR := RR.Field(5);
        GlobalLanguage(1031);
        asserterror FR.Validate('First Cap');
        GlobalLanguage(1033);
        H.ErrorIs('Der Wert „First Cap“ kann nicht in Typ Option ausgewertet werden.', 'Evaluate:Format');
    end;

    [Test]
    procedure Validate_German_Word()
    var
        R: Record "NBR Text Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        R.Init();
        RR.GetTable(R);
        FR := RR.Field(2);
        GlobalLanguage(1031);
        asserterror FR.Validate('Nonsense');
        GlobalLanguage(1033);
        H.ErrorIs('Der Wert „Nonsense“ kann nicht in Typ Option ausgewertet werden.', 'Evaluate:Format');
    end;
}

codeunit 50104 "NBR Text Kept"
{
    Subtype = Test;

    var
        H: Codeunit "NBR Text Helper";

    [Test]
    procedure Validate_German_CaptionDigit()
    var
        R: Record "NBR Text Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        R.Init();
        RR.GetTable(R);
        FR := RR.Field(5);
        GlobalLanguage(1031);
        asserterror FR.Validate('Stufe 1');
        GlobalLanguage(1033);
        H.ErrorIs('The value "Stufe 1" can''t be evaluated into type Option.', 'Evaluate:Format');
        H.IsEqual('0', Format(FR.Value, 0, 2));
    end;

    [Test]
    procedure Validate_German_CaptionUmlaut()
    var
        R: Record "NBR Text Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        R.Init();
        RR.GetTable(R);
        FR := RR.Field(5);
        GlobalLanguage(1031);
        asserterror FR.Validate('Größe');
        GlobalLanguage(1033);
        H.ErrorIs('The value "Größe" can''t be evaluated into type Option.', 'Evaluate:Format');
        H.IsEqual('0', Format(FR.Value, 0, 2));
    end;

    [Test]
    procedure Validate_German_CaptionHyphen()
    var
        R: Record "NBR Text Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        R.Init();
        RR.GetTable(R);
        FR := RR.Field(5);
        GlobalLanguage(1031);
        asserterror FR.Validate('Pre-Order');
        GlobalLanguage(1033);
        H.ErrorIs('The value "Pre-Order" can''t be evaluated into type Option.', 'Evaluate:Format');
        H.IsEqual('0', Format(FR.Value, 0, 2));
    end;

    [Test]
    procedure Validate_German_CaptionDigit_AnyError()
    var
        R: Record "NBR Text Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        R.Init();
        RR.GetTable(R);
        FR := RR.Field(5);
        GlobalLanguage(1031);
        asserterror FR.Validate('Stufe 1');
        GlobalLanguage(1033);
        H.IsEqual('0', Format(FR.Value, 0, 2));
    end;

    [Test]
    procedure Validate_German_CodeCaption()
    var
        R: Record "NBR Text Row";
        RR: RecordRef;
        FR: FieldRef;
        C: Code[20];
    begin
        R.Init();
        RR.GetTable(R);
        FR := RR.Field(5);
        C := 'STUFE 1';
        GlobalLanguage(1031);
        asserterror FR.Validate(C);
        GlobalLanguage(1033);
        H.IsEqual('0', Format(FR.Value, 0, 2));
    end;

    [Test]
    procedure Validate_German_TwoWords()
    var
        R: Record "NBR Text Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        R.Init();
        RR.GetTable(R);
        FR := RR.Field(5);
        GlobalLanguage(1031);
        asserterror FR.Validate('No Sense');
        GlobalLanguage(1033);
        H.IsEqual('0', Format(FR.Value, 0, 2));
    end;

    [Test]
    procedure Number_TextBehindInLength()
    var
        O: Option Zero,One,Two;
    begin
        O := O::Two;
        H.IsEqual('2x   ', Format(O, 5, '<Number>x'));
    end;

    [Test]
    procedure Number_TwiceInLength()
    var
        O: Option Zero,One,Two;
    begin
        O := O::Two;
        H.IsEqual('22   ', Format(O, 5, '<Number><Number>'));
    end;

    [Test]
    procedure Number_WidthNegativeLength()
    var
        O: Option Zero,One,Two;
    begin
        O := O::Two;
        H.IsEqual('2  ', Format(O, -3, '<Number,5>'));
    end;

    [Test]
    procedure Variant_French_Format1()
    var
        R: Record "NBR Text Row";
        V: Variant;
        S: Text;
    begin
        R.Capt := R.Capt::Closed;
        V := R.Capt;
        GlobalLanguage(1036);
        S := Format(V, 0, 1);
        GlobalLanguage(1033);
        H.IsEqual('Closed', S);
    end;

    [Test]
    procedure Validate_WordBehindBlank()
    var
        R: Record "NBR Text Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        R.Init();
        RR.GetTable(R);
        FR := RR.Field(2);
        asserterror FR.Validate(' Nonsense');
        H.ErrorIs('The value " Nonsense" can''t be evaluated into type Option.', 'Evaluate:Format');
    end;

    [Test]
    procedure Validate_BlankAfterName()
    var
        R: Record "NBR Text Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        R.Init();
        RR.GetTable(R);
        FR := RR.Field(3);
        asserterror FR.Validate('Open ');
        H.ErrorIs('The value "Open " can''t be evaluated into type Option.', 'Evaluate:Format');
    end;

    [Test]
    procedure Validate_VariantBlanks()
    var
        R: Record "NBR Text Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        S: Text;
    begin
        R.Init();
        RR.GetTable(R);
        FR := RR.Field(2);
        S := '  ';
        V := S;
        asserterror FR.Validate(V);
        H.ErrorIs('The value "  " can''t be evaluated into type Option.', 'Evaluate:Format');
    end;

    [Test]
    procedure Assign_VariantNegative()
    var
        R: Record "NBR Text Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        S: Text;
    begin
        R.Init();
        RR.GetTable(R);
        FR := RR.Field(2);
        S := '-1';
        V := S;
        FR.Value := V;
        H.IsEqual('-1', Format(FR.Value, 0, 2));
    end;

    [Test]
    procedure Assign_OptionMember()
    var
        R: Record "NBR Text Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        R.Init();
        RR.GetTable(R);
        FR := RR.Field(2);
        FR.Value := '1';
        H.IsEqual('1', Format(FR.Value, 0, 2));
    end;

    [Test]
    procedure Validate_NegativeOther()
    var
        R: Record "NBR Text Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        R.Init();
        RR.GetTable(R);
        FR := RR.Field(2);
        FR.Validate('-2');
        H.IsEqual('-2', Format(FR.Value, 0, 2));
    end;

    [Test]
    procedure Assign_German_Name()
    var
        R: Record "NBR Text Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        R.Init();
        RR.GetTable(R);
        FR := RR.Field(5);
        GlobalLanguage(1031);
        asserterror FR.Value := 'First';
        GlobalLanguage(1033);
        H.ErrorIs('Der Wert „First“ kann nicht in Typ Option ausgewertet werden.', 'Evaluate:Format');
    end;

    [Test]
    procedure Validate_German_CaptionNoBlank()
    var
        R: Record "NBR Text Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        R.Init();
        RR.GetTable(R);
        FR := RR.Field(4);
        GlobalLanguage(1031);
        asserterror FR.Validate('Large Cap');
        GlobalLanguage(1033);
        H.ErrorIs('Der Wert „Large Cap“ kann nicht in Typ Option ausgewertet werden.', 'Evaluate:Format');
    end;

    [Test]
    procedure Validate_French_Name()
    var
        R: Record "NBR Text Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        R.Init();
        RR.GetTable(R);
        FR := RR.Field(2);
        GlobalLanguage(1036);
        asserterror FR.Validate('Closed');
        GlobalLanguage(1033);
        H.ErrorIs('The value "Closed" can''t be evaluated into type Option.', 'Evaluate:Format');
    end;

    [Test]
    procedure Assign_OptionNoMember()
    var
        R: Record "NBR Text Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        R.Init();
        RR.GetTable(R);
        FR := RR.Field(2);
        FR.Value := '99';
        H.IsEqual('99', Format(FR.Value, 0, 2));
    end;

    [Test]
    procedure Assign_EnumNoMember()
    var
        R: Record "NBR Text Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        R.Init();
        RR.GetTable(R);
        FR := RR.Field(5);
        FR.Value := '99';
        H.IsEqual('99', Format(FR.Value, 0, 2));
    end;
}
