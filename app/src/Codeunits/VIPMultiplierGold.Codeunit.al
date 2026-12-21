namespace Portfolio.VIPCustomerAPI;

codeunit 50202 "VIP Multiplier Gold" implements "VIP Credit Multiplier"
{
    Access = Internal;

    procedure GetMultiplier(): Decimal
    begin
        exit(1.5);
    end;
}