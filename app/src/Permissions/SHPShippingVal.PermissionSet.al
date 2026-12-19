namespace Portfolio.ShippingValidator;

using Microsoft.Foundation.Shipping;
using Microsoft.Sales.Customer;
using Microsoft.Sales.Document;

permissionset 50102 "SHP Shipping Val."
{
    assignable = true;
    caption = 'SHP Shipping Weight Validator';

    permissions =
        codeunit "SHP Shipping Validator" = X,
        codeunit "SHP Sales Event Subscribers" = X,
        tabledata "Shipping Agent" = R,
        tabledata Customer = R,
        tabledata "Sales Line" = R;
}