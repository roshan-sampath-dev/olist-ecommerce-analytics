-- Sales analysis starter queries.
-- Revenue uses item price. Freight and payment values are kept separate.

-- 1. Monthly item revenue for all order statuses.
-- Partial first/last reporting periods should not be compared as full months.
SELECT
    DATE_TRUNC('month', o.order_purchase_timestamp)::DATE AS purchase_month,
    SUM(i.price) AS item_revenue,
    SUM(i.freight_value) AS freight_value,
    COUNT(DISTINCT o.order_id) AS order_count
FROM raw.orders o
JOIN raw.order_items i ON i.order_id = o.order_id
GROUP BY DATE_TRUNC('month', o.order_purchase_timestamp)::DATE
ORDER BY purchase_month;

-- 2. Delivered-order monthly performance.
-- Average order value is total item price per delivered order, excluding freight.
WITH delivered_order_values AS (
    SELECT
        o.order_id,
        DATE_TRUNC('month', o.order_purchase_timestamp)::DATE AS purchase_month,
        SUM(i.price) AS item_revenue,
        SUM(i.freight_value) AS freight_value
    FROM raw.orders o
    JOIN raw.order_items i ON i.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY o.order_id,
             DATE_TRUNC('month', o.order_purchase_timestamp)::DATE
)
SELECT
    purchase_month,
    COUNT(*) AS delivered_order_count,
    SUM(item_revenue) AS item_revenue,
    SUM(freight_value) AS freight_value,
    AVG(item_revenue) AS average_order_value
FROM delivered_order_values
GROUP BY purchase_month
ORDER BY purchase_month;

-- 3. Payment method volume and payment value (not item revenue).
SELECT
    payment_type,
    COUNT(*) AS payment_record_count,
    COUNT(DISTINCT order_id) AS orders_with_payment_type,
    SUM(payment_value) AS payment_value
FROM raw.payments
GROUP BY payment_type
ORDER BY payment_record_count DESC, payment_type;