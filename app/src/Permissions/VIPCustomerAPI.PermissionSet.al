namespace Portfolio.VIPCustomerAPI;

using Microsoft.Sales.Customer;
using Microsoft.Sales.Receivables;

permissionset 50200 "VIP Customer API"
{
    Assignable = true;
    Caption = 'VIP Customer API';

    Permissions =
        codeunit "VIP Multiplier Standard" = X,
        codeunit "VIP Multiplier Silver" = X,
        codeunit "VIP Multiplier Gold" = X,
        codeunit "VIP Multiplier Platinum" = X,
        codeunit "VIP Credit Calculator" = X,
        page "VIP Customer API" = X,
        query "VIP Customer Sales API" = X,
        tabledata Customer = RM,
        tabledata "Cust. Ledger Entry" = R;
}