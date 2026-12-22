-- Read-only checks for loaded raw tables. Review outputs before adding keys.

-- 1. Row counts by source table.
SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM raw.customers
UNION ALL SELECT 'geolocation', COUNT(*) FROM raw.geolocation
UNION ALL SELECT 'order_items', COUNT(*) FROM raw.order_items
UNION ALL SELECT 'payments', COUNT(*) FROM raw.payments
UNION ALL SELECT 'reviews', COUNT(*) FROM raw.reviews
UNION ALL SELECT 'orders', COUNT(*) FROM raw.orders
UNION ALL SELECT 'products', COUNT(*) FROM raw.products
UNION ALL SELECT 'sellers', COUNT(*) FROM raw.sellers
UNION ALL SELECT 'category_translation', COUNT(*) FROM raw.category_translation
ORDER BY table_name;

-- 2. Candidate primary-key duplicate checks. Expected: no returned rows.
SELECT 'customers.customer_id' AS candidate_key, customer_id AS key_value, COUNT(*) AS row_count
FROM raw.customers GROUP BY customer_id HAVING COUNT(*) > 1
UNION ALL
SELECT 'sellers.seller_id', seller_id, COUNT(*)
FROM raw.sellers GROUP BY seller_id HAVING COUNT(*) > 1
UNION ALL
SELECT 'products.product_id', product_id, COUNT(*)
FROM raw.products GROUP BY product_id HAVING COUNT(*) > 1
UNION ALL
SELECT 'orders.order_id', order_id, COUNT(*)
FROM raw.orders GROUP BY order_id HAVING COUNT(*) > 1;

SELECT product_category_name, COUNT(*) AS row_count
FROM raw.category_translation
GROUP BY product_category_name
HAVING COUNT(*) > 1;

SELECT order_id, order_item_id, COUNT(*) AS row_count
FROM raw.order_items
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;

SELECT order_id, payment_sequential, COUNT(*) AS row_count
FROM raw.payments
GROUP BY order_id, payment_sequential
HAVING COUNT(*) > 1;

SELECT review_id, order_id, COUNT(*) AS row_count
FROM raw.reviews
GROUP BY review_id, order_id
HAVING COUNT(*) > 1;

-- review_id alone repeats in the source; this query documents the repetitions.
SELECT review_id, COUNT(*) AS row_count
FROM raw.reviews
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY row_count DESC, review_id;

-- 3. Required-key null checks. Expected: zero for proposed primary keys.
SELECT
    (SELECT COUNT(*) FROM raw.customers WHERE customer_id IS NULL) AS customers_missing_id,
    (SELECT COUNT(*) FROM raw.sellers WHERE seller_id IS NULL) AS sellers_missing_id,
    (SELECT COUNT(*) FROM raw.products WHERE product_id IS NULL) AS products_missing_id,
    (SELECT COUNT(*) FROM raw.category_translation
     WHERE product_category_name IS NULL) AS translations_missing_key,
    (SELECT COUNT(*) FROM raw.orders WHERE order_id IS NULL) AS orders_missing_id,
    (SELECT COUNT(*) FROM raw.order_items WHERE order_id IS NULL OR order_item_id IS NULL) AS order_items_missing_key,
    (SELECT COUNT(*) FROM raw.payments WHERE order_id IS NULL OR payment_sequential IS NULL) AS payments_missing_key,
    (SELECT COUNT(*) FROM raw.reviews WHERE review_id IS NULL OR order_id IS NULL) AS reviews_missing_key;

-- 4. Relationship integrity checks. Expected zero blank/orphan counts.
SELECT 'orders.customer_id -> customers.customer_id' AS relationship,
       COUNT(*) FILTER (WHERE o.customer_id IS NULL) AS blank_keys,
       COUNT(*) FILTER (WHERE o.customer_id IS NOT NULL AND c.customer_id IS NULL) AS orphan_keys
FROM raw.orders o LEFT JOIN raw.customers c ON c.customer_id = o.customer_id
UNION ALL
SELECT 'order_items.order_id -> orders.order_id',
       COUNT(*) FILTER (WHERE i.order_id IS NULL),
       COUNT(*) FILTER (WHERE i.order_id IS NOT NULL AND o.order_id IS NULL)
FROM raw.order_items i LEFT JOIN raw.orders o ON o.order_id = i.order_id
UNION ALL
SELECT 'order_items.product_id -> products.product_id',
       COUNT(*) FILTER (WHERE i.product_id IS NULL),
       COUNT(*) FILTER (WHERE i.product_id IS NOT NULL AND p.product_id IS NULL)
FROM raw.order_items i LEFT JOIN raw.products p ON p.product_id = i.product_id
UNION ALL
SELECT 'order_items.seller_id -> sellers.seller_id',
       COUNT(*) FILTER (WHERE i.seller_id IS NULL),
       COUNT(*) FILTER (WHERE i.seller_id IS NOT NULL AND s.seller_id IS NULL)
FROM raw.order_items i LEFT JOIN raw.sellers s ON s.seller_id = i.seller_id
UNION ALL
SELECT 'payments.order_id -> orders.order_id',
       COUNT(*) FILTER (WHERE p.order_id IS NULL),
       COUNT(*) FILTER (WHERE p.order_id IS NOT NULL AND o.order_id IS NULL)
FROM raw.payments p LEFT JOIN raw.orders o ON o.order_id = p.order_id
UNION ALL
SELECT 'reviews.order_id -> orders.order_id',
       COUNT(*) FILTER (WHERE r.order_id IS NULL),
       COUNT(*) FILTER (WHERE r.order_id IS NOT NULL AND o.order_id IS NULL)
FROM raw.reviews r LEFT JOIN raw.orders o ON o.order_id = r.order_id;

-- This relationship is intentionally not an FK: blanks and unmapped values exist.
SELECT
    COUNT(*) FILTER (WHERE p.product_category_name IS NULL) AS blank_product_categories,
    COUNT(*) FILTER (
        WHERE p.product_category_name IS NOT NULL
          AND t.product_category_name IS NULL
    ) AS categories_without_translation
FROM raw.products p
LEFT JOIN raw.category_translation t
    ON t.product_category_name = p.product_category_name;

-- 5. Exact duplicate geolocation records; duplicates are expected in the source.
SELECT COALESCE(SUM(duplicate_count - 1), 0) AS repeated_geolocation_rows
FROM (
    SELECT geolocation_zip_code_prefix, geolocation_lat, geolocation_lng,
           geolocation_city, geolocation_state, COUNT(*) AS duplicate_count
    FROM raw.geolocation
    GROUP BY geolocation_zip_code_prefix, geolocation_lat, geolocation_lng,
             geolocation_city, geolocation_state
    HAVING COUNT(*) > 1
) AS duplicate_groups;

-- Coordinate ranges can expose invalid or anomalous locations for follow-up.
SELECT
    MIN(geolocation_lat) AS minimum_latitude,
    MAX(geolocation_lat) AS maximum_latitude,
    MIN(geolocation_lng) AS minimum_longitude,
    MAX(geolocation_lng) AS maximum_longitude
FROM raw.geolocation;

-- 6. Status distribution and missing delivery dates by status.
SELECT
    order_status,
    COUNT(*) AS order_count,
    COUNT(*) FILTER (WHERE order_delivered_carrier_date IS NULL) AS missing_carrier_date,
    COUNT(*) FILTER (WHERE order_delivered_customer_date IS NULL) AS missing_customer_delivery_date
FROM raw.orders
GROUP BY order_status
ORDER BY order_count DESC, order_status;

-- 7. Numeric and domain checks; non-zero results require investigation.
SELECT
    COUNT(*) FILTER (WHERE price < 0) AS negative_item_prices,
    COUNT(*) FILTER (WHERE freight_value < 0) AS negative_freight_values
FROM raw.order_items;

SELECT review_score, COUNT(*) AS review_count
FROM raw.reviews
GROUP BY review_score
ORDER BY review_score;