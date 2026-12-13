# InsightIQ — Phase 2 Analysis Report

**Project:** Brazilian Olist e-commerce analytics
**Phase:** SQL analytics and Python exploratory data analysis
**Database:** PostgreSQL 19, `insightiq`, port `5433`

## Executive Summary

Phase 2 analyses delivered-order sales, customer behaviour, product categories, seller performance, payments, delivery performance and review scores. The SQL results are the source of truth. Python EDA recalculates the findings where practical.

The verified results show:

- November 2017 had 7,289 delivered orders and R$987,765.37 in product revenue.
- Freight was R$165,598.83 and remains separate from product revenue.
- Of 96,096 unique customers, 93,099 placed one order and 2,997 placed repeat orders.
- `health_beauty` was the highest-revenue category at R$1,233,131.72.
- Seller `4869f7a5dfa277a7dca6462dcf3b52b2` led in delivered-order product revenue.
- Credit cards contributed the largest payment value.
- 88,644 of 96,470 valid delivery records were on time.
- 57,328 reviews were five-star reviews.

## Project and Dataset Overview

The project uses the Brazilian Olist dataset. The database contains nine public tables:

| Table | Approximate rows |
|---|---:|
| customers | 99,441 |
| orders | 99,441 |
| products | 32,951 |
| sellers | 3,095 |
| order_items | 112,650 |
| order_payments | 103,886 |
| order_reviews | 99,224 |
| geolocation | 1,000,163 |
| category_translation | 71 |

Raw tables are preserved. Missing timestamps remain null, and no rows are deleted for presentation purposes.

## Revenue Analysis

### Observed facts

- November 2017 delivered orders: **7,289**
- November 2017 product revenue: **R$987,765.37**
- November 2017 freight: **R$165,598.83**

Product revenue is the sum of `order_items.price` for delivered orders. Freight is the sum of `order_items.freight_value` and is reported separately.

### Interpretation

November 2017 was the highest observed monthly product-revenue month in the available delivered-order data. This is a descriptive result and does not by itself explain the cause of the peak.

## Customer Behaviour

### Observed facts

- Unique customers: **96,096**
- One-time customers: **93,099**
- Repeat customers: **2,997**

Customer-level identity uses `customer_unique_id`. `customer_id` identifies the customer associated with an order and is not used as the customer identity for repeat-purchase analysis.

### Interpretation

Repeat customers represent approximately 3.12% of unique customers. The dataset therefore shows a large one-time customer population, but this does not establish why customers do not return.

## Product Category Analysis

### Observed facts

| Category | Product revenue |
|---|---:|
| health_beauty | R$1,233,131.72 |
| watches_gifts | R$1,166,176.98 |
| bed_bath_table | R$1,023,434.76 |

The SQL uses the English category translation when available and falls back to the Portuguese category name, then `Unknown`.

### Interpretation

Health & Beauty was the highest-revenue category. Revenue is a sales-value measure, not a profit measure.

## Seller Performance

### Observed facts

Highest-revenue seller:

- Seller ID: `4869f7a5dfa277a7dca6462dcf3b52b2`
- Product revenue: R$226,987.93
- Delivered orders: 1,124

The SQL also calculates average revenue per order separately from total revenue.

### Seller average threshold

A raw average across every seller is unstable because sellers with only one order can have a very high average. A one-order seller can show R$6,735 average revenue per order, but that does not represent a stable seller comparison.

For a defensible threshold, the analysis requires at least **100 delivered orders**. Under that threshold:

- Seller `53243585a1d6dc2643021fd1853d8905`
- Delivered orders: 348
- Average revenue per order: R$626.27

The threshold is an analysis assumption, not a universal rule. The report does not present this seller as the unconditional highest average across all sellers.

### Interpretation

The highest-revenue seller is not necessarily the seller with the highest order count. Revenue and order-count rankings are separate metrics.

## Payment Analysis

### Observed facts

| Payment method | Payment value |
|---|---:|
| Credit card | R$12,542,084.19 |
| Boleto | R$2,869,361.27 |
| Voucher | R$379,436.87 |
| Debit card | R$217,989.79 |

The payment table contains payment records, not only distinct orders. One order can contain multiple payment records.

### Interpretation

Credit cards dominate payment value. Payment value is not profit and does not account for fees, refunds or costs.

## Delivery Performance

### Observed facts

- Valid delivery records: **96,470**
- Average delivery time: **12.56 days**
- On-time: **88,644**
- Late: **7,826**

A valid record has purchase, delivered-customer and estimated-delivery timestamps. On-time means the delivered-customer timestamp is on or before the estimated timestamp.

### Interpretation

Approximately 8.11% of valid delivered records were late. This result is descriptive and does not prove the cause of delay.

## Review Analysis

### Observed facts

| Review score | Count |
|---|---:|
| 5 | 57,328 |
| 4 | 19,142 |
| 3 | 8,179 |
| 2 | 3,151 |
| 1 | 11,424 |

The composite key `(review_id, order_id)` has no duplicate groups in the verified SQL check.

### Interpretation

Five-star reviews are the largest score group. Review sentiment should not be treated as proof of delivery causality without additional analysis.

## Key Business Insights

1. **Revenue:** November 2017 was the strongest observed month in the verified monthly revenue results.
2. **Customer behaviour:** Repeat purchase is uncommon in the available customer population.
3. **Products:** Health & Beauty led category revenue.
4. **Sellers:** Revenue, average revenue per order and order count answer different business questions.
5. **Payments:** Credit cards contributed the largest payment value.
6. **Delivery:** Most valid deliveries were on time, but 7,826 arrived late.
7. **Reviews:** Five-star reviews were the largest score group.

## Business Recommendations

1. Investigate November 2017 demand drivers and campaign effects before assuming sustained growth.
2. Build a repeat-purchase programme focused on customers after their first order.
3. Review category-level inventory and promotion performance, while tracking margin separately.
4. Monitor seller performance using both revenue and an order-count threshold to avoid one-order outliers.
5. Continue monitoring late deliveries and compare delay patterns by carrier, state and order period.
6. Analyse review scores alongside delivery timing, but do not infer causality from descriptive counts alone.

## Limitations and Assumptions

- Revenue is product price only; freight, discounts, refunds, fees and profit are outside this definition.
- Delivered-order status is used for sales and seller calculations.
- Partial months at the beginning or end of the available period should not be compared as full-month performance.
- Delivery analysis excludes records missing required timestamps.
- Payment value is not platform profit.
- The 100-order seller threshold is an analytical stability assumption.
- The analysis is descriptive and does not establish causality.

## SQL and Python Validation Methodology

The SQL files are the source of truth. Python EDA:

1. Loads tables through SQLAlchemy using `.env`.
2. Uses distinct-order counts where required.
3. Uses `customer_unique_id` for customer identity.
4. Filters delivered orders before revenue and seller calculations.
5. Keeps freight separate from product revenue.
6. Uses `COALESCE` for category translation fallback.
7. Preserves null timestamps.
8. Compares Python values with verified SQL values.

The notebook reports differences rather than forcing expected values.
