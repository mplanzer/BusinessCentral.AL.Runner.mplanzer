// The app with the lower app id of the two.
tableextension 71800 "MRO P Apps" extends "MRO Apps Line"
{
    fields
    {
        modify(Bare) { TableRelation = "MRO A"; }
        modify(Mixed) { TableRelation = if (Kind = const(X)) "MRO A"; }
        modify(Owned) { TableRelation = "MRO B"; }
    }
}

tableextension 71801 "MRO P Pulled" extends "MRO Pulled Line"
{
    fields
    {
        modify(Bare) { TableRelation = "MRO A"; }
    }
}
