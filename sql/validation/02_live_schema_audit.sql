ALTER TABLE raw.order_items
ADD CONSTRAINT fk_order_items_products
FOREIGN KEY (product_id)
REFERENCES raw.products(product_id);