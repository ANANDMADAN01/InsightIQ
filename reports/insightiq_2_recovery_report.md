# InsightIQ 2.0 — Project Recovery Report

**Recovery Inspection Time:** 2026-12-16  
**Project Directory:** `D:\projects\InsightIQ`  
**Original PBIX Inspected:** `D:\projects\InsightIQ\powerbi\INSIGHTIQ.pbix` (`32,322,601` bytes, modified `2026-12-16 21:19:14`)  
**Verified Backup Created:** `D:\projects\InsightIQ_Backup_PowerBI\powerbi\INSIGHTIQ.pbix` (SHA-256 verified match)

---

## 1. Work Already Completed (and Verified)

- **Phase 1 (Data Foundation):** PostgreSQL 19 (`localhost:5433`, `insightiq`) populated with all 9 Olist tables; `reports/phase1.md` and `python/test_db_connection.py` committed (`2026-12-13`, commit `9814154`).
- **Phase 2 (SQL & Python Analytics):** `sql/01_revenue_analysis.sql` through `sql/09_business_summary.sql`, `notebooks/01_exploratory_data_analysis.ipynb`, and `reports/phase_2_analysis.md` committed (`2026-12-13`).
- **Power BI Live Import (`INSIGHTIQ.pbix`):**
  - Connected to PostgreSQL 19 (`localhost:5433`, `insightiq`) in **Import** mode.
  - Imported all 7 core tables (`customers`: `99,441`, `orders`: `99,441`, `order_items`: `112,650`, `order_payments`: `103,886`, `order_reviews`: `99,224`, `products`: `32,951`, `sellers`: `3,095`).
  - Removed nested navigation columns (`public.*`) in `sellers`, `products`, `orders`, `order_reviews`, and `order_payments`.
  - Created 2 initial DAX measures (`orders[Total Orders] = DISTINCTCOUNT(orders[order_id])`, `order_items[Total Revenue] = SUM(order_items[price])`).
  - Built 1 PBIR report page (`ec98c381954af030892c`, `report page`) containing 1 `cardVisual` bound to `order_items[Total Revenue]`.

---

## 2. Work Completed and Tested

- All Phase 1 and Phase 2 deliverables (SQL scripts `01`–`09`, EDA notebook, `.env` connection test).
- All 7 table data loads inside `INSIGHTIQ.pbix`, verified directly against the running Power BI Desktop Analysis Services instance (`msmdsrv`, `localhost:64615`) with exact row-count parity vs. PostgreSQL 19.
- 4 working 1-to-many (`*:1`, `OneDirection`) relationships inside `INSIGHTIQ.pbix`:
  - `order_payments[order_id] -> orders[order_id]`
  - `order_reviews[order_id] -> orders[order_id]`
  - `order_items[product_id] -> products[product_id]`
  - `order_items[seller_id] -> sellers[seller_id]`

---

## 3. Files Generated Earlier But Found Empty (0 Bytes)

Inspection of the workspace at `2026-12-16 11:50:35–11:50:36` revealed that the following Phase 3 files from an earlier run existed on disk as **0-byte empty files** (`Length = 0`):

- `sql/phase_3_data_quality_checks.sql` (0 bytes)
- `powerbi/queries/*.pq` (all 11 files, 0 bytes)
- `powerbi/model/InsightIQ.pbip`, `dax_measures.dax`, `star_schema_spec.json`, `InsightIQ.Report/*`, `InsightIQ.SemanticModel/*` (all 0 bytes)
- `powerbi/documentation/power_bi_manual_steps.md` (0 bytes)
- `powerbi/validation/phase_3_powerbi_validation_checklist.md` (0 bytes)
- `reports/phase_3_data_quality.md`, `phase_3_power_query.md`, `phase_3_data_model.md`, `phase_3_execution_report.md` (all 0 bytes)
- `README.md` (`4,931` bytes) remained at its Phase 2 committed state.

*(Status: **Generated but not tested / Empty stubs requiring regeneration**.)*

---

## 4. Partially Completed Work & Defects Found in `INSIGHTIQ.pbix`

1. **`order_items[order_id]` Missing (Confirmed Critical Bug):**
   - Observed M partition in live `msmdsrv`:
     `Table.RemoveColumns(public_order_items,{"order_id", "public.orders", "public.products", "public.sellers"})`
   - Removing `"order_id"` broke the `order_items -> orders` relationship and prevents any order-date, order-status, or customer slicing of revenue.
2. **`customers` Query Cleanup Incomplete:**
   - M partition stops at `Source{[Schema="public",Item="customers"]}[Data]` without explicitly selecting/removing `public.orders`.
3. **`orders <-> customers` Relationship Misconfigured:**
   - Auto-created as `orders[customer_id] (One) -> customers[customer_id] (One)` with `BothDirections` cross-filtering instead of `orders[customer_id] (*) -> customers[customer_id] (1)` with `Single` (`OneDirection`) cross-filtering.
4. **No Dedicated Date Dimension:**
   - Model currently relies on 8 hidden `LocalDateTable_*` auto-date tables instead of a dedicated `Date` table (`dim_date`) with `USERELATIONSHIP` support and clean time-intelligence slicing.
5. **No `category_translation` Mapping:**
   - `products` currently exposes only Portuguese `product_category_name` (and leaves `610` `NULL`s and `2` unmapped categories unhandled).
6. **Incomplete DAX & Report Scope:**
   - `Total Revenue` sums all `order_items[price]` (`$13,591,643.70`) without filtering `order_status = "delivered"` (`R$ 13,221,498.11`) and uses `$` formatting instead of `R$` (or clarified business definition).
   - Only 1 visual exists on 1 page in the saved `INSIGHTIQ.pbix` (`cardVisual` for `Total Revenue`); `Total Orders` card, core KPIs, and Pages 1–3 are not yet built.

---

## 5. Tasks Not Started

- `D:\projects\InsightIQ\powerbi\InsightIQ 2.0.pbix` (not yet created).
- Full DAX measure suite (Core KPIs, Order, Customer, Product, Seller, Delivery, Time Intelligence).
- Three finished dashboard pages (Executive Overview, Product & Seller Analysis, Customer & Delivery Analysis).
- `reports/powerbi_validation_report.md`, `reports/powerbi_model_documentation.md`, `reports/powerbi_dax_dictionary.md`.
- Dashboard page screenshots in `D:\projects\InsightIQ\powerbi\screenshots\`.

---

## 6. Errors & Blockers

- **Technical Boundary for Direct `.pbix` Automation:** Power BI Desktop `2.160.1151.0` (`PBIDesktop.exe`, PID `4240`) is running, and its live Tabular engine (`msmdsrv`, `localhost:64615`) is reachable via `Microsoft.PowerBI.Tabular.dll` and `Microsoft.PowerBI.AdomdClient.dll`, **but** Power BI Desktop has no headless CLI to refresh/save `.pbix` files and this agent has no desktop GUI mouse/keyboard tool (`pyautogui`/`pywinauto`/`uiautomation` are not installed).
- **Mitigation Strategy:**
  1. Reuse and preserve the valid original `INSIGHTIQ.pbix` (already backed up at `D:\projects\InsightIQ_Backup_PowerBI`).
  2. Build a complete, natively openable **Power BI Project (`InsightIQ 2.0.pbip`)** in `D:\projects\InsightIQ\powerbi\` using Power BI Desktop's exact PBIR (`report/3.4.0`, `page/2.1.0`, `visualContainer/2.15.0`) + TMDL (`compat=1606`) formats observed directly inside `INSIGHTIQ.pbix` — including all fixed M queries, star-schema relationships, 30+ DAX measures, and all 3 formatted dashboard pages!
  3. Test whether opening `InsightIQ 2.0.pbip` in Power BI Desktop loads cleanly into `msmdsrv` and validate live queries if reachable, while clearly reporting any remaining manual GUI save/screenshot step if GUI automation is blocked.

---

## 7. Existing Working Artifacts Reused

- Original PostgreSQL 19 connection (`localhost:5433`, `insightiq`) and Phase 2 SQL benchmarks (`sql/01`–`09`, `reports/phase_2_analysis.md`).
- Valid Power BI Desktop `Fluent2-CY26SU11` PBIR schema (`2.15.0` / `3.4.0`) and `INSIGHTIQ.pbix` table schemas (`customers`, `orders`, `order_items`, `order_payments`, `order_reviews`, `products`, `sellers`).
- Existing `Total Revenue` and `Total Orders` measure concepts (refined cleanly into explicit delivered vs. all-order definitions).

---

## 8. Exact Next Task to Execute

1. Restore/complete `sql/phase_3_data_quality_checks.sql` and Power Query `.pq` scripts (`powerbi/queries/`) with `order_items[order_id]` restored.
2. Build the complete `InsightIQ 2.0.pbip` (TMDL Semantic Model + PBIR 3-Page Report) and `reports/powerbi_dax_dictionary.md`, `reports/powerbi_model_documentation.md`, and `reports/powerbi_validation_report.md`.
3. Test opening/refreshing `InsightIQ 2.0.pbip` via Power BI Desktop / `msmdsrv` and save `InsightIQ 2.0.pbix` if Desktop permits, or clearly report exact validation results and remaining manual GUI steps.
