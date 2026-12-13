# InsightIQ

InsightIQ is an end-to-end analytics project using the Brazilian Olist e-commerce dataset. It demonstrates PostgreSQL analysis, Python exploratory data analysis, reproducible SQL and project documentation.

## Business Problem

E-commerce teams need a reliable view of sales, customer behaviour, product and seller performance, payment methods, delivery efficiency and customer satisfaction. InsightIQ builds that view while keeping metric definitions explicit and raw data unchanged.

## Dataset

The project uses the Brazilian Olist dataset, including customers, orders, products, sellers, order items, payments, reviews, geolocation and category translation.

The database is named `insightiq` and runs on PostgreSQL 19 at:

- Host: `localhost`
- Port: `5433`
- Database: `insightiq`

Port `5432` is a separate PostgreSQL installation and is not used by this project.

## Technology Stack

- PostgreSQL 19
- Python 3.12
- Pandas and NumPy
- Matplotlib and Seaborn
- SQLAlchemy and psycopg2
- Jupyter Notebook
- Git and GitHub
- Power BI is planned for future work

## Folder Structure

```text
InsightIQ/
├── data/
│   ├── raw/             # Source CSV files; excluded from Git
│   └── processed/       # Derived files; excluded from Git
├── notebooks/
│   └── 01_exploratory_data_analysis.ipynb
├── powerbi/             # Reserved for future Power BI work
├── python/
│   └── test_db_connection.py
├── reports/
│   ├── phase1.md
│   └── phase_2_analysis.md
└── sql/
    ├── 01_revenue_analysis.sql
    ├── 02_customer_analysis.sql
    ├── 03_product_analysis.sql
    ├── 04_seller_analysis.sql
    ├── 05_payment_analysis.sql
    ├── 06_delivery_analysis.sql
    ├── 07_review_analysis.sql
    ├── 07_advanced_sql.sql
    └── 08_business_summary.sql
```

## Environment Setup

Create a Python environment and install dependencies:

```powershell
python -m venv .venv
.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
```

Create a local `.env` file from `.env.example` and fill in local values. Never commit `.env`.

```text
DB_HOST=localhost
DB_PORT=5433
DB_NAME=insightiq
DB_USER=postgres
DB_PASSWORD=<local-password>
```

The `.env` file is ignored by Git. `.env.example` contains placeholders only.

## PostgreSQL Setup

1. Start the PostgreSQL 19 instance that listens on port `5433`.
2. Confirm the `insightiq` database exists.
3. Import the Olist tables without modifying raw source files.
4. Test the connection:

```powershell
python python\test_db_connection.py
```

The script loads database settings from `.env`.

## Running SQL Analyses

Run the SQL files in numerical order using your PostgreSQL client or VS Code SQL extension:

```text
01_revenue_analysis.sql
02_customer_analysis.sql
03_product_analysis.sql
04_seller_analysis.sql
05_payment_analysis.sql
06_delivery_analysis.sql
07_review_analysis.sql
07_advanced_sql.sql
08_business_summary.sql
```

SQL queries use PostgreSQL syntax and read existing tables only.

## Running the Python Notebook

From the project root:

```powershell
jupyter notebook notebooks\01_exploratory_data_analysis.ipynb
```

Select a Python kernel with the project dependencies installed. Run cells from top to bottom. The notebook loads `.env`, connects to PostgreSQL and validates Python calculations against verified SQL findings.

## Key Findings

Verified SQL findings include:

- November 2017: 7,289 delivered orders and R$987,765.37 product revenue.
- Freight: R$165,598.83, reported separately from product revenue.
- Customers: 96,096 unique customers; 93,099 one-time and 2,997 repeat.
- Top category revenue:
  - `health_beauty`: R$1,233,131.72
  - `watches_gifts`: R$1,166,176.98
  - `bed_bath_table`: R$1,023,434.76
- Highest-revenue seller: `4869f7a5dfa277a7dca6462dcf3b52b2`, R$226,987.93 across 1,124 delivered orders.
- Credit-card payment value: R$12,542,084.19.
- Valid delivery records: 96,470; average 12.56 days; 88,644 on time and 7,826 late.
- Five-star reviews: 57,328.

Seller average revenue per order is evaluated with a minimum threshold of 100 delivered orders to avoid one-order outliers.

## Current Project Status

Completed:

- PostgreSQL dataset loading and connection testing
- Nine SQL analysis files
- Python EDA notebook
- Phase 2 analysis report
- Project setup documentation

Not yet completed:

- Power BI dashboard
- Automated tests and CI
- Deployment or production hosting

## Future Scope

- Build Power BI dashboards from validated SQL views.
- Add automated data-quality tests.
- Add a repeat-purchase cohort analysis.
- Investigate delivery delay drivers.
- Create an automated reporting pipeline.
