-- Read-only live database audit.
-- Run while connected to olist_analytics. This does not change any data or DDL.

-- 1. Actual columns and data types in raw schema.
SELECT
    table_name,
    ordinal_position,
    column_name,
    data_type,
    character_maximum_length,
    numeric_precision,
    numeric_scale,
    is_nullable
FROM information_schema.columns
WHERE table_schema = 'raw'
ORDER BY table_name, ordinal_position;

-- 2. Primary keys, unique constraints, and foreign keys currently present.
SELECT
    tc.table_name,
    tc.constraint_name,
    tc.constraint_type,
    pg_get_constraintdef(c.oid, true) AS constraint_definition,
    c.convalidated AS is_validated
FROM information_schema.table_constraints tc
JOIN pg_constraint c
  ON c.conname = tc.constraint_name
 AND c.conrelid = (quote_ident(tc.table_schema) || '.' || quote_ident(tc.table_name))::regclass
WHERE tc.table_schema = 'raw'
ORDER BY tc.table_name, tc.constraint_type, tc.constraint_name;

-- 3. Table row counts (exact counts; may take time on very large tables).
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
