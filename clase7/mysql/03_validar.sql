USE olist_clase7;
SELECT 'olist_orders' AS tabla, COUNT(*) AS filas, 99441 AS esperadas FROM olist_orders
UNION ALL SELECT 'olist_customers' AS tabla, COUNT(*) AS filas, 99441 AS esperadas FROM olist_customers
UNION ALL SELECT 'olist_products' AS tabla, COUNT(*) AS filas, 32951 AS esperadas FROM olist_products
UNION ALL SELECT 'olist_order_items' AS tabla, COUNT(*) AS filas, 112650 AS esperadas FROM olist_order_items
UNION ALL SELECT 'olist_order_payments' AS tabla, COUNT(*) AS filas, 103886 AS esperadas FROM olist_order_payments
UNION ALL SELECT 'olist_category_translation' AS tabla, COUNT(*) AS filas, 71 AS esperadas FROM olist_category_translation;

SELECT COUNT(*) AS pedidos, COUNT(DISTINCT order_id) AS pedidos_unicos,
       MIN(order_purchase_timestamp) AS primera_compra,
       MAX(order_purchase_timestamp) AS ultima_compra,
       SUM(order_delivered_customer_date IS NULL) AS sin_fecha_entrega
FROM olist_orders;

SELECT
 (SELECT COUNT(*) FROM olist_orders o LEFT JOIN olist_customers c USING (customer_id) WHERE c.customer_id IS NULL) AS pedidos_sin_cliente,
 (SELECT COUNT(*) FROM olist_order_items i LEFT JOIN olist_orders o USING (order_id) WHERE o.order_id IS NULL) AS items_sin_pedido,
 (SELECT COUNT(*) FROM olist_order_items i LEFT JOIN olist_products p USING (product_id) WHERE p.product_id IS NULL) AS items_sin_producto,
 (SELECT COUNT(*) FROM olist_order_payments p LEFT JOIN olist_orders o USING (order_id) WHERE o.order_id IS NULL) AS pagos_sin_pedido;
