-- =====================================================
-- InsightIQ | Phase 2
-- Analysis 02: Customer Analysis
--
-- Business Question:
-- How many customers place one order versus repeat orders?
--
-- Customer Identity:
-- customer_unique_id represents the actual customer.
-- customer_id identifies an order-to-customer relationship
-- and may repeat for the same customer.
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
            WHEN order_count = 1 THEN 'One-time Customer'
            ELSE 'Repeat Customer'
        END AS customer_type
    FROM customer_order_counts
)

SELECT
    customer_type,
    COUNT(*) AS total_customers
FROM customer_segments
GROUP BY customer_type
ORDER BY total_customers DESC;


-- =====================================================
-- Validation: Customer totals and segment counts
-- =====================================================

WITH customer_order_counts AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS order_count
    FROM customers AS c
    INNER JOIN orders AS o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
)

SELECT
    COUNT(*) AS total_unique_customers,
    COUNT(*) FILTER (WHERE order_count = 1) AS one_time_customers,
    COUNT(*) FILTER (WHERE order_count > 1) AS repeat_customers
FROM customer_order_counts;
