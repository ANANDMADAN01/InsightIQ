-- =====================================================
-- InsightIQ | Phase 2
-- Analysis 03: Product Analysis
--
-- Business Question:
-- Which product categories generate the highest revenue?
--
-- Revenue Definition:
-- Product revenue is the sum of order_items.price.
-- Freight is excluded.
--
-- Category Handling:
-- Use the English category translation when available.
-- Fall back to the Portuguese category name, then 'Unknown'.
-- =====================================================

WITH delivered_category_items AS (
    SELECT
        oi.order_id,
        oi.price,
        p.product_category_name,
        ct.product_category_name_english
    FROM order_items AS oi
    INNER JOIN orders AS o
        ON oi.order_id = o.order_id
    INNER JOIN products AS p
        ON oi.product_id = p.product_id
    LEFT JOIN category_translation AS ct
        ON p.product_category_name = ct.product_category_name
    WHERE o.order_status = 'delivered'
)

SELECT
    COALESCE(
        product_category_name_english,
        product_category_name,
        'Unknown'
    ) AS product_category,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(*) AS total_items,
    ROUND(SUM(price)::numeric, 2) AS product_revenue
FROM delivered_category_items
GROUP BY
    COALESCE(
        product_category_name_english,
        product_category_name,
        'Unknown'
    )
ORDER BY product_revenue DESC
LIMIT 10;


-- =====================================================
-- Validation: Translation coverage for delivered items
-- =====================================================

SELECT
    COUNT(*) AS delivered_items,
    COUNT(*) FILTER (
        WHERE ct.product_category_name_english IS NOT NULL
    ) AS translated_items,
    COUNT(*) FILTER (
        WHERE ct.product_category_name_english IS NULL
    ) AS fallback_items
FROM order_items AS oi
INNER JOIN orders AS o
    ON oi.order_id = o.order_id
INNER JOIN products AS p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation AS ct
    ON p.product_category_name = ct.product_category_name
WHERE o.order_status = 'delivered';
