namespace Portfolio.ShippingValidator;
using Microsoft.Foundation.Shipping;
using Microsoft.Sales.Customer;
using Microsoft.Sales.Document;
codeunit 50100 "SHP Shipping Validator"
{
    access = public;

    procedure ValidateSalesOrderWeight(SalesHeader: Record "Sales Header")
    var
        ShippingAgent: Record "Shipping Agent";
        Customer: Record Customer;
        TotalWeight: Decimal;
        IsHandled: Boolean;
    begin
        if SalesHeader."Document Type" <> SalesHeader."Document Type"::Order then
            exit;

        OnBeforeValidateShippingWeight(SalesHeader, IsHandled);
        if IsHandled then
            exit;

        if SalesHeader."Shipping Agent Code" = '' then
            exit;

        if not ShippingAgent.Get(SalesHeader."Shipping Agent Code") then
            exit;

        if ShippingAgent."SHP Max Shipping Weight" <= 0 then
            exit;

        TotalWeight := CalculateOutstandingGrossWeight(SalesHeader);
        if TotalWeight <= ShippingAgent."SHP Max Shipping Weight" then
            exit;

        if Customer.Get(SalesHeader."Sell-to Customer No.") and Customer."SHP VIP Customer" then begin
            NotifyVIPWeightExemption(SalesHeader, ShippingAgent, TotalWeight);
            exit;
        end;

        ThrowWeightExceededError(SalesHeader, ShippingAgent, TotalWeight);
    end;

    procedure CalculateOutstandingGrossWeight(SalesHeader: Record "Sales Header"): Decimal
    var
        SalesLine: Record "Sales Line";
        TotalWeight: Decimal;
    begin
        SalesLine.SetRange("Document Type", SalesHeader."Document Type");
        SalesLine.SetRange("Document No.", SalesHeader."No.");
        SalesLine.SetRange(Type, SalesLine.Type::Item);
        SalesLine.SetFilter("Outstanding Quantity", '>0');
        SalesLine.SetLoadFields("Outstanding Quantity", "Gross Weight");

        if SalesLine.FindSet() then
            repeat
                TotalWeight += SalesLine."Outstanding Quantity" * SalesLine."Gross Weight";
            until SalesLine.Next() = 0;

        exit(TotalWeight);
    end;

    local procedure NotifyVIPWeightExemption(SalesHeader: Record "Sales Header"; ShippingAgent: Record "Shipping Agent"; TotalWeight: Decimal)
    var
        VIPNotification: Notification;
        VIPExemptionMsg: Label 'VIP exemption applied: Sales Order %1 (%2) exceeds the max shipping weight (%3) for Shipping Agent %4.',
            Comment = '%1 = Sales Order No., %2 = Total Weight, %3 = Max Weight, %4 = Shipping Agent Code';
    begin
        if not GuiAllowed() then
            exit;

        VIPNotification.Id := '7d3e9f1a-4b2c-4e8a-9c5d-1f6a8b3e2c4d';
        VIPNotification.Scope := NotificationScope::LocalScope;
        VIPNotification.Message := StrSubstNo(
            VIPExemptionMsg,
            SalesHeader."No.",
            TotalWeight,
            ShippingAgent."SHP Max Shipping Weight",
            ShippingAgent.Code);
        VIPNotification.Send();
    end;

    local procedure ThrowWeightExceededError(SalesHeader: Record "Sales Header"; ShippingAgent: Record "Shipping Agent"; TotalWeight: Decimal)
    var
        WeightExceededErr: ErrorInfo;
        WeightExceededTitleLbl: Label 'Shipping weight limit exceeded';
        WeightExceededMsg: Label 'Sales Order %1 cannot be released. Total outstanding gross weight (%2) exceeds the maximum allowed weight (%3) for Shipping Agent %4.',
            Comment = '%1 = Sales Order No., %2 = Total Weight, %3 = Max Weight, %4 = Shipping Agent Code';
        WeightExceededDetailMsg: Label 'Reduce the outstanding quantity on item lines, select another Shipping Agent, or review the Max Shipping Weight limit on Shipping Agent %1 (current limit: %2).',
            Comment = '%1 = Shipping Agent Code, %2 = Max Weight';
        OpenShippingAgentsLbl: Label 'Open Shipping Agents';
    begin
        WeightExceededErr.Title := WeightExceededTitleLbl;
        WeightExceededErr.Message := StrSubstNo(
            WeightExceededMsg,
            SalesHeader."No.",
            TotalWeight,
            ShippingAgent."SHP Max Shipping Weight",
            ShippingAgent.Code);
        WeightExceededErr.DetailedMessage := StrSubstNo(
            WeightExceededDetailMsg,
            ShippingAgent.Code,
            ShippingAgent."SHP Max Shipping Weight");
        WeightExceededErr.RecordId := ShippingAgent.RecordId();
        WeightExceededErr.PageNo := Page::"Shipping Agents";
        WeightExceededErr.AddNavigationAction(OpenShippingAgentsLbl);
        Error(WeightExceededErr);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnBeforeValidateShippingWeight(SalesHeader: Record "Sales Header"; var IsHandled: Boolean)
    begin
    end;

}