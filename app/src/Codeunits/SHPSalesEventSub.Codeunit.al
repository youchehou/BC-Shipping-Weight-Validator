namespace Portfolio.ShippingValidator;
using Microsoft.Sales.Document;

codeunit 50101 "SHP Sales Event Subscribers"
{
    access = internal;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Sales Document", OnBeforeReleaseSalesDoc, '', false, false)]
    local procedure HandleOnBeforeReleaseSalesDoc(var SalesHeader: Record "Sales Header"; PreviewMode: Boolean; var IsHandled: Boolean; var SkipCheckReleaseRestrictions: Boolean)
    var
        SHPShippingValidator: Codeunit "SHP Shipping Validator";
    begin
        if IsHandled or PreviewMode or SkipCheckReleaseRestrictions then
            exit;

        SHPShippingValidator.ValidateSalesOrderWeight(SalesHeader);
    end;
}