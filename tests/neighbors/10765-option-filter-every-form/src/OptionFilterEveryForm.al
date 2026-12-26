// Neighbors of the SetFilter cells corpus PR 2879 measured (al-runner issue 10765): a caption in every form of a filter text, and the
// error of a value that is no member on every kind of Option and Enum field.
// "NBR Filter Served" holds measured cells, "NBR Filter Kept" the shapes beside them, which keep the answer of main.
table 50100 "NBR Filter Row"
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
        field(6; Bare; Option)
        {
            OptionMembers = Alpha,Beta,Gamma;
        }
        field(7; Lang; Option)
        {
            OptionMembers = Small,Medium,Large;
            OptionCaptionML = ENU = 'Small Cap,Medium Cap,Large Cap';
        }
        field(8; "Blank"; Enum "NBR Filter Blank Kind") { }
        field(5; Kind; Enum "NBR Filter Kind") { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

enum 50101 "NBR Filter Kind"
{
    Extensible = true;
    value(0; First) { Caption = 'First Cap'; }
    value(7; Seventh) { Caption = 'Seventh Cap'; }
}

enum 50107 "NBR Filter Blank Kind"
{
    value(0; " ") { Caption = ' '; }
    value(1; Some) { }
}

codeunit 50102 "NBR Filter Helper"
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
        R: Record "NBR Filter Row";
        i: Integer;
    begin
        R.DeleteAll();
        for i := 0 to 2 do begin
            R.K := i;
            R.Capt := i;
            R.Plain := i;
            R.Size := i;
            R.Bare := i;
            if i > 0 then
                R.Kind := R.Kind::Seventh;
            R.Insert();
        end;
    end;
}

enumextension 50106 "NBR Filter Kind Ext" extends "NBR Filter Kind"
{
    value(50106; Extra) { Caption = 'Extra Cap'; }
}

codeunit 50103 "NBR Filter Served"
{
    Subtype = Test;

    var
        H: Codeunit "NBR Filter Helper";

    [Test]
    procedure Size_AfterCaption()
    var
        R: Record "NBR Filter Row";
    begin
        asserterror R.SetFilter(Size, 'Medium Cap|Nonsense');
        H.ErrorIs('The filter "Medium Cap|Nonsense" is not valid for the Size field on the NBR Filter Row table. ''Nonsense'' is not an option. The existing options are: Small Cap,Medium Cap,Large Cap', 'Filter:CSide');
    end;

    [Test]
    procedure Size_BeforeCaption()
    var
        R: Record "NBR Filter Row";
    begin
        asserterror R.SetFilter(Size, 'Nonsense..Medium Cap');
        H.ErrorIs('The filter "Nonsense..Medium Cap" is not valid for the Size field on the NBR Filter Row table. ''Nonsense'' is not an option. The existing options are: Small Cap,Medium Cap,Large Cap', 'Filter:CSide');
    end;

    [Test]
    procedure FieldRef_Size_AfterCaption()
    var
        RR: RecordRef;
        FR: FieldRef;
    begin
        RR.Open(Database::"NBR Filter Row");
        FR := RR.Field(4);
        asserterror FR.SetFilter('Medium Cap|Nonsense');
        H.ErrorIs('The filter "Medium Cap|Nonsense" is not valid for the Size field on the NBR Filter Row table. ''Nonsense'' is not an option. The existing options are: Small Cap,Medium Cap,Large Cap', 'Filter:CSide');
    end;

    [Test]
    procedure Capt_OpenRange()
    var
        R: Record "NBR Filter Row";
    begin
        H.Fill();
        R.SetFilter(Capt, 'Open Cap..');
        H.IsEqual('2|Open Cap..', Format(R.Count()) + '|' + R.GetFilter(Capt));
    end;

    [Test]
    procedure Capt_RangeTo()
    var
        R: Record "NBR Filter Row";
    begin
        H.Fill();
        R.SetFilter(Capt, '..open cap');
        H.IsEqual('2|..Open Cap', Format(R.Count()) + '|' + R.GetFilter(Capt));
    end;

    [Test]
    procedure Size_Greater()
    var
        R: Record "NBR Filter Row";
    begin
        H.Fill();
        R.SetFilter(Size, '>Medium Cap');
        H.IsEqual('1|>Medium Cap', Format(R.Count()) + '|' + R.GetFilter(Size));
    end;

    [Test]
    procedure Capt_And()
    var
        R: Record "NBR Filter Row";
    begin
        H.Fill();
        R.SetFilter(Capt, '<>Open Cap&<>Closed Cap');
        H.IsEqual('1|<>Open Cap&<>Closed Cap', Format(R.Count()) + '|' + R.GetFilter(Capt));
    end;

    [Test]
    procedure Capt_Quoted()
    var
        R: Record "NBR Filter Row";
    begin
        H.Fill();
        R.SetFilter(Capt, '''Closed Cap''');
        H.IsEqual('1|Closed Cap', Format(R.Count()) + '|' + R.GetFilter(Capt));
    end;

    [Test]
    procedure FieldRef_Size_And()
    var
        RR: RecordRef;
        FR: FieldRef;
    begin
        H.Fill();
        RR.Open(Database::"NBR Filter Row");
        FR := RR.Field(4);
        FR.SetFilter('<>Small Cap&<>Large Cap');
        H.IsEqual('1|<>Small Cap&<>Large Cap', Format(RR.Count()) + '|' + FR.GetFilter());
    end;

    [Test]
    procedure FieldRef_Capt_Quoted()
    var
        RR: RecordRef;
        FR: FieldRef;
    begin
        H.Fill();
        RR.Open(Database::"NBR Filter Row");
        FR := RR.Field(2);
        FR.SetFilter('''Closed Cap''');
        H.IsEqual('1|Closed Cap', Format(RR.Count()) + '|' + FR.GetFilter());
    end;

    [Test]
    procedure Capt_Words()
    var
        R: Record "NBR Filter Row";
    begin
        asserterror R.SetFilter(Capt, 'No Sense');
        H.ErrorIs('The filter "No Sense" is not valid for the Capt field on the NBR Filter Row table. ''No Sense'' is not an option. The existing options are:  ,Open Cap,Closed Cap', 'Filter:CSide');
    end;

    [Test]
    procedure Capt_AfterCaption()
    var
        R: Record "NBR Filter Row";
    begin
        asserterror R.SetFilter(Capt, 'Open Cap|Nonsense');
        H.ErrorIs('The filter "Open Cap|Nonsense" is not valid for the Capt field on the NBR Filter Row table. ''Nonsense'' is not an option. The existing options are:  ,Open Cap,Closed Cap', 'Filter:CSide');
    end;

    [Test]
    procedure Capt_Negative()
    var
        R: Record "NBR Filter Row";
    begin
        asserterror R.SetFilter(Capt, '-1');
        H.ErrorIs('The filter "-1" is not valid for the Capt field on the NBR Filter Row table. ''-1'' is not an option. The existing options are:  ,Open Cap,Closed Cap', 'Filter:CSide');
    end;

    [Test]
    procedure Plain_NotEqual()
    var
        R: Record "NBR Filter Row";
    begin
        asserterror R.SetFilter(Plain, '<>Nonsense');
        H.ErrorIs('The filter "<>Nonsense" is not valid for the Plain field on the NBR Filter Row table. ''Nonsense'' is not an option. The existing options are:  ,Open,Closed', 'Filter:CSide');
    end;

    [Test]
    procedure Size_QuotedBlank()
    var
        R: Record "NBR Filter Row";
    begin
        asserterror R.SetFilter(Size, ''' ''');
        H.ErrorIs('The filter "'' ''" is not valid for the Size field on the NBR Filter Row table. '' '' is not an option. The existing options are: Small Cap,Medium Cap,Large Cap', 'Filter:CSide');
    end;

    [Test]
    procedure Bare_Words()
    var
        R: Record "NBR Filter Row";
    begin
        asserterror R.SetFilter(Bare, 'No Sense');
        H.ErrorIs('The filter "No Sense" is not valid for the Bare field on the NBR Filter Row table. ''No Sense'' is not an option. The existing options are: Alpha,Beta,Gamma', 'Filter:CSide');
    end;

    [Test]
    procedure Kind_Word()
    var
        R: Record "NBR Filter Row";
    begin
        asserterror R.SetFilter(Kind, 'Nonsense');
        H.ErrorIs('The filter "Nonsense" is not valid for the Kind field on the NBR Filter Row table. ''Nonsense'' is not an option. The existing options are: First Cap,Seventh Cap,Extra Cap', 'Filter:CSide');
    end;

    [Test]
    procedure Kind_Negative()
    var
        R: Record "NBR Filter Row";
    begin
        asserterror R.SetFilter(Kind, '-1');
        H.ErrorIs('The filter "-1" is not valid for the Kind field on the NBR Filter Row table. ''-1'' is not an option. The existing options are: First Cap,Seventh Cap,Extra Cap', 'Filter:CSide');
    end;

    [Test]
    procedure Kind_QuotedBlank()
    var
        R: Record "NBR Filter Row";
    begin
        asserterror R.SetFilter(Kind, ''' ''');
        H.ErrorIs('The filter "'' ''" is not valid for the Kind field on the NBR Filter Row table. '' '' is not an option. The existing options are: First Cap,Seventh Cap,Extra Cap', 'Filter:CSide');
    end;

    [Test]
    procedure Kind_BeforeCaption()
    var
        R: Record "NBR Filter Row";
    begin
        asserterror R.SetFilter(Kind, 'Nonsense..Seventh Cap');
        H.ErrorIs('The filter "Nonsense..Seventh Cap" is not valid for the Kind field on the NBR Filter Row table. ''Nonsense'' is not an option. The existing options are: First Cap,Seventh Cap,Extra Cap', 'Filter:CSide');
    end;

    [Test]
    procedure FieldRef_Kind_AfterCaption()
    var
        RR: RecordRef;
        FR: FieldRef;
    begin
        RR.Open(Database::"NBR Filter Row");
        FR := RR.Field(5);
        asserterror FR.SetFilter('Seventh Cap|Nonsense');
        H.ErrorIs('The filter "Seventh Cap|Nonsense" is not valid for the Kind field on the NBR Filter Row table. ''Nonsense'' is not an option. The existing options are: First Cap,Seventh Cap,Extra Cap', 'Filter:CSide');
    end;

    [Test]
    procedure FieldRef_Bare_Negative()
    var
        RR: RecordRef;
        FR: FieldRef;
    begin
        RR.Open(Database::"NBR Filter Row");
        FR := RR.Field(6);
        asserterror FR.SetFilter('-1');
        H.ErrorIs('The filter "-1" is not valid for the Bare field on the NBR Filter Row table. ''-1'' is not an option. The existing options are: Alpha,Beta,Gamma', 'Filter:CSide');
    end;
}

codeunit 50104 "NBR Filter Kept"
{
    Subtype = Test;

    var
        H: Codeunit "NBR Filter Helper";

    [Test]
    procedure Size_AfterCaptionOtherCase()
    var
        R: Record "NBR Filter Row";
    begin
        asserterror R.SetFilter(Size, 'medium cap|Nonsense');
        H.ErrorIs('The filter "medium cap|Nonsense" is not valid for the Size field on the NBR Filter Row table. ''Nonsense'' is not an option. The existing options are: Small Cap,Medium Cap,Large Cap', 'Filter:CSide');
    end;

    [Test]
    procedure Size_AfterName()
    var
        R: Record "NBR Filter Row";
    begin
        asserterror R.SetFilter(Size, 'Medium|Nonsense');
        H.ErrorIs('The filter "Medium|Nonsense" is not valid for the Size field on the NBR Filter Row table. ''Nonsense'' is not an option. The existing options are: Small Cap,Medium Cap,Large Cap', 'Filter:CSide');
    end;

    [Test]
    procedure Size_BeforeCaptionOtherCase()
    var
        R: Record "NBR Filter Row";
    begin
        asserterror R.SetFilter(Size, 'Nonsense..medium cap');
        H.ErrorIs('The filter "Nonsense..medium cap" is not valid for the Size field on the NBR Filter Row table. ''Nonsense'' is not an option. The existing options are: Small Cap,Medium Cap,Large Cap', 'Filter:CSide');
    end;

    [Test]
    procedure FieldRef_Size_AfterCaptionOtherCase()
    var
        RR: RecordRef;
        FR: FieldRef;
    begin
        RR.Open(Database::"NBR Filter Row");
        FR := RR.Field(4);
        asserterror FR.SetFilter('medium cap|Nonsense');
        H.ErrorIs('The filter "medium cap|Nonsense" is not valid for the Size field on the NBR Filter Row table. ''Nonsense'' is not an option. The existing options are: Small Cap,Medium Cap,Large Cap', 'Filter:CSide');
    end;

    [Test]
    procedure FieldRef_Size_AfterName()
    var
        RR: RecordRef;
        FR: FieldRef;
    begin
        RR.Open(Database::"NBR Filter Row");
        FR := RR.Field(4);
        asserterror FR.SetFilter('Medium|Nonsense');
        H.ErrorIs('The filter "Medium|Nonsense" is not valid for the Size field on the NBR Filter Row table. ''Nonsense'' is not an option. The existing options are: Small Cap,Medium Cap,Large Cap', 'Filter:CSide');
    end;

    [Test]
    procedure Blank_Negative()
    var
        R: Record "NBR Filter Row";
    begin
        // Kept, not measured: Business Central probably rejects it, as it rejects -1 on the Enum without a blank value.
        R.SetFilter(Blank, '-1');
        H.IsEqual('0', Format(R.Count()));
    end;

    [Test]
    procedure Blank_Word()
    var
        R: Record "NBR Filter Row";
    begin
        asserterror R.SetFilter(Blank, 'Nonsense');
        H.ErrorIs('The filter "Nonsense" is not valid for the Blank field on the NBR Filter Row table. ''Nonsense'' is not an option. The existing options are:  ,Some', 'Filter:CSide');
    end;

    [Test]
    procedure Kind_AfterName()
    var
        R: Record "NBR Filter Row";
    begin
        asserterror R.SetFilter(Kind, 'Seventh|Nonsense');
        H.ErrorIs('The filter "Seventh|Nonsense" is not valid for the Kind field on the NBR Filter Row table. ''Nonsense'' is not an option. The existing options are: First Cap,Seventh Cap,Extra Cap', 'Filter:CSide');
    end;

    [Test]
    procedure Capt_Less()
    var
        R: Record "NBR Filter Row";
    begin
        H.Fill();
        R.SetFilter(Capt, '<Closed Cap');
        H.IsEqual('2|<Closed Cap', Format(R.Count()) + '|' + R.GetFilter(Capt));
    end;

    [Test]
    procedure Capt_GreaterOrEqual()
    var
        R: Record "NBR Filter Row";
    begin
        H.Fill();
        R.SetFilter(Capt, '>=Open Cap');
        H.IsEqual('2|>=Open Cap', Format(R.Count()) + '|' + R.GetFilter(Capt));
    end;

    [Test]
    procedure Capt_AndPlain()
    var
        R: Record "NBR Filter Row";
    begin
        H.Fill();
        R.SetFilter(Capt, 'Open Cap&Closed Cap');
        H.IsEqual('0|Open Cap&Closed Cap', Format(R.Count()) + '|' + R.GetFilter(Capt));
    end;

    [Test]
    procedure Capt_QuotedInList()
    var
        R: Record "NBR Filter Row";
    begin
        H.Fill();
        R.SetFilter(Capt, '''Open Cap''|Closed Cap');
        H.IsEqual('2|Open Cap|Closed Cap', Format(R.Count()) + '|' + R.GetFilter(Capt));
    end;

    [Test]
    procedure Capt_NegativeOther()
    var
        R: Record "NBR Filter Row";
    begin
        asserterror R.SetFilter(Capt, '-2');
        H.ErrorIs('The filter "-2" is not valid for the Capt field on the NBR Filter Row table. ''-2'' is not an option. The existing options are:  ,Open Cap,Closed Cap', 'Filter:CSide');
    end;

    [Test]
    procedure Capt_NegativeInList()
    var
        R: Record "NBR Filter Row";
    begin
        asserterror R.SetFilter(Capt, 'Open|-1');
        H.ErrorIs('The filter "Open|-1" is not valid for the Capt field on the NBR Filter Row table. ''-1'' is not an option. The existing options are:  ,Open Cap,Closed Cap', 'Filter:CSide');
    end;

    [Test]
    procedure Kind_NegativeOther()
    var
        R: Record "NBR Filter Row";
    begin
        // Kept, not measured: Business Central probably rejects it, as it rejects -1 on the Enum without a blank value.
        R.SetFilter(Kind, '-2');
        H.IsEqual('0', Format(R.Count()));
    end;

    [Test]
    procedure Capt_StartOfMember()
    var
        R: Record "NBR Filter Row";
    begin
        asserterror R.SetFilter(Capt, 'Clo');
        H.ErrorIs('The filter "Clo" is not valid for the Capt field on the NBR Filter Row table. ''Clo'' is not an option. The existing options are:  ,Open Cap,Closed Cap', 'Filter:CSide');
    end;

    [Test]
    procedure Capt_TwoUnknown()
    var
        R: Record "NBR Filter Row";
    begin
        asserterror R.SetFilter(Capt, 'Nonsense|Rubbish');
        H.ErrorIs('The filter "Nonsense|Rubbish" is not valid for the Capt field on the NBR Filter Row table. ''Nonsense'' is not an option. The existing options are:  ,Open Cap,Closed Cap', 'Filter:CSide');
    end;

    [Test]
    procedure Lang_Word()
    var
        R: Record "NBR Filter Row";
    begin
        asserterror R.SetFilter(Lang, 'Nonsense');
        H.ErrorIs('The filter "Nonsense" is not valid for the Lang field on the NBR Filter Row table. ''Nonsense'' is not an option. The existing options are: Small Cap,Medium Cap,Large Cap', 'Filter:CSide');
    end;

    [Test]
    procedure Kind_Danish()
    var
        R: Record "NBR Filter Row";
    begin
        GlobalLanguage(1030);
        asserterror R.SetFilter(Kind, 'Nonsense');
        GlobalLanguage(1033);
    end;

    [Test]
    procedure Size_WithArgument()
    var
        R: Record "NBR Filter Row";
    begin
        asserterror R.SetFilter(Size, 'Medium Cap|Nonsense', 1);
        H.ErrorIs('The filter "Medium Cap|Nonsense" is not valid for the Size field on the NBR Filter Row table. ''Nonsense'' is not an option. The existing options are: Small Cap,Medium Cap,Large Cap', 'Filter:CSide');
    end;

    [Test]
    procedure Capt_QuotedTwoBlanks()
    var
        R: Record "NBR Filter Row";
    begin
        asserterror R.SetFilter(Size, '''  ''');
        H.ErrorIs('The filter "''  ''" is not valid for the Size field on the NBR Filter Row table. ''  '' is not an option. The existing options are: Small Cap,Medium Cap,Large Cap', 'Filter:CSide');
    end;
}
