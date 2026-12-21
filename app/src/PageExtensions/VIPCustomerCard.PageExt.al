namespace Portfolio.VIPCustomerAPI;

using Microsoft.Sales.Customer;

pageextension 50200 "VIP Customer Card" extends "Customer Card"
{
    layout
    {
        addafter("Credit Limit (LCY)")
        {
            field("VIP Tier"; Rec."VIP Tier")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the VIP tier used to determine the credit limit multiplier for this customer.';
            }
            field("VIP Credit Review Date"; Rec."VIP Credit Review Date")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the last date when the customer credit limit was recalculated.';
            }
        }
    }

    actions
    {
        addlast(Processing)
        {
            action("VIP Recalculate Credit Limit")
            {
                ApplicationArea = All;
                Caption = 'Recalculate VIP Credit Limit';
                Image = Calculate;
                ToolTip = 'Recalculates the customer credit limit based on the last 12 months of sales and the selected VIP tier.';

                trigger OnAction()
                var
                    VIPCreditCalculator: Codeunit "VIP Credit Calculator";
                    NewLimit: Decimal;
                begin
                    NewLimit := VIPCreditCalculator.RecalculateCustomerCreditLimit(Rec);
                    NotifyCreditLimitUpdated(Rec."No.", NewLimit);
                    CurrPage.Update(false);
                end;
            }
        }
        addlast(Promoted)
        {
            group("VIP Actions")
            {
                Caption = 'VIP';

                actionref(VIPRecalculateCreditLimit_Promoted; "VIP Recalculate Credit Limit")
                {
                }
            }
        }
    }

    local procedure NotifyCreditLimitUpdated(CustomerNo: Code[20]; NewLimit: Decimal)
    var
        CreditNotification: Notification;
        CreditUpdatedMsg: Label 'Credit limit for Customer %1 has been recalculated to %2.',
            Comment = '%1 = Customer No., %2 = New Credit Limit';
    begin
        if not GuiAllowed() then
            exit;

        CreditNotification.Id := '4b8f2c1e-9a3d-4c6b-8e2f-5d1a7c9e3b0f';
        CreditNotification.Scope := NotificationScope::LocalScope;
        CreditNotification.Message := StrSubstNo(CreditUpdatedMsg, CustomerNo, NewLimit);
        CreditNotification.Send();
    end;
}