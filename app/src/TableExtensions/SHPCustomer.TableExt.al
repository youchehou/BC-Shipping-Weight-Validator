namespace Portfolio.ShippingValidator;
using Microsoft.Sales.Customer;
tableextension 50101 "SHP Customer" extends Customer
{
    fields
    {
        // Add changes to table fields here
        field(50100; "SHP VIP Customer"; Boolean)
        {
            Caption = 'VIP Customer';
            DataClassification = CustomerContent;
        }
    }
}