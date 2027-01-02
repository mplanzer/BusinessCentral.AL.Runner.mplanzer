// Every expected value is the one Business Central gives. Rows with another outcome on main are in differences.tsv.
codeunit 50460 "NPS Tests"
{
    Subtype = Test;

    [Test]
    procedure NameInAllObj()
    var
        Row: Record AllObj;
    begin
        Row.Get(Row."Object Type"::PermissionSet, 50460);
        Check(Row."Object Name", 'NPS MIXED');
    end;

    [Test]
    procedure NameInAllObjWithCaption()
    var
        Row: Record AllObjWithCaption;
    begin
        Row.Get(Row."Object Type"::PermissionSet, 50460);
        Check(Row."Object Name", 'NPS MIXED');
    end;

    [Test]
    procedure CaptionOfASetWithACaption()
    var
        Row: Record AllObjWithCaption;
    begin
        Row.Get(Row."Object Type"::PermissionSet, 50460);
        Check(Row."Object Caption", 'NPS MIXED');
    end;

    [Test]
    procedure CaptionOfASetWithoutACaption()
    var
        Row: Record AllObjWithCaption;
    begin
        Row.Get(Row."Object Type"::PermissionSet, 50461);
        Check(Row."Object Caption", 'NPS PLAIN');
    end;

    [Test]
    procedure CaptionOfAnUpperCaseName()
    var
        Row: Record AllObjWithCaption;
    begin
        Row.Get(Row."Object Type"::PermissionSet, 50462);
        Check(Row."Object Caption", 'NPS UPPER');
    end;

    [Test]
    procedure NameOfAMicrosoftSet()
    var
        Row: Record AllObj;
    begin
        Row.Get(Row."Object Type"::PermissionSet, 21);
        Check(Row."Object Name", 'SYSTEM APPLICATION - READ');
    end;

    [Test]
    procedure FilterOnTheDeclaredName()
    var
        Row: Record AllObj;
    begin
        Row.SetRange("Object Name", 'NPS Mixed');
        Check(Format(Row.Count()), '0');
    end;

    [Test]
    procedure FilterOnTheUpperCaseName()
    var
        Row: Record AllObj;
    begin
        Row.SetRange("Object Name", 'NPS MIXED');
        Check(Format(Row.Count()), '1');
    end;

    [Test]
    procedure FilterOnTheDeclaredCaption()
    var
        Row: Record AllObjWithCaption;
    begin
        Row.SetRange("Object Caption", 'NPS Mixed Caption');
        Check(Format(Row.Count()), '0');
    end;

    [Test]
    procedure ThroughAFieldRef()
    var
        Row: Record AllObj;
        Ref: RecordRef;
    begin
        Row.Get(Row."Object Type"::PermissionSet, 50461);
        Ref.GetTable(Row);
        Check(Format(Ref.Field(4).Value), 'NPS PLAIN');
    end;

    [Test]
    procedure NameColumn()
    var
        Row: Record AllObj;
        Ref: RecordRef;
    begin
        Row.Get(Row."Object Type"::PermissionSet, 50462);
        Ref.GetTable(Row);
        // The column exists from BC 29 on.
        if Ref.FieldExist(5) then
            Check(Format(Ref.Field(5).Value), 'NPS UPPER');
    end;

    [Test]
    procedure ThroughATemporaryRecord()
    var
        Row: Record AllObj;
        Buffer: Record AllObj temporary;
    begin
        Row.Get(Row."Object Type"::PermissionSet, 50461);
        Buffer := Row;
        Buffer.Insert();
        Buffer.FindFirst();
        Check(Buffer."Object Name", 'NPS PLAIN');
    end;

    local procedure Check(Actual: Text; Expected: Text)
    begin
        if Actual <> Expected then
            Error('got [%1], expected [%2]', Actual, Expected);
    end;
}

codeunit 50461 "NPS Kept"
{
    Subtype = Test;

    [Test]
    procedure UpperCaseName()
    var
        Row: Record AllObj;
    begin
        Row.Get(Row."Object Type"::PermissionSet, 50462);
        Check(Row."Object Name", 'NPS UPPER');
    end;

    [Test]
    procedure FilterWithoutCase()
    var
        Row: Record AllObj;
    begin
        Row.SetFilter("Object Name", '@nps mix*');
        Row.SetRange("Object Type", Row."Object Type"::PermissionSet);
        Check(Format(Row.Count()), '1');
    end;

    [Test]
    procedure FilterOnAnotherObjectsName()
    var
        Row: Record AllObj;
    begin
        Row.SetRange("Object Name", 'NPS Kept');
        Check(Format(Row.Count()), '1');
    end;

    [Test]
    procedure CountOfTheSets()
    var
        Row: Record AllObj;
    begin
        Row.SetRange("Object Type", Row."Object Type"::PermissionSet);
        Row.SetRange("Object ID", 50460, 50462);
        Check(Format(Row.Count()), '3');
    end;

    [Test]
    procedure IdOfASet()
    var
        Row: Record AllObj;
    begin
        Row.Get(Row."Object Type"::PermissionSet, 50460);
        Check(Format(Row."Object ID"), '50460');
    end;

    [Test]
    procedure PermissionSetExtensionKeepsItsName()
    var
        Row: Record AllObj;
    begin
        Row.Get(Row."Object Type"::PermissionSetExtension, 50463);
        Check(Row."Object Name", 'NPS Ext');
    end;

    [Test]
    procedure OtherKindKeepsItsName()
    var
        Row: Record AllObj;
    begin
        Row.Get(Row."Object Type"::Codeunit, 50461);
        Check(Row."Object Name", 'NPS Kept');
    end;

    [Test]
    procedure RoleIdAndNameElsewhere()
    var
        Row: Record "Metadata Permission Set";
    begin
        Row.SetRange("Role ID", 'NPS MIXED');
        Row.FindFirst();
        Check(Row.Name, 'NPS Mixed Caption');
    end;

    local procedure Check(Actual: Text; Expected: Text)
    begin
        if Actual <> Expected then
            Error('got [%1], expected [%2]', Actual, Expected);
    end;
}
