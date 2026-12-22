-- PostgreSQL 18 source-table definitions.
-- Keep the source column names and nullability; keys are added separately.
-- IF NOT EXISTS does not alter a table imported with a different definition.

CREATE TABLE IF NOT EXISTS raw.customers (
    customer_id VARCHAR(32),
    customer_unique_id VARCHAR(32),
    customer_zip_code_prefix VARCHAR(5),
    customer_city TEXT,
    customer_state VARCHAR(2)
);

CREATE TABLE IF NOT EXISTS raw.geolocation (
    geolocation_zip_code_prefix VARCHAR(5),
    geolocation_lat NUMERIC,
    geolocation_lng NUMERIC,
    geolocation_city TEXT,
    geolocation_state VARCHAR(2)
);

CREATE TABLE IF NOT EXISTS raw.order_items (
    order_id VARCHAR(32),
    order_item_id SMALLINT,
    product_id VARCHAR(32),
    seller_id VARCHAR(32),
    shipping_limit_date TIMESTAMP WITHOUT TIME ZONE,
    price NUMERIC(12, 2),
    freight_value NUMERIC(12, 2)
);

CREATE TABLE IF NOT EXISTS raw.payments (
    order_id VARCHAR(32),
    payment_sequential SMALLINT,
    payment_type VARCHAR(20),
    payment_installments SMALLINT,
    payment_value NUMERIC(12, 2)
);

CREATE TABLE IF NOT EXISTS raw.reviews (
    review_id VARCHAR(32),
    order_id VARCHAR(32),
    review_score SMALLINT,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date TIMESTAMP WITHOUT TIME ZONE,
    review_answer_timestamp TIMESTAMP WITHOUT TIME ZONE
);

CREATE TABLE IF NOT EXISTS raw.orders (
    order_id VARCHAR(32),
    customer_id VARCHAR(32),
    order_status VARCHAR(20),
    order_purchase_timestamp TIMESTAMP WITHOUT TIME ZONE,
    order_approved_at TIMESTAMP WITHOUT TIME ZONE,
    order_delivered_carrier_date TIMESTAMP WITHOUT TIME ZONE,
    order_delivered_customer_date TIMESTAMP WITHOUT TIME ZONE,
    order_estimated_delivery_date TIMESTAMP WITHOUT TIME ZONE
);

CREATE TABLE IF NOT EXISTS raw.products (
    product_id VARCHAR(32),
    product_category_name VARCHAR(100),
    product_name_lenght SMALLINT,
    product_description_lenght SMALLINT,
    product_photos_qty SMALLINT,
    product_weight_g INTEGER,
    product_length_cm SMALLINT,
    product_height_cm SMALLINT,
    product_width_cm SMALLINT
);

CREATE TABLE IF NOT EXISTS raw.sellers (
    seller_id VARCHAR(32),
    seller_zip_code_prefix VARCHAR(5),
    seller_city TEXT,
    seller_state VARCHAR(2)
);

CREATE TABLE IF NOT EXISTS raw.category_translation (
    product_category_name VARCHAR(100),
    product_category_name_english VARCHAR(100)
);
