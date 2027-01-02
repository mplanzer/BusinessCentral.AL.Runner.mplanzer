codeunit 94641 "NB Assert"
{
    procedure AreEqual(Expected: Variant; Actual: Variant; Msg: Text)
    begin
        if Format(Expected) <> Format(Actual) then
            Error('%1: expected %2, got %3', Msg, Expected, Actual);
    end;
}
