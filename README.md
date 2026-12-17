# InsightIQ 2.0 — End-to-End E-Commerce Analytics Platform

InsightIQ 2.0 is an end-to-end data engineering, SQL/Python analytics, and Power BI business intelligence solution built on the **Brazilian Olist E-Commerce Dataset**. It combines a **PostgreSQL 19** relational warehouse, reproducible **SQL** and **Python** exploratory data analysis, and a multi-fact star-schema **Power BI** dashboard (`InsightIQ 2.0`).

---

## Business Problem

E-commerce teams need a single, reliable source of truth across revenue, customer retention, product categories, seller performance, payments, delivery SLA efficiency, and customer reviews. Naive table joins across item, payment, and review grains inflate revenue by millions of BRL (`R$`). InsightIQ solves this by keeping metric definitions explicit, preserving raw data untouched, and modeling transactional facts at their true grain.

---

## Architecture & Workflow

```text
Raw Olist CSVs (9 datasets, preserved unchanged)
        │
        ▼
PostgreSQL 19 Warehouse (localhost:5433 / insightiq / schema: public)
        │
        ├──► SQL Analytics (sql/01–09) & Python EDA (notebooks/01_exploratory_data_analysis.ipynb)
        │
        └──► Power BI Desktop (Power Query M -> Conformed Order-Hub Star Schema -> 39 DAX Measures)
                   ├── Page 1: Executive Overview
                   ├── Page 2: Product & Seller Analysis
                   └── Page 3: Customer & Delivery Analysis
```

1. **Phase 1 — Data Foundation:** Imported all 9 Olist CSV datasets (`1,550,922` total rows) into PostgreSQL 19 (`localhost:5433`, database `insightiq`) while preserving `NULL`s, leading-zero ZIP codes, and composite keys.
2. **Phase 2 — SQL & Python Analytics:** Built 9 modular SQL scripts (`sql/01`–`09`) and validated findings in Jupyter (`notebooks/01_exploratory_data_analysis.ipynb`).
3. **Phase 3 & 4 — Power BI (`InsightIQ 2.0`):**
   - Executed PostgreSQL data-quality and star-schema checks (`sql/phase_3_data_quality_checks.sql`).
   - Standardized Power Query M transformations (`powerbi/queries/`), restored `order_items[order_id]`, merged `category_translation` via `Value.NativeQuery` + buffered lookup without `PagingEnumerator` row duplication, and added `dim_date`.
   - Modeled 9 single-direction `*:1` star-schema relationships with `orders` as the conformed hub and authored 39 DAX measures (`powerbi/model/dax_measures.dax`).
   - Built 3 interactive dashboard pages and documented the model, DAX dictionary, recovery audit, and validation results in `reports/`.

---

## Technology Stack

- **Database:** PostgreSQL 19 (`localhost:5433`, database `insightiq`; port `5432` is separate and unused)
- **Analytics & Scripting:** Python 3.12, Pandas, NumPy, Matplotlib, Seaborn, SQLAlchemy, psycopg2, Jupyter Notebook
- **Business Intelligence:** Power BI Desktop, Power Query M, TMDL Semantic Model, PBIR Reports, DAX
- **Version Control:** Git and GitHub

---

## Key Features

- **Non-Inflated Multi-Fact Star Schema:** Separates `order_items`, `order_payments`, and `order_reviews` behind `orders` (`1:*`, single cross-filter direction), preventing the `+R$ 592,330.60` product revenue inflation caused by flattened item-payment joins.
- **39 Validated DAX Measures:** Strict separation of product revenue (`R$ 13,221,498.11` delivered) and freight (`R$ 2,198,275.64`), `customer_unique_id` repeat-buyer logic, SLA delivery metrics excluding missing delivery timestamps, and row-context-safe `Cancellation Rate` (`0.63%`).
- **Category Translation Fallback:** Enriches `products` with English categories and falls back cleanly to Portuguese (`pc_gamer`, `portateis_cozinha_e_preparadores_de_alimentos`) and `"Unknown"` (`610` uncategorized products) without dropping records.
- **Zero-Loss Data Preservation:** Raw CSVs and PostgreSQL source rows remain unmodified; missing lifecycle timestamps remain `NULL`.

---

## Dashboard Previews

### Page 1 — Executive Overview
![Executive Overview](powerbi/screenshots/01_executive_overview.png.png)

### Page 2 — Product & Seller Analysis
![Product & Seller Analysis](powerbi/screenshots/02_product_seller_analysis.png.png)

### Page 3 — Customer & Delivery Analysis
![Customer & Delivery Analysis](powerbi/screenshots/03_customer_delivery_analysis.png.png)

---

## Key Verified Findings

- **Scale & Revenue:** `99,441` total orders (`96,478` delivered, `625` canceled / `0.63%` cancellation rate), `R$ 13,221,498.11` delivered product revenue (`R$ 13,591,643.70` across all order items), and `R$ 2,198,275.64` delivered freight (`R$ 137.04` AOV).
- **Peak Month:** November 2017 recorded `7,289` delivered orders and `R$ 987,765.37` in product revenue (`R$ 165,598.83` freight).
- **Customers:** `96,096` unique customers (`customer_unique_id`) — `93,099` one-time buyers and `2,997` repeat customers (`3.12%` repeat purchase rate).
- **Top Product Categories (Delivered Revenue):** `health_beauty` (`R$ 1,233,131.72`), `watches_gifts` (`R$ 1,166,176.98`), and `bed_bath_table` (`R$ 1,023,434.76`).
- **Top Seller:** `4869f7a5dfa277a7dca6462dcf3b52b2` generated `R$ 226,987.93` across `1,124` delivered orders (among sellers with ≥ 100 delivered orders, `53243585a1d6dc2643021fd1853d8905` led average revenue per order at `R$ 626.27`).
- **Payments:** Credit card accounted for `R$ 12,542,084.19` of `R$ 15,422,461.77` delivered payment value (`boleto`: `R$ 2,869,361.27`, `voucher`: `R$ 379,436.87`, `debit_card`: `R$ 217,989.79`).
- **Delivery & Reviews:** Across `96,470` valid delivery records, average delivery time was `12.56` days with `88,644` on-time (`91.89%`) and `7,826` late deliveries; `57,328` of `99,224` reviews were 5-star (average score `4.09`).

---

## Project Structure

```text
InsightIQ/
├── .env.example
├── requirements.txt
├── data/
│   ├── raw/                                     # Source Olist CSVs (excluded from Git)
│   └── processed/                               # Derived outputs (excluded from Git)
├── notebooks/
│   └── 01_exploratory_data_analysis.ipynb
├── powerbi/
│   ├── INSIGHTIQ.pbix                           # Original Phase 3 baseline PBIX
│   ├── InsightIQ 2.0.pbip                       # InsightIQ 2.0 Power BI Project
│   ├── InsightIQ 2.0.Report/                    # 3-page PBIR dashboard definition
│   ├── InsightIQ 2.0.SemanticModel/             # TMDL model & 39 DAX measures
│   ├── documentation/power_bi_manual_steps.md
│   ├── model/                                   # star_schema_spec.json & dax_measures.dax
│   ├── queries/                                 # Modular Power Query M scripts (.pq)
│   ├── screenshots/                             # Dashboard PNG captures
│   └── validation/
├── python/
│   └── test_db_connection.py
├── reports/
│   ├── phase1.md
│   ├── phase_2_analysis.md
│   ├── insightiq_2_recovery_report.md
│   ├── powerbi_model_documentation.md
│   ├── powerbi_dax_dictionary.md
│   └── powerbi_validation_report.md
└── sql/
    ├── 01_revenue_analysis.sql
    ├── 02_customer_analysis.sql
    ├── 03_product_analysis.sql
    ├── 04_seller_analysis.sql
    ├── 05_payment_analysis.sql
    ├── 06_delivery_analysis.sql
    ├── 07_review_analysis.sql
    ├── 08_advanced_sql.sql
    ├── 09_business_summary.sql
    └── phase_3_data_quality_checks.sql
```

---

## Setup & Execution Instructions

### 1. Python Environment

```powershell
python -m venv .venv
.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
```

### 2. PostgreSQL Configuration (via `.env.example`)

Copy [`.env.example`](.env.example) to a local `.env` file (excluded from Git via [`.gitignore`](.gitignore)) and set your local PostgreSQL 19 password:

```ini
DB_HOST=localhost
DB_PORT=5433
DB_NAME=insightiq
DB_USER=postgres
DB_PASSWORD=
```

Never commit `.env` or hardcode database passwords in scripts or reports.

### 3. Verify Database & Run SQL / Python Analytics

```powershell
# Test PostgreSQL 19 connectivity
python python\test_db_connection.py

# Launch Jupyter Notebook EDA
jupyter notebook notebooks\01_exploratory_data_analysis.ipynb
```

Run `sql/01_revenue_analysis.sql` through `sql/09_business_summary.sql` for business metrics, and `sql/phase_3_data_quality_checks.sql` for key, null, orphan, and star-schema non-inflation checks.

### 4. Power BI Desktop (`InsightIQ 2.0`)

1. Ensure PostgreSQL 19 is running on `localhost:5433`.
2. Open [`powerbi/InsightIQ 2.0.pbip`](powerbi/InsightIQ%202.0.pbip) (or the refreshed [`powerbi/InsightIQ 2.0.pbix.pbip`](powerbi/InsightIQ%202.0.pbix.pbip) project) in Power BI Desktop.
3. Enter local `postgres` credentials if prompted, click **Home -> Refresh**, and use **File -> Save As -> Power BI files (\*.pbix)** to export a standalone `.pbix` file.

---

## Reports & Documentation

- [Phase 1: Data Foundation & Validation](reports/phase1.md)
- [Phase 2: SQL & Python Analysis Report](reports/phase_2_analysis.md)
- [InsightIQ 2.0 Recovery Report](reports/insightiq_2_recovery_report.md)
- [Power BI Model Documentation](reports/powerbi_model_documentation.md)
- [Power BI DAX Dictionary](reports/powerbi_dax_dictionary.md)
- [Power BI Validation Report](reports/powerbi_validation_report.md)
- [Power BI Desktop Manual Steps](powerbi/documentation/power_bi_manual_steps.md)
