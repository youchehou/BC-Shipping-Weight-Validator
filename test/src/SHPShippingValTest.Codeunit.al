namespace Portfolio.ShippingValidator.Test;

using Microsoft.Foundation.Shipping;
using Microsoft.Inventory.Item;
using Microsoft.Sales.Customer;
using Microsoft.Sales.Document;

codeunit 50151 "SHP Shipping Val. Test"
{
    Subtype = Test;
    testtype = unittest;
    requiredtestisolation = function;

    [Test]
    procedure ReleaseSalesOrderBelowMaxWeightSucceeds()
    var
        SalesHeader: Record "Sales Header";
        CustomerNo: Code[20];
        ItemNo: Code[20];
        ShippingAgentCode: Code[10];

    begin
        // [Feature] [Shipping Weight Validation]
        // [Scenario 1] Releasing a Sales Order with weight below the Shipping Agent limit succeeds.

        // [Given] A Shipping Agent with Max Shipping Weight = 500, a standard Customer, and an Item with Gross Weight = 100
        ShippingAgentCode := CreateTestShippingAgent(500);
        CustomerNo := CreateTestCustomer(false);
        ItemNo := CreateTestItem(100);

        // [Given] A Sales Order with Quantity = 3 (Total Outstanding Gross Weight = 300 <= 500)
        CreateSalesOrder(SalesHeader, CustomerNo, ShippingAgentCode, ItemNo, 3);

        // [When] The Sales Order is released
        ReleaseSalesOrder(SalesHeader);

        // [Then] The Sales Order status is Released
        SalesHeader.Get(SalesHeader."Document Type", SalesHeader."No.");
        SHPTestAssert.AreEqual(format(SalesHeader.Status::Released), format(SalesHeader.Status), 'Sales Order below max shipping weight should be released.');

    end;

    [Test]
    procedure ReleaseSalesOrderExceedingMaxWeightFailsForStandardCustomer()
    var
        SalesHeader: Record "Sales Header";
        CustomerNo: Code[20];
        ItemNo: Code[20];
        ShippingAgentCode: Code[10];
    begin
        // [Feature] [Shipping Weight Validation]
        // [Scenario 2] Releasing a Sales Order exceeding the limit fails for a standard Customer.

        // [Given] A Shipping Agent with Max Shipping Weight = 500, a standard Customer, and an Item with Gross Weight = 100
        ShippingAgentCode := CreateTestShippingAgent(500);
        CustomerNo := CreateTestCustomer(false);
        ItemNo := CreateTestItem(100);

        // [Given] A Sales Order with Quantity = 6 (Total Outstanding Gross Weight = 600 > 500)
        CreateSalesOrder(SalesHeader, CustomerNo, ShippingAgentCode, ItemNo, 6);

        // [When] Releasing the Sales Order triggers the shipping weight validation error
        asserterror ReleaseSalesOrder(SalesHeader);

        // [Then] The expected error message is raised
        shptestassert.ExpectedError('cannot be released');
    end;

    [Test]
    procedure ReleaseSalesOrderExceedingMaxWeightSucceedsForVIPCustomer()
    var
        SalesHeader: Record "Sales Header";
        CustomerNo: Code[20];
        ItemNo: Code[20];
        ShippingAgentCode: Code[10];
    begin
        // [Feature] [Shipping Weight Validation]
        // [Scenario 3] Releasing a Sales Order exceeding the limit succeeds for a VIP Customer.

        // [Given] A Shipping Agent with Max Shipping Weight = 500, a VIP Customer, and an Item with Gross Weight = 100
        ShippingAgentCode := CreateTestShippingAgent(500);
        CustomerNo := CreateTestCustomer(true);
        ItemNo := CreateTestItem(100);

        // [Given] A Sales Order with Quantity = 6 (Total Outstanding Gross Weight = 600 > 500)
        CreateSalesOrder(SalesHeader, CustomerNo, ShippingAgentCode, ItemNo, 6);

        // [When] The Sales Order is released
        ReleaseSalesOrder(SalesHeader);

        // [Then] The Sales Order status is Released thanks to VIP exemption
        SalesHeader.Get(SalesHeader."Document Type", SalesHeader."No.");
        SHPTestAssert.AreEqual(format(SalesHeader.Status::Released), format(SalesHeader.Status), 'Sales Order for VIP Customer should be released despite exceeding weight.');
    end;

    [Test]
    procedure ReleaseSalesOrderWithZeroMaxWeightSucceeds()
    var
        SalesHeader: Record "Sales Header";
        CustomerNo: Code[20];
        ItemNo: Code[20];
        ShippingAgentCode: Code[10];
    begin
        // [Feature] [Shipping Weight Validation]
        // [Scenario 4] Releasing a heavy Sales Order succeeds when Shipping Agent Max Weight is 0 (unlimited).

        // [Given] A Shipping Agent with Max Shipping Weight = 0 (unlimited), a standard Customer, and an Item with Gross Weight = 100
        ShippingAgentCode := CreateTestShippingAgent(0);
        CustomerNo := CreateTestCustomer(false);
        ItemNo := CreateTestItem(100);

        // [Given] A Sales Order with Quantity = 10 (Total Outstanding Gross Weight = 1000)
        CreateSalesOrder(SalesHeader, CustomerNo, ShippingAgentCode, ItemNo, 10);

        // [When] The Sales Order is released
        ReleaseSalesOrder(SalesHeader);

        // [Then] The Sales Order status is Released
        SalesHeader.Get(SalesHeader."Document Type", SalesHeader."No.");
        SHPTestAssert.AreEqual(format(SalesHeader.Status::Released), format(SalesHeader.Status), 'Sales Order with unlimited Shipping Agent should be released.');
    end;

    local procedure CreateTestShippingAgent(MaxWeight: Decimal): Code[10]
    var
        ShippingAgent: Record "Shipping Agent";
    begin
        ShippingAgent.Init();
        ShippingAgent.Code := 'SHPAGENT';
        ShippingAgent.Name := 'SHP Test Carrier';
        ShippingAgent."SHP Max Shipping Weight" := MaxWeight;
        ShippingAgent.Insert(false);
        exit(ShippingAgent.Code);
    end;

    local procedure CreateTestCustomer(IsVIP: Boolean): Code[20]
    var
        BaseCustomer: Record Customer;
        NewCustomer: Record Customer;
    begin
        BaseCustomer.FindFirst();
        NewCustomer.Init();
        NewCustomer."No." := 'SHPTESTCUST';
        NewCustomer.Name := 'SHP Test Customer';
        NewCustomer."Gen. Bus. Posting Group" := BaseCustomer."Gen. Bus. Posting Group";
        NewCustomer."VAT Bus. Posting Group" := BaseCustomer."VAT Bus. Posting Group";
        NewCustomer."Customer Posting Group" := BaseCustomer."Customer Posting Group";
        NewCustomer."Tax Area Code" := BaseCustomer."Tax Area Code";
        NewCustomer."Tax Liable" := BaseCustomer."Tax Liable";
        NewCustomer."SHP VIP Customer" := IsVIP;
        NewCustomer.Insert(false);
        exit(NewCustomer."No.");
    end;

    local procedure CreateTestItem(GrossWeight: Decimal): Code[20]
    var
        BaseItem: Record Item;
        NewItem: Record Item;
        ItemUOM: Record "Item Unit of Measure";
    begin
        BaseItem.SetRange(Type, BaseItem.Type::Inventory);
        BaseItem.SetFilter("Base Unit of Measure", '<>%1', '');
        BaseItem.FindFirst();

        NewItem.Init();
        NewItem."No." := 'SHPTESTITEM';
        NewItem.Description := 'SHP Test Item';
        NewItem.Type := NewItem.Type::Inventory;
        NewItem."Base Unit of Measure" := BaseItem."Base Unit of Measure";
        NewItem."Gen. Prod. Posting Group" := BaseItem."Gen. Prod. Posting Group";
        NewItem."VAT Prod. Posting Group" := BaseItem."VAT Prod. Posting Group";
        NewItem."Inventory Posting Group" := BaseItem."Inventory Posting Group";
        NewItem."Tax Group Code" := BaseItem."Tax Group Code";
        NewItem."Gross Weight" := GrossWeight;
        NewItem.Insert(false);

        ItemUOM.Init();
        ItemUOM."Item No." := NewItem."No.";
        ItemUOM.Code := NewItem."Base Unit of Measure";
        ItemUOM."Qty. per Unit of Measure" := 1;
        ItemUOM.Insert(false);

        exit(NewItem."No.");
    end;

    local procedure CreateSalesOrder(var SalesHeader: Record "Sales Header"; CustomerNo: Code[20]; ShippingAgentCode: Code[10]; ItemNo: Code[20]; Qty: Decimal)
    var
        SalesLine: Record "Sales Line";
    begin
        SalesHeader.Init();
        SalesHeader."Document Type" := SalesHeader."Document Type"::Order;
        SalesHeader."No." := 'SHPTESTSO';
        SalesHeader.Insert(false);
        SalesHeader.Validate("Sell-to Customer No.", CustomerNo);
        SalesHeader.Validate("Shipping Agent Code", ShippingAgentCode);
        SalesHeader.Modify(false);

        SalesLine.Init();
        SalesLine."Document Type" := SalesHeader."Document Type";
        SalesLine."Document No." := SalesHeader."No.";
        SalesLine."Line No." := 10000;
        SalesLine.Insert(false);
        SalesLine.Validate(Type, SalesLine.Type::Item);
        SalesLine.Validate("No.", ItemNo);
        SalesLine.Validate(Quantity, Qty);
        SalesLine.Modify(false);
    end;

    local procedure ReleaseSalesOrder(var SalesHeader: Record "Sales Header")
    var
        ReleaseSalesDoc: Codeunit "Release Sales Document";
    begin
        ReleaseSalesDoc.Run(SalesHeader);
    end;

    var
        SHPTestAssert: Codeunit "SHP Test Assert";


}