with items as (
  select order_id, count(*) as item_count, sum(price) as item_value, sum(freight_value) as freight_value
  from {{ ref('stg_order_items') }} group by order_id
), payments as (
  select order_id, sum(payment_value) as payment_value
  from {{ ref('stg_order_payments') }} group by order_id
)
select o.order_id, o.customer_id, c.customer_unique_id, c.customer_city, c.customer_state,
       o.order_status, o.order_purchase_timestamp, o.order_delivered_customer_date,
       o.order_estimated_delivery_date, i.item_count, i.item_value, i.freight_value, p.payment_value
from {{ ref('stg_orders') }} o
left join {{ ref('stg_customers') }} c on o.customer_id = c.customer_id
left join items i on o.order_id = i.order_id
left join payments p on o.order_id = p.order_id
