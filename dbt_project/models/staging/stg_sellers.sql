WITH typed AS (
    SELECT
        NULLIF(BTRIM(seller_id), '') AS seller_id,
        NULLIF(BTRIM(seller_zip_code_prefix), '') AS seller_zip_code_prefix,
        NULLIF(BTRIM(seller_city), '') AS seller_city,
        NULLIF(BTRIM(seller_state), '') AS seller_state
    FROM {{ source('olist_raw', 'olist_sellers_dataset') }}
),
ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY seller_id
            ORDER BY seller_zip_code_prefix, seller_city, seller_state
        ) AS row_number
    FROM typed
)
SELECT
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
FROM ranked
WHERE row_number = 1