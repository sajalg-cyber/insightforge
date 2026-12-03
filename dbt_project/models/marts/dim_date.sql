WITH event_dates AS (
    SELECT order_purchase_timestamp::DATE AS date_day
    FROM {{ ref('stg_orders') }}
    UNION ALL
    SELECT order_delivered_customer_date::DATE
    FROM {{ ref('stg_orders') }}
    WHERE order_delivered_customer_date IS NOT NULL
    UNION ALL
    SELECT shipping_limit_date::DATE
    FROM {{ ref('stg_order_items') }}
    WHERE shipping_limit_date IS NOT NULL
    UNION ALL
    SELECT review_creation_date::DATE
    FROM {{ ref('stg_order_reviews') }}
    WHERE review_creation_date IS NOT NULL
    UNION ALL
    SELECT review_answer_timestamp::DATE
    FROM {{ ref('stg_order_reviews') }}
    WHERE review_answer_timestamp IS NOT NULL
),
date_bounds AS (
    SELECT
        MIN(date_day)::TIMESTAMP AS first_day,
        MAX(date_day)::TIMESTAMP AS last_day
    FROM event_dates
),
calendar AS (
    SELECT series.date_value::DATE AS date_day
    FROM date_bounds
    CROSS JOIN LATERAL GENERATE_SERIES(
        first_day,
        last_day,
        INTERVAL '1 day'
    ) AS series(date_value)
)
SELECT
    TO_CHAR(date_day, 'YYYYMMDD')::INTEGER AS date_key,
    date_day,
    EXTRACT(YEAR FROM date_day)::INTEGER AS year,
    EXTRACT(QUARTER FROM date_day)::INTEGER AS quarter,
    EXTRACT(MONTH FROM date_day)::INTEGER AS month,
    TO_CHAR(date_day, 'FMMonth') AS month_name,
    EXTRACT(DAY FROM date_day)::INTEGER AS day_of_month,
    EXTRACT(ISODOW FROM date_day)::INTEGER AS day_of_week,
    EXTRACT(ISODOW FROM date_day) IN (6, 7) AS is_weekend
FROM calendar