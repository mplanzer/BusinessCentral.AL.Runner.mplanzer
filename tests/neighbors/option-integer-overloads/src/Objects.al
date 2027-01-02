// The shapes next to the conversion order of overloads (al-sema check/overload_order.rs).
enum 95700 "Neighbor OIO Kind"
{
    Extensible = true;

    value(0; A) { }
    value(1; B) { }
}

table 95700 "Neighbor OIO Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Choice; Option)
        {
            OptionMembers = A,B;
        }
    }

    keys
    {
        key(PK; "No.") { }
    }

    procedure OfTable(P: Option C,D): Text
    begin
        exit('Option');
    end;

    procedure OfTable(P: Integer): Text
    begin
        exit('Integer');
    end;
}

page 95700 "Neighbor OIO Page"
{
    SourceTable = "Neighbor OIO Row";

    procedure OfPage(P: Option C,D): Text
    begin
        exit('Option');
    end;

    procedure OfPage(P: Integer): Text
    begin
        exit('Integer');
    end;
}

interface "Neighbor OIO Holder"
{
    procedure OfInterface(P: Option C,D): Text
    procedure OfInterface(P: Integer): Text
}

codeunit 95700 "Neighbor OIO Host" implements "Neighbor OIO Holder"
{
    var
        Log: Text;

    procedure OfInterface(P: Option C,D): Text
    begin
        exit('Option');
    end;

    procedure OfInterface(P: Integer): Text
    begin
        exit('Integer');
    end;

    procedure OfCodeunit(P: Option C,D): Text
    begin
        exit('Option');
    end;

    procedure OfCodeunit(P: Integer): Text
    begin
        exit('Integer');
    end;

    procedure Note(P: Option C,D)
    begin
        Log := 'Option';
    end;

    procedure Note(P: Integer)
    begin
        Log := 'Integer';
    end;

    procedure LastNote(): Text
    begin
        exit(Log);
    end;
}
