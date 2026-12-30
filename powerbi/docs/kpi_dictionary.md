# KPI Dictionary

All revenue in this dictionary is item revenue. Freight and payment value are separate metrics.

| KPI | Definition | Grain | DAX measure |
|---|---|---|---|
| Total Revenue | Sum of item price for delivered orders | Order item | `[Total Revenue]` |
| Total Orders | Distinct orders in the active status filter | Order | `[Total Orders]` |
| Average Order Value | Delivered item revenue divided by delivered orders | Order | `[Average Order Value]` |
| Delivered Orders | Distinct orders whose status is delivered | Order | `[Delivered Orders]` |
| Delivered Order Share | Delivered orders divided by all orders | Order | `[Delivered Order Share]` |
| Total Freight | Sum of freight value on delivered order items | Order item | `[Total Freight]` |
| Freight-to-Revenue Ratio | Delivered freight divided by delivered item revenue | Order item | `[Freight-to-Revenue Ratio]` |
| Monthly Revenue | Delivered item revenue by purchase month | Month | `[Monthly Revenue]` |
| Unique Customers | Distinct `CustomerUniqueId` with delivered orders | Customer | `[Unique Customers]` |
| Repeat Customer Rate | Delivered customers with more than one delivered order divided by delivered customers | Customer | `[Repeat Customer Rate]` |
| Orders per Customer | Delivered distinct orders divided by delivered unique customers | Customer | `[Orders per Customer]` |
| Customer Revenue Share | A customer's delivered revenue divided by total delivered revenue | Customer | `[Customer Revenue Share]` |
| Average Delivery Time | Actual customer delivery date minus purchase date, in calendar days | Order | `[Average Delivery Time]` |
| Late Delivery Rate | Delivered orders with actual delivery after estimate divided by delivered orders with both dates | Order | `[Late Delivery Rate]` |
| Estimated vs Actual Delivery | Difference between actual and estimated customer delivery date | Order | `[Delivery Variance Days]` |
| Average Review Score | Average of review scores for delivered orders | Review | `[Average Review Score]` |

## Formula notes

### Revenue

`SUM(FactSales[ItemPrice])`

Do not add payment value to item revenue. Do not use item count as a proxy for order count.

### AOV

`DIVIDE([Total Revenue], [Delivered Orders])`

An order with multiple items contributes one order and the sum of its item prices.

### Repeat customers

A repeat customer is a `CustomerUniqueId` with more than one distinct delivered `OrderId`. Customer state and city are descriptive attributes of `DimCustomer`, while repeat behavior is calculated from `FactOrders`.

### Delivery time

Use `DATEDIFF(PurchaseDate, ActualCustomerDeliveryDate, DAY)` only for rows with both valid dates. Missing delivered-customer dates remain in the dataset but are excluded from delivery metrics.

### Late delivery

Late means actual delivery date is later than estimated delivery date. Missing actual or estimated values are excluded from the numerator and denominator.

### RFM

- Recency: days from the selected analysis date to the customer's latest delivered purchase date.
- Frequency: distinct delivered order count.
- Monetary: delivered item revenue.
- Segmentation: rule-based RFM bands in DAX or as a display-only customer summary table.

RFM thresholds are configuration assumptions and must not be presented as causal customer behavior.

## Assumptions

- Executive page defaults to delivered revenue and all order statuses in status distribution.
- Partial first/last months should be identified and excluded from month-over-month ranking when appropriate.
- All customer, delivery, and review calculations use the active date and status slicers.
- The analysis date is the latest delivered purchase date represented in the selected filter context unless a snapshot date is explicitly introduced.
