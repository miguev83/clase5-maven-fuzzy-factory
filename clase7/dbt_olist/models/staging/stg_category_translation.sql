select
    product_category_name,
    product_category_name_english
from {{ source('olist_raw', 'olist_category_translation') }}
