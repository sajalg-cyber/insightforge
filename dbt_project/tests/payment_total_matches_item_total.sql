WITH payment_totals AS (
    SELECT
        order_id,
        SUM(payment_value) AS payment_total
    FROM {{ ref('stg_order_payments') }}
    GROUP BY order_id
),
item_totals AS (
    SELECT
        order_id,
        SUM(price + freight_value) AS item_total
    FROM {{ ref('stg_order_items') }}
    GROUP BY order_id
),
order_totals AS (
    SELECT
        COALESCE(payment_totals.order_id, item_totals.order_id) AS order_id,
        COALESCE(payment_totals.payment_total, 0) AS payment_total,
        COALESCE(item_totals.item_total, 0) AS item_total
    FROM payment_totals
    FULL OUTER JOIN item_totals USING (order_id)
)
SELECT
    order_id,
    payment_total,
    item_total,
    ABS(payment_total - item_total) AS difference
FROM order_totals
-- Amounts are stored to cents; allow a one-cent difference per order.
WHERE ABS(payment_total - item_total) > 0.01
