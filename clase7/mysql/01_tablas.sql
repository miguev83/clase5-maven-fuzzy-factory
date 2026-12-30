USE olist_clase7;

CREATE TABLE olist_orders (
  order_id CHAR(32) NOT NULL,
  customer_id CHAR(32) NOT NULL,
  order_status VARCHAR(30) NOT NULL,
  order_purchase_timestamp DATETIME NOT NULL,
  order_approved_at DATETIME NULL,
  order_delivered_carrier_date DATETIME NULL,
  order_delivered_customer_date DATETIME NULL,
  order_estimated_delivery_date DATETIME NOT NULL,
  PRIMARY KEY (order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE olist_customers (
  customer_id CHAR(32) NOT NULL,
  customer_unique_id CHAR(32) NOT NULL,
  customer_zip_code_prefix CHAR(5) NOT NULL,
  customer_city VARCHAR(100) NOT NULL,
  customer_state CHAR(2) NOT NULL,
  PRIMARY KEY (customer_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE olist_products (
  product_id CHAR(32) NOT NULL,
  product_category_name VARCHAR(100) NULL,
  product_name_lenght INT NULL,
  product_description_lenght INT NULL,
  product_photos_qty INT NULL,
  product_weight_g INT NULL,
  product_length_cm INT NULL,
  product_height_cm INT NULL,
  product_width_cm INT NULL,
  PRIMARY KEY (product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE olist_order_items (
  order_id CHAR(32) NOT NULL,
  order_item_id INT NOT NULL,
  product_id CHAR(32) NOT NULL,
  seller_id CHAR(32) NOT NULL,
  shipping_limit_date DATETIME NOT NULL,
  price DECIMAL(12,2) NOT NULL,
  freight_value DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (order_id, order_item_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE olist_order_payments (
  order_id CHAR(32) NOT NULL,
  payment_sequential INT NOT NULL,
  payment_type VARCHAR(40) NOT NULL,
  payment_installments INT NOT NULL,
  payment_value DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (order_id, payment_sequential)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE olist_category_translation (
  product_category_name VARCHAR(100) NOT NULL,
  product_category_name_english VARCHAR(100) NOT NULL,
  PRIMARY KEY (product_category_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
