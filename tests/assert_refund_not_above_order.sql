-- Detecta pedidos con importes nulos o reembolsos
-- mayores al precio de la orden.

select
    order_id,
    price_usd,
    refund_amount
from {{ ref('obt_orders_enriched') }}
where price_usd is null
   or refund_amount is null
   or refund_amount > price_usd