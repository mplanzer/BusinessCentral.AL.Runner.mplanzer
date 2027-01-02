codeunit 65197 "TFO Order"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure FieldCaptionsXo(): Text
    var
        Row: Record "LT XO Row";
    begin
        exit('All=' + Row.FieldCaption(All) + '|' +
            'Main=' + Row.FieldCaption(Main) + '|' +
            'English=' + Row.FieldCaption(English) + '|' +
            'None=' + Row.FieldCaption("None") + '|' +
            'Old=' + Row.FieldCaption(Old) + '|' +
            'NoAttr=' + Row.FieldCaption(NoAttr) + '|' +
            'No=' + Row.FieldCaption(No) + '|' +
            'OldOnly=' + Row.FieldCaption(OldOnly) + '|' +
            'OldEnglish=' + Row.FieldCaption(OldEnglish) + '|');
    end;

    local procedure EnumCaptionsXo() Result: Text
    var
        Kind: Enum "LT XO Kind";
        Ordinal: Integer;
    begin
        foreach Ordinal in Enum::"LT XO Kind".Ordinals() do begin
            Kind := Enum::"LT XO Kind".FromInteger(Ordinal);
            Result += Kind.Names().Get(Kind.Ordinals().IndexOf(Ordinal)) + '=' + Format(Kind) + '|';
        end;
    end;

    [Test]
    procedure Label_Read_OwnFiles_CultureThenPrimaryThenEnglish()
    // CLAIM: the text comes from the file of the language, else from that of its primary language (de-DE), else from the en-US file, else it is the source text; a unit with another source, without translate="yes" or with translate="no" is passed over (a Label)
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LT XO Labels";
    begin
        GlobalLanguage(3079);
        Observer.Observe('3079', Labels.ReadLabels());
        GlobalLanguage(1031);
        Observer.Observe('1031', Labels.ReadLabels());
        GlobalLanguage(2055);
        Observer.Observe('2055', Labels.ReadLabels());
        GlobalLanguage(1033);
        Observer.Expect('3079', 'All=de-AT All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1031', 'All=de-DE All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('2055', 'All=de-DE All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    [Test]
    procedure Label_Read_NeutralFile_PassedOver()
    // CLAIM: a Label passes over the file of the neutral language (nl) and reads the nl-NL file, under 1043 and 2067 (a Label)
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LT XO Labels";
    begin
        GlobalLanguage(1043);
        Observer.Observe('1043', Labels.ReadLabels());
        GlobalLanguage(2067);
        Observer.Observe('2067', Labels.ReadLabels());
        GlobalLanguage(1033);
        Observer.Expect('1043', 'All=nl-NL All|Main=nl-NL Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('2067', 'All=nl-NL All|Main=nl-NL Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    [Test]
    procedure Label_Read_FileOfAnotherApp_EveryUnitCounts()
    // CLAIM: in a file whose `original` names another app, and in one without `original`, every unit counts, also one with another source, without translate="yes" or with translate="no" (a Label)
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LT XO Labels";
    begin
        GlobalLanguage(1036);
        Observer.Observe('1036', Labels.ReadLabels());
        GlobalLanguage(1040);
        Observer.Observe('1040', Labels.ReadLabels());
        GlobalLanguage(1033);
        Observer.Expect('1036', 'All=fr-FR All|Main=fr-FR Main|English=en-US English|None=Source None|Old=fr-FR Old|NoAttr=fr-FR NoAttr|No=fr-FR No|OldOnly=fr-FR OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1040', 'All=it-IT All|Main=it-IT Main|English=en-US English|None=Source None|Old=it-IT Old|NoAttr=it-IT NoAttr|No=it-IT No|OldOnly=it-IT OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    [Test]
    procedure Label_Read_EnglishFile_InEveryLanguage()
    // CLAIM: the en-US file gives the text in English and in a language without a file of its own; a unit with another source does not count (a Label)
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LT XO Labels";
    begin
        GlobalLanguage(1033);
        Observer.Observe('1033', Labels.ReadLabels());
        GlobalLanguage(1030);
        Observer.Observe('1030', Labels.ReadLabels());
        GlobalLanguage(1033);
        Observer.Expect('1033', 'All=en-US All|Main=en-US Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1030', 'All=en-US All|Main=en-US Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_Read_OwnFiles_CultureThenPrimaryThenEnglish()
    // CLAIM: the text comes from the file of the language, else from that of its primary language (de-DE), else from the en-US file, else it is the source text; a unit with another source, without translate="yes" or with translate="no" is passed over (FieldCaption)
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(3079);
        Observer.Observe('3079', FieldCaptionsXo());
        GlobalLanguage(1031);
        Observer.Observe('1031', FieldCaptionsXo());
        GlobalLanguage(2055);
        Observer.Observe('2055', FieldCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('3079', 'All=de-AT All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1031', 'All=de-DE All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('2055', 'All=de-DE All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_Read_NeutralFile_BeforeThePrimaryFile()
    // CLAIM: the file of the neutral language (nl) is read before the nl-NL file, under 1043 and 2067 (FieldCaption)
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(1043);
        Observer.Observe('1043', FieldCaptionsXo());
        GlobalLanguage(2067);
        Observer.Observe('2067', FieldCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('1043', 'All=nl All|Main=nl-NL Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('2067', 'All=nl All|Main=nl-NL Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_Read_FileOfAnotherApp_EveryUnitCounts()
    // CLAIM: in a file whose `original` names another app, and in one without `original`, every unit counts, also one with another source, without translate="yes" or with translate="no" (FieldCaption)
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(1036);
        Observer.Observe('1036', FieldCaptionsXo());
        GlobalLanguage(1040);
        Observer.Observe('1040', FieldCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('1036', 'All=fr-FR All|Main=fr-FR Main|English=en-US English|None=Source None|Old=fr-FR Old|NoAttr=fr-FR NoAttr|No=fr-FR No|OldOnly=fr-FR OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1040', 'All=it-IT All|Main=it-IT Main|English=en-US English|None=Source None|Old=it-IT Old|NoAttr=it-IT NoAttr|No=it-IT No|OldOnly=it-IT OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_Read_EnglishFile_InEveryLanguage()
    // CLAIM: the en-US file gives the text in English and in a language without a file of its own; a unit with another source does not count (FieldCaption)
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(1033);
        Observer.Observe('1033', FieldCaptionsXo());
        GlobalLanguage(1030);
        Observer.Observe('1030', FieldCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('1033', 'All=en-US All|Main=en-US Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1030', 'All=en-US All|Main=en-US Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    [Test]
    procedure EnumFormat_Read_OwnFiles_CultureThenPrimaryThenEnglish()
    // CLAIM: the text comes from the file of the language, else from that of its primary language (de-DE), else from the en-US file, else it is the source text; a unit with another source, without translate="yes" or with translate="no" is passed over (Format of an enum value)
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(3079);
        Observer.Observe('3079', EnumCaptionsXo());
        GlobalLanguage(1031);
        Observer.Observe('1031', EnumCaptionsXo());
        GlobalLanguage(2055);
        Observer.Observe('2055', EnumCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('3079', 'All=de-AT All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1031', 'All=de-DE All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('2055', 'All=de-DE All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    [Test]
    procedure EnumFormat_Read_NeutralFile_BeforeThePrimaryFile()
    // CLAIM: the file of the neutral language (nl) is read before the nl-NL file, under 1043 and 2067 (Format of an enum value)
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(1043);
        Observer.Observe('1043', EnumCaptionsXo());
        GlobalLanguage(2067);
        Observer.Observe('2067', EnumCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('1043', 'All=nl All|Main=nl-NL Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('2067', 'All=nl All|Main=nl-NL Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    [Test]
    procedure EnumFormat_Read_FileOfAnotherApp_EveryUnitCounts()
    // CLAIM: in a file whose `original` names another app, and in one without `original`, every unit counts, also one with another source, without translate="yes" or with translate="no" (Format of an enum value)
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(1036);
        Observer.Observe('1036', EnumCaptionsXo());
        GlobalLanguage(1040);
        Observer.Observe('1040', EnumCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('1036', 'All=fr-FR All|Main=fr-FR Main|English=en-US English|None=Source None|Old=fr-FR Old|NoAttr=fr-FR NoAttr|No=fr-FR No|OldOnly=fr-FR OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1040', 'All=it-IT All|Main=it-IT Main|English=en-US English|None=Source None|Old=it-IT Old|NoAttr=it-IT NoAttr|No=it-IT No|OldOnly=it-IT OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    [Test]
    procedure EnumFormat_Read_EnglishFile_InEveryLanguage()
    // CLAIM: the en-US file gives the text in English and in a language without a file of its own; a unit with another source does not count (Format of an enum value)
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(1033);
        Observer.Observe('1033', EnumCaptionsXo());
        GlobalLanguage(1030);
        Observer.Observe('1030', EnumCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('1033', 'All=en-US All|Main=en-US Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1030', 'All=en-US All|Main=en-US Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    local procedure OptionCaptionsXo() Result: Text
    var
        Row: Record "LT XO Row";
    begin
        Result := 'All=' + SelectStr(1, Format(Row.OptAll)) + '|' +
            'Main=' + SelectStr(1, Format(Row.OptMain)) + '|' +
            'English=' + SelectStr(1, Format(Row.OptEnglish)) + '|' +
            'None=' + SelectStr(1, Format(Row.OptNone)) + '|' +
            'Old=' + SelectStr(1, Format(Row.OptOld)) + '|' +
            'NoAttr=' + SelectStr(1, Format(Row.OptNoAttr)) + '|' +
            'No=' + SelectStr(1, Format(Row.OptNo)) + '|' +
            'OldOnly=' + SelectStr(1, Format(Row.OptOldOnly)) + '|' +
            'OldEnglish=' + SelectStr(1, Format(Row.OptOldEnglish)) + '|';
    end;

    local procedure ControlCaptionsXo() Result: Text
    var
        Card: TestPage "LT XO Card";
    begin
        Card.OpenView();
        Result := 'All=' + Card.All.Caption + '|' +
            'Main=' + Card.Main.Caption + '|' +
            'English=' + Card.English.Caption + '|' +
            'None=' + Card."None".Caption + '|' +
            'Old=' + Card.Old.Caption + '|' +
            'NoAttr=' + Card.NoAttr.Caption + '|' +
            'No=' + Card.No.Caption + '|' +
            'OldOnly=' + Card.OldOnly.Caption + '|' +
            'OldEnglish=' + Card.OldEnglish.Caption + '|';
        Card.Close();
    end;

    local procedure ColumnCaptionsXo() Result: Text
    var
        Columns: Query "LT XO Columns";
    begin
        Result := 'All=' + Columns.ColumnCaption(ColAll) + '|' +
            'Main=' + Columns.ColumnCaption(ColMain) + '|' +
            'English=' + Columns.ColumnCaption(ColEnglish) + '|' +
            'None=' + Columns.ColumnCaption(ColNone) + '|' +
            'Old=' + Columns.ColumnCaption(ColOld) + '|' +
            'NoAttr=' + Columns.ColumnCaption(ColNoAttr) + '|' +
            'No=' + Columns.ColumnCaption(ColNo) + '|' +
            'OldOnly=' + Columns.ColumnCaption(ColOldOnly) + '|' +
            'OldEnglish=' + Columns.ColumnCaption(ColOldEnglish) + '|';
    end;

    local procedure TableCaptionsXo() Result: Text
    var
        MainRow: Record "LT XO Main";
        EnglishRow: Record "LT XO English";
        OldRow: Record "LT XO Old";
    begin
        Result := 'Main=' + MainRow.TableCaption() + '|' +
            'English=' + EnglishRow.TableCaption() + '|' +
            'Old=' + OldRow.TableCaption() + '|';
    end;

    local procedure RecordRefCaptionsXo(): Text
    begin
        exit('Main=' + RecordRefCaptionXo(Database::"LT XO Main") + '|English=' + RecordRefCaptionXo(Database::"LT XO English") + '|Old=' + RecordRefCaptionXo(Database::"LT XO Old") + '|');
    end;

    local procedure RecordRefCaptionXo(TableNo: Integer): Text
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(TableNo);
        exit(RecRef.Caption());
    end;

    local procedure PageCaptionsXo() Result: Text
    var
        MainPage: TestPage "LT XO Main";
        EnglishPage: TestPage "LT XO English";
        OldPage: TestPage "LT XO Old";
    begin
        MainPage.OpenView();
        EnglishPage.OpenView();
        OldPage.OpenView();
        Result := 'Main=' + MainPage.Caption + '|' +
            'English=' + EnglishPage.Caption + '|' +
            'Old=' + OldPage.Caption + '|';
    end;

    [Test]
    procedure OptionFormat_Read_SameFilesAndUnits()
    // CLAIM: Format of an Option field takes its text from the same file and by the same rule for its unit as FieldCaption, in nine languages
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(3079);
        Observer.Observe('3079', OptionCaptionsXo());
        GlobalLanguage(1031);
        Observer.Observe('1031', OptionCaptionsXo());
        GlobalLanguage(2055);
        Observer.Observe('2055', OptionCaptionsXo());
        GlobalLanguage(1043);
        Observer.Observe('1043', OptionCaptionsXo());
        GlobalLanguage(2067);
        Observer.Observe('2067', OptionCaptionsXo());
        GlobalLanguage(1036);
        Observer.Observe('1036', OptionCaptionsXo());
        GlobalLanguage(1040);
        Observer.Observe('1040', OptionCaptionsXo());
        GlobalLanguage(1033);
        Observer.Observe('1033', OptionCaptionsXo());
        GlobalLanguage(1030);
        Observer.Observe('1030', OptionCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('3079', 'All=de-AT All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1031', 'All=de-DE All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('2055', 'All=de-DE All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1043', 'All=nl All|Main=nl-NL Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('2067', 'All=nl All|Main=nl-NL Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1036', 'All=fr-FR All|Main=fr-FR Main|English=en-US English|None=Source None|Old=fr-FR Old|NoAttr=fr-FR NoAttr|No=fr-FR No|OldOnly=fr-FR OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1040', 'All=it-IT All|Main=it-IT Main|English=en-US English|None=Source None|Old=it-IT Old|NoAttr=it-IT NoAttr|No=it-IT No|OldOnly=it-IT OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1033', 'All=en-US All|Main=en-US Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1030', 'All=en-US All|Main=en-US Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    [Test]
    procedure ControlCaption_Read_SameFilesAndUnits()
    // CLAIM: Caption of a TestPage control takes its text from the same file and by the same rule for its unit as FieldCaption, in nine languages
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(3079);
        Observer.Observe('3079', ControlCaptionsXo());
        GlobalLanguage(1031);
        Observer.Observe('1031', ControlCaptionsXo());
        GlobalLanguage(2055);
        Observer.Observe('2055', ControlCaptionsXo());
        GlobalLanguage(1043);
        Observer.Observe('1043', ControlCaptionsXo());
        GlobalLanguage(2067);
        Observer.Observe('2067', ControlCaptionsXo());
        GlobalLanguage(1036);
        Observer.Observe('1036', ControlCaptionsXo());
        GlobalLanguage(1040);
        Observer.Observe('1040', ControlCaptionsXo());
        GlobalLanguage(1033);
        Observer.Observe('1033', ControlCaptionsXo());
        GlobalLanguage(1030);
        Observer.Observe('1030', ControlCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('3079', 'All=de-AT All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1031', 'All=de-DE All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('2055', 'All=de-DE All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1043', 'All=nl All|Main=nl-NL Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('2067', 'All=nl All|Main=nl-NL Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1036', 'All=fr-FR All|Main=fr-FR Main|English=en-US English|None=Source None|Old=fr-FR Old|NoAttr=fr-FR NoAttr|No=fr-FR No|OldOnly=fr-FR OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1040', 'All=it-IT All|Main=it-IT Main|English=en-US English|None=Source None|Old=it-IT Old|NoAttr=it-IT NoAttr|No=it-IT No|OldOnly=it-IT OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1033', 'All=en-US All|Main=en-US Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1030', 'All=en-US All|Main=en-US Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_Read_SameFilesAndUnits()
    // CLAIM: ColumnCaption of a Query column over a field takes its text from the same file and by the same rule for its unit as FieldCaption, in nine languages
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(3079);
        Observer.Observe('3079', ColumnCaptionsXo());
        GlobalLanguage(1031);
        Observer.Observe('1031', ColumnCaptionsXo());
        GlobalLanguage(2055);
        Observer.Observe('2055', ColumnCaptionsXo());
        GlobalLanguage(1043);
        Observer.Observe('1043', ColumnCaptionsXo());
        GlobalLanguage(2067);
        Observer.Observe('2067', ColumnCaptionsXo());
        GlobalLanguage(1036);
        Observer.Observe('1036', ColumnCaptionsXo());
        GlobalLanguage(1040);
        Observer.Observe('1040', ColumnCaptionsXo());
        GlobalLanguage(1033);
        Observer.Observe('1033', ColumnCaptionsXo());
        GlobalLanguage(1030);
        Observer.Observe('1030', ColumnCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('3079', 'All=de-AT All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1031', 'All=de-DE All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('2055', 'All=de-DE All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1043', 'All=nl All|Main=nl-NL Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('2067', 'All=nl All|Main=nl-NL Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1036', 'All=fr-FR All|Main=fr-FR Main|English=en-US English|None=Source None|Old=fr-FR Old|NoAttr=fr-FR NoAttr|No=fr-FR No|OldOnly=fr-FR OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1040', 'All=it-IT All|Main=it-IT Main|English=en-US English|None=Source None|Old=it-IT Old|NoAttr=it-IT NoAttr|No=it-IT No|OldOnly=it-IT OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1033', 'All=en-US All|Main=en-US Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1030', 'All=en-US All|Main=en-US Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    [Test]
    procedure TableCaption_Read_SameFilesAndUnits()
    // CLAIM: TableCaption takes its text from the same file and by the same rule for its unit as FieldCaption, in nine languages
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(3079);
        Observer.Observe('3079', TableCaptionsXo());
        GlobalLanguage(1031);
        Observer.Observe('1031', TableCaptionsXo());
        GlobalLanguage(2055);
        Observer.Observe('2055', TableCaptionsXo());
        GlobalLanguage(1043);
        Observer.Observe('1043', TableCaptionsXo());
        GlobalLanguage(2067);
        Observer.Observe('2067', TableCaptionsXo());
        GlobalLanguage(1036);
        Observer.Observe('1036', TableCaptionsXo());
        GlobalLanguage(1040);
        Observer.Observe('1040', TableCaptionsXo());
        GlobalLanguage(1033);
        Observer.Observe('1033', TableCaptionsXo());
        GlobalLanguage(1030);
        Observer.Observe('1030', TableCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('3079', 'Main=de-DE Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('1031', 'Main=de-DE Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('2055', 'Main=de-DE Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('1043', 'Main=nl-NL Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('2067', 'Main=nl-NL Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('1036', 'Main=fr-FR Main|English=en-US English|Old=fr-FR Old|');
        Observer.Expect('1040', 'Main=it-IT Main|English=en-US English|Old=it-IT Old|');
        Observer.Expect('1033', 'Main=en-US Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('1030', 'Main=en-US Main|English=en-US English|Old=en-US Old|');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefCaption_Read_SameFilesAndUnits()
    // CLAIM: RecordRef.Caption takes its text from the same file and by the same rule for its unit as FieldCaption, in nine languages
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(3079);
        Observer.Observe('3079', RecordRefCaptionsXo());
        GlobalLanguage(1031);
        Observer.Observe('1031', RecordRefCaptionsXo());
        GlobalLanguage(2055);
        Observer.Observe('2055', RecordRefCaptionsXo());
        GlobalLanguage(1043);
        Observer.Observe('1043', RecordRefCaptionsXo());
        GlobalLanguage(2067);
        Observer.Observe('2067', RecordRefCaptionsXo());
        GlobalLanguage(1036);
        Observer.Observe('1036', RecordRefCaptionsXo());
        GlobalLanguage(1040);
        Observer.Observe('1040', RecordRefCaptionsXo());
        GlobalLanguage(1033);
        Observer.Observe('1033', RecordRefCaptionsXo());
        GlobalLanguage(1030);
        Observer.Observe('1030', RecordRefCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('3079', 'Main=de-DE Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('1031', 'Main=de-DE Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('2055', 'Main=de-DE Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('1043', 'Main=nl-NL Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('2067', 'Main=nl-NL Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('1036', 'Main=fr-FR Main|English=en-US English|Old=fr-FR Old|');
        Observer.Expect('1040', 'Main=it-IT Main|English=en-US English|Old=it-IT Old|');
        Observer.Expect('1033', 'Main=en-US Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('1030', 'Main=en-US Main|English=en-US English|Old=en-US Old|');
        Observer.Verify();
    end;

    [Test]
    procedure PageCaption_Read_SameFilesAndUnits()
    // CLAIM: Caption of a TestPage takes its text from the same file and by the same rule for its unit as FieldCaption, in nine languages
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(3079);
        Observer.Observe('3079', PageCaptionsXo());
        GlobalLanguage(1031);
        Observer.Observe('1031', PageCaptionsXo());
        GlobalLanguage(2055);
        Observer.Observe('2055', PageCaptionsXo());
        GlobalLanguage(1043);
        Observer.Observe('1043', PageCaptionsXo());
        GlobalLanguage(2067);
        Observer.Observe('2067', PageCaptionsXo());
        GlobalLanguage(1036);
        Observer.Observe('1036', PageCaptionsXo());
        GlobalLanguage(1040);
        Observer.Observe('1040', PageCaptionsXo());
        GlobalLanguage(1033);
        Observer.Observe('1033', PageCaptionsXo());
        GlobalLanguage(1030);
        Observer.Observe('1030', PageCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('3079', 'Main=de-DE Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('1031', 'Main=de-DE Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('2055', 'Main=de-DE Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('1043', 'Main=nl-NL Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('2067', 'Main=nl-NL Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('1036', 'Main=fr-FR Main|English=en-US English|Old=fr-FR Old|');
        Observer.Expect('1040', 'Main=it-IT Main|English=en-US English|Old=it-IT Old|');
        Observer.Expect('1033', 'Main=en-US Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('1030', 'Main=en-US Main|English=en-US English|Old=en-US Old|');
        Observer.Verify();
    end;

    [Test]
    procedure Evaluate_Enum_CaptionInForceOnly()
    // CLAIM: Evaluate into an Enum takes the caption of the file that Format reads (nl-NL file of a language without a neutral unit, en-US file in Danish) and not the source caption that it replaces
    var
        Observer: Codeunit "Probe Observer";
        Kind: Enum "LT XO Kind";
    begin
        GlobalLanguage(2067);
        Observer.Observe('nl', Format(Evaluate(Kind, 'nl-NL Main'), 0, 9) + Format(Evaluate(Kind, 'Source Main'), 0, 9));
        GlobalLanguage(1030);
        Observer.Observe('da', Format(Evaluate(Kind, 'en-US English'), 0, 9) + Format(Evaluate(Kind, 'Source English'), 0, 9));
        GlobalLanguage(1033);
        Observer.Observe('en', Format(Evaluate(Kind, 'en-US English'), 0, 9) + Format(Evaluate(Kind, 'Source English'), 0, 9));
        Observer.Expect('nl', 'truefalse');
        Observer.Expect('da', 'truefalse');
        Observer.Expect('en', 'truefalse');
        Observer.Verify();
    end;
}
codeunit 65200 "Probe Observer"
{
    var O: Dictionary of [Text, Text]; E: TextBuilder;
    procedure Observe(N: Text; V: Text) begin O.Set(N, V); end;
    procedure Expect(N: Text; V: Text) begin if O.Get(N) <> V then E.Append('%' + N + ' WANT ' + V + ' GOT ' + O.Get(N) + '%'); end;
    procedure Verify() begin if E.Length() > 0 then Error(E.ToText()); end;
}
