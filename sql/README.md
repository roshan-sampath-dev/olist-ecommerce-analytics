# PostgreSQL Analytics

This folder contains a PostgreSQL 18 schema definition, read-only validation queries, and starter business-analysis queries for the Olist Brazilian E-Commerce dataset.

## Database and schema assumptions

- Database: `olist_analytics`
- Source schema: `raw`
- Source CSVs: `data/raw/`
- Table names: `customers`, `geolocation`, `order_items`, `payments`, `reviews`, `orders`, `products`, `sellers`, and `category_translation`

The nine CSVs have already been imported in the project database. These scripts document the desired source schema and are intended for controlled setup of a new schema. They have **not** been executed against the live database. `CREATE TABLE IF NOT EXISTS` does not alter an existing table to match a changed definition. Before applying DDL to an existing import, compare the live definitions with `schema/02_create_tables.sql`; do not recreate or overwrite imported tables.

The canonical table definitions are in `schema/02_create_tables.sql`. `schema/01_create_tables.sql` is a legacy placeholder and should not be run; use the canonical file listed below.

## Script execution order

For a new/empty `raw` schema, review the scripts and run in this order:

1. `schema/01_create_schema.sql`
2. `schema/02_create_tables.sql` (for a new/empty database only; it does not migrate existing tables)
3. `validation/01_data_quality_checks.sql` — inspect the result sets.
4. `schema/03_primary_keys.sql` — key candidates were checked against the supplied CSV snapshots; confirm the target tables contain the same rows.
5. `schema/04_foreign_keys.sql` — each constraint has an orphan pre-check and is skipped with a notice if violations remain.
6. `schema/05_indexes.sql`
7. `schema/06_schema_documentation.sql`
8. Run analysis scripts in `analysis/` as needed.

The key/constraint and index files contain DDL and change the database when run. The primary-key script verifies existing PK columns, checks candidate-key NULLs and duplicates, and raises an exception rather than silently accepting a mismatched key. The foreign-key script checks for blank/orphan references before adding constraints. Still inspect live constraints before applying either script; an existing same-named FK should be checked against its intended definition. The validation and analysis files contain read-only `SELECT` statements. No script drops tables, truncates data, or deletes records.

### Example `psql` usage

Run commands from the repository root. `psql` connects to the database; these examples are instructions only and have not been run as part of this review:

```powershell
psql -d olist_analytics -f sql/schema/01_create_schema.sql
psql -d olist_analytics -f sql/schema/02_create_tables.sql
psql -d olist_analytics -f sql/validation/01_data_quality_checks.sql
```

Use your configured PostgreSQL authentication method. Do not put database passwords in command history or repository files. In pgAdmin, open and execute each file in the same order.

## Table and key design

All source column names are preserved, including Olist's source spelling `product_name_lenght` and `product_description_lenght`. Postal-code prefixes are `VARCHAR(5)` rather than numeric so leading zeros remain intact. Source timestamps are `TIMESTAMP WITHOUT TIME ZONE`; money is `NUMERIC(12,2)`; latitude and longitude use unconstrained `NUMERIC` to retain the decimal precision in the CSV.

Candidate primary keys:

| Table | Proposed primary key |
|---|---|
| `raw.customers` | `customer_id` |
| `raw.sellers` | `seller_id` |
| `raw.products` | `product_id` |
| `raw.category_translation` | `product_category_name` |
| `raw.orders` | `order_id` |
| `raw.order_items` | (`order_id`, `order_item_id`) |
| `raw.payments` | (`order_id`, `payment_sequential`) |
| `raw.reviews` | (`review_id`, `order_id`); `review_id` alone is not unique |
| `raw.geolocation` | None; duplicate full rows and repeated ZIP prefixes exist |

Proposed foreign keys:

- `orders.customer_id` → `customers.customer_id`
- `order_items.order_id` → `orders.order_id`
- `order_items.product_id` → `products.product_id`
- `order_items.seller_id` → `sellers.seller_id`
- `payments.order_id` → `orders.order_id`
- `reviews.order_id` → `orders.order_id`

No product-category translation FK is defined: in the supplied CSV snapshot, 610 product category values are blank, and 13 product records reference two nonblank categories with no translation rows. Geolocation ZIP prefixes are also not unique and therefore are not suitable FK targets.

## KPI and query interpretation

- Item revenue is `SUM(order_items.price)`; it excludes freight.
- Freight is reported separately from item revenue.
- Payment value is a separate measure and must not be added to item revenue.
- Average order value is based on per-order item-price totals and should state its order-status filter.
- Order counts use distinct `order_id`, not item rows or payment rows.
- Monthly periods at the beginning/end of the dataset may be incomplete.

## Validation evidence and known data quality

CSV-level checks on the supplied files found no blank values or duplicate candidate keys for the proposed primary keys, including composite item/payment/review keys. The following candidate relationships had zero blank and zero orphan keys in the CSV snapshot: orders-to-customers, items-to-orders/products/sellers, payments-to-orders, and reviews-to-orders.

Other verified findings:

- 261,831 repeated full rows occur in geolocation; no geolocation primary key is proposed.
- The geolocation CSV includes coordinate values outside expected mainland Brazil ranges; validate locations before using them for mapping or distance analysis.
- 814 repeated occurrences of `review_id` are present, though `(review_id, order_id)` is unique in the CSV snapshot.
- Product category has 610 blanks; 13 product records reference two distinct nonblank category values without an English translation.
- Orders include missing approval and delivery timestamps; review comment fields are often empty.

These are CSV-snapshot checks, not a live PostgreSQL validation. Run `validation/01_data_quality_checks.sql` on the imported database before adding constraints.

## File guide

```text
sql/
├── README.md
├── schema/
│   ├── 01_create_schema.sql
│   ├── 02_create_tables.sql
│   ├── 03_primary_keys.sql
│   ├── 04_foreign_keys.sql
│   ├── 05_indexes.sql
│   └── 06_schema_documentation.sql
├── validation/
│   └── 01_data_quality_checks.sql
└── analysis/
    ├── 01_sales_analysis.sql
    ├── 02_customer_analysis.sql
    ├── 03_product_analysis.sql
    └── 04_business_kpis.sql
```


## Existing database warning and live-schema audit

The original database was created/imported using earlier table definitions (for example, ZIP prefixes may be integer columns). The current schema DDL uses text ZIP prefixes to preserve leading zeroes. **Do not run `02_create_tables.sql` expecting it to alter existing tables.** `CREATE TABLE IF NOT EXISTS` only creates missing tables; it does not change columns or data types.

Use `validation/02_live_schema_audit.sql` to inspect actual columns and constraints in the connected database. It is read-only and does not add constraints or alter data. Any type normalization should be planned as a separate migration with backups and explicit casts; these files do not automatically migrate or rewrite the imported source tables.

## KPI naming correction

`delivered_order_share_pct` means delivered orders divided by all orders. It is a status share, not a true delivery success rate among eligible shipments and not an on-time delivery metric. Cancellation rate uses all orders as its denominator. Item revenue excludes freight, and recorded payment value is reported separately.
