namespace Portfolio.VIPCustomerAPI.Test;

codeunit 50250 "VIP Test Assert"
{
    Access = Internal;

    procedure AreEqualDecimal(Expected: Decimal; Actual: Decimal; ContextMsg: Text)
    var
        NotEqualErr: Label '%1 Expected: <%2>, Actual: <%3>.',
            Comment = '%1 = Context Message, %2 = Expected Decimal, %3 = Actual Decimal';
    begin
        if Expected <> Actual then
            Error(NotEqualErr, ContextMsg, Expected, Actual);
    end;

    procedure AreEqualDate(Expected: Date; Actual: Date; ContextMsg: Text)
    var
        NotEqualErr: Label '%1 Expected: <%2>, Actual: <%3>.',
            Comment = '%1 = Context Message, %2 = Expected Date, %3 = Actual Date';
    begin
        if Expected <> Actual then
            Error(NotEqualErr, ContextMsg, Expected, Actual);
    end;

    procedure IsTrue(Condition: Boolean; ContextMsg: Text)
    var
        ConditionErr: Label '%1 Expected condition to be true.',
            Comment = '%1 = Context Message';
    begin
        if not Condition then
            Error(ConditionErr, ContextMsg);
    end;

    procedure IsFalse(Condition: Boolean; ContextMsg: Text)
    var
        ConditionErr: Label '%1 Expected condition to be false.',
            Comment = '%1 = Context Message';
    begin
        if Condition then
            Error(ConditionErr, ContextMsg);
    end;
}