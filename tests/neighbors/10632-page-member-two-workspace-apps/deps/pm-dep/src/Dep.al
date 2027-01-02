// The other app of the neighbor app above it (issue 10632). Each shape has interfaces of its own, and the root of each has a member with a page.
page 50400 "PM Card"
{
}

interface "PM One Root"
{
    procedure Take(P: Page "PM Card"): Text;
}

interface "PM Two Root"
{
    procedure Take(P: Page "PM Card"): Text;
}

interface "PM Over Root"
{
    procedure Take(P: Page "PM Card"): Text;
}

interface "PM Over Side"
{
    procedure Side(): Text;
}

interface "PM Over List" extends "PM Over Root", "PM Over Side"
{
}

interface "PM Beside Root"
{
    procedure Take(P: Page "PM Card"): Text;
}

interface "PM Beside Side"
{
    procedure Side(): Text;
}

interface "PM Beside List" extends "PM Beside Root", "PM Beside Side"
{
}

interface "PM Sibling Root"
{
    procedure Take(P: Page "PM Card"): Text;
}

interface "PM Sibling Side"
{
    procedure Side(): Text;
}

interface "PM Sibling List" extends "PM Sibling Root", "PM Sibling Side"
{
}
