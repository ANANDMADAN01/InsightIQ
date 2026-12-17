# InsightIQ 2.0 — Power BI DAX Dictionary

**Source Files:** `powerbi/model/dax_measures.dax`, `powerbi/InsightIQ 2.0.SemanticModel/definition/tables/*.tmdl`  
**Total Measures:** `39` (`35` in `_Measures`, `2` in `order_items`, `1` in `orders`, `1` in `customers`)

---

## 1. Core KPIs

| Measure | Table | Format | DAX Logic | Verified PostgreSQL Benchmark |
|---|---|---|---|---|
| `Total Revenue` | `order_items` | `"R$" #,0.00` | `CALCULATE(SUM(order_items[price]), orders[order_status] = "delivered")` | `R$ 13,221,498.11` |
| `All-Order Item Revenue` | `order_items` | `"R$" #,0.00` | `SUM(order_items[price])` (matches original `INSIGHTIQ.pbix` card) | `R$ 13,591,643.70` |
| `Total Orders` | `orders` | `#,0` | `DISTINCTCOUNT(orders[order_id])` (reused from `INSIGHTIQ.pbix`) | `99,441` |
| `Total Customers` | `customers` | `#,0` | `DISTINCTCOUNT(customers[customer_unique_id])` | `96,096` |
| `Average Order Value` | `_Measures` | `"R$" #,0.00` | `DIVIDE([Total Revenue], [Delivered Orders])` | `R$ 137.04` |
| `Total Freight` | `_Measures` | `"R$" #,0.00` | `CALCULATE(SUM(order_items[freight_value]), orders[order_status] = "delivered")` | `R$ 2,198,275.64` |
| `Average Review Score` | `_Measures` | `0.00` | `AVERAGE(order_reviews[review_score])` | `4.09` (`4.0864`) |

---

## 2. Order & Payment Analysis

| Measure | Table | Format | DAX Logic | Verified PostgreSQL Benchmark |
|---|---|---|---|---|
| `Delivered Orders` | `_Measures` | `#,0` | `CALCULATE(DISTINCTCOUNT(orders[order_id]), orders[order_status] = "delivered")` | `96,478` |
| `Cancelled Orders` | `_Measures` | `#,0` | `CALCULATE(DISTINCTCOUNT(orders[order_id]), orders[order_status] = "canceled")` | `625` |
| `Cancellation Rate` | `_Measures` | `0.00%` | `DIVIDE([Cancelled Orders], [Total Orders])` | `0.63%` |
| `Total Order Items` | `_Measures` | `#,0` | `CALCULATE(COUNTROWS(order_items), orders[order_status] = "delivered")` | `110,197` |
| `Average Items per Order` | `_Measures` | `0.00` | `DIVIDE([Total Order Items], CALCULATE(DISTINCTCOUNT(order_items[order_id]), orders[order_status] = "delivered"))` | `1.14` |
| `Total Payment Value` | `_Measures` | `"R$" #,0.00` | `CALCULATE(SUM(order_payments[payment_value]), orders[order_status] = "delivered")` | `R$ 15,422,461.77` |

---

## 3. Customer Analysis

| Measure | Table | Format | DAX Logic | Verified PostgreSQL Benchmark |
|---|---|---|---|---|
| `Repeat Customers` | `_Measures` | `#,0` | `COUNTROWS(FILTER(VALUES(customers[customer_unique_id]), CALCULATE(DISTINCTCOUNT(orders[order_id])) > 1))` | `2,997` |
| `One-Time Customers` | `_Measures` | `#,0` | `COUNTROWS(FILTER(VALUES(customers[customer_unique_id]), CALCULATE(DISTINCTCOUNT(orders[order_id])) = 1))` | `93,099` |
| `Repeat Purchase Rate` | `_Measures` | `0.00%` | `DIVIDE([Repeat Customers], [Total Customers])` | `3.12%` |
| `Orders per Customer` | `_Measures` | `0.000` | `DIVIDE([Total Orders], [Total Customers])` | `1.035` |

---

## 4. Product & Seller Analysis

| Measure | Table | Format | DAX Logic | Verified PostgreSQL Benchmark |
|---|---|---|---|---|
| `Total Products Sold` | `_Measures` | `#,0` | `[Total Order Items]` | `110,197` |
| `Distinct Products Sold` | `_Measures` | `#,0` | `CALCULATE(DISTINCTCOUNT(order_items[product_id]), orders[order_status] = "delivered")` | — |
| `Total Catalog Products` | `_Measures` | `#,0` | `DISTINCTCOUNT(products[product_id])` | `32,951` |
| `Freight Share of Gross Value` | `_Measures` | `0.00%` | `DIVIDE([Total Freight], [Total Revenue] + [Total Freight])` | `14.26%` |
| `Total Sellers` | `_Measures` | `#,0` | `DISTINCTCOUNT(sellers[seller_id])` | `3,095` |
| `Active Sellers` | `_Measures` | `#,0` | `CALCULATE(DISTINCTCOUNT(order_items[seller_id]), orders[order_status] = "delivered")` | — |
| `Seller Revenue per Order` | `_Measures` | `"R$" #,0.00` | `DIVIDE([Total Revenue], CALCULATE(DISTINCTCOUNT(order_items[order_id]), orders[order_status] = "delivered"))` | Top 100+ seller: `R$ 626.27` |

---

## 5. Delivery & Review Analysis

| Measure | Table | Format | DAX Logic | Verified PostgreSQL Benchmark |
|---|---|---|---|---|
| `Valid Delivery Orders` | `_Measures` | `#,0` | `CALCULATE(COUNTROWS(orders), orders[order_status] = "delivered", NOT ISBLANK(orders[order_purchase_timestamp]), NOT ISBLANK(orders[order_delivered_customer_date]), NOT ISBLANK(orders[order_estimated_delivery_date]))` | `96,470` |
| `Average Delivery Time (Days)` | `_Measures` | `0.00` | `CALCULATE(AVERAGEX(FILTER(orders, orders[order_status] = "delivered" && NOT ISBLANK(orders[order_purchase_timestamp]) && NOT ISBLANK(orders[order_delivered_customer_date])), DATEDIFF(orders[order_purchase_timestamp], orders[order_delivered_customer_date], SECOND) / 86400.0))` | `12.56` |
| `Average Estimated Delivery (Days)` | `_Measures` | `0.00` | Same pattern using `order_estimated_delivery_date` | `23.74` |
| `Delivery vs Estimated (Days)` | `_Measures` | `0.00` | `[Average Delivery Time (Days)] - [Average Estimated Delivery (Days)]` | `-11.18` |
| `On-Time Delivery Orders` | `_Measures` | `#,0` | `Valid Delivery Orders` where `order_delivered_customer_date <= order_estimated_delivery_date` | `88,644` |
| `Late Delivery Orders` | `_Measures` | `#,0` | `[Valid Delivery Orders] - [On-Time Delivery Orders]` | `7,826` |
| `On-Time Delivery Rate` | `_Measures` | `0.00%` | `DIVIDE([On-Time Delivery Orders], [Valid Delivery Orders])` | `91.89%` |
| `Total Reviews` | `_Measures` | `#,0` | `COUNTROWS(order_reviews)` | `99,224` |
| `Five Star Reviews` | `_Measures` | `#,0` | `CALCULATE(COUNTROWS(order_reviews), order_reviews[review_score] = 5)` | `57,328` |
| `Five Star Review Share` | `_Measures` | `0.00%` | `DIVIDE([Five Star Reviews], [Total Reviews])` | `57.78%` |

---

## 6. Time Intelligence

| Measure | Table | Format | DAX Logic | Notes |
|---|---|---|---|---|
| `Monthly Revenue` | `_Measures` | `"R$" #,0.00` | `[Total Revenue]` | Evaluated over `dim_date[year_month]`; Nov 2017 = `R$ 987,765.37` |
| `Monthly Orders` | `_Measures` | `#,0` | `[Delivered Orders]` | Evaluated over `dim_date[year_month]`; Nov 2017 = `7,289` |
| `Previous Month Revenue` | `_Measures` | `"R$" #,0.00` | `CALCULATE([Total Revenue], DATEADD(dim_date[date], -1, MONTH))` | Uses active `orders[order_purchase_date] -> dim_date[date]` |
| `MoM Revenue Growth %` | `_Measures` | `0.00%` | `VAR CurrRev = [Total Revenue] VAR PrevRev = [Previous Month Revenue] RETURN IF(NOT ISBLANK(CurrRev) && NOT ISBLANK(PrevRev) && PrevRev > 0, DIVIDE(CurrRev - PrevRev, PrevRev))` | Guarded against zero/blank prior month |
| `YoY Revenue Growth %` | `_Measures` | `0.00%` | `VAR CurrRev = [Total Revenue] VAR PrevYearRev = CALCULATE([Total Revenue], SAMEPERIODLASTYEAR(dim_date[date])) RETURN IF(NOT ISBLANK(CurrRev) && NOT ISBLANK(PrevYearRev) && PrevYearRev > 0, DIVIDE(CurrRev - PrevYearRev, PrevYearRev))` | Meaningful only for overlapping months (`2017-01`..`2018-08`) |
