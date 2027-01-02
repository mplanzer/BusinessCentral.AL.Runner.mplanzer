codeunit 60021 Assert
{
    procedure AreEqual(Expected: Variant; Actual: Variant; Msg: Text)
    begin
        if Format(Expected) <> Format(Actual) then
            Error('Expected:<%1>. Actual:<%2>. %3.', Expected, Actual, Msg);
    end;
}
