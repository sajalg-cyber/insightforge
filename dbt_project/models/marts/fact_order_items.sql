SELECT
    item.order_item_key,
    item.order_id,
    orders.customer_id,
    item.product_id,
    item.seller_id,
    TO_CHAR(orders.order_purchase_timestamp::DATE, 'YYYYMMDD')::INTEGER
        AS order_date_key,
    item.order_item_id,
    orders.order_status,
    orders.order_purchase_timestamp,
    item.shipping_limit_date,
    item.price,
    item.freight_value,
    item.price + item.freight_value AS item_total
FROM {{ ref('stg_order_items') }} AS item
INNER JOIN {{ ref('stg_orders') }} AS orders USING (order_id)