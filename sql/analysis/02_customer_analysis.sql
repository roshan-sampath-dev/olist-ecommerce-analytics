-- Customer analyses use customer_unique_id to count people across orders.
-- Query 1 includes all order statuses; query 2 intentionally uses delivered
-- orders only. Compare like-for-like populations when reporting rates.

-- 1. All-order one-time and repeat customer counts.
WITH customer_order_counts AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS order_count
    FROM raw.orders o
    JOIN raw.customers c ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
)
SELECT
    COUNT(*) AS total_customers,
    COUNT(*) FILTER (WHERE order_count = 1) AS one_time_customers,
    COUNT(*) FILTER (WHERE order_count > 1) AS repeat_customers,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE order_count > 1) / NULLIF(COUNT(*), 0),
        2
    ) AS repeat_customer_rate_pct
FROM customer_order_counts;

-- 2. Delivered-order customer frequency and revenue contribution.
WITH customer_metrics AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS delivered_order_count,
        SUM(i.price) AS item_revenue
    FROM raw.orders o
    JOIN raw.customers c ON c.customer_id = o.customer_id
    JOIN raw.order_items i ON i.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    CASE WHEN delivered_order_count = 1 THEN 'One-Time' ELSE 'Repeat' END AS customer_type,
    COUNT(*) AS customer_count,
    SUM(item_revenue) AS item_revenue,
    AVG(item_revenue) AS average_item_revenue_per_customer,
    ROUND(
        100.0 * SUM(item_revenue) / NULLIF(SUM(SUM(item_revenue)) OVER (), 0),
        2
    ) AS revenue_share_pct
FROM customer_metrics
GROUP BY CASE WHEN delivered_order_count = 1 THEN 'One-Time' ELSE 'Repeat' END
ORDER BY customer_type;

-- 3. Customer purchase-frequency distribution, delivered orders only.
WITH customer_order_counts AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS delivered_order_count
    FROM raw.orders o
    JOIN raw.customers c ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT delivered_order_count, COUNT(*) AS customer_count
FROM customer_order_counts
GROUP BY delivered_order_count
ORDER BY delivered_order_count;