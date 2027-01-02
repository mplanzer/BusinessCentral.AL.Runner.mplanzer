table 50400 "NRT Removed"
{
    Caption = 'NRT Removed Caption';
    ObsoleteState = Removed;
    ObsoleteReason = 'under test';

    fields
    {
        field(1; Id; Integer) { }
    }
}

table 50401 "NRT Pending"
{
    ObsoleteState = Pending;
    ObsoleteReason = 'under test';

    fields
    {
        field(1; Id; Integer) { }
    }
}

table 50402 "NRT Live"
{

    fields
    {
        field(1; Id; Integer) { }
    }
}
