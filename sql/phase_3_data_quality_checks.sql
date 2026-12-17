-- ============================================================================
-- InsightIQ | Phase 3 Data Quality & Star-Schema Integrity Checks (Read-Only)
-- Target: PostgreSQL 19 | Database: insightiq | Schema: public | Port: 5433
-- ============================================================================

-- 1. Row Counts (All 9 Tables)
SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM public.customers
UNION ALL SELECT 'orders', COUNT(*) FROM public.orders
UNION ALL SELECT 'order_items', COUNT(*) FROM public.order_items
UNION ALL SELECT 'order_payments', COUNT(*) FROM public.order_payments
UNION ALL SELECT 'order_reviews', COUNT(*) FROM public.order_reviews
UNION ALL SELECT 'products', COUNT(*) FROM public.products
UNION ALL SELECT 'sellers', COUNT(*) FROM public.sellers
UNION ALL SELECT 'category_translation', COUNT(*) FROM public.category_translation
UNION ALL SELECT 'geolocation', COUNT(*) FROM public.geolocation
ORDER BY table_name;

-- 2. Primary / Composite Key Uniqueness Checks
SELECT 'customers.customer_id' AS key_name,
       COUNT(*) AS total_rows,
       COUNT(DISTINCT customer_id) AS distinct_keys,
       COUNT(*) - COUNT(DISTINCT customer_id) AS duplicate_excess
FROM public.customers
UNION ALL
SELECT 'orders.order_id', COUNT(*), COUNT(DISTINCT order_id), COUNT(*) - COUNT(DISTINCT order_id)
FROM public.orders
UNION ALL
SELECT 'order_items.(order_id, order_item_id)', COUNT(*), COUNT(DISTINCT (order_id, order_item_id)), COUNT(*) - COUNT(DISTINCT (order_id, order_item_id))
FROM public.order_items
UNION ALL
SELECT 'order_payments.(order_id, payment_sequential)', COUNT(*), COUNT(DISTINCT (order_id, payment_sequential)), COUNT(*) - COUNT(DISTINCT (order_id, payment_sequential))
FROM public.order_payments
UNION ALL
SELECT 'order_reviews.(review_id, order_id)', COUNT(*), COUNT(DISTINCT (review_id, order_id)), COUNT(*) - COUNT(DISTINCT (review_id, order_id))
FROM public.order_reviews
UNION ALL
SELECT 'products.product_id', COUNT(*), COUNT(DISTINCT product_id), COUNT(*) - COUNT(DISTINCT product_id)
FROM public.products
UNION ALL
SELECT 'sellers.seller_id', COUNT(*), COUNT(DISTINCT seller_id), COUNT(*) - COUNT(DISTINCT seller_id)
FROM public.sellers
UNION ALL
SELECT 'category_translation.product_category_name', COUNT(*), COUNT(DISTINCT product_category_name), COUNT(*) - COUNT(DISTINCT product_category_name)
FROM public.category_translation;

-- 3. Non-Key Business Multiplicity (Expected Repeated Values - Do Not Delete)
SELECT 'customers.customer_unique_id' AS business_key,
       COUNT(*) AS total_rows,
       COUNT(DISTINCT customer_unique_id) AS distinct_values,
       COUNT(*) - COUNT(DISTINCT customer_unique_id) AS repeated_rows
FROM public.customers
UNION ALL
SELECT 'order_reviews.review_id',
       COUNT(*),
       COUNT(DISTINCT review_id),
       COUNT(*) - COUNT(DISTINCT review_id)
FROM public.order_reviews
UNION ALL
SELECT 'order_items.order_id',
       COUNT(*),
       COUNT(DISTINCT order_id),
       COUNT(*) - COUNT(DISTINCT order_id)
FROM public.order_items
UNION ALL
SELECT 'order_payments.order_id',
       COUNT(*),
       COUNT(DISTINCT order_id),
       COUNT(*) - COUNT(DISTINCT order_id)
FROM public.order_payments;

-- 4. Foreign-Key Integrity (Orphan Checks)
SELECT 'orders -> customers' AS relationship,
       COUNT(*) AS orphan_count
FROM public.orders o
LEFT JOIN public.customers c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL
UNION ALL
SELECT 'order_items -> orders',
       COUNT(*)
FROM public.order_items oi
LEFT JOIN public.orders o ON oi.order_id = o.order_id
WHERE o.order_id IS NULL
UNION ALL
SELECT 'order_items -> products',
       COUNT(*)
FROM public.order_items oi
LEFT JOIN public.products p ON oi.product_id = p.product_id
WHERE p.product_id IS NULL
UNION ALL
SELECT 'order_items -> sellers',
       COUNT(*)
FROM public.order_items oi
LEFT JOIN public.sellers s ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL
UNION ALL
SELECT 'order_payments -> orders',
       COUNT(*)
FROM public.order_payments op
LEFT JOIN public.orders o ON op.order_id = o.order_id
WHERE o.order_id IS NULL
UNION ALL
SELECT 'order_reviews -> orders',
       COUNT(*)
FROM public.order_reviews r
LEFT JOIN public.orders o ON r.order_id = o.order_id
WHERE o.order_id IS NULL;

-- 5. Revenue Non-Inflation Check (Delivered vs All Orders)
SELECT
    (SELECT SUM(price)::numeric(14,2) FROM public.order_items) AS all_items_revenue,
    (SELECT SUM(freight_value)::numeric(14,2) FROM public.order_items) AS all_items_freight,
    (SELECT SUM(oi.price)::numeric(14,2) FROM public.order_items oi JOIN public.orders o ON oi.order_id = o.order_id WHERE o.order_status = 'delivered') AS delivered_revenue,
    (SELECT SUM(oi.freight_value)::numeric(14,2) FROM public.order_items oi JOIN public.orders o ON oi.order_id = o.order_id WHERE o.order_status = 'delivered') AS delivered_freight,
    (SELECT SUM(op.payment_value)::numeric(14,2) FROM public.order_payments op JOIN public.orders o ON op.order_id = o.order_id WHERE o.order_status = 'delivered') AS delivered_payment_value;

