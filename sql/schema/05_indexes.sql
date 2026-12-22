-- Supporting indexes for common joins and filters.
-- Primary-key indexes are created automatically and are not duplicated here.

CREATE INDEX IF NOT EXISTS idx_customers_customer_unique_id
    ON raw.customers (customer_unique_id);

CREATE INDEX IF NOT EXISTS idx_orders_customer_id
    ON raw.orders (customer_id);

CREATE INDEX IF NOT EXISTS idx_order_items_product_id
    ON raw.order_items (product_id);

CREATE INDEX IF NOT EXISTS idx_order_items_seller_id
    ON raw.order_items (seller_id);

CREATE INDEX IF NOT EXISTS idx_reviews_order_id
    ON raw.reviews (order_id);

CREATE INDEX IF NOT EXISTS idx_products_category_name
    ON raw.products (product_category_name);

CREATE INDEX IF NOT EXISTS idx_geolocation_zip_code_prefix
    ON raw.geolocation (geolocation_zip_code_prefix);
