// Interfaces of two apps with a page member (issue 10632, review of runner pull request 12017). Every shape keeps main's result.
// The error the change brings back between two workspace apps (AL0868 for two bases) and the refusal of a type that names an object that
// is not loaded cannot be rows here, because an app with a compile error does not run. The Rust tests in al-sema hold them.

// One: a local interface over a root, with the member for another type. Another type is another member.
interface "PM One X" extends "PM One Root"
{
    procedure Take(P: array[2] of Page "PM Card"): Text;
}

// Two: the same in a local list.
interface "PM Two Local"
{
    procedure Own(): Text;
}

interface "PM Two X" extends "PM Two Root", "PM Two Local"
{
    procedure Take(P: array[2] of Page "PM Card"): Text;
}

// Over and Beside: the page member stands in the other app only.
interface "PM Over X" extends "PM Over List"
{
}

interface "PM Beside Local"
{
    procedure Own(): Text;
}

interface "PM Beside X" extends "PM Beside List", "PM Beside Local"
{
}

// Sibling: the member stands in both apps, and no interface has both: only "PM Sibling Local" joins them.
interface "PM Sibling Twin"
{
    procedure Take(P: Page "PM Card"): Text;
}

interface "PM Sibling Local"
{
    procedure Own(): Text;
}

interface "PM Sibling X" extends "PM Sibling List", "PM Sibling Local"
{
}

interface "PM Sibling Other" extends "PM Sibling Twin", "PM Sibling Local"
{
}

codeunit 50300 "PM One Impl" implements "PM One X"
{
    procedure Take(P: Page "PM Card"): Text
    begin
        exit('page');
    end;

    procedure Take(P: array[2] of Page "PM Card"): Text
    begin
        exit('array');
    end;
}

codeunit 50301 "PM Two Impl" implements "PM Two X"
{
    procedure Take(P: Page "PM Card"): Text
    begin
        exit('page');
    end;

    procedure Take(P: array[2] of Page "PM Card"): Text
    begin
        exit('array');
    end;

    procedure Own(): Text
    begin
        exit('own');
    end;
}

codeunit 50302 "PM Over Impl" implements "PM Over X"
{
    procedure Take(P: Page "PM Card"): Text
    begin
        exit('page');
    end;

    procedure Side(): Text
    begin
        exit('side');
    end;
}

codeunit 50303 "PM Beside Impl" implements "PM Beside X"
{
    procedure Take(P: Page "PM Card"): Text
    begin
        exit('page');
    end;

    procedure Side(): Text
    begin
        exit('side');
    end;

    procedure Own(): Text
    begin
        exit('own');
    end;
}

codeunit 50304 "PM Sibling Impl" implements "PM Sibling X"
{
    procedure Take(P: Page "PM Card"): Text
    begin
        exit('page');
    end;

    procedure Side(): Text
    begin
        exit('side');
    end;

    procedure Own(): Text
    begin
        exit('own');
    end;
}

codeunit 50390 "PM Served Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure One()
    var
        Impl: Codeunit "PM One Impl";
        V: Interface "PM One X";
        Root: Interface "PM One Root";
        Card: Page "PM Card";
        Cards: array[2] of Page "PM Card";
    begin
        V := Impl;
        Root := V;
        AreEqual('page', V.Take(Card));
        AreEqual('array', V.Take(Cards));
        AreEqual('page', Root.Take(Card));
        AreEqual('Yes', Format(Root is "PM One X"));
    end;

    [Test]
    procedure Two()
    var
        Impl: Codeunit "PM Two Impl";
        V: Interface "PM Two X";
        Root: Interface "PM Two Root";
        Card: Page "PM Card";
        Cards: array[2] of Page "PM Card";
    begin
        V := Impl;
        Root := V;
        AreEqual('page', V.Take(Card));
        AreEqual('array', V.Take(Cards));
        AreEqual('own', V.Own());
        AreEqual('page', Root.Take(Card));
        AreEqual('Yes', Format(Root is "PM Two X"));
    end;

    [Test]
    procedure Over()
    var
        Impl: Codeunit "PM Over Impl";
        V: Interface "PM Over X";
        Root: Interface "PM Over Root";
        Card: Page "PM Card";
    begin
        V := Impl;
        Root := V;
        AreEqual('page', V.Take(Card));
        AreEqual('side', V.Side());
        AreEqual('page', Root.Take(Card));
        AreEqual('Yes', Format(Root is "PM Over X"));
    end;

    [Test]
    procedure Beside()
    var
        Impl: Codeunit "PM Beside Impl";
        V: Interface "PM Beside X";
        Root: Interface "PM Beside Root";
        Card: Page "PM Card";
    begin
        V := Impl;
        Root := V;
        AreEqual('page', V.Take(Card));
        AreEqual('side', V.Side());
        AreEqual('own', V.Own());
        AreEqual('page', Root.Take(Card));
        AreEqual('Yes', Format(Root is "PM Beside X"));
    end;

    local procedure AreEqual(Expected: Text; Actual: Text)
    begin
        if Expected <> Actual then
            Error('expected %1, got %2', Expected, Actual);
    end;
}

codeunit 50391 "PM Refused Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Sibling()
    var
        Impl: Codeunit "PM Sibling Impl";
        V: Interface "PM Sibling X";
        Root: Interface "PM Sibling Root";
        Card: Page "PM Card";
    begin
        V := Impl;
        Root := V;
        AreEqual('page', V.Take(Card));
        AreEqual('side', V.Side());
        AreEqual('own', V.Own());
        AreEqual('page', Root.Take(Card));
        AreEqual('Yes', Format(Root is "PM Sibling X"));
    end;

    local procedure AreEqual(Expected: Text; Actual: Text)
    begin
        if Expected <> Actual then
            Error('expected %1, got %2', Expected, Actual);
    end;
}
