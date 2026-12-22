-- Delivered-order category performance.
-- Use a LEFT JOIN so missing/untranslated category labels remain visible.
SELECT
    COALESCE(
        t.product_category_name_english,
        p.product_category_name,
        'Unclassified (missing category)'
    ) AS category_label,
    p.product_category_name AS source_category_name,
    SUM(i.price) AS delivered_item_revenue,
    SUM(i.freight_value) AS delivered_freight_value,
    COUNT(DISTINCT o.order_id) AS delivered_order_count,
    COUNT(*) AS delivered_item_count
FROM raw.orders o
JOIN raw.order_items i ON i.order_id = o.order_id
JOIN raw.products p ON p.product_id = i.product_id
LEFT JOIN raw.category_translation t
    ON t.product_category_name = p.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY
    COALESCE(
        t.product_category_name_english,
        p.product_category_name,
        'Unclassified (missing category)'
    ),
    p.product_category_name
ORDER BY delivered_item_revenue DESC NULLS LAST
LIMIT 10;

-- Coverage check for product category translations.
SELECT
    COUNT(*) AS product_count,
    COUNT(*) FILTER (WHERE p.product_category_name IS NULL) AS missing_category_count,
    COUNT(*) FILTER (
        WHERE p.product_category_name IS NOT NULL
          AND t.product_category_name IS NULL
    ) AS untranslated_category_product_count
FROM raw.products p
LEFT JOIN raw.category_translation t
    ON t.product_category_name = p.product_category_name;