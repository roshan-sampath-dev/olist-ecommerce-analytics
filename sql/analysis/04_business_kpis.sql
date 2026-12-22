-- Portfolio KPI summary.
-- The delivered/total ratio is named delivered_order_share_pct, not "delivery
-- rate": status counts alone do not measure successful delivery among eligible
-- shipments or delivery timeliness.
-- Revenue and AOV use item price on delivered orders; freight is separate.
-- Payment value is a distinct accounting measure and is not added to revenue.

WITH order_status_summary AS (
    SELECT
        COUNT(*) AS total_orders,
        COUNT(*) FILTER (WHERE order_status = 'delivered') AS delivered_orders,
        COUNT(*) FILTER (WHERE order_status = 'canceled') AS canceled_orders,
        COUNT(*) FILTER (WHERE order_status = 'unavailable') AS unavailable_orders
    FROM raw.orders
),
delivered_order_values AS (
    SELECT
        o.order_id,
        SUM(i.price) AS item_revenue,
        SUM(i.freight_value) AS freight_value
    FROM raw.orders o
    JOIN raw.order_items i ON i.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY o.order_id
),
delivered_sales_summary AS (
    SELECT
        COUNT(*) AS delivered_orders_with_items,
        SUM(item_revenue) AS delivered_item_revenue,
        SUM(freight_value) AS delivered_freight_value,
        AVG(item_revenue) AS delivered_average_order_value
    FROM delivered_order_values
),
payment_summary AS (
    SELECT SUM(payment_value) AS recorded_payment_value
    FROM raw.payments
)
SELECT
    s.total_orders,
    s.delivered_orders,
    s.canceled_orders,
    s.unavailable_orders,
    ROUND(100.0 * s.delivered_orders / NULLIF(s.total_orders, 0), 2) AS delivered_order_share_pct,
    ROUND(100.0 * s.canceled_orders / NULLIF(s.total_orders, 0), 2) AS cancellation_rate_pct,
    d.delivered_orders_with_items,
    d.delivered_item_revenue,
    d.delivered_freight_value,
    d.delivered_average_order_value,
    p.recorded_payment_value
FROM order_status_summary s
CROSS JOIN delivered_sales_summary d
CROSS JOIN payment_summary p;
