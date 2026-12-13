-- =====================================================
-- InsightIQ | Phase 2
-- Analysis 07: Review Analysis
--
-- Business Question:
-- What is the distribution of customer review scores?
--
-- Data Handling:
-- Each row represents a review record.
-- The duplicate-key check below is diagnostic only.
-- It does not delete or modify review data.
-- =====================================================

SELECT
    review_score,
    COUNT(*) AS total_reviews,
    ROUND(
        (
            COUNT(*) * 100.0
            / SUM(COUNT(*)) OVER ()
        )::numeric,
        2
    ) AS percentage_of_reviews
FROM order_reviews
GROUP BY review_score
ORDER BY review_score DESC;


-- =====================================================
-- Validation: Review row count and composite-key duplicates
-- =====================================================

WITH review_key_counts AS (
    SELECT
        review_id,
        order_id,
        COUNT(*) AS row_count
    FROM order_reviews
    GROUP BY review_id, order_id
)

SELECT
    (SELECT COUNT(*) FROM order_reviews) AS total_review_rows,
    (
        SELECT COUNT(DISTINCT (review_id, order_id))
        FROM order_reviews
    ) AS distinct_review_order_keys,
    COUNT(*) FILTER (WHERE row_count > 1) AS duplicate_key_groups,
    COALESCE(SUM(row_count - 1), 0) AS excess_rows
FROM review_key_counts;
