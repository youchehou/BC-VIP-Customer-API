namespace Portfolio.VIPCustomerAPI;

codeunit 50200 "VIP Multiplier Standard" implements "VIP Credit Multiplier"
{
    Access = Internal;

    procedure GetMultiplier(): Decimal
    begin
        exit(1.0);
    end;
}