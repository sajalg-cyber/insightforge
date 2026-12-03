WITH typed AS (
    SELECT
        NULLIF(BTRIM(review_id), '') AS review_id,
        NULLIF(BTRIM(order_id), '') AS order_id,
        NULLIF(BTRIM(review_score), '')::SMALLINT AS review_score,
        NULLIF(BTRIM(review_comment_title), '') AS review_comment_title,
        NULLIF(BTRIM(review_comment_message), '') AS review_comment_message,
        NULLIF(BTRIM(review_creation_date), '')::TIMESTAMP AS review_creation_date,
        NULLIF(BTRIM(review_answer_timestamp), '')::TIMESTAMP AS review_answer_timestamp
    FROM {{ source('olist_raw', 'olist_order_reviews_dataset') }}
),
ranked AS (
    SELECT
        *,
        review_id || '-' || order_id AS review_key,
        ROW_NUMBER() OVER (
            PARTITION BY review_id, order_id
            ORDER BY review_answer_timestamp DESC NULLS LAST, review_score DESC
        ) AS row_number
    FROM typed
)
SELECT
    review_key,
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp
FROM ranked
WHERE row_number = 1