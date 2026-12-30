USE olist_clase7;
-- Carga inicial para la edicion descargada. Una cantidad diferente cancela la transaccion.
START TRANSACTION;

LOAD DATA INFILE '/var/lib/mysql-files/olist_orders_dataset.csv'
INTO TABLE olist_orders CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(order_id, customer_id, order_status, order_purchase_timestamp, @v_order_approved_at, @v_order_delivered_carrier_date, @v_order_delivered_customer_date, order_estimated_delivery_date)
SET order_approved_at = NULLIF(@v_order_approved_at, ''),
    order_delivered_carrier_date = NULLIF(@v_order_delivered_carrier_date, ''),
    order_delivered_customer_date = NULLIF(@v_order_delivered_customer_date, '');
SHOW COUNT(*) WARNINGS;

LOAD DATA INFILE '/var/lib/mysql-files/olist_customers_dataset.csv'
INTO TABLE olist_customers CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(customer_id, customer_unique_id, customer_zip_code_prefix, customer_city, customer_state);
SHOW COUNT(*) WARNINGS;

LOAD DATA INFILE '/var/lib/mysql-files/olist_products_dataset.csv'
INTO TABLE olist_products CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(product_id, @v_product_category_name, @v_product_name_lenght, @v_product_description_lenght, @v_product_photos_qty, @v_product_weight_g, @v_product_length_cm, @v_product_height_cm, @v_product_width_cm)
SET product_category_name = NULLIF(@v_product_category_name, ''),
    product_name_lenght = NULLIF(@v_product_name_lenght, ''),
    product_description_lenght = NULLIF(@v_product_description_lenght, ''),
    product_photos_qty = NULLIF(@v_product_photos_qty, ''),
    product_weight_g = NULLIF(@v_product_weight_g, ''),
    product_length_cm = NULLIF(@v_product_length_cm, ''),
    product_height_cm = NULLIF(@v_product_height_cm, ''),
    product_width_cm = NULLIF(@v_product_width_cm, '');
SHOW COUNT(*) WARNINGS;

LOAD DATA INFILE '/var/lib/mysql-files/olist_order_items_dataset.csv'
INTO TABLE olist_order_items CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(order_id, order_item_id, product_id, seller_id, shipping_limit_date, price, freight_value);
SHOW COUNT(*) WARNINGS;

LOAD DATA INFILE '/var/lib/mysql-files/olist_order_payments_dataset.csv'
INTO TABLE olist_order_payments CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(order_id, payment_sequential, payment_type, payment_installments, payment_value);
SHOW COUNT(*) WARNINGS;

LOAD DATA INFILE '/var/lib/mysql-files/product_category_name_translation.csv'
INTO TABLE olist_category_translation CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(product_category_name, product_category_name_english);
SHOW COUNT(*) WARNINGS;

SET @coinciden = (SELECT COUNT(*) FROM olist_orders) = 99441
 AND (SELECT COUNT(*) FROM olist_customers) = 99441
 AND (SELECT COUNT(*) FROM olist_products) = 32951
 AND (SELECT COUNT(*) FROM olist_order_items) = 112650
 AND (SELECT COUNT(*) FROM olist_order_payments) = 103886
 AND (SELECT COUNT(*) FROM olist_category_translation) = 71;
SET @accion = IF(@coinciden, 'COMMIT', 'ROLLBACK');
PREPARE cierre FROM @accion;
EXECUTE cierre;
DEALLOCATE PREPARE cierre;
SELECT @accion AS resultado_carga;
