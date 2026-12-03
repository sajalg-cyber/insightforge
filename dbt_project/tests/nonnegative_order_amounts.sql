SELECT
    'item_price' AS amount_type,
    order_id,
    order_item_id::TEXT AS line_id,
    price AS amount
FROM {{ ref('stg_order_items') }}
WHERE price < 0

UNION ALL

SELECT
    'freight_value' AS amount_type,
    order_id,
    order_item_id::TEXT AS line_id,
    freight_value AS amount
FROM {{ ref('stg_order_items') }}
WHERE freight_value < 0

UNION ALL

SELECT
    'payment_value' AS amount_type,
    order_id,
    payment_sequential::TEXT AS line_id,
    payment_value AS amount
FROM {{ ref('stg_order_payments') }}
WHERE payment_value < 0