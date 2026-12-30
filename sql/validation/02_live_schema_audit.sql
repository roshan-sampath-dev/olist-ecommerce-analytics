-- Read-only live PostgreSQL schema audit for the imported Olist source tables.
-- Run against database olist_analytics. This query reports actual columns and types;
-- it does not alter tables, add constraints, or modify records.

SELECT
    table_schema,
    table_name,
    ordinal_position,
    column_name,
    data_type,
    character_maximum_length,
    is_nullable
FROM information_schema.columns
WHERE table_schema = 'raw'
  AND table_name IN (
      'customers', 'geolocation', 'order_items', 'payments', 'reviews',
      'orders', 'products', 'sellers', 'category_translation'
  )
ORDER BY table_name, ordinal_position;

SELECT
    tc.table_name,
    tc.constraint_name,
    tc.constraint_type,
    kcu.column_name,
    ccu.table_name AS referenced_table,
    ccu.column_name AS referenced_column
FROM information_schema.table_constraints AS tc
LEFT JOIN information_schema.key_column_usage AS kcu
    ON tc.constraint_schema = kcu.constraint_schema
   AND tc.constraint_name = kcu.constraint_name
LEFT JOIN information_schema.constraint_column_usage AS ccu
    ON tc.constraint_schema = ccu.constraint_schema
   AND tc.constraint_name = ccu.constraint_name
WHERE tc.table_schema = 'raw'
  AND tc.table_name IN (
      'customers', 'geolocation', 'order_items', 'payments', 'reviews',
      'orders', 'products', 'sellers', 'category_translation'
  )
ORDER BY tc.table_name, tc.constraint_type, tc.constraint_name;
