// Texts beside the ones the probe measures. Where a text has a unit, the en-US file alone has it.
table 65210 "TFO Row"
{
    TableType = Temporary;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Plain; Integer) { }
        field(3; Stated; Integer) { Caption = 'Source Stated'; }
        field(4; Ml; Integer) { CaptionML = ENU = 'Source Ml', DAN = 'Dansk Ml'; }
        field(5; Empty; Integer) { Caption = 'Source Empty'; }
        field(6; Same; Integer) { Caption = 'Source Same'; }
        field(7; Zh; Integer) { Caption = 'Source Zh'; }
        field(8; NoUnit; Integer) { Caption = 'Source NoUnit'; }
    }
    keys { key(PK; Id) { } }
}

table 65217 "TFO Extended"
{
    TableType = Temporary;

    fields
    {
        field(1; Id; Integer) { }
    }
    keys { key(PK; Id) { } }
}

tableextension 65211 "TFO Extended Ext" extends "TFO Extended"
{
    fields { field(65211; ExtField; Integer) { Caption = 'Source ExtField'; } }
}

codeunit 65212 "TFO Locked"
{
    var
        LockedLbl: Label 'Source Locked', Locked = true;

    procedure LockedLabel(): Text
    begin
        exit(LockedLbl);
    end;

    procedure LocalLabel(): Text
    var
        LocalLbl: Label 'Source Local';
    begin
        exit(LocalLbl);
    end;
}

codeunit 65213 "TFO Neighbors"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Equal(Want: Text; Got: Text)
    begin
        GlobalLanguage(1033);
        if Want <> Got then
            Error('Expected <%1>, actual <%2>', Want, Got);
    end;

    [Test]
    procedure LocalLabel_EnglishFile_1033()
    var
        Labels: Codeunit "TFO Locked";
    begin
        Equal('en-US Local', Labels.LocalLabel());
    end;

    [Test]
    procedure LabelInMessage_EnglishFile_1030()
    var
        Labels: Codeunit "TFO Locked";
    begin
        GlobalLanguage(1030);
        Equal('<en-US Local>', StrSubstNo('<%1>', Labels.LocalLabel()));
    end;

    [Test]
    procedure TextWithoutUnit_StaysSourceUnflagged()
    var
        Row: Record "TFO Row";
    begin
        GlobalLanguage(1030);
        Equal('Source NoUnit', Row.FieldCaption(NoUnit));
    end;

    [Test]
    procedure TargetEqualsSource_StaysUnflagged()
    var
        Row: Record "TFO Row";
    begin
        GlobalLanguage(1030);
        Equal('Source Same', Row.FieldCaption(Same));
    end;

    [Test]
    procedure EmptyTarget_StaysSource()
    var
        Row: Record "TFO Row";
    begin
        Equal('Source Empty', Row.FieldCaption(Empty));
    end;

    [Test]
    procedure FieldWithoutCaption_EnglishFile_1033()
    var
        Row: Record "TFO Row";
    begin
        Equal('en-US Plain|en-US Stated', Row.FieldCaption(Plain) + '|' + Row.FieldCaption(Stated));
    end;
}

// BC 28.5 gives the source under 2052.
codeunit 65214 "TFO Refused"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ChineseFileWithoutRegion()
    var
        Row: Record "TFO Row";
    begin
        GlobalLanguage(2052);
        Error('%1', Row.FieldCaption(Zh));
    end;
}

// BC 28.5 gives "en-US ExtField".
codeunit 65215 "TFO Extension Field"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FieldOfOwnAppExtension_EnglishFile()
    var
        Row: Record "TFO Extended";
    begin
        GlobalLanguage(1030);
        Error('%1', Row.FieldCaption(ExtField));
    end;
}

codeunit 65218 "TFO Known Wrong"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // BC 28.5 gives the unit's text ("en-US Locked"). Main and this branch give the source.
    [Test]
    procedure LockedLabel_UnitInTheEnglishFile()
    var
        Labels: Codeunit "TFO Locked";
    begin
        GlobalLanguage(1030);
        Error('%1', Labels.LockedLabel());
    end;
}

// BC 28.5 gives "Source Ml".
codeunit 65216 "TFO Ml"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure CaptionML_EnglishFile_1033()
    var
        Row: Record "TFO Row";
    begin
        Error('%1', Row.FieldCaption(Ml));
    end;
}
