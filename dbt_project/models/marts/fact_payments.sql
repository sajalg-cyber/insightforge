SELECT
    payment.payment_key,
    payment.order_id,
    orders.customer_id,
    TO_CHAR(orders.order_purchase_timestamp::DATE, 'YYYYMMDD')::INTEGER
        AS order_date_key,
    payment.payment_sequential,
    payment.payment_type,
    payment.payment_installments,
    payment.payment_value
FROM {{ ref('stg_order_payments') }} AS payment
INNER JOIN {{ ref('stg_orders') }} AS orders USING (order_id)