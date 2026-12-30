# Diccionario de datos y relaciones — Olist

**Facultad:** Facultad Politécnica, Universidad Nacional de Asunción<br />
**Programa:** Maestría en Inteligencia Artificial y Análisis de Datos<br />
**Asignatura:** Introducción a la Integración de Datos C26 G1<br />
**Profesor:** Prof. Rodrigo Parra M.Sc.<br />
**Estudiante:** Miguel Ángel Vera

Este diccionario resume las seis entidades de la carga y su uso analítico. La ubicación observada en MotherDuck es `airbyte_curso.main`; los tipos concretos pueden variar según el motor y las conversiones de la integración. Los nombres conservan la grafía de origen.

| Tabla | Clave o relación principal | Columnas de negocio y significado |
|---|---|---|
| `olist_orders` | `order_id`; `customer_id` relaciona con clientes | `order_status`: situación del pedido; `order_purchase_timestamp`: fecha de compra; `order_approved_at`: aprobación; `order_delivered_carrier_date`: entrega al transportista; `order_delivered_customer_date`: entrega al cliente; `order_estimated_delivery_date`: fecha estimada. |
| `olist_customers` | `customer_id`; `customer_unique_id` identifica al cliente entre pedidos | `customer_city`, `customer_state` y `customer_zip_code_prefix`: ciudad, estado y prefijo postal. |
| `olist_order_items` | Combinación `order_id`, `order_item_id`; `product_id` relaciona con productos | `seller_id`: vendedor; `price`: importe del artículo; `freight_value`: flete; `shipping_limit_date`: fecha límite de envío. |
| `olist_order_payments` | Combinación `order_id`, `payment_sequential` | `payment_type`: medio de pago; `payment_installments`: cuotas; `payment_value`: importe. Un pedido puede tener más de un registro de pago. |
| `olist_products` | `product_id`; `product_category_name` relaciona categorías | `product_weight_g`, `product_width_cm`, `product_height_cm`, `product_length_cm`: peso y dimensiones; `product_photos_qty`: fotos; `product_name_lenght` y `product_description_lenght`: longitudes. |
| `olist_category_translation` | `product_category_name` | `product_category_name_english`: nombre traducido al inglés. |

En términos generales, los identificadores y categorías son texto, las cantidades son numéricas, los importes son decimales y las fechas se representan como fecha y hora. Airbyte también agrega metadatos técnicos, como `_airbyte_raw_id`, `_airbyte_extracted_at` y `_airbyte_meta`.

## Relaciones y granularidad

- Clientes se relaciona con pedidos mediante `customer_id`.
- Un pedido puede tener varios artículos y varios registros de pago, relacionados mediante `order_id`.
- Productos se relaciona con artículos por `product_id` y con las traducciones por categoría.

Estas son relaciones lógicas para el análisis; no se afirma que todas estén declaradas como restricciones físicas. Antes de combinar artículos y pagos en `fct_orders`, cada grupo se agrega por pedido para evitar multiplicaciones. `fct_orders` tiene granularidad de pedido; `fct_order_items`, de artículo del pedido.

La región se deriva de `customer_state` en la consulta de Metabase: por ejemplo, BA pertenece a Nordeste y SP a Sudeste. `order_status` expresa el estado del pedido, no la ubicación del cliente.
