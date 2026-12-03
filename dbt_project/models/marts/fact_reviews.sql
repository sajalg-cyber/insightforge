SELECT
    review.review_key,
    review.review_id,
    review.order_id,
    orders.customer_id,
    TO_CHAR(orders.order_purchase_timestamp::DATE, 'YYYYMMDD')::INTEGER
        AS order_date_key,
    TO_CHAR(review.review_creation_date::DATE, 'YYYYMMDD')::INTEGER
        AS review_date_key,
    review.review_score,
    review.review_creation_date,
    review.review_answer_timestamp
FROM {{ ref('stg_order_reviews') }} AS review
INNER JOIN {{ ref('stg_orders') }} AS orders USING (order_id)