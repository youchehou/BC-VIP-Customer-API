# BC VIP Customer API (Dynamics 365 Business Central REST API v2.0)

A modern **Microsoft Dynamics 365 Business Central Cloud (2026 / Runtime 18.0)** Per-Tenant Extension (PTE) demonstrating **REST API v2.0 design**, **OData Bound Actions (`[ServiceEnabled]`)**, **SQL Read Scale-Out API Queries**, the **`Enum` + `Interface` Strategy Pattern**, and **autonomous ATDD unit tests** ready for Microsoft Power Platform integration.

## Business Use Case

External CRM portals, Power Apps canvas apps, and Power Automate flows frequently need to manage VIP Customers, trigger remote credit limit recalculations based on rolling 12-month sales history, and retrieve aggregated VIP sales analytics without impacting transactional ERP workloads.

This extension delivers:
- **Extensible VIP Tiers (`Enum` + `Interface`)**: `None` (`1.0x`), `Silver` (`1.25x`), `Gold` (`1.5x`), and `Platinum` (`2.0x`) implemented via polymorphism (`DefaultImplementation` & `UnknownValueImplementation`)—new tiers can be added by downstream extensions without modifying the calculator.
- **12-Month Rolling Credit Recalculation**: Uses language-independent `CalcDate('<-12M>', Today())` on `"Date Filter"` (`FlowField` `"Sales (LCY)"`), applies the tier multiplier, rounds up to the next `1,000`, updates `"Credit Limit (LCY)"`, stamps `"VIP Credit Review Date"`, and raises `[IntegrationEvent] OnAfterRecalculateCreditLimit`.
- **REST API v2.0 CRUD + Bound Action**: Exposes `portfolio/crm/v2.0/vipCustomers` (`DelayedInsert = true`, `ODataKeyFields = SystemId`, `ChangeTrackingAllowed = true`, `Extensible = false`) with a `[ServiceEnabled]` OData Bound Action (`RecalculateCreditLimit`).
- **Read Scale-Out Analytics (`QueryType = API`)**: Exposes `portfolio/crm/v2.0/vipCustomerSales` with `DataAccessIntent = ReadOnly`, `SqlJoinType = LeftOuterJoin`, SQL `Sum` / `Count` aggregations, and an exposed `postingDate` query filter.

## Repository Structure & Object Registry

| Extension | Object Type | ID | Name | Purpose |
| :--- | :--- | :---: | :--- | :--- |
| `/app` | `interface` | — | `VIP Credit Multiplier` | Strategy contract (`GetMultiplier(): Decimal`) |
| `/app` | `enum` | `50200` | `VIP Customer Tier` | Extensible enum (`None`, `Silver`, `Gold`, `Platinum`) |
| `/app` | `codeunit` | `50200..50203` | `VIP Multiplier Standard/Silver/Gold/Platinum` | `Access = Internal` strategy implementations |
| `/app` | `codeunit` | `50204` | `VIP Credit Calculator` | `Access = Public` facade, 12M sales calc, `[IntegrationEvent]` |
| `/app` | `tableextension` | `50200` | `VIP Customer` | Adds `VIP Tier` and `VIP Credit Review Date` to `Customer` |
| `/app` | `pageextension` | `50200` | `VIP Customer Card` | Adds fields, promoted action, and non-blocking `Notification` (`GuiAllowed()`) |
| `/app` | `page` (`API`) | `50200` | `VIP Customer API` | REST API v2.0 CRUD + `[ServiceEnabled]` Bound Action |
| `/app` | `query` (`API`) | `50200` | `VIP Customer Sales API` | `DataAccessIntent = ReadOnly` (`Read Scale-Out`) + `LeftOuterJoin` |
| `/app` | `permissionset` | `50200` | `VIP Customer API` | Assignable AL permission set (`X`, `R`, `RM`) |
| `/test` | `codeunit` | `50250` | `VIP Test Assert` | Autonomous Cloud Sandbox assertion helper |
| `/test` | `codeunit` | `50251` | `VIP Customer API Test` | `Subtype = Test`, `UnitTest`, `RequiredTestIsolation = Function` (4 ATDD tests) |

## REST API v2.0 Endpoints & Examples

Base URL (Business Central Online, OAuth 2.0 via Microsoft Entra ID):
`https://api.businesscentral.dynamics.com/v2.0/{tenantId}/{environmentName}/api/portfolio/crm/v2.0/companies({companyId})`

### 1. List VIP Customers (`GET`)
```http
GET .../vipCustomers?$filter=vipTier ne 'None'&$select=id,number,displayName,vipTier,creditLimit,vipCreditReviewDate
Authorization: Bearer {access_token}
```

### 2. Update a Customer's VIP Tier (`PATCH` with Optimistic Concurrency)
```http
PATCH .../vipCustomers({systemId})
Authorization: Bearer {access_token}
If-Match: {odata.etag}
Content-Type: application/json

{
  "vipTier": "Platinum"
}
```

### 3. Trigger OData Bound Action (`POST`)
```http
POST .../vipCustomers({systemId})/Microsoft.NAV.recalculateCreditLimit
Authorization: Bearer {access_token}
```
Returns `WebServiceActionResultCode::Updated` via `WebServiceActionContext`.

### 4. Query Aggregated VIP Sales on Read Scale-Out (`GET`)
```http
GET .../vipCustomerSales?$filter=postingDate ge 2026-01-01
Authorization: Bearer {access_token}
```

## Power Platform Integration

Once deployed to Business Central Online, both `vipCustomers` and `vipCustomerSales` are automatically exposed to **Power Apps** and **Power Automate** via the standard **Business Central** connector (OAuth 2.0) by selecting:
- **API category**: `portfolio/crm/v2.0`
- **Table name**: `vipCustomers` or `vipCustomerSales`
- **Run action (V3)**: `recalculateCreditLimit`

## Automated ATDD Unit Tests

Runnable directly from **VS Code Test Explorer (BC 2026 / v28)** on any Cloud Sandbox:
1. **Scenario 1**: Platinum (`2.0x`) on `12,400` sales -> rounds up to `25,000`.
2. **Scenario 2**: Silver (`1.25x`) on `10,000` sales -> rounds up to `13,000`.
3. **Scenario 3**: Recalculating a Customer with `0` sales -> sets `Credit Limit (LCY) = 0` and `VIP Credit Review Date = Today()`.
4. **Scenario 4**: `VIP Customer Sales API` Query (`ReadOnly` + `LeftOuterJoin`) -> returns Gold VIP customer (even with 0 invoices) and excludes `None` tier customers.

## Getting Started

1. Clone this repository and open `BC-VIP-Customer-API.code-workspace` in Visual Studio Code.
2. Add `.vscode/launch.json` inside `app/` and `test/` with your Sandbox `tenant` and `environmentName` (excluded via `.gitignore`).
3. Run `AL: Download Symbols` in both `app/` and `test/`.
4. Publish `app/` (`Ctrl+F5`) and execute the 4 unit tests in the VS Code **Testing** panel (`Publish & Run`).