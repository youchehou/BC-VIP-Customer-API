namespace Portfolio.VIPCustomerAPI;

enum 50200 "VIP Customer Tier" implements "VIP Credit Multiplier"
{
    Extensible = true;
    DefaultImplementation = "VIP Credit Multiplier" = "VIP Multiplier Standard";
    UnknownValueImplementation = "VIP Credit Multiplier" = "VIP Multiplier Standard";

    value(0; None)
    {
        Caption = 'None';
    }
    value(1; Silver)
    {
        Caption = 'Silver';
        Implementation = "VIP Credit Multiplier" = "VIP Multiplier Silver";
    }
    value(2; Gold)
    {
        Caption = 'Gold';
        Implementation = "VIP Credit Multiplier" = "VIP Multiplier Gold";
    }
    value(3; Platinum)
    {
        Caption = 'Platinum';
        Implementation = "VIP Credit Multiplier" = "VIP Multiplier Platinum";
    }
}