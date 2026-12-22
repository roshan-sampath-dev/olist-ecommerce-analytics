# Olist E-Commerce Analytics & Business Intelligence

An end-to-end data analytics portfolio project exploring sales performance, customer purchasing behavior, product categories, delivery performance, and customer value using the Brazilian Olist E-Commerce dataset.

The project demonstrates practical data analysis skills using Python, Pandas, SQL, PostgreSQL, and Power BI.

## Project Objectives

- Analyze e-commerce revenue and order trends.
- Identify high-performing product categories.
- Evaluate customer purchasing frequency and spending behavior.
- Investigate order delivery performance and operational issues.
- Segment customers using Recency, Frequency, and Monetary (RFM) analysis.
- Develop business insights and data-driven recommendations.

## Dataset

**Brazilian E-Commerce Public Dataset by Olist**

Source: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

The dataset contains approximately 100,000 orders from a Brazilian e-commerce marketplace, with information about customers, orders, products, sellers, payments, reviews, and delivery.

### Dataset Tables

| Dataset | Description |
|---|---|
| Customers | Customer identifiers and location |
| Orders | Order dates and order status |
| Order Items | Products, prices, and freight |
| Payments | Payment methods and payment values |
| Reviews | Customer feedback and ratings |
| Products | Product attributes and categories |
| Sellers | Seller identifiers and location |
| Geolocation | Brazilian postal code coordinates |
| Category Translation | Portuguese to English category names |

## Technology Stack

- Python
- Pandas
- NumPy
- Matplotlib
- Seaborn
- Jupyter Notebook
- PostgreSQL
- SQL
- Power BI
- Git and GitHub

## Project Structure

```text
olist-ecommerce-analytics/
├── data/
│   ├── raw/                 # Original Olist CSV datasets
│   └── processed/           # Cleaned and analysis-ready data
├── notebooks/
│   └── 01_data_exploration.ipynb
├── sql/                     # SQL analysis queries (planned)
├── src/                     # Reusable Python scripts (planned)
├── powerbi/                 # Power BI dashboard (planned)
├── reports/                 # Final analytical reports (planned)
├── README.md
├── requirements.txt
└── .gitignore
```

## Analysis Completed

### 1. Data Exploration and Quality Assessment

- Loaded and explored the nine original dataset tables.
- Reviewed dataset dimensions, column types, and missing values.
- Investigated order statuses and delivery date completeness.
- Created a cleaned orders dataset while preserving the original data.

### 2. Sales Performance Analysis

- Analyzed monthly revenue and order trends.
- Evaluated order value and freight costs.
- Identified top-performing product categories by revenue.

### 3. Customer Behavior Analysis

- Analyzed customer purchasing frequency.
- Identified one-time and repeat customers.
- Compared spending patterns and revenue contributions across customer groups.

### 4. RFM Customer Segmentation

Developed customer segments using:

- **Recency:** How recently a customer purchased.
- **Frequency:** How often a customer purchased.
- **Monetary:** How much a customer spent.

Created rule-based customer segments to investigate customer value and potential retention opportunities.

## Preliminary Business Insights

- Repeat customers represent approximately 3% of the delivered-order customer base.
- Repeat customers spend approximately 1.88 times as much on average as one-time customers in the delivered-order analysis.
- The two largest rule-based customer segments account for approximately 78% of analyzed customer revenue.
- Health and beauty, watches and gifts, and bed/bath/table categories are among the leading categories by delivered-order item revenue.
- The dataset contains incomplete delivery timestamps and a small number of non-delivered orders that require careful treatment during performance analysis.

These are exploratory findings and should be interpreted in the context of the dataset's historical period and analytical definitions.

## Project Roadmap

- [x] Dataset loading and exploration
- [x] Data quality assessment
- [x] Initial data cleaning
- [x] Sales and order analysis
- [x] Customer frequency analysis
- [x] RFM segmentation
- [ ] PostgreSQL database design and data loading
- [ ] SQL business analysis
- [ ] Power BI dashboard development
- [ ] Final business report and recommendations

## How to Run

### 1. Clone the repository

```bash
git clone https://github.com/roshan-sampath-dev/olist-ecommerce-analytics.git
cd olist-ecommerce-analytics
```

### 2. Create a Python virtual environment

```bash
python -m venv .venv
```

### 3. Activate the environment

Windows PowerShell:

```powershell
.venv\Scripts\Activate.ps1
```

### 4. Install dependencies

```bash
pip install -r requirements.txt
```

### 5. Explore the notebook

Open the following notebook in Jupyter or VS Code:

`notebooks/01_data_exploration.ipynb`

The raw and processed CSV files are included in the repository.

## Project Limitations

- The analysis uses historical marketplace data rather than current e-commerce activity.
- Customer segments are rule-based and descriptive, not validated predictive models.
- The dataset does not provide all business costs needed to calculate true profit.
- Incomplete final-period data and missing timestamps may affect trend and delivery analyses.
- Revenue metrics are defined by the selected order-item and delivery filters; they should not automatically be interpreted as accounting revenue.

## Author

**Roshan Sampath**

Aspiring Data Analyst | Software Engineer

GitHub: https://github.com/roshan-sampath-dev

---

*This project is developed for practical data analytics learning, portfolio development, and business intelligence demonstration.*
