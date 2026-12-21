namespace Portfolio.VIPCustomerAPI;

codeunit 50203 "VIP Multiplier Platinum" implements "VIP Credit Multiplier"
{
    Access = Internal;

    procedure GetMultiplier(): Decimal
    begin
        exit(2.0);
    end;
}