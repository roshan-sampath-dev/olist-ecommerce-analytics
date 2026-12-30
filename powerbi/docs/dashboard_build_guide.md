# Power BI Dashboard Build Guide

## 1. Open and preserve the existing PBIX

Before changes, save a copy:

`olist_ecommerce_dashboard_before_improvement.pbix`

Open `olist_ecommerce_dashboard-v2.pbix` in Power BI Desktop and preserve it as a separate improved version after the model rebuild. Do not claim that the repository PBIX has changed until this workflow is complete and the file is saved.

## 2. Prepare data

Load the CSV source files from `data/raw/`. Keep raw source queries separate and use the following as staging names:

- `stg_orders`
- `stg_order_items`
- `stg_customers`
- `stg_products`
- `stg_category_translation`
- `stg_sellers`
- `stg_payments`
- `stg_reviews`

Use Power Query for data shaping only:

- Convert timestamps to `datetime`.
- Preserve ZIP prefixes as text.
- Create integer date keys.
- Create surrogate keys or use source keys consistently.
- Trim category strings and join English category names.
- Replace blank category labels with `Unclassified`.

Do not create a revenue or AOV calculated column.

## 3. Build the model

Follow [data_model.md](data_model.md).

1. Create `DimDate` with a complete range.
2. Create customer, product, seller, and order keys.
3. Create the order, sales, payment, and review fact tables.
4. Mark `DimDate[Date]` as the date table.
5. Create only the relationships in the model document.
6. Set filter direction to `Single`.
7. Hide all keys and source-only columns that users do not need.
8. Set formats and summaries for facts and dimensions.

## 4. Apply theme

In Power BI Desktop:

1. View > Themes > Browse for themes.
2. Import `../theme/olist_theme.json`.
3. Keep the teal primary, navy text, and white card surfaces.
4. Use the same title and label styles on every page.

## 5. Create DAX

Create a measures table named `_Measures`.

Paste the measures from [reviewed_measures.dax](../dax/reviewed_measures.dax). Add format strings separately in the Measure tools pane:

- Currency: BRL or R$, depending on report locale
- Percent: `0.0%`
- Integer: `#,0`
- Decimal: `#,0.00`
- Delivery days: `0.0`

For the category and product visual, use the English category label from `DimProduct`. Keep `Unclassified` visible.

## 6. Page 1 — Executive Overview

- Add a page title textbox.
- Add cards for Total Revenue, Total Orders, Average Order Value, and Delivered Orders.
- Add a line chart for month by `[Monthly Revenue]`.
- Add a 100% stacked or clustered status bar for order status.
- Add a horizontal bar for Revenue by Category.
- Add a map or bar chart for Revenue by Customer State. For a state map, use the customer state code, not an invoice or seller location.

Add page-level date and order-status slicers. The status slicer does not alter the status-distribution visual if status distribution is intentionally fixed.

## 7. Page 2 — Sales & Product Analysis

- Revenue by Category: horizontal bar, sorted descending.
- Order Volume by Category: clustered column or bar.
- Top 10 Products: table or bar limited to TopN by delivered revenue.
- Monthly Sales Trend: line chart.
- Freight Cost Analysis: scatter or combo chart using revenue and freight.
- Product Performance: matrix with revenue, orders, freight ratio, and review score.

Use a TopN filter and provide a tooltip showing item count and freight.

## 8. Page 3 — Customer Analytics

- Add cards for Unique Customers, Repeat Customer Rate, and Orders per Customer.
- Add RFM segment bars or a matrix.
- Add customer revenue contribution ranked by segment or customer.
- Add a retention table of At-Risk Repeat Customers and Win-Back Candidates.
- Do not expose raw customer IDs in public screenshots.

RFM should use delivered orders and can use a dynamic analysis date. Add assumptions to the page tooltip or subtitle.

## 9. Page 4 — Delivery & Operations

- Add cards for Delivered Orders, Average Delivery Time, Late Delivery Rate, and Average Review Score.
- Add estimated versus actual delivery scatter or a separate line chart.
- Add delivery performance by state.
- Add review score versus delivery variance using a column or scatter visual.
- Exclude missing actual or estimated dates in the late and variance calculations.

## 10. Visual formatting checklist

- Page margin 24 px.
- Visual spacing 16 px.
- Titles left-aligned.
- KPI labels above values.
- Use zero-axis baseline where appropriate.
- Use no 3D charts or overdrawn labels.
- Limit state/category visuals to concise ranks.
- Add tooltips and drill-through only where they answer an action.
- Use consistent currency and date formats.

## 11. Validation

Before publishing:

1. Confirm Total Revenue equals the delivered CSV item-price snapshot.
2. Confirm all-order item revenue is not mixed into delivered revenue.
3. Confirm order counts use distinct order IDs.
4. Confirm AOV equals revenue divided by delivered order count.
5. Confirm repeat customers match `customer_unique_id`.
6. Confirm category totals reconcile to delivered revenue.
7. Confirm late orders exclude missing dates.
8. Check cross-filter behavior for payments and reviews.
9. Save and verify the PBIX after the model is complete.
