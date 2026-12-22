-- Database-level documentation for the raw Olist source tables.

COMMENT ON TABLE raw.customers IS
    'Olist customer records; customer_unique_id identifies a person across order-specific customer_id values.';
COMMENT ON COLUMN raw.customers.customer_id IS 'Source customer identifier used by orders.';
COMMENT ON COLUMN raw.customers.customer_unique_id IS 'Customer identifier intended to link a person across purchases.';
COMMENT ON COLUMN raw.customers.customer_zip_code_prefix IS 'Five-character postal prefix; stored as text to preserve leading zeroes.';
COMMENT ON COLUMN raw.customers.customer_city IS 'Customer city as supplied by the source CSV.';
COMMENT ON COLUMN raw.customers.customer_state IS 'Two-character Brazilian state code.';

COMMENT ON TABLE raw.geolocation IS
    'Postal-prefix geolocation observations. The source includes repeated full rows and has no safe primary key.';
COMMENT ON COLUMN raw.geolocation.geolocation_zip_code_prefix IS 'Five-character postal prefix; not unique.';
COMMENT ON COLUMN raw.geolocation.geolocation_lat IS 'Latitude from the source CSV.';
COMMENT ON COLUMN raw.geolocation.geolocation_lng IS 'Longitude from the source CSV.';
COMMENT ON COLUMN raw.geolocation.geolocation_city IS 'City label associated with the geolocation observation.';
COMMENT ON COLUMN raw.geolocation.geolocation_state IS 'Two-character Brazilian state code.';

COMMENT ON TABLE raw.order_items IS
    'Line items associated with orders, products, and sellers; price excludes freight_value.';
COMMENT ON COLUMN raw.order_items.order_id IS 'Order identifier; part of the composite line-item key.';
COMMENT ON COLUMN raw.order_items.order_item_id IS 'Item sequence within an order; part of the composite line-item key.';
COMMENT ON COLUMN raw.order_items.product_id IS 'Product sold on this line.';
COMMENT ON COLUMN raw.order_items.seller_id IS 'Seller fulfilling this line.';
COMMENT ON COLUMN raw.order_items.shipping_limit_date IS 'Seller shipping deadline from the source.';
COMMENT ON COLUMN raw.order_items.price IS 'Item price in Brazilian reais, excluding freight.';
COMMENT ON COLUMN raw.order_items.freight_value IS 'Freight charge in Brazilian reais.';

COMMENT ON TABLE raw.payments IS
    'Payment records; an order may have multiple sequential payment records.';
COMMENT ON COLUMN raw.payments.order_id IS 'Order identifier; part of the composite payment key.';
COMMENT ON COLUMN raw.payments.payment_sequential IS 'Payment sequence within the order; part of the composite payment key.';
COMMENT ON COLUMN raw.payments.payment_type IS 'Payment method recorded for the payment.';
COMMENT ON COLUMN raw.payments.payment_installments IS 'Number of installments recorded.';
COMMENT ON COLUMN raw.payments.payment_value IS 'Payment amount in Brazilian reais; distinct from item price and freight.';

COMMENT ON TABLE raw.reviews IS
    'Order review records. review_id repeats in the source; the candidate key is (review_id, order_id).';
COMMENT ON COLUMN raw.reviews.review_id IS 'Review identifier; not unique by itself in the supplied CSV.';
COMMENT ON COLUMN raw.reviews.order_id IS 'Order associated with the review.';
COMMENT ON COLUMN raw.reviews.review_score IS 'Review score as supplied by Olist.';
COMMENT ON COLUMN raw.reviews.review_comment_title IS 'Optional review title; frequently empty.';
COMMENT ON COLUMN raw.reviews.review_comment_message IS 'Optional review text; frequently empty.';
COMMENT ON COLUMN raw.reviews.review_creation_date IS 'Review creation date from the source.';
COMMENT ON COLUMN raw.reviews.review_answer_timestamp IS 'Review response timestamp from the source.';

COMMENT ON TABLE raw.orders IS
    'Order lifecycle and timestamp records; one source row per order.';
COMMENT ON COLUMN raw.orders.order_id IS 'Unique order identifier.';
COMMENT ON COLUMN raw.orders.customer_id IS 'Customer record associated with the order.';
COMMENT ON COLUMN raw.orders.order_status IS 'Order lifecycle status as provided by Olist.';
COMMENT ON COLUMN raw.orders.order_purchase_timestamp IS 'Timestamp when the purchase was placed.';
COMMENT ON COLUMN raw.orders.order_approved_at IS 'Payment approval timestamp; may be missing.';
COMMENT ON COLUMN raw.orders.order_delivered_carrier_date IS 'Timestamp when the order was handed to the carrier; may be missing.';
COMMENT ON COLUMN raw.orders.order_delivered_customer_date IS 'Timestamp when the order was delivered to the customer; may be missing.';
COMMENT ON COLUMN raw.orders.order_estimated_delivery_date IS 'Estimated delivery date provided for the order.';

COMMENT ON TABLE raw.products IS
    'Product catalogue attributes. Source misspellings in column names are preserved for CSV compatibility.';
COMMENT ON COLUMN raw.products.product_id IS 'Unique product identifier.';
COMMENT ON COLUMN raw.products.product_category_name IS 'Portuguese product-category name; may be missing or untranslated.';
COMMENT ON COLUMN raw.products.product_name_lenght IS 'Source field for product-name character count (source spelling retained).';
COMMENT ON COLUMN raw.products.product_description_lenght IS 'Source field for description character count (source spelling retained).';
COMMENT ON COLUMN raw.products.product_photos_qty IS 'Number of product photographs recorded.';
COMMENT ON COLUMN raw.products.product_weight_g IS 'Product weight in grams.';
COMMENT ON COLUMN raw.products.product_length_cm IS 'Product length in centimetres.';
COMMENT ON COLUMN raw.products.product_height_cm IS 'Product height in centimetres.';
COMMENT ON COLUMN raw.products.product_width_cm IS 'Product width in centimetres.';

COMMENT ON TABLE raw.sellers IS
    'Seller identifiers and location attributes.';
COMMENT ON COLUMN raw.sellers.seller_id IS 'Unique seller identifier.';
COMMENT ON COLUMN raw.sellers.seller_zip_code_prefix IS 'Five-character seller postal prefix; stored as text to preserve leading zeroes.';
COMMENT ON COLUMN raw.sellers.seller_city IS 'Seller city from the source CSV.';
COMMENT ON COLUMN raw.sellers.seller_state IS 'Two-character Brazilian state code.';

COMMENT ON TABLE raw.category_translation IS
    'English translations for a subset of Portuguese product-category names.';
COMMENT ON COLUMN raw.category_translation.product_category_name IS 'Portuguese category name; translation lookup key.';
COMMENT ON COLUMN raw.category_translation.product_category_name_english IS 'English category label.';
