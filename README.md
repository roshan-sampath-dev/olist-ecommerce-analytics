# Olist Brazilian E-Commerce Analytics

An end-to-end Data Analyst portfolio project examining the Brazilian E-Commerce Public Dataset by Olist. The notebook explores order fulfillment, sales, freight, monthly performance, product categories, customer purchase behavior, and customer retention segments.

**Repository:** https://github.com/roshan-sampath-dev/olist-ecommerce-analytics

## Business Problem

An e-commerce marketplace needs a clear view of historical commercial performance and customer behavior to support product, sales, and retention decisions. This project answers:

- What share of orders is delivered, canceled, or unavailable?
- How do item revenue and freight charges compare?
- How has monthly revenue and delivered-order volume changed?
- Which product categories contribute the most delivered-order revenue?
- How concentrated is customer purchase frequency and revenue?
- Which customer groups should be prioritized for retention or win-back activity?

## Analytical Objectives

- Assess order status and delivery completeness.
- Distinguish item revenue, freight value, payment value, average order value, and order counts.
- Evaluate monthly and category-level performance.
- Identify one-time and repeat customers using `customer_unique_id`.
- Create RFM customer segments from delivered orders.
- Document data-quality limitations and reproducible KPI definitions.

## Dataset

The project uses the [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), a public marketplace dataset covering approximately 100,000 orders.

The raw data includes:

| Dataset | Primary analytical role |
|---|---|
| Orders | Order status and purchase/delivery timestamps |
| Customers | Unique customer identity and location |
| Order items | Item price, freight, product, and seller |
| Payments | Payment type and transaction value |
| Reviews | Review scores and optional comments |
| Products | Product attributes and Portuguese category names |
| Sellers | Seller identity and location |
| Geolocation | Postal-prefix location coordinates |
| Category translation | Portuguese-to-English category names |

See [data/README.md](data/README.md) for file-level details and reproducibility instructions.

## Tools and Technologies

- Python, Jupyter Notebook, Pandas, NumPy, Matplotlib, and Seaborn
- PostgreSQL 18 and SQL for schema design, data validation, and business analysis
- Power BI Desktop for dashboard reporting and DAX measures
- Git and GitHub for version control and portfolio publication

## Project Structure

```text
olist-ecommerce-analytics/
├── data/
│   ├── raw/                         # Original Olist CSV source files
│   ├── processed/                   # Cleaned analytical orders dataset
│   └── README.md                    # Dataset and data-quality documentation
├── notebooks/
│   └── 01_data_exploration.ipynb   # Main end-to-end analysis
├── src/                             # Reusable loading, cleaning, and KPI utilities
├── tests/                           # Automated data and KPI validation
├── docs/                            # Audit and testing reports
├── sql/                             # PostgreSQL schema, validation, and analysis scripts
├── powerbi/                         # PBIX report, DAX, model docs, theme, and build guide
├── README.md
├── requirements.txt
└── .gitignore
```

SQL and Power BI deliverables are included. A reusable Python package and exported report files are future improvements. Dataset CSVs are retained in the repository for now; see `data/README.md` for their source and usage.

## Key Notebook Findings

All figures below are from the existing notebook outputs and use the notebook's stated definitions.

- The order dataset contains 99,441 records; 96,478 are delivered and 625 are canceled.
- The calculated delivery rate is 97.02%, and the cancellation rate is 0.63%.
- All-order item revenue totals R$ 13,591,643.70; delivered-order item revenue totals R$ 13,221,498.11.
- All-order freight totals R$ 2,251,909.54; delivered-order freight totals R$ 2,198,275.64.
- The average item-based order value is R$ 137.75 across order-item rows; the delivered-order-only AOV is R$ 137.04.
- Credit card is the most frequent recorded payment type.
- 2017-11 is the highest-revenue month in the displayed monthly item-revenue table at R$ 1,010,271.37.
- `beleza_saude`, `relogios_presentes`, and `cama_mesa_banho` lead the displayed top-ten delivered-order category ranking.
- All-order customer-frequency analysis identifies 93,099 one-time customers and 2,997 repeat customers; the repeat-purchase rate is 3.12%.
- In delivered-order RFM analysis, one-time customers represent 96.9997% and repeat customers 3.0003% of unique customers.
- Recent High Spenders and Previously High Value contribute approximately 78.02% of displayed RFM monetary revenue.

These are historical exploratory findings, not forecasts or causal estimates.

## Visualizations

The notebook includes professional charts for:

- Monthly item revenue and delivered-order volume
- Revenue compared with order volume
- Top product categories
- Customer order-frequency distribution
- Customer item-revenue distribution
- Repeat-versus-one-time customer metrics
- RFM customer-segment counts
- RFM segment revenue contributions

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

The notebook uses paths relative to the `notebooks/` directory. Keeping the notebook in this location and the data in `data/raw/` and `data/processed/` preserves the expected paths.

## Data Quality and Limitations

- Review comment fields contain many missing values.
- The geolocation dataset contains duplicate rows; it is not used for the current sales conclusions.
- Some order records have missing approval or delivery timestamps.
- Eight delivered orders show missing customer delivery dates.
- Monthly series include partial periods, including 2016-09 and 2018-09.
- Item revenue excludes freight, taxes, discounts, refunds, profit, and accounting adjustments.
- RFM segmentation is descriptive and rule-based, not a validated predictive model.
- No external campaign, cost, margin, or current-market data is included.

## Project Roadmap

- [x] Dataset loading and inventory
- [x] Data quality assessment
- [x] Order and sales analysis
- [x] Monthly performance analysis
- [x] Product-category analysis
- [x] Customer frequency analysis
- [x] RFM customer segmentation
- [x] SQL database schema, validation, and business queries
- [x] Power BI dashboard PBIX and supporting DAX/model documentation
- [ ] Reusable Python pipeline
- [ ] Complete and validate the proposed 4-page Power BI dashboard
- [ ] Cohort, profit, refund, and retention analysis

## Power BI Improvement Assets

The current PBIX is `powerbi/dashboard/olist_ecommerce_dashboard-v2.pbix`. Supporting documentation and reviewed DAX are included. The improvement plan describes further work; it does not claim the four-page design is already implemented.

- [Dashboard improvement plan](powerbi/docs/dashboard_improvement_plan.md)
- [Recommended data model](powerbi/docs/data_model.md)
- [KPI dictionary](powerbi/docs/kpi_dictionary.md)
- [Reviewed DAX measures](powerbi/dax/reviewed_measures.dax)
- [Professional theme](powerbi/theme/olist_theme.json)
- [Dashboard build guide](powerbi/docs/dashboard_build_guide.md)
- [CSV validation results](powerbi/docs/validation_results.md)

These assets define the recommended model and four-page report, but they do not modify the PBIX. The PBIX must be rebuilt or edited and saved through Power BI Desktop using the documented workflow.

## Author

**Roshan Sampath**

GitHub: https://github.com/roshan-sampath-dev
