namespace Portfolio.VIPCustomerAPI;

using Microsoft.Sales.Customer;
using Microsoft.Sales.Receivables;

query 50200 "VIP Customer Sales API"
{
    QueryType = API;
    APIPublisher = 'portfolio';
    APIGroup = 'crm';
    APIVersion = 'v2.0';
    EntityName = 'vipCustomerSale';
    EntitySetName = 'vipCustomerSales';
    DataAccessIntent = ReadOnly;
    Caption = 'VIP Customer Sales API';

    elements
    {
        dataitem(Customer; Customer)
        {
            DataItemTableFilter = "VIP Tier" = filter(<> None);

            column(customerId; SystemId)
            {
                Caption = 'Customer Id';
            }
            column(customerNumber; "No.")
            {
                Caption = 'Customer No.';
            }
            column(customerName; Name)
            {
                Caption = 'Customer Name';
            }
            column(vipTier; "VIP Tier")
            {
                Caption = 'VIP Tier';
            }
            column(creditLimit; "Credit Limit (LCY)")
            {
                Caption = 'Credit Limit (LCY)';
            }

            dataitem(CustLedgerEntry; "Cust. Ledger Entry")
            {
                DataItemLink = "Customer No." = Customer."No.";
                SqlJoinType = LeftOuterJoin;
                DataItemTableFilter = "Document Type" = const(Invoice);

                filter(postingDate; "Posting Date")
                {
                    Caption = 'Posting Date';
                }
                column(totalSalesLCY; "Sales (LCY)")
                {
                    Caption = 'Total Sales (LCY)';
                    Method = Sum;
                }
                column(invoiceCount)
                {
                    Caption = 'Invoice Count';
                    Method = Count;
                }
            }
        }
    }
}