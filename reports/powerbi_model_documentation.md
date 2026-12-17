# InsightIQ 2.0 — Power BI Model Documentation

**Model Name:** `InsightIQ 2.0` (`powerbi/InsightIQ 2.0.pbip`, `powerbi/InsightIQ 2.0.SemanticModel/`)  
**Target PBIX Output:** `D:\projects\InsightIQ\powerbi\InsightIQ 2.0.pbix`  
**Original Preserved PBIX:** `D:\projects\InsightIQ\powerbi\INSIGHTIQ.pbix` (backed up at `D:\projects\InsightIQ_Backup_PowerBI\powerbi\INSIGHTIQ.pbix`)  
**Source Database:** PostgreSQL 19 (`localhost:5433`, database `insightiq`, schema `public`, Import mode)

---

## 1. Architecture Overview (Conformed Order-Hub Star Schema)

Olist contains three separate transactional grains beneath an order (`order_items`, `order_payments`, and `order_reviews`). Flattening them into a single table produces Cartesian multiplication (**+R$ 592,330.60** product revenue inflation and **+R$ 4,353,698.67** payment inflation on delivered orders).

`InsightIQ 2.0` uses `orders` as the conformed order hub connected via **1-to-many (`1:*`), single cross-filter direction** relationships to the three fact tables, eliminating row multiplication and ambiguous filter paths.

### Excluded & Merged Reference Tables
- **`geolocation` (1,000,163 rows) — Excluded:** Contains `261,831` exact duplicates and multiple coordinates per ZIP prefix while omitting `157` customer ZIPs and `7` seller ZIPs. State/city attributes on `customers` and `sellers` provide clean geographic slicing without M:M inflation.
- **`category_translation` (71 rows) — Merged via Staging (`stg_category_translation`, load disabled):** Left Outer Joined onto `products` to produce `product_category_name_english` and `product_category_resolved` (`English -> Portuguese -> "Unknown"` fallback), preserving `pc_gamer` (3 products), `portateis_cozinha_e_preparadores_de_alimentos` (10 products), and `610` `NULL`-category products.

---

## 2. Table Descriptions & Grains

| Table | Role | Source | Grain | Primary Key | Row Count |
|---|---|---|---|---|---:|
| `customers` | Dimension | `public.customers` | 1 row per order-level `customer_id` (`96,096` distinct `customer_unique_id`) | `customer_id` | 99,441 |
| `orders` | Conformed Order Hub | `public.orders` | 1 row per `order_id` | `order_id` | 99,441 |
| `products` | Dimension | `public.products` + `category_translation` | 1 row per `product_id` | `product_id` | 32,951 |
| `sellers` | Dimension | `public.sellers` | 1 row per `seller_id` | `seller_id` | 3,095 |
| `dim_date` | Date Dimension | M Calendar (`2016-09-01`..`2018-12-31`) | 1 row per calendar date | `date` | 852 |
| `order_items` | Fact | `public.order_items` | 1 row per `(order_id, order_item_id)` | `(order_id, order_item_id)` | 112,650 |
| `order_payments` | Fact | `public.order_payments` | 1 row per `(order_id, payment_sequential)` | `(order_id, payment_sequential)` | 103,886 |
| `order_reviews` | Fact | `public.order_reviews` | 1 row per `(review_id, order_id)` | `(review_id, order_id)` | 99,224 |
| `_Measures` | Measures Table | Blank M placeholder | N/A (holds centralized DAX measures) | N/A | 0 |

---

## 3. Power Query Fixes Applied vs. `INSIGHTIQ.pbix`

1. **Restored `order_items[order_id]`:** `INSIGHTIQ.pbix` mistakenly removed `"order_id"` (`Table.RemoveColumns(public_order_items,{"order_id", "public.orders", "public.products", "public.sellers"})`), breaking the `order_items -> orders` relationship. `InsightIQ 2.0` uses `Table.SelectColumns` to keep all 7 columns (`order_id`, `order_item_id`, `product_id`, `seller_id`, `shipping_limit_date`, `price`, `freight_value`).
2. **Cleaned `customers` Navigation Column:** Added `Table.SelectColumns` on `customers` to drop `public.orders` and enforce `Text` on `customer_zip_code_prefix` (`23,995` leading-zero ZIPs preserved).
3. **Added Date Columns on `orders`:** Added `order_purchase_date`, `order_delivered_date`, and `order_estimated_date` (`type date`) for clean `dim_date` joins while preserving all legitimate `NULL` timestamps (`160` approved, `1,783` carrier, `2,965` customer delivery).
4. **Cleaned `order_reviews` Whitespace Safely:** Applied `fn_clean_text` to trim outer whitespace and convert whitespace-only strings (`2` titles, `27` messages) to `null` while preserving `3,852` embedded newlines and all `99,224` rows.
5. **Disabled Auto Date/Time Local Tables:** Replaced 8 hidden `LocalDateTable_*` hierarchies with one explicit `dim_date` table (`2016-09-01` to `2018-12-31`).

---

## 4. Relationships

| From (`*`) | To (`1`) | Cardinality | Filter Direction | Active | Notes |
|---|---|---|---|---|---|
| `orders[customer_id]` | `customers[customer_id]` | `*:1` | Single (`customers -> orders`) | Yes | Fixes `INSIGHTIQ.pbix` auto-detected `1:1 BothDirections` |
| `orders[order_purchase_date]` | `dim_date[date]` | `*:1` | Single (`dim_date -> orders`) | Yes | Primary reporting timeline |
| `orders[order_delivered_date]` | `dim_date[date]` | `*:1` | Single (`dim_date -> orders`) | **No** | Use with `USERELATIONSHIP` when needed |
| `orders[order_estimated_date]` | `dim_date[date]` | `*:1` | Single (`dim_date -> orders`) | **No** | Use with `USERELATIONSHIP` when needed |
| `order_items[order_id]` | `orders[order_id]` | `*:1` | Single (`orders -> order_items`) | Yes | Restored by keeping `order_items[order_id]` |
| `order_items[product_id]` | `products[product_id]` | `*:1` | Single (`products -> order_items`) | Yes | Item-grain product slicing |
| `order_items[seller_id]` | `sellers[seller_id]` | `*:1` | Single (`sellers -> order_items`) | Yes | Item-grain seller slicing |
| `order_payments[order_id]` | `orders[order_id]` | `*:1` | Single (`orders -> order_payments`) | Yes | Isolated from `order_items` |
| `order_reviews[order_id]` | `orders[order_id]` | `*:1` | Single (`orders -> order_reviews`) | Yes | Isolated from `order_items` |

---

## 5. Dashboard Pages (`InsightIQ 2.0.Report`)

1. **Page 1 — Executive Overview (`12` visuals):** Header + `Year` and `Order Status` slicers; 5 KPI cards (`Total Revenue`, `Total Orders`, `Total Customers`, `Average Order Value`, `Total Freight`); Monthly Delivered Revenue & Orders trend; Orders by Status; Revenue by Product Category; Geographic Distribution by Customer State.
2. **Page 2 — Product & Seller Analysis (`12` visuals):** Header + `Product Category` and `Seller State` slicers; 5 KPI cards (`Total Products Sold`, `Distinct Products Sold`, `Total Sellers`, `Freight Share %`, `Avg Seller Rev / Order`); Product Revenue vs Freight by Category; Top Sellers by Delivered Revenue; Top Products Performance table; Seller Performance Summary table.
3. **Page 3 — Customer & Delivery Analysis (`12` visuals):** Header + `Customer State` and `Year` slicers; 5 KPI cards (`Repeat Customers`, `Repeat Purchase Rate`, `Avg Delivery Days`, `On-Time Delivery Rate`, `Average Review Score`); Customer Distribution & Repeat Buyers by State; Review Score Distribution (`1`–`5`); Actual vs Estimated Delivery Time trend; Order Status & Delivery Breakdown table.

---

## 6. Key Assumptions, Limitations & Refresh Instructions

- **Revenue Definition:** Official `Total Revenue` measures `SUM(order_items[price])` for `orders[order_status] = "delivered"` (`R$ 13,221,498.11`), keeping freight separate (`R$ 2,198,275.64`) and keeping `All-Order Item Revenue` (`R$ 13,591,643.70`) as a secondary transparency measure matching `INSIGHTIQ.pbix`'s initial unfiltered card (`~$13.59M`).
- **Customer Identity:** `customers[customer_unique_id]` (`96,096`) identifies unique shoppers; `customers[customer_id]` (`99,441`) is the order-level join key.
- **Partial Boundary Months:** `2016-09` (1 order), `2016-12` (1 order), and `2018-09`/`2018-10` (0 delivered orders) have partial coverage and affect MoM/YoY boundary comparisons.
- **Refresh Instructions:** Ensure PostgreSQL 19 is running on `localhost:5433`, open `D:\projects\InsightIQ\powerbi\InsightIQ 2.0.pbip` in Power BI Desktop, enter local `postgres` credentials if prompted, click **Refresh**, verify `reports/powerbi_validation_report.md` checks, and save as `D:\projects\InsightIQ\powerbi\InsightIQ 2.0.pbix`.
