// The related tables and a table whose fields apps P and Q relate (neighbor app 11752-modify-relation-arms).
table 71700 "MRO A"
{
    fields
    {
        field(1; Code; Code[20]) { }
    }
    keys { key(PK; Code) { } }
}

table 71701 "MRO B"
{
    fields
    {
        field(1; Code; Code[20]) { }
    }
    keys { key(PK; Code) { } }
}

table 71702 "MRO Apps Line"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Kind; Option) { OptionMembers = X,Y,Z; }
        field(3; Bare; Code[20]) { }
        field(4; Mixed; Code[20]) { }
        field(5; Owned; Code[20]) { TableRelation = "MRO A"; }
    }
    keys { key(PK; Id) { } }
}

// App S extends this one too, without a relation, and depends on Q.
table 71703 "MRO Pulled Line"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Kind; Option) { OptionMembers = X,Y,Z; }
        field(3; Bare; Code[20]) { }
    }
    keys { key(PK; Id) { } }
}
