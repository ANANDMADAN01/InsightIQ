-- =====================================================
-- InsightIQ | Phase 2
-- Analysis 04: Seller Analysis
--
-- Business Question:
-- Which sellers lead in revenue, average revenue per order,
-- and order count?
--
-- Metric Definitions:
-- - Total revenue: sum of delivered order_items.price.
-- - Average revenue per order: seller revenue / distinct orders.
-- - Order count: distinct orders handled by the seller.
-- =====================================================

WITH seller_metrics AS (
    SELECT
        oi.seller_id,
        COUNT(DISTINCT oi.order_id) AS total_orders,
        COUNT(*) AS total_items,
        SUM(oi.price) AS total_revenue
    FROM order_items AS oi
    INNER JOIN orders AS o
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY oi.seller_id
)

SELECT
    seller_id,
    total_orders,
    total_items,
    ROUND(total_revenue::numeric, 2) AS total_revenue,
    ROUND(
        (total_revenue / total_orders)::numeric,
        2
    ) AS average_revenue_per_order
FROM seller_metrics
ORDER BY total_revenue DESC, seller_id
LIMIT 10;


-- =====================================================
-- Highest average revenue per order
--
-- A minimum of 100 delivered orders prevents one-order
-- sellers from dominating this average-revenue metric.
-- =====================================================

WITH seller_metrics AS (
    SELECT
        oi.seller_id,
        COUNT(DISTINCT oi.order_id) AS total_orders,
        SUM(oi.price) AS total_revenue
    FROM order_items AS oi
    INNER JOIN orders AS o
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY oi.seller_id
    HAVING COUNT(DISTINCT oi.order_id) >= 100
)

SELECT
    seller_id,
    total_orders,
    ROUND(total_revenue::numeric, 2) AS total_revenue,
    ROUND(
        (total_revenue / total_orders)::numeric,
        2
    ) AS average_revenue_per_order
FROM seller_metrics
ORDER BY average_revenue_per_order DESC, seller_id
LIMIT 10;


-- =====================================================
-- Highest order count
-- =====================================================

WITH seller_metrics AS (
    SELECT
        oi.seller_id,
        COUNT(DISTINCT oi.order_id) AS total_orders,
        SUM(oi.price) AS total_revenue
    FROM order_items AS oi
    INNER JOIN orders AS o
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY oi.seller_id
)

SELECT
    seller_id,
    total_orders,
    ROUND(total_revenue::numeric, 2) AS total_revenue
FROM seller_metrics
ORDER BY total_orders DESC, seller_id
LIMIT 10;
