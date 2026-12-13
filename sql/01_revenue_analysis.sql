-- =====================================================
-- InsightIQ | Phase 2
-- Analysis 01: Revenue Analysis
--
-- Business Question:
-- How does delivered-order product revenue change by month?
--
-- Revenue Definition:
-- Product revenue is the sum of order_items.price.
-- Freight is reported separately and is not included in revenue.
-- =====================================================

WITH delivered_order_items AS (
    SELECT
        o.order_id,
        o.order_purchase_timestamp,
        oi.price,
        oi.freight_value
    FROM orders AS o
    INNER JOIN order_items AS oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
)

SELECT
    DATE_TRUNC('month', order_purchase_timestamp) AS month,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(price)::numeric, 2) AS product_revenue,
    ROUND(SUM(freight_value)::numeric, 2) AS total_freight
FROM delivered_order_items
GROUP BY DATE_TRUNC('month', order_purchase_timestamp)
ORDER BY month;


-- =====================================================
-- Validation: November 2017
-- =====================================================

WITH november_2017 AS (
    SELECT
        o.order_id,
        oi.price,
        oi.freight_value
    FROM orders AS o
    INNER JOIN order_items AS oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp >= TIMESTAMP '2017-11-01'
      AND o.order_purchase_timestamp < TIMESTAMP '2017-12-01'
)

SELECT
    COUNT(DISTINCT order_id) AS november_orders,
    ROUND(SUM(price)::numeric, 2) AS november_product_revenue,
    ROUND(SUM(freight_value)::numeric, 2) AS november_freight
FROM november_2017;
