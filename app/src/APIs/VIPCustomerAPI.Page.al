namespace Portfolio.VIPCustomerAPI;

using Microsoft.Sales.Customer;

page 50200 "VIP Customer API"
{
    PageType = API;
    APIPublisher = 'portfolio';
    APIGroup = 'crm';
    APIVersion = 'v2.0';
    EntityName = 'vipCustomer';
    EntitySetName = 'vipCustomers';
    SourceTable = Customer;
    DelayedInsert = true;
    ODataKeyFields = SystemId;
    ChangeTrackingAllowed = true;
    Extensible = false;
    Caption = 'VIP Customer API';

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(id; Rec.SystemId)
                {
                    Caption = 'Id';
                    Editable = false;
                }
                field(number; Rec."No.")
                {
                    Caption = 'No.';
                }
                field(displayName; Rec.Name)
                {
                    Caption = 'Display Name';
                }
                field(email; Rec."E-Mail")
                {
                    Caption = 'Email';
                }
                field(phoneNumber; Rec."Phone No.")
                {
                    Caption = 'Phone No.';
                }
                field(creditLimit; Rec."Credit Limit (LCY)")
                {
                    Caption = 'Credit Limit (LCY)';
                }
                field(vipTier; Rec."VIP Tier")
                {
                    Caption = 'VIP Tier';
                }
                field(vipCreditReviewDate; Rec."VIP Credit Review Date")
                {
                    Caption = 'VIP Credit Review Date';
                    Editable = false;
                }
                field(lastModifiedDateTime; Rec.SystemModifiedAt)
                {
                    Caption = 'Last Modified Date Time';
                    Editable = false;
                }
            }
        }
    }

    [ServiceEnabled]
    procedure RecalculateCreditLimit(var ActionContext: WebServiceActionContext)
    var
        VIPCreditCalculator: Codeunit "VIP Credit Calculator";
    begin
        VIPCreditCalculator.RecalculateCustomerCreditLimit(Rec);
        SetActionResponse(ActionContext, Page::"VIP Customer API", Rec.SystemId);
    end;

    local procedure SetActionResponse(var ActionContext: WebServiceActionContext; PageId: Integer; EntityId: Guid)
    begin
        ActionContext.SetObjectType(ObjectType::Page);
        ActionContext.SetObjectId(PageId);
        ActionContext.AddEntityKey(Rec.FieldNo(SystemId), EntityId);
        ActionContext.SetResultCode(WebServiceActionResultCode::Updated);
    end;
}