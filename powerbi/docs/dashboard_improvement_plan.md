# Power BI Dashboard Improvement Plan

## 1. Executive findings

- The repository contains the current report at `powerbi/dashboard/olist_ecommerce_dashboard-v2.pbix` and an older baseline snapshot (kept locally, not part of the recommended lean repo).
- The current report definition contains only one page (`Page 1`) and six visuals: four card visuals, one shape, and one textbox.
- The card visuals reference `raw category_translation` as the entity. This does not demonstrate that the existing model is a safe star schema and should not be preserved as an architectural assumption.
- The repository already contains all nine source CSVs, cleaning logic in the notebook, PostgreSQL DDL, validation queries, and business-analysis SQL.
- The improvement plan is a proposed design specification. Confirm the report pages and model in Power BI Desktop before describing the dashboard as fully implemented.

## 2. Recommended analytical scope

Use delivered orders as the fulfillment and revenue population unless a KPI explicitly states another status. Item revenue is `SUM(FactSales[ItemPrice])`; freight is separate. Payment value is not item revenue.

### Page 1 — Executive Overview

- Page title and as-of date
- Total Revenue
- Total Orders
- Average Order Value
- Delivered Orders
- Monthly Revenue Trend
- Order Status Distribution
- Revenue by Product Category
- Revenue by Customer State

### Page 2 — Sales & Product Analysis

- Revenue by Category
- Order Volume by Category
- Top 10 Products
- Monthly Sales Trend
- Freight Cost Analysis
- Product Performance Comparison

### Page 3 — Customer Analytics

- Unique Customers
- Repeat Customer Rate
- Orders per Customer
- RFM Customer Segmentation
- Customer Revenue Contribution
- Retention Opportunities

### Page 4 — Delivery & Operations

- Delivered Orders
- Average Delivery Time
- Late Delivery Rate
- Estimated vs Actual Delivery
- Delivery Performance by State
- Review Score vs Delivery Performance

## 3. Page layout standards

- 16:9 canvas, 1920 × 1080.
- 24 px page margin and 16 px visual spacing.
- One title line per page, one compact filter row, and a clear KPI band.
- Use 4 KPI cards on Executive and Operations pages.
- Use a 12-column grid for consistent alignment.
- Place the page date slicer and status slicer in the filter area, not in the chart.
- Use consistent tooltips and always include a time and status context.
- Sort category and rank visuals by the relevant value, not alphabetically.

## 4. Model implementation sequence

1. Prepare clean fact and dimension queries in Power Query.
2. Create `DimDate` and mark it as the date table.
3. Create `FactOrders`, `FactSales`, `FactPayments`, and `FactReviews`.
4. Create `DimCustomer`, `DimProduct`, `DimSeller`, and `DimCustomerLocation`.
5. Use one-way single-direction relationships from dimensions to facts.
6. Route all purchase-date filtering through `FactOrders` or `DimDate`.
7. Hide source/surrogate IDs and numeric keys from report view.
8. Create measures only in DAX; avoid calculated sales or revenue columns.
9. Apply the theme and rebuild the four pages.
10. Validate every card and chart against SQL and raw CSV totals.

## 5. KPI and filter decisions

- `Total Revenue` means delivered item revenue.
- `Total Orders` means distinct order count in the active status filter. The executive default should use all statuses only in status-distribution context.
- `Average Order Value` uses item-price totals divided by distinct delivered orders.
- `Late Delivery` uses `actual customer delivery > estimated delivery`; missing actual or estimated dates are excluded from the denominator.
- `Repeat Customer Rate` uses customers with more than one delivered order divided by all customers with at least one delivered order.
- RFM uses delivered orders and the latest purchase date in the selected data as the analysis date.
- `Customer Revenue Contribution` uses delivered item revenue.

## 6. Data limitations

- The period includes partial boundary months.
- Freight is recorded per item and is not equal to a full-order shipping expense.
- 610 products have missing Portuguese category names; 13 product records have categories without a translation.
- Eight delivered orders have a missing customer delivery date.
- Payment value is not item revenue and can include multiple payment records.
- Geolocation is duplicated and is not suitable as a one-to-one location table.
- The data has no profit, margin, discount, refund, campaign, or cost ledger.
- RFM is a descriptive, rule-based portfolio analysis, not a predictive model.
