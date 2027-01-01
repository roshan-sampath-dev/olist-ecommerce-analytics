# Olist Brazilian E-Commerce Analytics

An end-to-end Data Analyst portfolio project exploring the Brazilian E-Commerce Public Dataset by Olist. The project combines Python, SQL, PostgreSQL, and Power BI to investigate sales performance, products, customers, order fulfillment, delivery, and payment behavior.

**Repository:** https://github.com/roshan-sampath-dev/olist-ecommerce-analytics

## Final Power BI Dashboard Gallery

The Power BI report contains five completed analytical pages. Open an image to view the dashboard at full size.

### 1. Executive Overview
![Executive Overview](00_FINAL_DASHBOARDS/01_Executive_Overview.PNG)

### 2. Sales & Product Analysis
![Sales & Product Analysis](00_FINAL_DASHBOARDS/02_Sales_Product_Analysis.PNG)

### 3. Customer Analytics
![Customer Analytics](00_FINAL_DASHBOARDS/03_Customer_Analytics.PNG)

### 4. Order & Delivery Performance
![Order & Delivery Performance](00_FINAL_DASHBOARDS/04_Order_Delivery_Performance.PNG)

### 5. Payment & Revenue Analysis
![Payment & Revenue Analysis](00_FINAL_DASHBOARDS/05_Payment_Revenue_Analysis.PNG)

## Project Overview

An e-commerce marketplace needs a clear view of historical commercial performance and customer behavior to support product, sales, delivery, and retention decisions. This project addresses questions such as:

- How much revenue and how many orders were generated?
- Which product categories contribute the most item revenue?
- How do customer purchase frequency and repeat purchasing vary?
- What proportion of orders are delivered, canceled, or unavailable?
- How long do deliveries take, and what share arrive on time?
- Which payment methods and installment patterns are most common?

## Analytical Objectives

- Assess order status and delivery completeness.
- Distinguish item revenue, freight value, payment value, average order value, and order counts.
- Evaluate monthly and category-level performance.
- Identify one-time and repeat customers using `customer_unique_id`.
- Analyze customer revenue and purchase frequency.
- Examine delivery performance and payment behavior.
- Document data-quality limitations and KPI definitions.

## Dataset

The project uses the [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), a public marketplace dataset covering approximately 100,000 orders.

The raw data includes:

| Dataset | Primary analytical role |
|---|---|
| Orders | Order status and purchase/delivery timestamps |
| Customers | Unique customer identity and location |
| Order items | Item price, freight, product, and seller |
| Payments | Payment type, installment count, and transaction value |
| Reviews | Review scores and optional comments |
| Products | Product attributes and Portuguese category names |
| Sellers | Seller identity and location |
| Geolocation | Postal-prefix location coordinates |
| Category translation | Portuguese-to-English category names |

See [data/README.md](data/README.md) for file-level details and reproducibility instructions. Raw source CSVs are deliberately excluded from this repository; only the documented processed output is tracked.

## Tools and Technologies

- **Python:** Pandas, NumPy, Matplotlib, Seaborn, and Jupyter Notebook
- **SQL and PostgreSQL 18:** Schema design, validation scripts, and business analysis; live database execution is pending authentication.
- **Power BI Desktop:** Data modeling, DAX measures, and interactive dashboards
- **Git and GitHub:** Version control and portfolio publication

## Project Structure

```text
olist-ecommerce-analytics/
├── 00_FINAL_DASHBOARDS/              # Five final Power BI dashboard screenshots
│   ├── 01_Executive_Overview.PNG
│   ├── 02_Sales_Product_Analysis.PNG
│   ├── 03_Customer_Analytics.PNG
│   ├── 04_Order_Delivery_Performance.PNG
│   └── 05_Payment_Revenue_Analysis.PNG
├── data/
│   ├── raw/                          # Local-only source CSVs (not tracked by Git)
│   ├── processed/                    # Tracked cleaned analytical dataset
│   └── README.md                     # Dataset and data-quality documentation
├── notebooks/
│   └── 01_data_exploration.ipynb     # Main end-to-end analysis
├── src/                              # Reusable loading, cleaning, and KPI utilities
├── tests/                            # Automated data and KPI validation
├── docs/                             # Audit and testing reports
├── sql/                              # PostgreSQL schema, validation, and analysis scripts
├── powerbi/
│   ├── dashboard/                    # Power BI report files
│   ├── dax/                          # Reviewed DAX measures
│   ├── docs/                         # Model, KPI, validation, and build documentation
│   └── theme/                        # Power BI theme
├── README.md
├── requirements.txt
└── .gitignore
```

## Key Analytical Findings

The following notebook findings use the notebook's stated definitions:

- The order dataset contains 99,441 records; 96,478 are delivered and 625 are canceled.
- The calculated delivery rate is 97.02%, and the cancellation rate is 0.63%.
- All-order item revenue totals **R$13,591,643.70**; delivered-order item revenue totals **R$13,221,498.11**.
- All-order freight totals **R$2,251,909.54**; delivered-order freight totals **R$2,198,275.64**.
- The notebook's average item-based order value is R$137.75 across order-item rows; delivered-order-only AOV is R$137.04.
- Credit card is the most frequent recorded payment type.
- November 2017 is the highest-revenue month in the notebook's displayed monthly item-revenue table, at R$1,010,271.37.
- `beleza_saude`, `relogios_presentes`, and `cama_mesa_banho` lead the displayed top-ten delivered-order category ranking.
- All-order customer-frequency analysis identifies 93,099 one-time customers and 2,997 repeat customers; the repeat-purchase rate is 3.12%.

The Power BI pages provide interactive views of these topics. Dashboard KPI values can differ from notebook findings where the measure definition, filter context, or reporting grain differs. These are historical descriptive findings, not forecasts or causal estimates.

## Power BI Report

The completed Power BI report contains five pages:

1. **Executive Overview** — headline revenue, order, review, category, and geographic KPIs.
2. **Sales & Product Analysis** — product revenue, category performance, product pricing, and monthly revenue.
3. **Customer Analytics** — customer counts, repeat purchasing, customer order frequency, customer revenue, and state-level analysis.
4. **Order & Delivery Performance** — order status, delivered orders, delivery duration, on-time delivery, and monthly delivery performance.
5. **Payment & Revenue Analysis** — payment value, transaction volume, payment methods, installments, and payment value patterns.

The final report file is available at [powerbi/dashboard/olist_ecommerce_dashboard_final.pbix](powerbi/dashboard/olist_ecommerce_dashboard_final.pbix).

Supporting Power BI documentation:

- [Dashboard build guide](powerbi/docs/dashboard_build_guide.md)
- [Data model](powerbi/docs/data_model.md)
- [KPI dictionary](powerbi/docs/kpi_dictionary.md)
- [Reviewed DAX measures](powerbi/dax/reviewed_measures.dax)
- [Power BI theme](powerbi/theme/olist_theme.json)
- [Validation results](powerbi/docs/validation_results.md)

## Notebook Visualizations

The notebook includes charts for:

- Monthly item revenue and delivered-order volume
- Revenue compared with order volume
- Top product categories
- Customer order-frequency distribution
- Customer item-revenue distribution
- Repeat-versus-one-time customer metrics
- RFM customer-segment counts and revenue contributions

## Setup and Execution

### 1. Clone the repository

```bash
git clone https://github.com/roshan-sampath-dev/olist-ecommerce-analytics.git
cd olist-ecommerce-analytics
```

### 2. Create a virtual environment

```bash
python -m venv .venv
```

Activate on Windows PowerShell:

```powershell
.venv\Scripts\Activate.ps1
```

### 3. Install dependencies

```bash
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
python -m ipykernel install --user --name olist-ecommerce --display-name "Olist E-Commerce"
```

### 4. Run the notebook

Open [notebooks/01_data_exploration.ipynb](notebooks/01_data_exploration.ipynb) in Jupyter Lab or VS Code, select the `Olist E-Commerce` kernel, and run all cells from a fresh kernel.

The repository intentionally excludes the original Olist source CSVs from GitHub. Download the dataset from the [Olist Kaggle page](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), extract the CSV files into the local `data/raw/` directory, and keep the tracked processed file(s) in `data/processed/`. The `data/raw/` directory is ignored by Git, so your local source files will not be uploaded. The notebook uses paths relative to the `notebooks/` directory; keep the notebook in its current location and preserve the `data/raw/` and `data/processed/` folder structure.

## Dataset attribution and handling

The source dataset is published by Olist through Kaggle. The source dataset page identifies a **CC BY-NC-SA 4.0** license; review its terms before redistributing source or derivative data. Raw source CSVs are not committed to this repository. The tracked processed dataset is derived from the source and should be handled with the applicable attribution and share-alike requirements in mind. This repository is a non-commercial learning and portfolio project.

## Data Quality and Limitations

- Review comment fields contain many missing values.
- The geolocation dataset contains duplicate rows; it is not used for the current sales conclusions.
- Some order records have missing approval or delivery timestamps.
- Eight delivered orders show missing customer delivery dates.
- Monthly series include partial periods, including 2016-09 and 2018-09.
- Item revenue excludes freight, taxes, discounts, refunds, profit, and accounting adjustments.
- RFM segmentation is descriptive and rule-based, not a validated predictive model.
- No external campaign, cost, margin, or current-market data is included.
- PostgreSQL schema and analysis scripts are committed, but live execution has not been completed. Treat SQL outputs as unverified until the workflow is run against an authenticated database; see [the SQL documentation](sql/README.md).

## Project Roadmap

- [x] Dataset loading and inventory
- [x] Data quality assessment
- [x] Order and sales analysis
- [x] Monthly performance analysis
- [x] Product-category analysis
- [x] Customer frequency analysis
- [x] RFM customer segmentation
- [x] SQL schema, validation scripts, and business queries prepared
- [ ] Live PostgreSQL execution and result verification
- [x] Five-page Power BI report and dashboard screenshots
- [x] Power BI DAX measures and supporting documentation
- [ ] Reusable Python pipeline
- [ ] Cohort, profit, refund, and retention analysis

## Author

**Roshan Sampath**

GitHub: https://github.com/roshan-sampath-dev
