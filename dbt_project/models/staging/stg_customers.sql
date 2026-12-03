WITH source_rows AS (
    SELECT
        NULLIF(BTRIM(customer_id), '') AS customer_id,
        NULLIF(BTRIM(customer_unique_id), '') AS customer_unique_id,
        NULLIF(BTRIM(customer_zip_code_prefix), '') AS customer_zip_code_prefix,
        NULLIF(BTRIM(customer_city), '') AS customer_city,
        NULLIF(BTRIM(customer_state), '') AS customer_state
    FROM {{ source('olist_raw', 'olist_customers_dataset') }}
),
ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY customer_unique_id, customer_zip_code_prefix
        ) AS row_number
    FROM source_rows
)
SELECT
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
FROM ranked
WHERE row_number = 1