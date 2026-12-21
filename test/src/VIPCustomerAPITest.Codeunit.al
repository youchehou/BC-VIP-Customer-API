namespace Portfolio.VIPCustomerAPI.Test;

using Portfolio.VIPCustomerAPI;
using Microsoft.Sales.Customer;

codeunit 50251 "VIP Customer API Test"
{
    Subtype = Test;
    TestType = UnitTest;
    RequiredTestIsolation = Function;

    [Test]
    procedure CalculateCreditLimitForPlatinumTierRoundsUpToNextThousand()
    var
        VIPCreditCalculator: Codeunit "VIP Credit Calculator";
        SalesAmount12M: Decimal;
        CalculatedLimit: Decimal;
    begin
        // [Feature] [VIP Credit Strategy]
        // [Scenario 1] Platinum tier (2.0x) on 12,400 sales rounds up from 24,800 to 25,000.

        // [Given] 12-month sales of 12,400 and VIP Tier = Platinum
        SalesAmount12M := 12400;

        // [When] The credit limit is calculated via the Enum/Interface strategy
        CalculatedLimit := VIPCreditCalculator.CalculateCreditLimitFromSales(SalesAmount12M, "VIP Customer Tier"::Platinum);

        // [Then] The calculated credit limit equals 25,000
        VIPTestAssert.AreEqualDecimal(
            25000,
            CalculatedLimit,
            'Platinum multiplier (2.0x) on 12,400 should round up to 25,000.');
    end;

    [Test]
    procedure CalculateCreditLimitForSilverTierAppliesCorrectMultiplier()
    var
        VIPCreditCalculator: Codeunit "VIP Credit Calculator";
        SalesAmount12M: Decimal;
        CalculatedLimit: Decimal;
    begin
        // [Feature] [VIP Credit Strategy]
        // [Scenario 2] Silver tier (1.25x) on 10,000 sales rounds up from 12,500 to 13,000.

        // [Given] 12-month sales of 10,000 and VIP Tier = Silver
        SalesAmount12M := 10000;

        // [When] The credit limit is calculated via the Enum/Interface strategy
        CalculatedLimit := VIPCreditCalculator.CalculateCreditLimitFromSales(SalesAmount12M, "VIP Customer Tier"::Silver);

        // [Then] The calculated credit limit equals 13,000
        VIPTestAssert.AreEqualDecimal(
            13000,
            CalculatedLimit,
            'Silver multiplier (1.25x) on 10,000 should round up to 13,000.');
    end;

    [Test]
    procedure RecalculateCustomerWithNoSalesSetsZeroLimitAndTodayReviewDate()
    var
        Customer: Record Customer;
        VIPCreditCalculator: Codeunit "VIP Credit Calculator";
        NewLimit: Decimal;
    begin
        // [Feature] [VIP Credit Calculator]
        // [Scenario 3] Recalculating a Customer with 0 sales sets Credit Limit = 0 and Review Date = Today.

        // [Given] A new Gold VIP Customer with no posted sales history
        CreateTestCustomer(Customer, 'VIPTESTZERO', "VIP Customer Tier"::Gold);

        // [When] RecalculateCustomerCreditLimit is executed
        NewLimit := VIPCreditCalculator.RecalculateCustomerCreditLimit(Customer);

        // [Then] Credit Limit (LCY) is 0 and VIP Credit Review Date is Today
        Customer.Get(Customer."No.");
        VIPTestAssert.AreEqualDecimal(0, NewLimit, 'Returned credit limit should be 0 for zero sales.');
        VIPTestAssert.AreEqualDecimal(0, Customer."Credit Limit (LCY)", 'Stored Credit Limit (LCY) should be 0.');
        VIPTestAssert.AreEqualDate(Today(), Customer."VIP Credit Review Date", 'VIP Credit Review Date should be set to Today.');
    end;

    [Test]
    procedure VIPCustomerSalesAPIQueryReturnsOnlyVIPCustomers()
    var
        GoldCustomer: Record Customer;
        StandardCustomer: Record Customer;
        VIPSalesQuery: Query "VIP Customer Sales API";
        FoundGold: Boolean;
        FoundStandard: Boolean;
    begin
        // [Feature] [Read Scale-Out API Query]
        // [Scenario 4] VIP Customer Sales API Query returns VIP customers (even with 0 invoices) and excludes None tier.

        // [Given] One Gold VIP Customer and one standard (None) Customer
        CreateTestCustomer(GoldCustomer, 'VIPTESTGOLD', "VIP Customer Tier"::Gold);
        CreateTestCustomer(StandardCustomer, 'VIPTESTSTD', "VIP Customer Tier"::None);

        // [When] Reading the ReadOnly API Query filtered to the two test customers
        VIPSalesQuery.SetFilter(customerNumber, '%1|%2', GoldCustomer."No.", StandardCustomer."No.");
        VIPSalesQuery.Open();
        while VIPSalesQuery.Read() do begin
            if VIPSalesQuery.customerNumber = GoldCustomer."No." then
                FoundGold := true;
            if VIPSalesQuery.customerNumber = StandardCustomer."No." then
                FoundStandard := true;
        end;
        VIPSalesQuery.Close();

        // [Then] The Gold customer is included (LeftOuterJoin) and the None customer is filtered out
        VIPTestAssert.IsTrue(FoundGold, 'Gold VIP Customer should be returned by VIP Customer Sales API Query.');
        VIPTestAssert.IsFalse(FoundStandard, 'Standard (None) Customer should be excluded from VIP Customer Sales API Query.');
    end;


    local procedure CreateTestCustomer(var NewCustomer: Record Customer; CustomerNo: Code[20]; VIPTier: Enum "VIP Customer Tier")
    var
        BaseCustomer: Record Customer;
    begin
        BaseCustomer.FindFirst();
        NewCustomer.Init();
        NewCustomer."No." := CustomerNo;
        NewCustomer.Name := 'Test ' + CustomerNo;
        NewCustomer."Gen. Bus. Posting Group" := BaseCustomer."Gen. Bus. Posting Group";
        NewCustomer."VAT Bus. Posting Group" := BaseCustomer."VAT Bus. Posting Group";
        NewCustomer."Customer Posting Group" := BaseCustomer."Customer Posting Group";
        NewCustomer."Tax Area Code" := BaseCustomer."Tax Area Code";
        NewCustomer."Tax Liable" := BaseCustomer."Tax Liable";
        NewCustomer."VIP Tier" := VIPTier;
        NewCustomer.Insert(false);
    end;

    var
        VIPTestAssert: Codeunit "VIP Test Assert";
}