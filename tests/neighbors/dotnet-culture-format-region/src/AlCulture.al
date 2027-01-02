// A .NET culture that AL code sets, and the UI culture of GlobalLanguage. The expected values are those of corpus pull request 2908,
// DotNetCultureScope.al (a local BC 29.0 gave them).
codeunit 77348 "Nb Ac Work"
{
    trigger OnRun()
    begin
        L.Add('run ' + F.Name());
    end;

    procedure SetAndRead()
    var
        Ci: DotNet NbRcCi;
    begin
        Ci.CurrentCulture := Ci.GetCultureInfo('ja-JP');
        L.Add('callee ' + F.Name());
    end;

    procedure SetAndFail()
    var
        Ci: DotNet NbRcCi;
    begin
        Ci.CurrentCulture := Ci.GetCultureInfo('ja-JP');
        Error('failed');
    end;

    procedure SetUi()
    var
        Ci: DotNet NbRcCi;
    begin
        Ci.CurrentUICulture := Ci.GetCultureInfo('ja-JP');
    end;

    procedure PutLanguage(Id: Integer)
    begin
        GlobalLanguage(Id);
        L.Add('callee ' + F.UiName());
    end;

    procedure FormatHere()
    begin
        if Format(1) = '' then;
        L.Add('callee ' + F.Name());
    end;

    var
        F: Codeunit "Nb Rc Facts";
        L: Codeunit "Nb Rc Log";
}

codeunit 77349 "Nb Ac Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        F: Codeunit "Nb Rc Facts";
        L: Codeunit "Nb Rc Log";
        W: Codeunit "Nb Ac Work";

    [Test]
    procedure Callee()
    begin
        L.Start('');
        W.SetAndRead();
        L.Add(F.Name());
        F.Want(L.Take(), 'callee ja-JP|en-US|');
    end;

    [Test]
    procedure CalleeFails()
    begin
        L.Start('');
        asserterror W.SetAndFail();
        L.Add(F.Name());
        F.Want(L.Take(), 'en-US|');
    end;

    [Test]
    procedure AssertErrorBlock()
    var
        Ci: DotNet NbRcCi;
    begin
        L.Start('');
        asserterror begin
            Ci.CurrentCulture := Ci.GetCultureInfo('ja-JP');
            GlobalLanguage(1031);
            L.Add(F.Name() + ' ' + F.UiName());
            Error('failed');
        end;
        L.Add(F.Name() + ' ' + F.UiName());
        GlobalLanguage(1033);
        F.Want(L.Take(), 'ja-JP de-DE|en-US en-US|');
    end;

    [Test]
    procedure Caller()
    var
        Ci: DotNet NbRcCi;
    begin
        L.Start('');
        Ci.CurrentCulture := Ci.GetCultureInfo('ja-JP');
        Codeunit.Run(Codeunit::"Nb Ac Work");
        W.FormatHere();
        L.Add(F.Name());
        if Format(1) = '' then;
        L.Add(F.Name());
        F.Want(L.Take(), 'run ja-JP|callee en-US|ja-JP|en-US|');
    end;

    [Test]
    procedure TwoCultures()
    var
        Ci: DotNet NbRcCi;
    begin
        L.Start('');
        Ci.CurrentCulture := Ci.GetCultureInfo('de-DE');
        W.SetAndRead();
        L.Add(F.Name());
        F.Want(L.Take(), 'callee ja-JP|de-DE|');
    end;

    [Test]
    procedure TextAfterTheCallee()
    var
        D: DotNet NbRcDt;
    begin
        W.SetAndRead();
        D := D.DateTime(2023, 1, 15, 15, 4, 5);
        F.Want(D.ToString(), '1/15/2023 3:04:05 PM');
    end;

    // No test set a language or a culture that the next one sees.
    [Test]
    procedure TestBefore()
    var
        Ci: DotNet NbRcCi;
    begin
        Ci.CurrentCulture := Ci.GetCultureInfo('ja-JP');
        F.Want(F.Name(), 'ja-JP');
    end;

    [Test]
    procedure TestAfter()
    begin
        F.Want(F.Name(), 'en-US');
    end;

    [Test]
    procedure Report_Under()
    var
        Ci: DotNet NbRcCi;
    begin
        Ci.CurrentCulture := Ci.GetCultureInfo('ja-JP');
        L.Start('rows');
        Report.Run(Report::"Nb Rc None", false);
        F.Want(L.Take(), 'en-US 1234.5 1/15/2023|en-US 1234.5 1/15/2023|');
        F.Want(F.Name(), 'ja-JP');
    end;

    [Test]
    procedure Language_Here()
    begin
        GlobalLanguage(1036);
        F.Want(F.UiName(), 'fr-FR');
        GlobalLanguage(1033);
        F.Want(F.UiName(), 'en-US');
    end;

    [Test]
    procedure Language_Callee()
    begin
        L.Start('');
        W.PutLanguage(1031);
        L.Add(F.UiName());
        GlobalLanguage(1033);
        F.Want(L.Take(), 'callee de-DE|en-US|');
    end;

    [Test]
    procedure Language_AndUiCulture()
    var
        Ci: DotNet NbRcCi;
    begin
        L.Start('');
        GlobalLanguage(1031);
        W.SetUi();
        L.Add(F.UiName());
        Ci.CurrentUICulture := Ci.GetCultureInfo('ja-JP');
        L.Add(F.UiName());
        GlobalLanguage(1031);
        L.Add(F.UiName());
        GlobalLanguage(1033);
        F.Want(L.Take(), 'de-DE|ja-JP|de-DE|');
    end;

    // What the runner gave before, which is BC's answer too, without a mark.
    [Test]
    procedure Kept_SameProcedure()
    var
        Ci: DotNet NbRcCi;
    begin
        Ci.CurrentCulture := Ci.GetCultureInfo('de-DE');
        F.Want(F.Here(), 'de-DE 1234,5 15.01.2023');
    end;

    [Test]
    procedure Kept_TextOfNoCulture()
    var
        D: DotNet NbRcDt;
    begin
        W.SetAndRead();
        D := D.DateTime(2023, 1, 15, 15, 4, 5);
        F.Want(D.ToString('yyyyMMdd'), '20230115');
    end;
}
