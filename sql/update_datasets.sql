UPDATE orders
SET order_delivered_carrier_date = NULL
WHERE order_delivered_carrier_date = '1900-01-01';

UPDATE orders
SET order_delivered_customer_date = NULL
WHERE order_delivered_customer_date = '1900-01-01';

UPDATE orders
SET order_approved_at = NULL
WHERE order_approved_at = '1900-01-01';
