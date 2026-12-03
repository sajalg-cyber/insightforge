WITH typed AS (
    SELECT
        NULLIF(BTRIM(product_id), '') AS product_id,
        NULLIF(BTRIM(product_category_name), '') AS product_category_name,
        NULLIF(BTRIM(product_name_lenght), '')::INTEGER AS product_name_length,
        NULLIF(BTRIM(product_description_lenght), '')::INTEGER
            AS product_description_length,
        NULLIF(BTRIM(product_photos_qty), '')::INTEGER AS product_photos_qty,
        NULLIF(BTRIM(product_weight_g), '')::INTEGER AS product_weight_g,
        NULLIF(BTRIM(product_length_cm), '')::NUMERIC(10, 2) AS product_length_cm,
        NULLIF(BTRIM(product_height_cm), '')::NUMERIC(10, 2) AS product_height_cm,
        NULLIF(BTRIM(product_width_cm), '')::NUMERIC(10, 2) AS product_width_cm
    FROM {{ source('olist_raw', 'olist_products_dataset') }}
),
ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY product_id
            ORDER BY product_category_name, product_name_length
        ) AS row_number
    FROM typed
)
SELECT
    product_id,
    product_category_name,
    product_name_length,
    product_description_length,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
FROM ranked
WHERE row_number = 1