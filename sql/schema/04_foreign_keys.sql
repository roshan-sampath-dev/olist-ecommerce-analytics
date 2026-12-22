-- Each relationship is checked against the current imported tables before
-- adding a foreign key. Violating relationships are reported and skipped.
-- No CASCADE behavior is configured; these are source-data relationships.

DO $$
DECLARE
    v_orphans BIGINT;
BEGIN
    SELECT COUNT(*) INTO v_orphans
    FROM raw.orders AS child
    LEFT JOIN raw.customers AS parent
        ON parent.customer_id = child.customer_id
    WHERE child.customer_id IS NULL OR parent.customer_id IS NULL;

    IF v_orphans = 0 AND NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conrelid = 'raw.orders'::regclass
          AND conname = 'orders_customer_id_fkey'
    ) THEN
        ALTER TABLE raw.orders
            ADD CONSTRAINT orders_customer_id_fkey
            FOREIGN KEY (customer_id) REFERENCES raw.customers (customer_id);
    ELSIF v_orphans > 0 THEN
        RAISE NOTICE 'Skipped orders.customer_id FK: % blank/orphan rows.', v_orphans;
    END IF;

    SELECT COUNT(*) INTO v_orphans
    FROM raw.order_items AS child
    LEFT JOIN raw.orders AS parent ON parent.order_id = child.order_id
    WHERE child.order_id IS NULL OR parent.order_id IS NULL;

    IF v_orphans = 0 AND NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conrelid = 'raw.order_items'::regclass
          AND conname = 'order_items_order_id_fkey'
    ) THEN
        ALTER TABLE raw.order_items
            ADD CONSTRAINT order_items_order_id_fkey
            FOREIGN KEY (order_id) REFERENCES raw.orders (order_id);
    ELSIF v_orphans > 0 THEN
        RAISE NOTICE 'Skipped order_items.order_id FK: % blank/orphan rows.', v_orphans;
    END IF;

    SELECT COUNT(*) INTO v_orphans
    FROM raw.order_items AS child
    LEFT JOIN raw.products AS parent ON parent.product_id = child.product_id
    WHERE child.product_id IS NULL OR parent.product_id IS NULL;

    IF v_orphans = 0 AND NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conrelid = 'raw.order_items'::regclass
          AND conname = 'order_items_product_id_fkey'
    ) THEN
        ALTER TABLE raw.order_items
            ADD CONSTRAINT order_items_product_id_fkey
            FOREIGN KEY (product_id) REFERENCES raw.products (product_id);
    ELSIF v_orphans > 0 THEN
        RAISE NOTICE 'Skipped order_items.product_id FK: % blank/orphan rows.', v_orphans;
    END IF;

    SELECT COUNT(*) INTO v_orphans
    FROM raw.order_items AS child
    LEFT JOIN raw.sellers AS parent ON parent.seller_id = child.seller_id
    WHERE child.seller_id IS NULL OR parent.seller_id IS NULL;

    IF v_orphans = 0 AND NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conrelid = 'raw.order_items'::regclass
          AND conname = 'order_items_seller_id_fkey'
    ) THEN
        ALTER TABLE raw.order_items
            ADD CONSTRAINT order_items_seller_id_fkey
            FOREIGN KEY (seller_id) REFERENCES raw.sellers (seller_id);
    ELSIF v_orphans > 0 THEN
        RAISE NOTICE 'Skipped order_items.seller_id FK: % blank/orphan rows.', v_orphans;
    END IF;

    SELECT COUNT(*) INTO v_orphans
    FROM raw.payments AS child
    LEFT JOIN raw.orders AS parent ON parent.order_id = child.order_id
    WHERE child.order_id IS NULL OR parent.order_id IS NULL;

    IF v_orphans = 0 AND NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conrelid = 'raw.payments'::regclass
          AND conname = 'payments_order_id_fkey'
    ) THEN
        ALTER TABLE raw.payments
            ADD CONSTRAINT payments_order_id_fkey
            FOREIGN KEY (order_id) REFERENCES raw.orders (order_id);
    ELSIF v_orphans > 0 THEN
        RAISE NOTICE 'Skipped payments.order_id FK: % blank/orphan rows.', v_orphans;
    END IF;

    SELECT COUNT(*) INTO v_orphans
    FROM raw.reviews AS child
    LEFT JOIN raw.orders AS parent ON parent.order_id = child.order_id
    WHERE child.order_id IS NULL OR parent.order_id IS NULL;

    IF v_orphans = 0 AND NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conrelid = 'raw.reviews'::regclass
          AND conname = 'reviews_order_id_fkey'
    ) THEN
        ALTER TABLE raw.reviews
            ADD CONSTRAINT reviews_order_id_fkey
            FOREIGN KEY (order_id) REFERENCES raw.orders (order_id);
    ELSIF v_orphans > 0 THEN
        RAISE NOTICE 'Skipped reviews.order_id FK: % blank/orphan rows.', v_orphans;
    END IF;
END
$$;

-- No FK is proposed from products.product_category_name to the translation
-- table: the CSV has blank values and 13 product records in two unmapped categories.
-- Geolocation ZIP prefixes are non-unique and are not FK targets.
