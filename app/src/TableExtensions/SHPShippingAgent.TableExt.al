namespace Portfolio.ShippingValidator;
using Microsoft.Foundation.Shipping;

tableextension 50100 "SHP Shipping Agent" extends "Shipping Agent"
{
    fields
    {
        // Add changes to table fields here
        field(50100; "SHP Max Shipping Weight"; Decimal)
        {
            Caption = 'Max Shipping Weight';
            DataClassification = CustomerContent;
            decimalPlaces = 0 : 2;
            MinValue = 0;
            BlankZero = true;

        }
    }
}