{{ config(materialized='view') }}

-- Una fila por orden, siempre que website_session_id sea unico en staging.
-- La union es LEFT para conservar ordenes sin sesion asociada.
with orders as (
    select * from {{ ref('stg_orders') }}
), sessions as (
    select * from {{ ref('stg_sessions') }}
)

select
    o.*,
    s.website_session_id as matched_session_id,
    s.utm_source,
    s.utm_campaign,
    s.utm_content,
    s.device_type,
    s.http_referer,
    s.is_repeat_session
from orders o
left join sessions s
    on o.website_session_id = s.website_session_id
