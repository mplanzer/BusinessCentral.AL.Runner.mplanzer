codeunit 70000 "NX State"
{
    SingleInstance = true;
    var
        P, T, V : Integer;
        Log: Text;
    procedure Set(NewP: Integer; NewT: Integer; NewV: Integer)
    begin
        P := NewP; T := NewT; V := NewV; Log := '';
    end;
    procedure GetP(): Integer begin exit(P); end;
    procedure GetT(): Integer begin exit(T); end;
    procedure GetV(): Integer begin exit(V); end;
    procedure Add(E: Text) begin Log += E + ';'; end;
    procedure Take() R: Text begin R := Log; Log := ''; end;
}
table 70001 "NX Other"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; "Group Code"; Code[10]) { }
        field(3; Text; Text[30]) { }
    }
    keys { key(PK; "Entry No.") { Clustered = true; } }
}
table 70002 "NX Line"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; "Group Code"; Code[10]) { }
        field(2; "Entry No."; Integer) { AutoIncrement = true; }
        field(3; Name; Text[30])
        {
            trigger OnValidate()
            var
                State: Codeunit "NX State";
            begin
                case State.GetT() of
                    0: if "Entry No." = 0 then Insert(true);
                    1: if "Entry No." = 0 then Insert(false);
                    2: if "Entry No." = 0 then Insert();
                    3: begin Note := 'Early'; if "Entry No." = 0 then Insert(true); end;
                    4: begin if "Entry No." = 0 then Insert(true); Note := 'ByTable'; end;
                    5: if "Entry No." = 0 then if Insert(true) then;
                    6: InsertIt();
                    7: begin if "Entry No." = 0 then Insert(true); Commit(); end;
                    8: begin if "Entry No." = 0 then Insert(true); Validate(Checked, 'c'); end;
                    9: begin if "Entry No." = 0 then Insert(true); Note := 'Mod'; Modify(); end;
                    10: begin if "Entry No." = 0 then Insert(true); Value := 'tv'; Amount := 5; Flag := true; end;
                end;
            end;
        }
        field(4; Note; Text[30]) { }
        field(5; Value; Text[30]) { }
        field(6; Checked; Text[30]) { trigger OnValidate() begin Note := 'Chk'; end; }
        field(7; Amount; Decimal) { }
        field(8; Flag; Boolean) { }
        field(9; Others; Integer) { FieldClass = FlowField; CalcFormula = count("NX Other" where("Group Code" = field("Group Code"))); Editable = false; }
    }
    keys { key(PK; "Group Code", "Entry No.") { Clustered = true; } }
    local procedure InsertIt()
    begin
        if "Entry No." = 0 then Insert(true);
    end;
}
codeunit 70003 "NX Lib"
{
    procedure Stamp(Line: Record "NX Line"; T: Text)
    var
        Other: Record "NX Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Note := CopyStr(T, 1, 30);
        Other.Modify();
    end;
    procedure StampValue(Line: Record "NX Line"; T: Text)
    var
        Other: Record "NX Line";
    begin
        Other.Get(Line."Group Code", Line."Entry No.");
        Other.Value := CopyStr(T, 1, 30);
        Other.Modify();
    end;
    procedure ByRef(var Line: Record "NX Line") begin Line.Note := 'ByRef'; end;
    procedure AddOther(G: Code[10])
    var
        O: Record "NX Other";
    begin
        O."Group Code" := G; O.Text := 'Added'; O.Insert();
    end;
    procedure ModOther()
    var
        O: Record "NX Other";
    begin
        if O.FindFirst() then begin O.Text := 'Changed'; O.Modify(); end;
    end;
    procedure DelOther()
    var
        O: Record "NX Other";
    begin
        if O.FindFirst() then O.Delete();
    end;
    procedure Rows() R: Text
    var
        Line: Record "NX Line"; O: Record "NX Other";
    begin
        if Line.FindSet() then
            repeat
                R += Line."Group Code" + ':' + Line.Name + '/' + Line.Note + '/' + Line.Value + '/' + Line.Checked + '/' + Format(Line.Amount, 0, 9) + '/' + Format(Line.Flag, 0, 9) + ';';
            until Line.Next() = 0;
        R += '|';
        if O.FindSet() then
            repeat R += O.Text + ';'; until O.Next() = 0;
    end;
    procedure Fill(S: Integer)
    var
        Line: Record "NX Line"; O: Record "NX Other"; R: Record "NX Repro Line";
    begin
        Line.DeleteAll(); O.DeleteAll(); R.DeleteAll();
        AddOther('G1');
        case S of
            1: Row('G1', 'B', '', '');
            2: begin Row('G0', 'Z', 'zn', 'zv'); Row('G1', 'B', 'bn', 'bv'); Row('G2', 'Y', 'yn', 'yv'); end;
            3: begin Row('G0', 'Z', 'zn', 'zv'); Row('G2', 'Y', 'yn', 'yv'); end;
        end;
        Commit();
    end;
    local procedure Row(G: Code[10]; N: Text[30]; A: Text[30]; V: Text[30])
    var
        Line: Record "NX Line"; R: Record "NX Repro Line";
    begin
        Line."Group Code" := G; Line.Name := N; Line.Note := A; Line.Value := V; Line.Insert();
        R."Group Code" := G; R.Name := N; R.Value := V; R.Insert();
    end;
    procedure ReproRows() T: Text
    var
        R: Record "NX Repro Line";
    begin
        if R.FindSet() then
            repeat T += R."Group Code" + ':' + R.Name + '/' + R.Value + ';'; until R.Next() = 0;
    end;
}
table 70004 "NX Repro Line"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; "Group Code"; Code[10]) { }
        field(2; "Entry No."; Integer) { AutoIncrement = true; }
        field(3; Name; Text[30])
        {
            trigger OnValidate()
            begin
                if "Entry No." = 0 then
                    Insert(true);
            end;
        }
        field(4; Value; Text[30]) { }
    }
    keys { key(PK; "Group Code", "Entry No.") { Clustered = true; } }
}
page 70005 "NX Repro FactBox"
{
    PageType = CardPart;
    SourceTable = "NX Repro Line";
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { field(Name; Rec.Name) { } } }
}
page 70006 "NX Repro Save"
{
    PageType = List;
    SourceTable = "NX Repro Line";
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    trigger OnValidate()
                    begin
                        CurrPage.SaveRecord(); CurrPage.Update(false);
                    end;
                }
                field(Value; Rec.Value) { }
            }
        }
    }
}
page 70007 "NX Repro True"
{
    PageType = List;
    SourceTable = "NX Repro Line";
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    trigger OnValidate()
                    begin
                        CurrPage.Update(true);
                    end;
                }
                field(Value; Rec.Value) { }
            }
        }
    }
}
page 70008 "NX Repro Host"
{
    PageType = List;
    SourceTable = "NX Repro Line";
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    trigger OnValidate()
                    begin
                        CurrPage.SaveRecord(); CurrPage.Update(false);
                    end;
                }
                field(Value; Rec.Value) { }
            }
        }
        area(FactBoxes)
        {
            part(LineFactBox; "NX Repro FactBox")
            {
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }
    trigger OnAfterGetRecord()
    begin
        RowsRead += 1;
    end;
    var
        RowsRead: Integer;
}
page 70010 "NX Plain"
{
    PageType = List;
    SourceTable = "NX Line";
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        case State.GetP() of
                            0: begin CurrPage.SaveRecord(); CurrPage.Update(false); end;
                            1: begin Rec.Note := 'Set'; CurrPage.SaveRecord(); CurrPage.Update(false); end;
                            2: begin CurrPage.SaveRecord(); Lib.Stamp(Rec, 'Stamped'); CurrPage.Update(false); end;
                            3: begin CurrPage.SaveRecord(); Rec.Note := 'Late'; CurrPage.Update(false); end;
                            4: begin CurrPage.SaveRecord(); Lib.AddOther(Rec."Group Code"); CurrPage.Update(false); end;
                            5: begin CurrPage.SaveRecord(); Lib.ModOther(); CurrPage.Update(false); end;
                            6: begin CurrPage.SaveRecord(); Lib.DelOther(); CurrPage.Update(false); end;
                            7: begin CurrPage.Update(true); end;
                            8: begin Rec.Note := 'Set'; CurrPage.Update(true); end;
                            9: begin CurrPage.SaveRecord(); Lib.Stamp(Rec, 'Stamped'); CurrPage.Update(true); end;
                            10: begin Lib.Stamp(Rec, 'Stamped'); CurrPage.SaveRecord(); CurrPage.Update(false); end;
                            11: begin Rec.Value := 'pv'; CurrPage.SaveRecord(); CurrPage.Update(false); end;
                            12: begin CurrPage.SaveRecord(); Lib.StampValue(Rec, 'sv'); CurrPage.Update(false); end;
                            13: begin Rec.Note := 'Set'; CurrPage.SaveRecord(); Lib.StampValue(Rec, 'sv'); CurrPage.Update(false); end;
                            14: begin CurrPage.SaveRecord(); Lib.Stamp(Rec, 'S1'); Lib.StampValue(Rec, 'S2'); CurrPage.Update(false); end;
                            15: begin CurrPage.SaveRecord(); Lib.Stamp(Rec, 'S1'); Lib.AddOther(Rec."Group Code"); CurrPage.Update(false); end;
                            16: begin Lib.ByRef(Rec); CurrPage.SaveRecord(); CurrPage.Update(false); end;
                            17: begin Rec.Validate(Checked, 'x'); CurrPage.SaveRecord(); CurrPage.Update(false); end;
                            18: begin CurrPage.SaveRecord(); Rec.Note := 'Late'; CurrPage.Update(true); end;
                            19: begin CurrPage.SaveRecord(); Lib.AddOther(Rec."Group Code"); CurrPage.Update(true); end;
                            20: begin Rec.Name := 'Other'; CurrPage.SaveRecord(); CurrPage.Update(false); end;
                            21: begin Rec.Amount := 2.5; Rec.Flag := true; CurrPage.SaveRecord(); CurrPage.Update(false); end;
                            22: begin CurrPage.SaveRecord(); Commit(); CurrPage.Update(false); end;
                            23: begin Commit(); CurrPage.SaveRecord(); CurrPage.Update(false); end;
                            24: begin CurrPage.SaveRecord(); Lib.Stamp(Rec, 'Stamped'); Rec.Find(); CurrPage.Update(false); end;
                            25: begin CurrPage.SaveRecord(); Rec.Value := 'late'; CurrPage.Update(false); end;
                            26: begin CurrPage.SaveRecord(); Rec.CalcFields(Others); CurrPage.Update(false); end;
                            27: begin Rec.CalcFields(Others); CurrPage.SaveRecord(); CurrPage.Update(false); end;
                            28: begin CurrPage.SaveRecord(); Lib.AddOther(Rec."Group Code"); Lib.ModOther(); CurrPage.Update(false); end;
                            29: begin CurrPage.SaveRecord(); Lib.Stamp(Rec, ''); CurrPage.Update(false); end;
                            30: begin SaveIt(); UpdateIt(); end;
                            31: begin CurrPage.SaveRecord(); Lib.AddOther(Rec."Group Code"); end;
                            32: begin CurrPage.SaveRecord(); end;
                            33: begin CurrPage.SaveRecord(); Rec.Note := 'Late'; end;
                            34: begin Lib.AddOther(Rec."Group Code"); CurrPage.SaveRecord(); CurrPage.Update(false); end;
                        end;
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Value; Rec.Value) { ApplicationArea = All; }
            }
        }
    }
    local procedure SaveIt() begin CurrPage.SaveRecord(); end;
    local procedure UpdateIt() begin CurrPage.Update(false); end;
    var
        State: Codeunit "NX State"; Lib: Codeunit "NX Lib"; 
}
page 70013 "NX Info"
{
    PageType = CardPart;
    SourceTable = "NX Line";
    layout
    {
        area(Content)
        {
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Value; Rec.Value) { ApplicationArea = All; }
            field(Info; Info) { ApplicationArea = All; }
        }
    }
    trigger OnAfterGetRecord()
    begin
        Info := Rec.Name;
        State.Add('P.AGR(' + Rec.Name + '/' + Rec.Note + '/' + Rec.Value + ')');
    end;
    var
        State: Codeunit "NX State"; Info: Text;
}
page 70014 "NX Host"
{
    PageType = List;
    SourceTable = "NX Line";
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        case State.GetP() of
                            0: begin CurrPage.SaveRecord(); CurrPage.Update(false); end;
                            1: begin Rec.Note := 'Set'; CurrPage.SaveRecord(); CurrPage.Update(false); end;
                            2: begin CurrPage.SaveRecord(); Lib.Stamp(Rec, 'Stamped'); CurrPage.Update(false); end;
                            3: begin CurrPage.SaveRecord(); Rec.Note := 'Late'; CurrPage.Update(false); end;
                            4: begin CurrPage.SaveRecord(); Lib.AddOther(Rec."Group Code"); CurrPage.Update(false); end;
                            5: begin CurrPage.SaveRecord(); Lib.ModOther(); CurrPage.Update(false); end;
                            6: begin CurrPage.SaveRecord(); Lib.DelOther(); CurrPage.Update(false); end;
                            7: begin CurrPage.Update(true); end;
                            8: begin Rec.Note := 'Set'; CurrPage.Update(true); end;
                            9: begin CurrPage.SaveRecord(); Lib.Stamp(Rec, 'Stamped'); CurrPage.Update(true); end;
                            10: begin Lib.Stamp(Rec, 'Stamped'); CurrPage.SaveRecord(); CurrPage.Update(false); end;
                            11: begin Rec.Value := 'pv'; CurrPage.SaveRecord(); CurrPage.Update(false); end;
                            12: begin CurrPage.SaveRecord(); Lib.StampValue(Rec, 'sv'); CurrPage.Update(false); end;
                            13: begin Rec.Note := 'Set'; CurrPage.SaveRecord(); Lib.StampValue(Rec, 'sv'); CurrPage.Update(false); end;
                            14: begin CurrPage.SaveRecord(); Lib.Stamp(Rec, 'S1'); Lib.StampValue(Rec, 'S2'); CurrPage.Update(false); end;
                            15: begin CurrPage.SaveRecord(); Lib.Stamp(Rec, 'S1'); Lib.AddOther(Rec."Group Code"); CurrPage.Update(false); end;
                            16: begin Lib.ByRef(Rec); CurrPage.SaveRecord(); CurrPage.Update(false); end;
                            17: begin Rec.Validate(Checked, 'x'); CurrPage.SaveRecord(); CurrPage.Update(false); end;
                            18: begin CurrPage.SaveRecord(); Rec.Note := 'Late'; CurrPage.Update(true); end;
                            19: begin CurrPage.SaveRecord(); Lib.AddOther(Rec."Group Code"); CurrPage.Update(true); end;
                            20: begin Rec.Name := 'Other'; CurrPage.SaveRecord(); CurrPage.Update(false); end;
                            21: begin Rec.Amount := 2.5; Rec.Flag := true; CurrPage.SaveRecord(); CurrPage.Update(false); end;
                            22: begin CurrPage.SaveRecord(); Commit(); CurrPage.Update(false); end;
                            23: begin Commit(); CurrPage.SaveRecord(); CurrPage.Update(false); end;
                            24: begin CurrPage.SaveRecord(); Lib.Stamp(Rec, 'Stamped'); Rec.Find(); CurrPage.Update(false); end;
                            25: begin CurrPage.SaveRecord(); Rec.Value := 'late'; CurrPage.Update(false); end;
                            26: begin CurrPage.SaveRecord(); Rec.CalcFields(Others); CurrPage.Update(false); end;
                            27: begin Rec.CalcFields(Others); CurrPage.SaveRecord(); CurrPage.Update(false); end;
                            28: begin CurrPage.SaveRecord(); Lib.AddOther(Rec."Group Code"); Lib.ModOther(); CurrPage.Update(false); end;
                            29: begin CurrPage.SaveRecord(); Lib.Stamp(Rec, ''); CurrPage.Update(false); end;
                            30: begin SaveIt(); UpdateIt(); end;
                            31: begin CurrPage.SaveRecord(); Lib.AddOther(Rec."Group Code"); end;
                            32: begin CurrPage.SaveRecord(); end;
                            33: begin CurrPage.SaveRecord(); Rec.Note := 'Late'; end;
                            34: begin Lib.AddOther(Rec."Group Code"); CurrPage.SaveRecord(); CurrPage.Update(false); end;
                        end;
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Value; Rec.Value) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "NX Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }
    trigger OnAfterGetRecord()
    begin
        State.Add('AGR(' + Rec.Name + '/' + Rec.Note + '/' + Rec.Value + ')');
    end;
    trigger OnAfterGetCurrRecord()
    begin
        State.Add('AGCR(' + Rec.Name + '/' + Rec.Note + '/' + Rec.Value + ')');
    end;
    local procedure SaveIt() begin CurrPage.SaveRecord(); end;
    local procedure UpdateIt() begin CurrPage.Update(false); end;
    var
        State: Codeunit "NX State"; Lib: Codeunit "NX Lib"; 
}
