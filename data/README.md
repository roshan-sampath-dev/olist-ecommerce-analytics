# Olist Dataset Documentation

## Source

This project uses the **Brazilian E-Commerce Public Dataset by Olist**, published on Kaggle:

https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

The dataset contains information about approximately 100,000 marketplace orders placed between 2016 and 2018.

## Raw and Processed Data

### Raw data

`data/raw/` is a local-only folder for the original Olist CSV exports. The raw CSV files are intentionally not tracked or distributed in this GitHub repository. Download the source dataset from the Kaggle link above, extract the CSV files into `data/raw/`, and preserve them as source inputs; do not overwrite them during analysis. The repository's `.gitignore` excludes this folder.

### Processed data

`data/processed/orders_clean.csv` is created by the notebook. It contains the order dataset with timestamp columns converted to datetime values and two delivery-quality flags:

- `delivery_date_missing_flag`: delivered status with a missing customer delivery timestamp
- `carrier_date_missing_flag`: missing carrier delivery timestamp

The processed file is a derived artifact, not a replacement for the raw order data.

## File Descriptions

| File | Rows | Columns | Purpose |
|---|---:|---:|---|
| `olist_customers_dataset.csv` | 99,441 | 5 | Customer ID, unique customer ID, ZIP prefix, city, and state |
| `olist_geolocation_dataset.csv` | 1,000,163 | 5 | Geolocation records by ZIP prefix |
| `olist_orders_dataset.csv` | 99,441 | 8 | Order status and purchase/delivery timestamps |
| `olist_order_items_dataset.csv` | 112,650 | 7 | Order items, product/seller IDs, price, and freight |
| `olist_order_payments_dataset.csv` | 103,886 | 5 | Payment type, installments, and payment value |
| `olist_order_reviews_dataset.csv` | 99,224 | 7 | Review score and optional comment fields |
| `olist_products_dataset.csv` | 32,951 | 9 | Product attributes and Portuguese category names |
| `olist_sellers_dataset.csv` | 3,095 | 4 | Seller identity and location |
| `product_category_name_translation.csv` | 71 | 2 | Portuguese-to-English category translation |

Row counts and dimensions should be revalidated after downloading a different dataset version.

## Cleaning and Derived Fields

The notebook:

- Reads the raw CSV files relative to `../data/raw/`.
- Converts order timestamp fields to pandas datetime values with coercion for invalid values.
- Adds delivery-date missing-value flags to the cleaned order dataset.
- Writes `data/processed/orders_clean.csv` without replacing raw files.

The notebook does not infer missing delivery dates or remove them automatically. Missing values are kept visible for status and data-quality analysis.

## Key Data Limitations

- Review comment title and message fields contain substantial missing values.
- The geolocation table contains duplicate rows.
- Missing delivery timestamps vary across order statuses.
- Eight records marked `delivered` have no customer delivery timestamp.
- Product category and physical-product fields contain missing values.
- Delivered status is used for fulfillment-focused sales and RFM analysis; canceled and unavailable orders are not treated as delivered revenue.
- Item price excludes freight. Payment value is not used as the item-revenue KPI.
- The dataset does not include profit, margin, discounts, refunds, or current campaign data.
- Monthly series contain partial reporting periods.

## Reproduce or Download

### Kaggle download

Download the dataset from the source link above and place all nine source CSV files in `data/raw/`.

Keep the original filenames. The notebook currently reads these exact names:

- `olist_customers_dataset.csv`
- `olist_geolocation_dataset.csv`
- `olist_orders_dataset.csv`
- `olist_order_items_dataset.csv`
- `olist_order_payments_dataset.csv`
- `olist_order_reviews_dataset.csv`
- `olist_products_dataset.csv`
- `olist_sellers_dataset.csv`
- `product_category_name_translation.csv`

Then run `notebooks/01_data_exploration.ipynb` from a fresh kernel. The notebook regenerates `data/processed/orders_clean.csv` through its cleaning cell.
