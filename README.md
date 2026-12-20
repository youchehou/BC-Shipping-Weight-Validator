# BC Shipping Weight Validator (Dynamics 365 Business Central AL)

A modern **Microsoft Dynamics 365 Business Central Cloud (2026 / Runtime 18.0)** Per-Tenant Extension (PTE) that validates the total outstanding gross weight of a Sales Order against the selected Shipping Agent's maximum capacity before document release, with VIP Customer exemption and autonomous ATDD unit tests.

## Business Problem & Solution

Warehouse teams occasionally release Sales Orders whose remaining gross weight exceeds the carrier's allowed weight limit, causing carrier rejections and shipping delays.

This extension solves the problem cleanly without modifying the Base Application:
- Adds **Max Shipping Weight** (`Decimal`, `0` = unlimited) to `Shipping Agent`.
- Adds **VIP Customer** (`Boolean`) to `Customer`.
- Subscribes to `Codeunit 414 "Release Sales Document"` (`OnBeforeReleaseSalesDoc`) to validate remaining weight before release.
- Blocks standard customers with an **actionable `ErrorInfo`** dialog (including a one-click navigation action to **Shipping Agents**).
- Allows VIP customers to release orders while displaying a **non-blocking `Notification`** (protected by `GuiAllowed()` for API/Job Queue safety).

## Architecture & Modern AL Best Practices

- **Multi-Root Workspace (`/app` + `/test`)**: Industry-standard layout ready for CI/CD (`AL-Go for GitHub` / Azure Pipelines).
- **Clean Separation (`Facade` / `Internal`)**:
  - `Codeunit 50100 "SHP Shipping Validator"` (`Access = Public`) exposes reusable business logic and its own `[IntegrationEvent]` (`OnBeforeValidateShippingWeight` with the `Handled Pattern`) for downstream extensibility.
  - `Codeunit 50101 "SHP Sales Event Subscribers"` (`Access = Internal`) uses typed event subscription and honors `IsHandled`, `PreviewMode`, and `SkipCheckReleaseRestrictions`.
- **SQL Server Performance**: Filters on clustered primary key fields (`"Document Type"`, `"Document No."`), `Type::Item`, `"Outstanding Quantity" > 0`, and uses `SetLoadFields("Outstanding Quantity", "Gross Weight")` prior to `FindSet()` (zero `SELECT *`).
- **Modern AL Hygiene**: `Namespaces`, `NoImplicitWith`, `PerTenantExtensionCop` zero-warning compliance, explicit `resourceExposurePolicy`, and an AL `PermissionSet` (`Assignable = true`).

### Architecture Decision Record (ADR): Why `"Outstanding Quantity"`?

Calculating weight on `"Outstanding Quantity" * "Gross Weight"` rather than `Quantity * "Gross Weight"` handles **partial shipments** accurately: on a new order both values match, but if a 600 kg order already has 400 kg shipped and is reopened/re-released, only the remaining 200 kg is validated against the carrier's 500 kg limit.

## Repository Structure & Object Registry

| Extension | Object Type | ID | Name | Purpose |
| :--- | :--- | :---: | :--- | :--- |
| `/app` | `tableextension` | `50100` | `SHP Shipping Agent` | Adds `SHP Max Shipping Weight` |
| `/app` | `tableextension` | `50101` | `SHP Customer` | Adds `SHP VIP Customer` |
| `/app` | `pageextension` | `50100` | `SHP Shipping Agents` | Exposes `Max Shipping Weight` in UI |
| `/app` | `pageextension` | `50101` | `SHP Customer Card` | Exposes `VIP Customer` in UI |
| `/app` | `codeunit` | `50100` | `SHP Shipping Validator` | Public facade, SQL weight calc, `ErrorInfo`, `Notification`, `[IntegrationEvent]` |
| `/app` | `codeunit` | `50101` | `SHP Sales Event Subscribers` | Internal subscriber to `OnBeforeReleaseSalesDoc` |
| `/app` | `permissionset` | `50100` | `SHP Shipping Val.` | Assignable AL permission set |
| `/test` | `codeunit` | `50150` | `SHP Test Assert` | Autonomous Cloud Sandbox assertion helper |
| `/test` | `codeunit` | `50151` | `SHP Shipping Val. Test` | `Subtype = Test`, `UnitTest`, `RequiredTestIsolation = Function` (4 ATDD tests) |

## Automated ATDD Unit Tests

Located in `/test` and runnable directly from **VS Code Test Explorer (BC 2026 / v28)** on any Cloud Sandbox without external Test Toolkit dependencies:

1. **Scenario 1 (Positive)**: Order weight (`300`) ≤ carrier limit (`500`) → Release succeeds.
2. **Scenario 2 (Negative — `asserterror`)**: Order weight (`600`) > carrier limit (`500`) for standard customer → Release blocked with expected error.
3. **Scenario 3 (VIP Exemption)**: Order weight (`600`) > carrier limit (`500`) for VIP customer → Release succeeds.
4. **Scenario 4 (Unlimited Carrier)**: Carrier max weight = `0`, order weight = `1,000` → Release succeeds.

## Getting Started

1. Clone this repository and open `BC-Shipping-Weight-Validator.code-workspace` in Visual Studio Code.
2. Configure `.vscode/launch.json` inside `app/` and `test/` with your Business Central Sandbox `tenant` and `environmentName` (excluded from Git via `.gitignore`).
3. Run `AL: Download Symbols` in both `app/` and `test/`.
4. Publish `app/` (`Ctrl+F5`) and execute the 4 unit tests from the VS Code **Testing** panel (`Publish & Run`).# BC-Shipping-Weight-Validator
Dynamics 365 Business Central AL extension validating Sales Order outstanding gross weight against Shipping Agent limits with VIP exemption and ATDD unit tests.
