-- =====================================================
-- InsightIQ | Phase 2
-- Analysis 05: Payment Analysis
--
-- Business Question:
-- Which payment methods contribute the most payment value?
--
-- Important Distinction:
-- A payment record is one row in order_payments.
-- An order may contain multiple payment records, so payment
-- records and distinct orders must not be treated as equal.
-- =====================================================

SELECT
    payment_type,
    COUNT(*) AS total_payment_records,
    COUNT(DISTINCT order_id) AS total_distinct_orders,
    ROUND(SUM(payment_value)::numeric, 2) AS total_payment_value,
    ROUND(AVG(payment_value)::numeric, 2) AS average_payment_record_value
FROM order_payments
GROUP BY payment_type
ORDER BY total_payment_value DESC, payment_type;


-- =====================================================
-- Validation: Payment records versus distinct orders
-- =====================================================

SELECT
    COUNT(*) AS total_payment_records,
    COUNT(DISTINCT order_id) AS total_distinct_orders,
    COUNT(*) - COUNT(DISTINCT order_id) AS extra_records
FROM order_payments;
