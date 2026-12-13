-- =====================================================
-- InsightIQ | Phase 2
-- Analysis 07: Advanced SQL
--
-- Business Questions:
-- 1. How does monthly revenue accumulate over time?
-- 2. How do sellers rank by revenue?
-- 3. How are customers segmented by purchase frequency?
-- 4. Which category leads each month?
--
-- This file demonstrates CTEs, window functions, RANK,
-- DENSE_RANK, CASE WHEN, subqueries and running totals.
-- =====================================================


-- =====================================================
-- 1. Monthly product revenue and running total
-- =====================================================

WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', o.order_purchase_timestamp) AS month,
        SUM(oi.price) AS product_revenue
    FROM orders AS o
    INNER JOIN order_items AS oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY DATE_TRUNC('month', o.order_purchase_timestamp)
)

SELECT
    month,
    ROUND(product_revenue::numeric, 2) AS product_revenue,
    ROUND(
        SUM(product_revenue) OVER (
            ORDER BY month
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        )::numeric,
        2
    ) AS running_product_revenue
FROM monthly_revenue
ORDER BY month;


-- =====================================================
-- 2. Seller revenue ranking with RANK and DENSE_RANK
-- =====================================================

WITH seller_revenue AS (
    SELECT
        oi.seller_id,
        COUNT(DISTINCT oi.order_id) AS total_orders,
        SUM(oi.price) AS total_revenue
    FROM order_items AS oi
    INNER JOIN orders AS o
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY oi.seller_id
),

ranked_sellers AS (
    SELECT
        seller_id,
        total_orders,
        total_revenue,
        RANK() OVER (
            ORDER BY total_revenue DESC
        ) AS revenue_rank,
        DENSE_RANK() OVER (
            ORDER BY total_revenue DESC
        ) AS dense_revenue_rank
    FROM seller_revenue
)

SELECT
    seller_id,
    total_orders,
    ROUND(total_revenue::numeric, 2) AS total_revenue,
    revenue_rank,
    dense_revenue_rank
FROM ranked_sellers
ORDER BY revenue_rank, seller_id
LIMIT 20;


-- =====================================================
-- 3. Customer segmentation using CASE WHEN
-- =====================================================

WITH customer_order_counts AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS order_count
    FROM customers AS c
    INNER JOIN orders AS o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
),

customer_segments AS (
    SELECT
        customer_unique_id,
        order_count,
        CASE
            WHEN order_count = 1 THEN 'One-time'
            WHEN order_count BETWEEN 2 AND 3 THEN '2-3 orders'
            ELSE '4+ orders'
        END AS customer_segment
    FROM customer_order_counts
)

SELECT
    customer_segment,
    COUNT(*) AS customer_count
FROM customer_segments
GROUP BY customer_segment
ORDER BY customer_count DESC;


-- =====================================================
-- 4. Subquery: sellers above average seller revenue
-- =====================================================

WITH seller_revenue AS (
    SELECT
        oi.seller_id,
        SUM(oi.price) AS total_revenue
    FROM order_items AS oi
    INNER JOIN orders AS o
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY oi.seller_id
)

SELECT
    seller_id,
    ROUND(total_revenue::numeric, 2) AS total_revenue
FROM seller_revenue
WHERE total_revenue >
      (
          SELECT AVG(total_revenue)
          FROM seller_revenue
      )
ORDER BY total_revenue DESC, seller_id;


-- =====================================================
-- 5. Leading category for each month
-- =====================================================

WITH monthly_category_revenue AS (
    SELECT
        DATE_TRUNC('month', o.order_purchase_timestamp) AS month,
        COALESCE(
            ct.product_category_name_english,
            p.product_category_name,
            'Unknown'
        ) AS product_category,
        SUM(oi.price) AS product_revenue
    FROM orders AS o
    INNER JOIN order_items AS oi
        ON o.order_id = oi.order_id
    INNER JOIN products AS p
        ON oi.product_id = p.product_id
    LEFT JOIN category_translation AS ct
        ON p.product_category_name = ct.product_category_name
    WHERE o.order_status = 'delivered'
    GROUP BY
        DATE_TRUNC('month', o.order_purchase_timestamp),
        COALESCE(
            ct.product_category_name_english,
            p.product_category_name,
            'Unknown'
        )
),

ranked_monthly_categories AS (
    SELECT
        month,
        product_category,
        product_revenue,
        ROW_NUMBER() OVER (
            PARTITION BY month
            ORDER BY product_revenue DESC, product_category
        ) AS category_rank
    FROM monthly_category_revenue
)

SELECT
    month,
    product_category,
    ROUND(product_revenue::numeric, 2) AS product_revenue
FROM ranked_monthly_categories
WHERE category_rank = 1
ORDER BY month;
