-- Add primary keys only when the target table does not already have one.
-- Candidate keys were checked against the supplied CSV snapshot.
-- A duplicate key or null key in the target database will make ALTER TABLE fail;
-- run validation/01_data_quality_checks.sql before applying this file.
-- If a table already has any primary key, this script leaves it unchanged;
-- manually confirm that existing key columns match the candidates below.

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conrelid = 'raw.customers'::regclass AND contype = 'p'
    ) THEN
        ALTER TABLE raw.customers
            ADD CONSTRAINT customers_pkey PRIMARY KEY (customer_id);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conrelid = 'raw.sellers'::regclass AND contype = 'p'
    ) THEN
        ALTER TABLE raw.sellers
            ADD CONSTRAINT sellers_pkey PRIMARY KEY (seller_id);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conrelid = 'raw.products'::regclass AND contype = 'p'
    ) THEN
        ALTER TABLE raw.products
            ADD CONSTRAINT products_pkey PRIMARY KEY (product_id);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conrelid = 'raw.category_translation'::regclass AND contype = 'p'
    ) THEN
        ALTER TABLE raw.category_translation
            ADD CONSTRAINT category_translation_pkey
            PRIMARY KEY (product_category_name);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conrelid = 'raw.orders'::regclass AND contype = 'p'
    ) THEN
        ALTER TABLE raw.orders
            ADD CONSTRAINT orders_pkey PRIMARY KEY (order_id);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conrelid = 'raw.order_items'::regclass AND contype = 'p'
    ) THEN
        ALTER TABLE raw.order_items
            ADD CONSTRAINT order_items_pkey
            PRIMARY KEY (order_id, order_item_id);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conrelid = 'raw.payments'::regclass AND contype = 'p'
    ) THEN
        ALTER TABLE raw.payments
            ADD CONSTRAINT payments_pkey
            PRIMARY KEY (order_id, payment_sequential);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conrelid = 'raw.reviews'::regclass AND contype = 'p'
    ) THEN
        ALTER TABLE raw.reviews
            ADD CONSTRAINT reviews_pkey PRIMARY KEY (review_id, order_id);
    END IF;
END
$$;

-- raw.geolocation has duplicate full rows; intentionally no primary key.
