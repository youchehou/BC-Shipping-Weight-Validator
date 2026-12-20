namespace Portfolio.ShippingValidator.Test;

codeunit 50150 "SHP Test Assert"
{
    access = Internal;

    procedure AreEqual(Expected: Text; Actual: Text; ContextMsg: Text)
    var
        NotEqualErr: label '%1 Expected: <%2>, Actual: <%3>.',
            Comment = '%1 = Context message, %2 = Expected value, %3 = Actual value';
    begin
        if Expected <> Actual then
            Error(NotEqualErr, ContextMsg, Expected, Actual);
    end;

    procedure ExpectedError(ExpectedSubstring: Text)
    var
        ActualErr: Text;
        UnexpectedErr: label 'Expected error containing <%1> but got <%2>.',
            Comment = '%1 = Expected substring, %2 = Actual error Text';
    begin
        // Implementation for expected error assertion
        ActualErr := GetLastErrorText(); // Hypothetical function to
        if not ActualErr.Contains(ExpectedSubstring) then
            Error(UnexpectedErr, ExpectedSubstring, ActualErr);
    end;



}