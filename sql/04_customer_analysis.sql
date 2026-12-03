-- Delivered orders and item revenue by year
select 
year(o.order_purchase_timestamp) as order_year,
o.order_status, 
count(distinct o.order_id) as delivered_order,
sum(oi.price) as total_item_revenue
from orders o
left join order_items oi
on o.order_id = oi.order_id
where o.order_status = 'delivered'
group by order_year
order by total_item_revenue desc;

-- Delivered orders and item revenue by month
select 
date_format(o.order_purchase_timestamp, '%Y-%m') as order_month,
o.order_status, 
count(distinct o.order_id) as delivered_order,
sum(oi.price) as total_item_revenue
from orders o
left join order_items oi
on o.order_id = oi.order_id
where o.order_status = 'delivered'
group by order_month
order by total_item_revenue desc;

-- Average order value by month
select 
date_format(o.order_purchase_timestamp, '%Y-%m') as order_month,
o.order_status,
count(distinct o.order_id) as delivered_order,
sum(oi.price) as total_item_revenue,
round(sum(oi.price)/count(distinct o.order_id), 2) as average_order_value
from orders o
left join order_items oi
on o.order_id = oi.order_id
where o.order_status = 'delivered'
group by order_month
order by total_item_revenue desc;

-- Months with the highest and lowest item revenue
select 
date_format(o.order_purchase_timestamp, '%Y-%m') as order_month,
sum(oi.price) as total_item_revenue
from orders o
left join order_items oi
on o.order_id = oi.order_id
where o.order_status = 'delivered'
group by order_month
order by total_item_revenue desc
limit 1;

select 
date_format(o.order_purchase_timestamp, '%Y-%m') as order_month,
sum(oi.price) as total_item_revenue
from orders o
left join order_items oi
on o.order_id = oi.order_id
where o.order_status = 'delivered'
group by order_month
order by total_item_revenue asc
limit 1;

-- Monthly revenue change and cumulative revenue
with monthly_sales as (select 
date_format(o.order_purchase_timestamp, '%Y-%m') as order_month,
o.order_status, 
sum(oi.price) as total_item_revenue
from orders o
left join order_items oi
on o.order_id = oi.order_id
where o.order_status = 'delivered'
group by order_month
order by total_item_revenue desc)
select order_month, total_item_revenue,
lag(total_item_revenue) over (order by order_month) as previous_month_revenue,
total_item_revenue - lag(total_item_revenue) over (order by order_month) as revenue_change,
sum(total_item_revenue) over (order by order_month) as cumulative_revenue
from monthly_sales
order by order_month;

-- Buyers, delivered orders, and item revenue by state
select c.customer_state, o.order_status, count(distinct c.customer_unique_id) as unique_buyers,
count(distinct o.order_id) as delivered_orders, sum(oi.price) as total_item_revenue
from customers c
left join orders o
on c.customer_id = o.customer_id
left join order_items oi
on o.order_id = oi.order_id
where o.order_status = 'delivered'
group by c.customer_state
order by total_item_revenue desc;

-- Cities with the most delivered orders
select c.customer_state, c.customer_city, 
count(distinct o.order_id) as delivered_orders, o.order_status
from customers c
join orders o
on c.customer_id = o.customer_id
where o.order_status = 'delivered'
group by c.customer_state, c.customer_city
order by delivered_orders desc;

-- Buyers with more than one delivered order
select c.customer_unique_id, count(distinct o.order_id) as delivered_orders, o.order_status
from customers c
left join orders o
on c.customer_id = o.customer_id
where o.order_status = 'delivered'
group by c.customer_unique_id
having delivered_orders>1
order by delivered_orders desc;

-- Number and percentage of repeat buyers
with buyer_orders as (select 
c.customer_unique_id, 
count(distinct o.order_id) as delivered_orders, 
o.order_status
from customers c
left join orders o
on c.customer_id = o.customer_id
where o.order_status = 'delivered'
group by c.customer_unique_id
order by delivered_orders desc)
select count(*) as total_buyers,
sum(case when delivered_orders > 1 then 1 else 0 end) as repeat_buyers,
round(100.0 * sum(case when delivered_orders > 1 then 1 else 0 end)/count(*), 2) as repeat_buyer_pct
from buyer_orders;

-- Buyers with the highest total item spending
select c.customer_unique_id, 
count(distinct o.order_id) as delivered_orders, 
o.order_status,
sum(oi.price) as total_item_spending
from customers c
left join orders o
on c.customer_id = o.customer_id
left join order_items oi
on o.order_id = oi.order_id
where o.order_status = 'delivered'
group by c.customer_unique_id
order by total_item_spending desc;

-- Share of item revenue from the top 10 buyers
with buyer_spending as (select c.customer_unique_id, 
count(distinct o.order_id) as delivered_orders, 
o.order_status,
sum(oi.price) as total_item_spending
from customers c
left join orders o
on c.customer_id = o.customer_id
left join order_items oi
on o.order_id = oi.order_id
where o.order_status = 'delivered'
group by c.customer_unique_id
order by total_item_spending desc),
top_10 as
(select customer_unique_id, total_item_spending
from buyer_spending
order by total_item_spending desc, customer_unique_id
limit 10),
revenue_totals as (
select 
(select sum(total_item_spending) from top_10) as top_10_buyers_revenue,
(select sum(total_item_spending) from buyer_spending) as total_item_revenue
)
select top_10_buyers_revenue, total_item_revenue,
round(100.00 * top_10_buyers_revenue/total_item_revenue, 2) as top_10_revenue_pct
from revenue_totals;

