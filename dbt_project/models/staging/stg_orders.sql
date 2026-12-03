WITH typed AS (
    SELECT
        NULLIF(BTRIM(order_id), '') AS order_id,
        NULLIF(BTRIM(customer_id), '') AS customer_id,
        LOWER(NULLIF(BTRIM(order_status), '')) AS order_status,
        NULLIF(BTRIM(order_purchase_timestamp), '')::TIMESTAMP
            AS order_purchase_timestamp,
        NULLIF(BTRIM(order_approved_at), '')::TIMESTAMP AS order_approved_at,
        NULLIF(BTRIM(order_delivered_carrier_date), '')::TIMESTAMP
            AS order_delivered_carrier_date,
        NULLIF(BTRIM(order_delivered_customer_date), '')::TIMESTAMP
            AS order_delivered_customer_date,
        NULLIF(BTRIM(order_estimated_delivery_date), '')::TIMESTAMP
            AS order_estimated_delivery_date
    FROM {{ source('olist_raw', 'olist_orders_dataset') }}
),
ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY order_id
            ORDER BY order_purchase_timestamp, customer_id
        ) AS row_number
    FROM typed
)
SELECT
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date
FROM ranked
WHERE row_number = 1