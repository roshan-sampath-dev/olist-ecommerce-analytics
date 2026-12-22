-- Add the documented candidate primary keys safely and repeatably.
-- This script validates NULLs/duplicates and refuses to silently accept a
-- different pre-existing primary key. Run validation/01_data_quality_checks.sql first.
-- No rows are changed or removed.

DO $$
DECLARE
    v_table REGCLASS;
    v_expected TEXT[];
    v_existing TEXT[];
    v_duplicate_count BIGINT;
    v_null_count BIGINT;
    r RECORD;
BEGIN
    FOR r IN
        SELECT * FROM (VALUES
            ('raw.customers'::REGCLASS, ARRAY['customer_id']::TEXT[]),
            ('raw.sellers'::REGCLASS, ARRAY['seller_id']::TEXT[]),
            ('raw.products'::REGCLASS, ARRAY['product_id']::TEXT[]),
            ('raw.category_translation'::REGCLASS, ARRAY['product_category_name']::TEXT[]),
            ('raw.orders'::REGCLASS, ARRAY['order_id']::TEXT[]),
            ('raw.order_items'::REGCLASS, ARRAY['order_id','order_item_id']::TEXT[]),
            ('raw.payments'::REGCLASS, ARRAY['order_id','payment_sequential']::TEXT[]),
            ('raw.reviews'::REGCLASS, ARRAY['review_id','order_id']::TEXT[])
        ) AS candidates(table_ref, expected_columns)
    LOOP
        v_table := r.table_ref;
        v_expected := r.expected_columns;

        IF NOT EXISTS (SELECT 1 FROM pg_class WHERE oid = v_table) THEN
            RAISE EXCEPTION 'Required table % does not exist. Create/import tables first.', v_table;
        END IF;

        SELECT ARRAY(
            SELECT a.attname::TEXT
            FROM pg_constraint c
            JOIN unnest(c.conkey) WITH ORDINALITY AS k(attnum, ord) ON TRUE
            JOIN pg_attribute a ON a.attrelid = c.conrelid AND a.attnum = k.attnum
            WHERE c.conrelid = v_table AND c.contype = 'p'
            ORDER BY k.ord
        ) INTO v_existing;

        IF v_existing IS NOT NULL AND cardinality(v_existing) > 0 THEN
            IF v_existing <> v_expected THEN
                RAISE EXCEPTION 'Table % already has PK columns %, expected %. Review manually; no changes made to this table.',
                    v_table, v_existing, v_expected;
            END IF;
            RAISE NOTICE 'Correct primary key already exists on %: %', v_table, v_expected;
            CONTINUE;
        END IF;

        -- Build NULL and duplicate checks for the candidate key columns.
        EXECUTE format(
            'SELECT COUNT(*) FROM %s WHERE %s',
            v_table,
            (SELECT string_agg(format('%I IS NULL', col), ' OR ')
             FROM unnest(v_expected) AS cols(col))
        ) INTO v_null_count;

        EXECUTE format(
            'SELECT COUNT(*) FROM (SELECT %s FROM %s GROUP BY %s HAVING COUNT(*) > 1) d',
            (SELECT string_agg(format('%I', col), ', ') FROM unnest(v_expected) AS cols(col)),
            v_table,
            (SELECT string_agg(format('%I', col), ', ') FROM unnest(v_expected) AS cols(col))
        ) INTO v_duplicate_count;

        IF v_null_count > 0 OR v_duplicate_count > 0 THEN
            RAISE EXCEPTION 'Cannot add PK to %: null key rows %, duplicate key groups %. Fix/inspect data first.',
                v_table, v_null_count, v_duplicate_count;
        END IF;

        EXECUTE format('ALTER TABLE %s ADD PRIMARY KEY (%s)',
            v_table,
            (SELECT string_agg(format('%I', col), ', ') FROM unnest(v_expected) AS cols(col))
        );
        RAISE NOTICE 'Added primary key to %: %', v_table, v_expected;
    END LOOP;
END
$$;

-- raw.geolocation intentionally has no PK: repeated rows and ZIP prefixes
-- are not unique in the source dataset.
