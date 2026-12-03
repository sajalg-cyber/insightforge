WITH typed AS (
    SELECT
        NULLIF(BTRIM(product_category_name), '') AS product_category_name,
        NULLIF(BTRIM(product_category_name_english), '')
            AS product_category_name_english
    FROM {{ source('olist_raw', 'product_category_name_translation') }}
),
ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY product_category_name
            ORDER BY product_category_name_english
        ) AS row_number
    FROM typed
)
SELECT product_category_name, product_category_name_english
FROM ranked
WHERE row_number = 1