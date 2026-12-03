WITH typed AS (
    SELECT
        NULLIF(BTRIM(order_id), '') AS order_id,
        NULLIF(BTRIM(payment_sequential), '')::INTEGER AS payment_sequential,
        LOWER(NULLIF(BTRIM(payment_type), '')) AS payment_type,
        NULLIF(BTRIM(payment_installments), '')::INTEGER AS payment_installments,
        NULLIF(BTRIM(payment_value), '')::NUMERIC(12, 2) AS payment_value
    FROM {{ source('olist_raw', 'olist_order_payments_dataset') }}
),
ranked AS (
    SELECT
        *,
        order_id || '-' || payment_sequential::TEXT AS payment_key,
        ROW_NUMBER() OVER (
            PARTITION BY order_id, payment_sequential
            ORDER BY payment_value DESC NULLS LAST, payment_type
        ) AS row_number
    FROM typed
)
SELECT
    payment_key,
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
FROM ranked
WHERE row_number = 1