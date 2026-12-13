-- =====================================================
-- InsightIQ | Phase 2
-- Analysis 08: Business Summary
--
-- Business Question:
-- What are the key business KPIs for the available dataset?
--
-- KPI Definitions:
-- - Product revenue: sum of delivered order_items.price.
-- - Freight: sum of delivered order_items.freight_value.
-- - AOV: delivered-order product revenue / distinct delivered orders.
-- - Customer segments: customer_unique_id with order counts.
-- - Delivery metrics: delivered orders with all required timestamps.
-- - Payment metric: credit-card payment_value.
-- - Review metric: review rows with score 5.
-- - Seller metric: highest delivered-order product revenue seller.
--
-- Each source is aggregated independently before the final
-- SELECT, preventing order or item counts from multiplying.
-- =====================================================

WITH order_metrics AS (
    SELECT
        COUNT(DISTINCT o.order_id) AS delivered_orders,
        SUM(oi.price) AS product_revenue,
        SUM(oi.freight_value) AS freight
    FROM orders AS o
    INNER JOIN order_items AS oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
),

customer_order_counts AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS order_count
    FROM customers AS c
    INNER JOIN orders AS o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
),

customer_metrics AS (
    SELECT
        COUNT(*) AS unique_customers,
        COUNT(*) FILTER (WHERE order_count = 1) AS one_time_customers,
        COUNT(*) FILTER (WHERE order_count > 1) AS repeat_customers
    FROM customer_order_counts
),

delivery_metrics AS (
    SELECT
        COUNT(*) AS valid_delivery_orders,
        ROUND(
            AVG(
                EXTRACT(
                    EPOCH FROM (
                        order_delivered_customer_date
                        - order_purchase_timestamp
                    )
                ) / 86400
            )::numeric,
            2
        ) AS average_delivery_days,
        COUNT(*) FILTER (
            WHERE order_delivered_customer_date
                  <= order_estimated_delivery_date
        ) AS on_time_orders,
        COUNT(*) FILTER (
            WHERE order_delivered_customer_date
                  > order_estimated_delivery_date
        ) AS late_orders
    FROM orders
    WHERE order_status = 'delivered'
      AND order_purchase_timestamp IS NOT NULL
      AND order_delivered_customer_date IS NOT NULL
      AND order_estimated_delivery_date IS NOT NULL
),

payment_metrics AS (
    SELECT
        ROUND(
            SUM(payment_value) FILTER (
                WHERE payment_type = 'credit_card'
            )::numeric,
            2
        ) AS credit_card_revenue
    FROM order_payments
),

review_metrics AS (
    SELECT
        COUNT(*) AS total_reviews,
        COUNT(*) FILTER (
            WHERE review_score = 5
        ) AS five_star_reviews
    FROM order_reviews
),

seller_metrics AS (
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

top_seller AS (
    SELECT
        seller_id,
        total_orders,
        total_revenue
    FROM seller_metrics
    ORDER BY total_revenue DESC, seller_id
    LIMIT 1
)

SELECT
    order_metrics.delivered_orders,
    ROUND(order_metrics.product_revenue::numeric, 2) AS product_revenue,
    ROUND(order_metrics.freight::numeric, 2) AS freight,
    ROUND(
        (
            order_metrics.product_revenue
            / order_metrics.delivered_orders
        )::numeric,
        2
    ) AS average_order_value,
    customer_metrics.unique_customers,
    customer_metrics.one_time_customers,
    customer_metrics.repeat_customers,
    delivery_metrics.valid_delivery_orders,
    delivery_metrics.average_delivery_days,
    delivery_metrics.on_time_orders,
    delivery_metrics.late_orders,
    payment_metrics.credit_card_revenue,
    review_metrics.total_reviews,
    review_metrics.five_star_reviews,
    top_seller.seller_id AS top_revenue_seller_id,
    ROUND(top_seller.total_revenue::numeric, 2) AS top_seller_revenue,
    top_seller.total_orders AS top_seller_orders
FROM order_metrics
CROSS JOIN customer_metrics
CROSS JOIN delivery_metrics
CROSS JOIN payment_metrics
CROSS JOIN review_metrics
CROSS JOIN top_seller;
