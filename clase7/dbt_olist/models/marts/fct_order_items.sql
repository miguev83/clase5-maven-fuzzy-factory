select i.order_id, i.order_item_id, i.product_id, i.seller_id,
       i.price, i.freight_value, o.order_purchase_timestamp, o.order_status,
       c.customer_state, p.product_category_name, t.product_category_name_english
from {{ ref('stg_order_items') }} i
left join {{ ref('stg_orders') }} o on i.order_id = o.order_id
left join {{ ref('stg_customers') }} c on o.customer_id = c.customer_id
left join {{ ref('stg_products') }} p on i.product_id = p.product_id
left join {{ ref('stg_category_translation') }} t on p.product_category_name = t.product_category_name
