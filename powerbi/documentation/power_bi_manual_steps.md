# Power BI Desktop Manual Steps (InsightIQ 2.0 Completion)

The Power BI Project (`D:\projects\InsightIQ\powerbi\InsightIQ 2.0.pbip`) already includes:
- All 7 fixed Power Query M partitions (with `order_items[order_id]` restored and `customers` cleaned) plus `stg_category_translation` and `dim_date`
- All 9 corrected `1:*` single-direction relationships
- All 39 DAX measures across `_Measures`, `orders`, `order_items`, and `customers`
- All 3 PBIR dashboard pages (36 visuals total)

## Final Steps in Power BI Desktop GUI

1. Open Power BI Desktop (`2.160.1151.0` or newer) -> **File -> Open report -> Browse reports**.
2. Select `D:\projects\InsightIQ\powerbi\InsightIQ 2.0.pbip`.
3. When prompted for PostgreSQL credentials (`localhost:5433`, database `insightiq`):
   - Choose **Database** authentication and enter your local `postgres` credentials.
   - Set Privacy Level to **Organizational** (or **Private**).
4. Click **Home -> Refresh** to import all 8 loaded tables and evaluate `products` + `category_translation` merge.
5. In **Model view**, verify `dim_date` is marked as the Date Table on `date`.
6. Review Pages 1–3 (`Executive Overview`, `Product & Seller Analysis`, `Customer & Delivery Analysis`), test slicers/cross-filtering, and verify KPI values against `reports/powerbi_validation_report.md`.
7. Click **File -> Save As -> Power BI file (*.pbix)** and save as:
   `D:\projects\InsightIQ\powerbi\InsightIQ 2.0.pbix`
   *(Do not overwrite `INSIGHTIQ.pbix`; keep the original intact.)*
8. Export or capture screenshots of all 3 pages into `D:\projects\InsightIQ\powerbi\screenshots\`.
