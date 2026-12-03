SELECT
    product.product_id,
    product.product_category_name,
    COALESCE(
        translation.product_category_name_english,
        product.product_category_name,
        'Unknown'
    ) AS product_category_name_english,
    product.product_name_length,
    product.product_description_length,
    product.product_photos_qty,
    product.product_weight_g,
    product.product_length_cm,
    product.product_height_cm,
    product.product_width_cm
FROM {{ ref('stg_products') }} AS product
LEFT JOIN {{ ref('stg_product_category_name_translation') }} AS translation
    ON product.product_category_name = translation.product_category_name