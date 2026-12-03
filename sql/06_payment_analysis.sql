-- Count orders and payment records by payment method
select 
op.payment_type, 
count(distinct op.order_id) as orders_using_method, 
count(*) as payment_records,
o.order_status
from order_payments op
join orders o
on op.order_id = o.order_id
where o.order_status = 'delivered'
group by op.payment_type
order by orders_using_method desc;

-- Find the most popular payment method
select 
op.payment_type, 
count(distinct op.order_id) as orders_using_method, 
count(*) as payment_records,
o.order_status
from order_payments op
join orders o
on op.order_id = o.order_id
where o.order_status = 'delivered'
group by op.payment_type
order by orders_using_method desc
limit 1;

-- Calculate total and average payment amount by method
select 
op.payment_type, 
count(distinct op.order_id) as orders_using_method, 
round(sum(op.payment_value), 2) as total_payment_value,
round(avg(op.payment_value), 2) as average_payment_value,
o.order_status
from order_payments op
join orders o
on op.order_id = o.order_id
where o.order_status = 'delivered'
group by op.payment_type
order by orders_using_method desc;

-- Count credit card payments by number of installments
select
op.payment_installments,
count(*) as payment_records
from order_payments op
join orders o
on op.order_id = o.order_id
where o.order_status = 'delivered'
and op.payment_type = 'credit_card'
group by op.payment_installments
order by payment_records desc;