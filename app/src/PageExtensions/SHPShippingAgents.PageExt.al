namespace Portfolio.ShippingValidator;
using Microsoft.Foundation.Shipping;
pageextension 50100 "SHP Shipping Agents" extends "Shipping Agents"
{
    layout
    {
        // Add changes to page layout here
        addafter("Name")
        {
            field("SHP Max Shipping Weight"; Rec."SHP Max Shipping Weight")
            {
                ApplicationArea = All;
                tooltip = 'Specifies the maximum total outstanding gross weight allowed on a sales order for this shipping agent. Zero means no limit.';
            }
        }
    }
}