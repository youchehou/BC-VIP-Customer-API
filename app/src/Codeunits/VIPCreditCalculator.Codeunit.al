namespace Portfolio.VIPCustomerAPI;

using Microsoft.Sales.Customer;

codeunit 50204 "VIP Credit Calculator"
{
    Access = Public;

    procedure RecalculateCustomerCreditLimit(var Customer: Record Customer): Decimal
    var
        Sales12M: Decimal;
        NewCreditLimit: Decimal;
    begin
        Sales12M := GetLast12MonthsSalesLCY(Customer);
        NewCreditLimit := CalculateCreditLimitFromSales(Sales12M, Customer."VIP Tier");

        Customer.Validate("Credit Limit (LCY)", NewCreditLimit);
        Customer."VIP Credit Review Date" := Today();
        Customer.Modify(true);

        OnAfterRecalculateCreditLimit(Customer, NewCreditLimit);
        exit(NewCreditLimit);
    end;

    procedure CalculateCreditLimitFromSales(SalesAmount12M: Decimal; VIPTier: Enum "VIP Customer Tier"): Decimal
    var
        VIPMultiplier: Interface "VIP Credit Multiplier";
        RawLimit: Decimal;
    begin
        if SalesAmount12M <= 0 then
            exit(0);

        VIPMultiplier := VIPTier;
        RawLimit := SalesAmount12M * VIPMultiplier.GetMultiplier();
        exit(Round(RawLimit, 1000, '>'));
    end;

    procedure GetLast12MonthsSalesLCY(Customer: Record Customer): Decimal
    var
        CustomerCopy: Record Customer;
    begin
        if not CustomerCopy.Get(Customer."No.") then
            exit(0);

        CustomerCopy.SetRange("Date Filter", CalcDate('<-12M>', Today()), Today());
        CustomerCopy.CalcFields("Sales (LCY)");
        exit(CustomerCopy."Sales (LCY)");
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAfterRecalculateCreditLimit(var Customer: Record Customer; NewCreditLimit: Decimal)
    begin
    end;
}