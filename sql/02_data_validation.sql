-- duplicates

select customer_id, COUNT(*) as row_count
from customers
group by customer_id
having COUNT(*) > 1;

select order_id, count(*) as row_count
from orders
group by order_id
having count(*) >1;

select product_id, count(*) as row_count
from products
group by product_id
having count(*)>1;

select order_id, order_item_id, count(*) as row_count
from order_items
group by order_id, order_item_id
having count(*)>1;

select order_id, payment_sequential, count(*) as row_count
from order_payments
group by order_id, payment_sequential
having count(*) >1;

-- Finding NULL for all main attributes

-- Orders:
select 
count(*) - count(order_status) as missing_status,
count(*) - count(order_purchase_timestamp) as missing_purchase,
count(*) - count(order_approved_at) as missing_approved,
count(*) - count(order_delivered_carrier_date) as missing_carrier,
count(*) - count(order_delivered_customer_date) as missing_delivery,
count(*) - count(order_estimated_delivery_date) as missing_estimated
from orders;
-- In the orders table, 160 orders are missing an approval date,
-- 1,783 are missing a carrier handoff date, and 2,965 are missing an actual delivery date.
-- All orders have a status, a purchase date, and an estimated delivery date.

-- Customers:
select 
count(*) - count(customer_state) as missing_state
from customers;

-- No NULL values were found in the customer_state column.

select 
count(*) - count(product_category_name) as missing_category_name
from products;

-- No NULL values were found in the product_category_name column.

-- Order items:
select
count(*) - count(price) as missing_price,
count(*) - count(freight_value) as missing_freight_value
from order_items;

-- Order payments:
select
count(*) - count(payment_type) as missing_payment_type,
count(*) - count(payment_value) as missing_payment_value
from order_payments;

-- Number of orders by status
select order_status, count(*) as number_of_orders
from orders
group by order_status
order by number_of_orders desc;

-- Earliest and latest order purchase dates
select
min(order_purchase_timestamp) as earliest_date, 
max(order_purchase_timestamp) as latest_date
from orders;


-- Check the price range and look for suspicious prices
select 
min(price) as min_price,
max(price) as max_price
from order_items;

-- Check for zero or negative prices
select order_id, price
from order_items
where price <=0;

-- Review the 10 most expensive order items
select order_id, price
from order_items
order by price desc
limit 10;

-- Count distinct orders and customers

select count(distinct order_id) as number_of_orders
from orders;
-- The orders table contains 99,441 order IDs.

select 
count(distinct customer_id) as number_of_customers,
count(distinct customer_unique_id) as number_of_unique_customers
from customers;
-- The customers table contains 99,441 customer IDs and 96,096 unique customers.


-- Check table relationships and prevent double counting
select o.*, c.*
from orders o
left join customers c
on o.customer_id = c.customer_id;

select o.*, oi.*
from orders o
left join order_items oi
on o.order_id = oi.order_id;

select oi.*, p.*
from order_items oi
left join products p
on oi.product_id = p.product_id;

select o.*, op.*
from orders o
left join order_payments op
on o.order_id = op.order_id;

-- Compare order counts before and after joining customers
-- Before joining customers
select 
count(*) as total_row,
count(distinct order_id) as unique_orders
from orders; 

-- After joining custmers 
select 
count(*) as total_row,
count(distinct o.order_id) as unique_orders
from orders o
left join customers c
on o.customer_id = c.customer_id;


-- Before joining order items
select 
count(*) as total_row,
count(distinct order_id) as unique_orders
from orders;

-- After joining order items
select
count(*) as total_row,
count(distinct o.order_id) as unique_orders
from orders o
left join order_items oi
    on o.order_id = oi.order_id;
    
-- Before joining product
select 
count(*) as total_row,
count(distinct order_id) as unique_orders
from order_items;

-- After joining products
select
count(*) as total_row,
count(distinct oi.order_id) as unique_orders
from order_items oi
left join products p
on oi.product_id = p.product_id;

-- Before joining order_payments
select 
count(*) as total_row,
count(distinct order_id) as unique_orders
from orders;

-- After joining order_payments
select
count(*) as total_row,
count(distinct o.order_id) as unique_orders
from orders o
left join order_payments op
on o.order_id = op.order_id;
    
    
-- Joining orders with customers kept one row per order (99,441 orders).
-- Joining orders with order_items increased the row count to 113,425 because
-- some orders contain multiple items. The number of distinct orders remained 99,441.
-- Joining products did not change the row count or the number of distinct orders.
-- Joining order_payments increased the row count from 99,441 to 103,887
-- because some orders have multiple payment records. The distinct order count stayed at 99,441.

-- Total payment amount before joining order items
select
sum(payment_value) as total_before_join
from order_payments;

-- Total payment amount after joining order items
select
sum(op.payment_value) as total_after_join
from order_payments op
left join order_items oi
on op.order_id = oi.order_id;

-- Group items and payments by order before joining
select
sum(op.total_payment) as total_after_grouping,
sum(coalesce(oi.number_of_items, 0)) as total_items_in_paid_orders
from (
    select order_id, sum(payment_value) as total_payment
    from order_payments
    group by order_id
) op
left join (
    select order_id, count(*) as number_of_items
    from order_items
    group by order_id
) oi
on op.order_id = oi.order_id;