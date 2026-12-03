-- 1. Count all orders across all statuses
select count(distinct order_id) as number_of_orders
from orders;

-- 2. Count delivered and canceled orders separately
select distinct order_status, count(order_id) as number_of_orders
from orders
where order_status = 'delivered' or order_status = 'canceled'
group by order_status;

-- 3. Count unique buyers across all order statuses
select count(distinct customer_unique_id) as number_of_unique_customers
from customers;

-- 4. Calculate total item revenue from delivered orders, excluding freight
select o.order_status, sum(oi.price) as total_item_revenue
from orders o
left join order_items oi
on o.order_id = oi. order_id
where o.order_status = 'delivered';

-- 5. Calculate average order value for delivered orders, excluding freight
select o.order_status, 
round(sum(oi.price)/count(distinct o.order_id), 2) as average_order_value
from orders o
left join order_items oi
on o.order_id = oi. order_id
where o.order_status = 'delivered';

-- 6. Calculate the average number of items per delivered order
select o.order_status,
round(count(oi.order_item_id)/count(distinct o.order_id), 2) as average_items_per_order
from orders o
left join order_items oi
on o.order_id = oi. order_id
where o.order_status = 'delivered'
group by o.order_status;

-- 7. Calculate the average freight cost per delivered order
select o.order_status, 
round(sum(freight_value)/count(distinct o.order_id), 2) as average_freight_cost_per_order
from orders o
left join order_items oi
on o.order_id = oi. order_id
where o.order_status = 'delivered'
group by o.order_status;