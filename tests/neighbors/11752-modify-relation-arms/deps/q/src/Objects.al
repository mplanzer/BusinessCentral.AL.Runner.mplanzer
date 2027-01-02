// The app with the higher app id; neither depends on the other.
tableextension 71900 "MRO Q Apps" extends "MRO Apps Line"
{
    fields
    {
        modify(Bare) { TableRelation = "MRO B"; }
        modify(Mixed) { TableRelation = "MRO B"; }
        modify(Owned) { TableRelation = "MRO B"; }
    }
}

tableextension 71901 "MRO Q Pulled" extends "MRO Pulled Line"
{
    fields
    {
        modify(Bare) { TableRelation = "MRO B"; }
    }
}
