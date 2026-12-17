# InsightIQ 2.0 — Power BI Validation Report

**PostgreSQL Source:** PostgreSQL 19 (`localhost:5433`, `insightiq`, schema `public`)  
**Existing Live PBIX Inspected:** `D:\projects\InsightIQ\powerbi\INSIGHTIQ.pbix` (via live `msmdsrv` on `localhost:64615`)  
**Target PBIP / PBIX:** `D:\projects\InsightIQ\powerbi\InsightIQ 2.0.pbip` / `D:\projects\InsightIQ\powerbi\InsightIQ 2.0.pbix`

---

## 1. Honest Verification Scope

- **PostgreSQL 19 Source Queries:** **Completed and tested** (executed directly against `localhost:5433`).
- **`INSIGHTIQ.pbix` Live Model Inspection:** **Completed and tested** (row counts and M/DAX/relationship audit verified directly against live `msmdsrv` on `localhost:64615`).
- **`InsightIQ 2.0.pbip` (TMDL + PBIR) Structural Validation:** **Completed and tested** (`TmdlSerializer` deserialized `9` tables, `9` relationships, `2` expressions, `39` measures cleanly; PBIR check verified `3` pages and `36` visuals with `0` missing symbol references).
- **`InsightIQ 2.0.pbix` Refresh & Interactive Visual Testing:** **Pending** (Power BI Desktop GUI refresh and `.pbix` save could not be executed automatically without GUI automation; `Power BI value` below reflects `INSIGHTIQ.pbix` where live-verified and **Pending refresh** for `InsightIQ 2.0`).

---

## 2. Table Row Count Validation (`INSIGHTIQ.pbix` Live vs. PostgreSQL 19)

| Table | PostgreSQL Value | `INSIGHTIQ.pbix` Live Value | Difference | Pass/Fail | Explanation |
|---|---:|---:|---:|---|---|
| `customers` | 99,441 | 99,441 | 0 | **PASS** | Exact parity verified in `msmdsrv` |
| `orders` | 99,441 | 99,441 | 0 | **PASS** | Exact parity verified in `msmdsrv` |
| `order_items` | 112,650 | 112,650 | 0 | **PASS (Schema Defect)** | Row count matches, but `order_id` column was stripped in `INSIGHTIQ.pbix`; restored in `InsightIQ 2.0.pbip` |
| `order_payments` | 103,886 | 103,886 | 0 | **PASS** | Exact parity verified in `msmdsrv` |
| `order_reviews` | 99,224 | 99,224 | 0 | **PASS** | Exact parity verified in `msmdsrv` |
| `products` | 32,951 | 32,951 | 0 | **PASS** | Exact parity verified in `msmdsrv` |
| `sellers` | 3,095 | 3,095 | 0 | **PASS** | Exact parity verified in `msmdsrv` |

---

## 3. KPI & Business Metric Benchmarks (PostgreSQL Ground Truth vs. Power BI)

| Metric | PostgreSQL Value | Power BI Value | Difference | Status | Explanation |
|---|---|---|---|---|---|
| `All-Order Item Revenue` | R$ 13,591,643.70 | ~\$13.59M (in `INSIGHTIQ.pbix`) | ~0 (currency symbol differs) | **PASS (in 1.0)** / **Pending refresh (2.0)** | Original `INSIGHTIQ.pbix` summed all `order_items[price]` without `delivered` filter |
| `Total Revenue` (Delivered) | R$ 13,221,498.11 | Pending `2.0` refresh | N/A | **Pending manual refresh** | `InsightIQ 2.0` filters `orders[order_status] = "delivered"` (requires restored `order_items[order_id]`) |
| `Total Orders` | 99,441 | ~99K (`DISTINCTCOUNT(orders[order_id])`) | 0 | **PASS** | Reused directly from `INSIGHTIQ.pbix` |
| `Delivered Orders` | 96,478 | Pending `2.0` refresh | N/A | **Pending manual refresh** | Verified in SQL (`orders[order_status] = "delivered"`) |
| `Cancelled Orders` | 625 | Pending `2.0` refresh | N/A | **Pending manual refresh** | Verified in SQL (`0.63%` cancellation rate) |
| `Total Customers` (Unique) | 96,096 | Pending `2.0` refresh | N/A | **Pending manual refresh** | Uses `DISTINCTCOUNT(customers[customer_unique_id])`, not `customer_id` (`99,441`) |
| `Repeat Customers` | 2,997 | Pending `2.0` refresh | N/A | **Pending manual refresh** | Customers with `> 1` distinct order across `customer_unique_id` |
| `Average Order Value` | R$ 137.04 | Pending `2.0` refresh | N/A | **Pending manual refresh** | `13,221,498.11 / 96,478 = 137.0416` |
| `Total Freight` (Delivered) | R$ 2,198,275.64 | Pending `2.0` refresh | N/A | **Pending manual refresh** | Kept strictly separate from product revenue |
| `Total Payment Value` (Delivered) | R$ 15,422,461.77 | Pending `2.0` refresh | N/A | **Pending manual refresh** | Computed on `order_payments`, never combined with `order_items[price]` |
| Top Category (`health_beauty`) | R$ 1,233,131.72 | Pending `2.0` refresh | N/A | **Pending manual refresh** | Followed by `watches_gifts` (`1,166,176.98`) and `bed_bath_table` (`1,023,434.76`) |
| Top Seller (`4869f7a5dfa277a7dca6462dcf3b52b2`) | R$ 226,987.93 (`1,124` orders) | Pending `2.0` refresh | N/A | **Pending manual refresh** | Verified against SQL `04_seller_analysis.sql` |
| `Average Delivery Time (Days)` | 12.56 days (`96,470` valid) | Pending `2.0` refresh | N/A | **Pending manual refresh** | Excludes `8` delivered orders with `NULL` delivery timestamp |
| `On-Time Delivery Rate` | 91.89% (`88,644 / 96,470`) | Pending `2.0` refresh | N/A | **Pending manual refresh** | `order_delivered_customer_date <= order_estimated_delivery_date` |
| `Average Review Score` | 4.09 (`4.0864`, `99,224` reviews) | Pending `2.0` refresh | N/A | **Pending manual refresh** | `57,328` five-star reviews (`57.78%`) |
| Peak Month (`2017-11`) | R$ 987,765.37 (`7,289` orders) | Pending `2.0` refresh | N/A | **Pending manual refresh** | Matches Phase 2 SQL & Python EDA |

---

## 4. Remaining Manual Verification Steps

1. Open `D:\projects\InsightIQ\powerbi\InsightIQ 2.0.pbip` in Power BI Desktop.
2. Click **Refresh** (entering local PostgreSQL 19 credentials if prompted).
3. Confirm each KPI card and table on Pages 1–3 matches the **PostgreSQL Value** column above with zero Power Query or visual errors.
4. Save as `D:\projects\InsightIQ\powerbi\InsightIQ 2.0.pbix` and export screenshots of the 3 pages into `D:\projects\InsightIQ\powerbi\screenshots\`.
