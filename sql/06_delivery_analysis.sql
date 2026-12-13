-- =====================================================
-- InsightIQ | Phase 2
-- Analysis 06: Delivery Analysis
--
-- Business Question:
-- How efficient are delivered orders, and how many arrive late?
--
-- Eligibility:
-- Include delivered orders only when purchase, delivered and
-- estimated delivery timestamps are all available.
--
-- Delivery Time:
-- Difference between purchase and customer-delivery timestamps.
-- On-time: delivered on or before estimated delivery date.
-- Late: delivered after estimated delivery date.
-- =====================================================

WITH valid_deliveries AS (
    SELECT
        order_id,
        order_purchase_timestamp,
        order_delivered_customer_date,
        order_estimated_delivery_date
    FROM orders
    WHERE order_status = 'delivered'
      AND order_purchase_timestamp IS NOT NULL
      AND order_delivered_customer_date IS NOT NULL
      AND order_estimated_delivery_date IS NOT NULL
)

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
FROM valid_deliveries;


-- =====================================================
-- Validation: Eligible versus missing delivery timestamps
-- =====================================================

SELECT
    COUNT(*) FILTER (
        WHERE order_status = 'delivered'
    ) AS delivered_orders,
    COUNT(*) FILTER (
        WHERE order_status = 'delivered'
          AND order_purchase_timestamp IS NOT NULL
          AND order_delivered_customer_date IS NOT NULL
          AND order_estimated_delivery_date IS NOT NULL
    ) AS valid_delivery_orders,
    COUNT(*) FILTER (
        WHERE order_status = 'delivered'
          AND (
              order_purchase_timestamp IS NULL
              OR order_delivered_customer_date IS NULL
              OR order_estimated_delivery_date IS NULL
          )
    ) AS missing_required_timestamp_orders
FROM orders;
