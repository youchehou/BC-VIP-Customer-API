namespace Portfolio.VIPCustomerAPI;

using Microsoft.Sales.Customer;

tableextension 50200 "VIP Customer" extends Customer
{
    fields
    {
        field(50200; "VIP Tier"; Enum "VIP Customer Tier")
        {
            Caption = 'VIP Tier';
            DataClassification = CustomerContent;
        }
        field(50201; "VIP Credit Review Date"; Date)
        {
            Caption = 'VIP Credit Review Date';
            DataClassification = CustomerContent;
            Editable = false;
        }
    }
}