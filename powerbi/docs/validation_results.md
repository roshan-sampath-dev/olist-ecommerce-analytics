# KPI Validation Results

## Validation scope

Validation was performed against the supplied raw CSV snapshot in `data/raw/`. The PostgreSQL live database was not available to the repository at this stage, and the SQL scripts have not been represented as live-query results.

The comparison is a cross-check, not a claim that the existing PBIX was executed or modified.

## CSV snapshot totals

| Metric | CSV result | Existing notebook/SQL interpretation |
|---|---:|---|
| Order rows | 99,441 | 99,441 |
| Delivered orders | 96,478 | 96,478 |
| Delivered order share | 97.02% | All delivered / all orders |
| Canceled orders | 625 | 625 |
| All-item revenue | R$ 13,591,643.70 | SQL revenue is item price, all statuses where supplied |
| Delivered-item revenue | R$ 13,221,498.11 | Delivered status only |
| Delivered freight | R$ 2,198,275.64 | Freight is separate |
| Delivered AOV | R$ 137.04 | Delivered item revenue / delivered orders |
| All-order customer count | 96,096 | Distinct `customer_unique_id` |
| All-order repeat customers | 2,997 | 3.12% of all-order customers |
| Delivered unique customers | 93,358 | Distinct delivered `customer_unique_id` |
| Delivered repeat customers | 2,801 | 3.00% of delivered customers |
| Delivered repeat revenue share | 5.51% | Repeat revenue / delivered customer revenue |
| Delivered missing customer dates | 8 | Excluded from delivery-time and late calculations |
| Delivered late orders with valid dates | 7,826 | 8.11% of valid delivered date pairs |
| Average delivered time | 12.56 days | Purchase to actual customer delivery |
| Median delivered time | 10.22 days | Purchase to actual customer delivery |
| Average review score | 4.16 | 99,224 source review rows |

## Business reconciliation

### Revenue

- All source item revenue: R$ 13,591,643.70.
- Delivered item revenue: R$ 13,221,498.11.
- Freight is R$ 2,198,275.64 for delivered order items.
- The executive revenue KPI must use delivered item revenue if it follows the notebook and SQL portfolio definition.

### AOV

- The delivered AOV denominator is 96,478 distinct delivered orders.
- The notebook's R$ 137.75 all-item revenue AOV is a different population and must not be labeled as delivered AOV.

### Customers

- Distinct `customer_unique_id` must be used for person-level customer measures.
- `customer_id` is a per-order customer record and is not valid for repeat-customer counts.
- All-status repeat rate is 3.12%.
- Delivered-status repeat rate is 3.00%.
- The documentation must never mix these denominators.

### Delivery

Late delivery denominator:

`delivered orders with both actual customer delivery date and estimated delivery date`

Late delivery numerator:

`actual customer delivery date > estimated delivery date`

The CSV snapshot has 96,470 delivered orders with both dates. The late share is 7,826 / 96,470 = 8.11%.

## Product and category validation

| Check | Result |
|---|---:|
| Products | 32,951 |
| Missing category | 610 products |
| Translation rows | 71 |
| Untranslated nonblank categories | 13 products across 2 categories |
| Top delivered category | health_beauty, R$ 1,233,131.72 |
| Second category | watches_gifts, R$ 1,166,176.98 |
| Third category | bed_bath_table, R$ 1,023,434.76 |

The category model must retain missing/unmapped labels instead of silently dropping them.

## Monthly validation

The highest delivered-revenue month in the CSV snapshot is 2017-11 at R$ 987,765.37. The notebook output reports 2017-11 at R$ 1,010,271.37 for a different displayed period/population; use the date, status filter, and source join consistently in Power BI.

The period begins in 2016-09 and ends in 2018-10, so boundary months are partial and must not be treated as full comparable months.

## SQL validation status

The following SQL scripts are ready to validate:

- `sql/analysis/01_sales_analysis.sql`
- `sql/analysis/02_customer_analysis.sql`
- `sql/analysis/03_product_analysis.sql`
- `sql/analysis/04_business_kpis.sql`
- `sql/validation/01_data_quality_checks.sql`
- `sql/validation/02_live_schema_audit.sql`

This validation file records only CSV-level results. Rerun the SQL business and validation queries against `olist_analytics.raw` before final publication and replace "not run" with exact result sets only after live execution.
