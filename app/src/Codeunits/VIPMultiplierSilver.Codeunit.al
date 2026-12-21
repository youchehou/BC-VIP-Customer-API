namespace Portfolio.VIPCustomerAPI;

codeunit 50201 "VIP Multiplier Silver" implements "VIP Credit Multiplier"
{
    Access = Internal;

    procedure GetMultiplier(): Decimal
    begin
        exit(1.25);
    end;
}