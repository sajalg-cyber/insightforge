WITH typed AS (
    SELECT
        NULLIF(BTRIM(order_id), '') AS order_id,
        NULLIF(BTRIM(order_item_id), '')::INTEGER AS order_item_id,
        NULLIF(BTRIM(product_id), '') AS product_id,
        NULLIF(BTRIM(seller_id), '') AS seller_id,
        NULLIF(BTRIM(shipping_limit_date), '')::TIMESTAMP AS shipping_limit_date,
        NULLIF(BTRIM(price), '')::NUMERIC(12, 2) AS price,
        NULLIF(BTRIM(freight_value), '')::NUMERIC(12, 2) AS freight_value
    FROM {{ source('olist_raw', 'olist_order_items_dataset') }}
),
ranked AS (
    SELECT
        *,
        order_id || '-' || order_item_id::TEXT AS order_item_key,
        ROW_NUMBER() OVER (
            PARTITION BY order_id, order_item_id
            ORDER BY shipping_limit_date DESC NULLS LAST, product_id, seller_id
        ) AS row_number
    FROM typed
)
SELECT
    order_item_key,
    order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,
    price,
    freight_value
FROM ranked
WHERE row_number = 1