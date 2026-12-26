// field(upperlimit(F)) over a FlowFilter that holds a list: the shapes next to the ones corpus "REC UpperLimit List Tests" measures.
// The comment "main's answer" marks a shape nobody measured. Line n holds the n-th value of each type, so a count is the place of the limit.
enum 50100 "NU Kind"
{
    value(1; One) { Caption = 'First'; }
    value(2; Two) { Caption = 'Second'; }
    value(3; Three) { Caption = 'Third'; }
    value(4; Four) { Caption = 'Fourth'; }
}

table 50100 "NU Line"
{
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(10; "Int"; Integer) { }
        field(11; "Big"; BigInteger) { }
        field(12; "Dec"; Decimal) { }
        field(13; "Day"; Date) { }
        field(14; "Letters"; Code[20]) { }
        field(15; "Words"; Text[50]) { }
        field(16; "Pick"; Option) { OptionMembers = Zero,One,Two,Three,Four; OptionCaption = 'None,First,Second,Third,Fourth'; }
        field(17; "Kind"; Enum "NU Kind") { }
        field(18; "Flag"; Boolean) { }
        field(19; "Number Code"; Code[20]) { SQLDataType = Integer; }
    }

    keys
    {
        key(PK; "Entry No.") { }
    }
}

table 50101 "NU Head"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(10; "Int"; Integer) { FieldClass = FlowFilter; }
        field(11; "Big"; BigInteger) { FieldClass = FlowFilter; }
        field(12; "Dec"; Decimal) { FieldClass = FlowFilter; }
        field(13; "Day"; Date) { FieldClass = FlowFilter; }
        field(14; "Letters"; Code[20]) { FieldClass = FlowFilter; }
        field(15; "Words"; Text[50]) { FieldClass = FlowFilter; }
        field(16; "Pick"; Option) { FieldClass = FlowFilter; OptionMembers = Zero,One,Two,Three,Four; OptionCaption = 'None,First,Second,Third,Fourth'; }
        field(17; "Kind"; Enum "NU Kind") { FieldClass = FlowFilter; }
        field(18; "Flag"; Boolean) { FieldClass = FlowFilter; }
        field(19; "Number Code"; Code[20]) { FieldClass = FlowFilter; }
        field(30; "Cnt Int"; Integer) { FieldClass = FlowField; CalcFormula = count("NU Line" where("Int" = field(upperlimit("Int")))); }
        field(31; "Cnt Big"; Integer) { FieldClass = FlowField; CalcFormula = count("NU Line" where("Big" = field(upperlimit("Big")))); }
        field(32; "Cnt Dec"; Integer) { FieldClass = FlowField; CalcFormula = count("NU Line" where("Dec" = field(upperlimit("Dec")))); }
        field(33; "Cnt Day"; Integer) { FieldClass = FlowField; CalcFormula = count("NU Line" where("Day" = field(upperlimit("Day")))); }
        field(34; "Cnt Letters"; Integer) { FieldClass = FlowField; CalcFormula = count("NU Line" where("Letters" = field(upperlimit("Letters")))); }
        field(35; "Cnt Words"; Integer) { FieldClass = FlowField; CalcFormula = count("NU Line" where("Words" = field(upperlimit("Words")))); }
        field(36; "Cnt Pick"; Integer) { FieldClass = FlowField; CalcFormula = count("NU Line" where("Pick" = field(upperlimit("Pick")))); }
        field(37; "Cnt Kind"; Integer) { FieldClass = FlowField; CalcFormula = count("NU Line" where("Kind" = field(upperlimit("Kind")))); }
        field(38; "Cnt Flag"; Integer) { FieldClass = FlowField; CalcFormula = count("NU Line" where("Flag" = field(upperlimit("Flag")))); }
        field(39; "Cnt Number Code"; Integer) { FieldClass = FlowField; CalcFormula = count("NU Line" where("Number Code" = field(upperlimit("Number Code")))); }
        field(50; "Sum Entry"; Integer) { FieldClass = FlowField; CalcFormula = sum("NU Line"."Entry No." where("Int" = field(upperlimit("Int")))); }
        field(51; "Limit Of Range"; Integer) { FieldClass = FlowField; CalcFormula = count("NU Line" where("Int" = field(filter("Int")))); }
    }

    keys
    {
        key(PK; "No.") { }
    }
}

query 50100 "NU Heads"
{
    elements
    {
        dataitem(Head; "NU Head")
        {
            filter(IntFilter; "Int") { }
            column(No; "No.") { }
            column(Cnt; "Cnt Int") { }
        }
    }
}

query 50101 "NU Pairs"
{
    elements
    {
        dataitem(Head; "NU Head")
        {
            filter(IntFilter; "Int") { }
            column(No; "No.") { }
            column(Cnt; "Cnt Int") { }
            column(Entries; "Sum Entry") { }
        }
    }
}

query 50102 "NU Totals"
{
    elements
    {
        dataitem(Head; "NU Head")
        {
            filter(IntFilter; "Int") { }
            column(Cnt; "Cnt Int") { }
            column(Rows) { Method = Count; }
        }
    }
}

page 50100 "NU Heads"
{
    PageType = List;
    SourceTable = "NU Head";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(No; Rec."No.") { }
                field(Cnt; Rec."Cnt Int") { }
            }
        }
    }
}

codeunit 50102 "NU Task"
{
    trigger OnRun()
    var
        Head: Record "NU Head";
        Results: Dictionary of [Text, Text];
    begin
        Head.Get('A');
        Head.SetFilter("Letters", Page.GetBackgroundParameters().Get('Filter'));
        if not TryCalc(Head) then
            Results.Add('Error', GetLastErrorText());
        Page.SetBackgroundTaskResult(Results);
    end;

    [TryFunction]
    local procedure TryCalc(var Head: Record "NU Head")
    begin
        Head.CalcFields("Cnt Letters");
    end;
}

codeunit 50100 "NU Tests"
{
    Subtype = Test;

    var
        Head: Record "NU Head";

    local procedure Seed()
    var
        Line: Record "NU Line";
        Index: Integer;
    begin
        Line.DeleteAll();
        Head.Reset();
        Head.SetAutoCalcFields();
        Head.DeleteAll();
        Head.Init();
        Head."No." := 'A';
        Head.Insert();
        for Index := 1 to 4 do begin
            Line.Init();
            Line."Entry No." := Index;
            Line."Int" := Index;
            Line."Big" := Index;
            Line."Dec" := Index;
            Line."Day" := DMY2Date(Index, 1, 2026);
            Line."Letters" := 'A' + Format(Index);
            Line."Words" := SelectStr(Index, 'ax,bx,cx,dx');
            Line."Pick" := Index;
            Line."Kind" := Enum::"NU Kind".FromInteger(Index);
            Line."Flag" := Index > 2;
            Line."Number Code" := Format(Index);
            Line.Insert();
        end;
    end;

    // The list of the error of more than one range in brackets, 'single' for the error of a read of many rows.
    local procedure Failure(): Text
    var
        Message: Text;
    begin
        Message := GetLastErrorText();
        if Message.StartsWith('The filter expression "') then
            exit('[' + CopyStr(Message, 24, StrPos(Message, '" applied to') - 24) + ']');
        if Message = 'Because the "Use Only Max Limit" setting is enabled for query column  in DataItem NU Line$0, any filters set on this column must only specify a single range.' then
            exit('single');
        exit(Message);
    end;

    local procedure Check(Actual: Text; Expected: Text)
    begin
        if Actual <> Expected then
            Error('expected %1, got %2', Expected, Actual);
    end;

    [Test]
    procedure Integer_Neighbors()
    begin
        Seed();
        Head.SetFilter("Int", '3|2');
        Head.CalcFields("Cnt Int");
        Check(Format(Head."Cnt Int"), '3');
    end;

    [Test]
    procedure Integer_Gap()
    begin
        Seed();
        Head.SetFilter("Int", '4|2');
        asserterror Head.CalcFields("Cnt Int");
        Check(Failure(), '[2|4]');
    end;

    [Test]
    procedure Integer_RangeAndValueInside()
    begin
        Seed();
        Head.SetFilter("Int", '1..3|2');
        Head.CalcFields("Cnt Int");
        Check(Format(Head."Cnt Int"), '3');
    end;

    [Test]
    procedure Integer_NoUpperEnd()
    begin
        Seed();
        Head.SetFilter("Int", '2..|1');
        asserterror Head.CalcFields("Cnt Int");
        Check(Failure(), '[>=1]');
    end;

    [Test]
    procedure Integer_NestedList()
    begin
        Seed();
        // nobody measured it: main's answer
        Head.SetFilter("Int", '1|(2|3)');
        asserterror Head.CalcFields("Cnt Int");
        Check(Failure(), '[1|2|3]');
    end;

    [Test]
    procedure BigInteger_Neighbors()
    begin
        Seed();
        Head.SetFilter("Big", '3|2');
        Head.CalcFields("Cnt Big");
        Check(Format(Head."Cnt Big"), '3');
    end;

    [Test]
    procedure Decimal_NeighborsStay()
    begin
        Seed();
        Head.SetFilter("Dec", '3|2');
        asserterror Head.CalcFields("Cnt Dec");
        Check(Failure(), '[2|3]');
    end;

    [Test]
    procedure Date_ListInOrder()
    begin
        Seed();
        Head.SetFilter("Day", '%1|%2', 20260101D, 20260103D);
        asserterror Head.CalcFields("Cnt Day");
        Check(Failure(), '[01/01/26|01/03/26]');
    end;

    [Test]
    procedure Date_NextDaysStay()
    begin
        Seed();
        Head.SetFilter("Day", '%1|%2', 20260102D, 20260101D);
        asserterror Head.CalcFields("Cnt Day");
        Check(Failure(), '[01/01/26|01/02/26]');
    end;

    [Test]
    procedure Code_ValueInsideRange()
    begin
        Seed();
        Head.SetFilter("Letters", 'A1..A3|a2');
        Head.CalcFields("Cnt Letters");
        Check(Format(Head."Cnt Letters"), '3');
    end;

    [Test]
    procedure Code_OtherLetters()
    begin
        Seed();
        // nobody measured it: main's answer
        Head.SetFilter("Letters", 'B_2|A_1');
        asserterror Head.CalcFields("Cnt Letters");
        Check(Failure(), '[B_2|A_1]');
    end;

    [Test]
    procedure Text_CaseCounts()
    begin
        Seed();
        Head.SetFilter("Words", 'AX|ax');
        asserterror Head.CalcFields("Cnt Words");
        Check(Failure(), '[ax|AX]');
    end;

    [Test]
    procedure Text_Wildcard()
    begin
        Seed();
        // nobody measured it: main's answer
        Head.SetFilter("Words", 'c*|ax');
        asserterror Head.CalcFields("Cnt Words");
        Check(Failure(), '[c*|ax]');
    end;

    [Test]
    procedure Option_Neighbors()
    begin
        Seed();
        Head.SetFilter("Pick", 'Third|Second');
        Head.CalcFields("Cnt Pick");
        Check(Format(Head."Cnt Pick"), '3');
    end;

    [Test]
    procedure Enum_Neighbors()
    begin
        Seed();
        Head.SetFilter("Kind", 'Third|Second');
        Head.CalcFields("Cnt Kind");
        Check(Format(Head."Cnt Kind"), '3');
    end;

    [Test]
    procedure Enum_FirstTwoMembers()
    begin
        Seed();
        Head.SetFilter("Kind", 'First|Second');
        Head.CalcFields("Cnt Kind");
        Check(Format(Head."Cnt Kind"), '2');
    end;

    [Test]
    procedure Boolean_BothValues()
    begin
        Seed();
        // nobody measured it: main's answer
        Head.SetFilter("Flag", '%1|%2', true, false);
        asserterror Head.CalcFields("Cnt Flag");
        Check(Failure(), '[Yes|No]');
    end;

    [Test]
    procedure Code_Wildcard()
    begin
        Seed();
        Head.SetFilter("Letters", 'A*|B3');
        asserterror Head.CalcFields("Cnt Letters");
        Check(Failure(), 'WildcardFilterExpression');
    end;

    [Test]
    procedure Sum_Neighbors()
    begin
        Seed();
        Head.SetFilter("Int", '3|2');
        Head.CalcFields("Sum Entry");
        Check(Format(Head."Sum Entry"), '6');
    end;

    [Test]
    procedure FieldFilter_KeepsTheList()
    begin
        Seed();
        Head.SetFilter("Int", '4|2');
        Head.CalcFields("Limit Of Range");
        Check(Format(Head."Limit Of Range"), '2');
    end;

    [Test]
    procedure AutoCalc_FindFirst_Neighbors()
    begin
        Seed();
        Head.SetFilter("Int", '3|2');
        Head.SetAutoCalcFields("Cnt Int");
        Head.FindFirst();
        Check(Format(Head."Cnt Int"), '3');
    end;

    [Test]
    procedure AutoCalc_FindFirst_Gap()
    begin
        Seed();
        Head.SetFilter("Int", '4|2');
        Head.SetAutoCalcFields("Cnt Int");
        asserterror Head.FindFirst();
        Check(Failure(), 'single');
    end;

    [Test]
    procedure AutoCalc_FindMinus_Gap()
    begin
        Seed();
        // nobody measured it: main's answer
        Head.SetFilter("Int", '4|2');
        Head.SetAutoCalcFields("Cnt Int");
        asserterror Head.Find('-');
        Check(Failure(), '[4|2]');
    end;

    [Test]
    procedure AutoCalc_FindSameRow_Gap()
    begin
        Seed();
        Head.SetFilter("Int", '4|2');
        Head.SetAutoCalcFields("Cnt Int");
        asserterror Head.Find('=');
        Check(Failure(), '[2|4]');
    end;

    [Test]
    procedure AutoCalc_Get_Gap()
    begin
        Seed();
        Head.SetFilter("Int", '4|2');
        Head.SetAutoCalcFields("Cnt Int");
        asserterror Head.Get('A');
        Check(Failure(), '[2|4]');
    end;

    [Test]
    procedure Filter_Count_OpenEnd()
    begin
        Seed();
        Head.SetFilter("Int", '3..');
        Head.SetRange("Cnt Int", 1);
        asserterror Error(Format(Head.Count()));
        Check(Failure(), 'single');
    end;

    [Test]
    procedure Filter_Count_RangeStaysServed()
    begin
        Seed();
        Head.SetFilter("Int", '1..3');
        Head.SetRange("Cnt Int", 3);
        Check(Format(Head.Count()), '1');
    end;

    [Test]
    procedure Filter_FindLast_Gap()
    begin
        Seed();
        // nobody measured it: main's answer
        Head.SetFilter("Int", '4|2');
        Head.SetRange("Cnt Int", 1);
        asserterror Head.FindLast();
        Check(Failure(), '[4|2]');
    end;

    [Test]
    procedure Key_FindLast_Gap()
    begin
        Seed();
        // nobody measured it: main's answer
        Head.SetFilter("Int", '4|2');
        Head.SetCurrentKey("Cnt Int");
        asserterror Head.FindLast();
        Check(Failure(), '[4|2]');
    end;

    [Test]
    procedure Temporary_Filter_Count_Gap()
    var
        TempHead: Record "NU Head" temporary;
    begin
        Seed();
        TempHead := Head;
        TempHead.Insert();
        TempHead.SetFilter("Int", '4|2');
        TempHead.SetRange("Cnt Int", 1);
        asserterror Error(Format(TempHead.Count()));
        Check(Failure(), '[2|4]');
    end;

    [Test]
    procedure Temporary_Key_FindFirst_Gap()
    var
        TempHead: Record "NU Head" temporary;
    begin
        Seed();
        // nobody measured it: main's answer
        TempHead := Head;
        TempHead.Insert();
        TempHead.SetFilter("Int", '4|2');
        TempHead.SetCurrentKey("Cnt Int");
        asserterror TempHead.FindFirst();
        Check(Failure(), '[4|2]');
    end;

    [Test]
    procedure RecordRef_FindFirst_AutoCalc_Gap()
    var
        HeadRef: RecordRef;
    begin
        Seed();
        // nobody measured it: main's answer
        Head.SetFilter("Int", '4|2');
        HeadRef.GetTable(Head);
        HeadRef.SetAutoCalcFields(Head.FieldNo("Cnt Int"));
        asserterror HeadRef.FindFirst();
        Check(Failure(), '[4|2]');
    end;

    [Test]
    procedure FieldRef_CalcField_Gap()
    var
        HeadRef: RecordRef;
        Field: FieldRef;
    begin
        Seed();
        Head.SetFilter("Int", '4|2');
        HeadRef.GetTable(Head);
        Field := HeadRef.Field(Head.FieldNo("Cnt Int"));
        asserterror Field.CalcField();
        Check(Failure(), '[2|4]');
    end;

    [Test]
    procedure AutoCalc_FindMinus_NoUpperEnd()
    begin
        Seed();
        // nobody measured it: main's answer
        Head.SetFilter("Int", '2..|1');
        Head.SetAutoCalcFields("Cnt Int");
        asserterror Head.Find('-');
        Check(Failure(), '[2..|1]');
    end;

    [Test]
    procedure AutoCalc_Next_NoUpperEnd()
    begin
        Seed();
        // nobody measured it: main's answer
        Head."No." := 'B';
        Head.Insert();
        Head.Get('A');
        Head.SetFilter("Int", '2..|1');
        Head.SetAutoCalcFields("Cnt Int");
        asserterror Head.Next();
        Check(Failure(), '[2..|1]');
    end;

    [Test]
    procedure Filter_FindLast_NoUpperEnd()
    begin
        Seed();
        // nobody measured it: main's answer
        Head.SetFilter("Int", '2..|1');
        Head.SetRange("Cnt Int", 1);
        asserterror Head.FindLast();
        Check(Failure(), '[2..|1]');
    end;

    [Test]
    procedure Key_FindLast_NoUpperEnd()
    begin
        Seed();
        // nobody measured it: main's answer
        Head.SetFilter("Int", '2..|1');
        Head.SetCurrentKey("Cnt Int");
        asserterror Head.FindLast();
        Check(Failure(), '[2..|1]');
    end;

    [Test]
    procedure Temporary_Key_FindFirst_NoUpperEnd()
    var
        TempHead: Record "NU Head" temporary;
    begin
        Seed();
        // nobody measured it: main's answer
        TempHead := Head;
        TempHead.Insert();
        TempHead.SetFilter("Int", '2..|1');
        TempHead.SetCurrentKey("Cnt Int");
        asserterror TempHead.FindFirst();
        Check(Failure(), '[2..|1]');
    end;

    [Test]
    procedure RecordRef_FindFirst_AutoCalc_NoUpperEnd()
    var
        HeadRef: RecordRef;
    begin
        Seed();
        // nobody measured it: main's answer
        Head.SetFilter("Int", '2..|1');
        HeadRef.GetTable(Head);
        HeadRef.SetAutoCalcFields(Head.FieldNo("Cnt Int"));
        asserterror HeadRef.FindFirst();
        Check(Failure(), '[2..|1]');
    end;

    [Test]
    procedure AutoCalc_FindFirst_NoUpperEnd()
    begin
        Seed();
        Head.SetFilter("Int", '2..|1');
        Head.SetAutoCalcFields("Cnt Int");
        asserterror Head.FindFirst();
        Check(Failure(), 'single');
    end;

    [Test]
    procedure AutoCalc_TwoFlowFields_Gap()
    begin
        Seed();
        // nobody measured it: main's answer
        Head.SetFilter("Int", '4|2');
        Head.SetAutoCalcFields("Cnt Int", "Sum Entry");
        asserterror Head.FindFirst();
        Check(Failure(), '[4|2]');
    end;

    [Test]
    procedure AutoCalc_FilterOnAnotherFlowField_Gap()
    begin
        Seed();
        // nobody measured it: main's answer
        Head.SetFilter("Int", '4|2');
        Head.SetRange("Cnt Big", 4);
        Head.SetAutoCalcFields("Cnt Int");
        asserterror Head.FindFirst();
        Check(Failure(), '[4|2]');
    end;

    [Test]
    procedure Filter_TwoFlowFields_Count_Gap()
    begin
        Seed();
        // nobody measured it: main's answer
        Head.SetFilter("Int", '4|2');
        Head.SetRange("Cnt Int", 1);
        Head.SetRange("Sum Entry", 1);
        asserterror Error(Format(Head.Count()));
        Check(Failure(), '[4|2]');
    end;

    [Test]
    procedure Filter_Count_AutoCalcOfAnother_Gap()
    begin
        Seed();
        // nobody measured it: main's answer
        Head.SetFilter("Int", '4|2');
        Head.SetRange("Cnt Int", 1);
        Head.SetAutoCalcFields("Cnt Big");
        asserterror Head.FindFirst();
        Check(Failure(), '[4|2]');
    end;

    [Test]
    procedure Key_FilterOnAnotherFlowField_Gap()
    begin
        Seed();
        // nobody measured it: main's answer
        Head.SetFilter("Int", '4|2');
        Head.SetRange("Cnt Big", 4);
        Head.SetCurrentKey("Cnt Int");
        asserterror Head.FindFirst();
        Check(Failure(), '[4|2]');
    end;

    [Test]
    procedure Query_TwoFlowFields_Gap()
    var
        Pairs: Query "NU Pairs";
    begin
        Seed();
        // nobody measured it: main's answer
        Pairs.SetFilter(IntFilter, '4|2');
        Pairs.Open();
        asserterror Pairs.Read();
        Check(Failure(), '[4|2]');
    end;

    [Test]
    procedure BackgroundTask_CodeWildcard()
    var
        Heads: TestPage "NU Heads";
        Parameters: Dictionary of [Text, Text];
        Results: Dictionary of [Text, Text];
        Message: Text;
    begin
        Seed();
        // nobody measured it: main's answer
        Parameters.Add('Filter', 'A*|B3');
        Heads.OpenView();
        Results := Heads.RunPageBackgroundTask(Codeunit::"NU Task", Parameters);
        Message := Results.Get('Error');
        Check(Message, 'The filter expression "A*|B3" applied to the field Letters in the NU Head table results in more than one range.');
    end;

    [Test]
    procedure Query_BesideATotal_Gap()
    var
        Totals: Query "NU Totals";
    begin
        Seed();
        // nobody measured it: main's answer
        Totals.SetFilter(IntFilter, '4|2');
        Totals.Open();
        asserterror Totals.Read();
        Check(Failure(), '[4|2]');
    end;

    [Test]
    procedure Query_Gap()
    var
        Heads: Query "NU Heads";
    begin
        Seed();
        Heads.SetFilter(IntFilter, '4|2');
        Heads.Open();
        asserterror Heads.Read();
        Check(Failure(), 'single');
    end;

    [Test]
    procedure Page_Neighbors()
    var
        Heads: TestPage "NU Heads";
    begin
        Seed();
        Heads.OpenView();
        Heads.Filter.SetFilter("Int", '3|2');
        Heads.First();
        Check(Heads.Cnt.Value(), '3');
    end;
}

// main refuses this one, so it has a session of its own.
codeunit 50101 "NU Same Range Tests"
{
    Subtype = Test;

    [Test]
    procedure Integer_SameRange()
    var
        Head: Record "NU Head";
        Line: Record "NU Line";
    begin
        Line."Entry No." := 1;
        Line."Int" := 3;
        Line.Insert();
        Line."Entry No." := 2;
        Line."Int" := 4;
        Line.Insert();
        Head.SetFilter("Int", '3..3');
        Head.CalcFields("Cnt Int");
        if Head."Cnt Int" <> 1 then
            Error('expected 1, got %1', Head."Cnt Int");
    end;
}
