namespace Portfolio.ShippingValidator;

using Microsoft.Sales.Customer;

pageextension 50101 "SHP Customer Card" extends "Customer Card"
{
    layout
    {
        // Add changes to page layout here
        addafter("Blocked")
        {
            field("SHP VIP Customer"; Rec."SHP VIP Customer")
            {
                ApplicationArea = All;
                tooltip = 'Specifies whether this customer is a VIP customer exempt from the shipping agent maximum weight block.';
            }
        }
    }
}