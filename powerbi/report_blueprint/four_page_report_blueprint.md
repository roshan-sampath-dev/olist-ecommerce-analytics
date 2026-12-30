# Power BI Report Blueprint — Olist E-commerce Analytics

This blueprint specifies a complete four-page report layout. It is a build-ready design spec, not a generated/validated PBIX or PBIP report definition.

## Global settings
- Canvas: 16:9, 1280 × 720 or default widescreen
- Theme: `../theme/olist_clean_theme.json`
- Background: very light neutral; cards white with subtle borders
- Typography: Segoe UI
- Slicers: Date (purchase date), Order Status, State; sync date/status across pages
- Revenue definition: delivered item price only; freight separate
- Keep partial first/last months visibly noted; avoid treating 2016-09 and 2018-10 as full months

## Page 1 — Executive Overview
Purpose: quickly answer business health, revenue, customer scale, delivery and review satisfaction.
Top KPI cards:
1. Delivered Item Revenue (R$)
2. Delivered Orders
3. AOV (R$)
4. Delivered Unique Customers
5. Late Delivery Rate
6. Average Review Score

Visuals:
- Line chart: Delivered Item Revenue by purchase Year-Month
- Bar chart: Revenue by product category (Top 10 + Other if configured)
- Filled map or bar: Revenue by customer state (prefer bar if map labels clutter)
- Donut: order status share
- Small trend/insight panel: peak month, top category, delivery metric

## Page 2 — Sales & Product Analysis
Purpose: identify revenue concentration, product/category performance and sales trend.
Visuals:
- Monthly revenue line with year/month hierarchy and continuous date axis
- Top 10 categories by delivered item revenue
- Category revenue + order/item count matrix
- Price distribution histogram (bin FactSales[ItemPrice])
- Freight vs item price scatter or category-level freight/revenue ratio
- Drill-through target: Product detail (optional)

## Page 3 — Customer Analytics
Purpose: customer acquisition, repeat behavior and revenue concentration.
Visuals:
- Delivered Unique Customers and Repeat Customer Rate cards
- New vs repeat customer order/revenue breakdown (create a calculated classification or validated SQL-derived customer table)
- Customer state revenue and customer counts
- RFM segment distribution (customer grain)
- Top customer revenue share / Pareto chart
- RFM detail table: customer unique ID, recency, frequency, monetary, segment
Caution: customer acquisition cohort requires first purchase date per customer; don’t label order counts as new customers.

## Page 4 — Delivery & Operations
Purpose: monitor delivery duration, late shipment and review experience.
Visuals:
- Average and median delivery days cards
- Late delivered orders and late delivery rate cards
- Delivery time distribution (bins)
- Late delivery rate by state
- Actual vs estimated delivery variance by month
- Review score distribution and average score
- Scatter: delivery days vs review score (use aggregated or order-level rows; disclose limitations)

## Recommended interactions
- Sync purchase-date, status and state slicers where relevant
- Use report-page tooltips for category/state details
- Drill-through by product category or customer state
- Keep cross-highlighting on; disable interactions that create misleading mixed-grain totals
- Add an info tooltip defining item revenue, AOV, late delivery rate and review population

## Validation before publishing
1. Validate every card against SQL or pandas source totals.
2. Confirm fact tables are not joined into a single flattened table causing order/payment/review duplication.
3. Check relationship direction and filter paths; prefer dimensions filtering facts, avoid fact-to-fact bi-directional relationships.
4. Test every slicer across all pages.
5. Check no measure silently counts canceled/unavailable orders as delivered.
6. Add snapshot date, data source and limitations to footer.
