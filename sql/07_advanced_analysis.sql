-- Find delivered orders above the average order value
with order_totals as (
select o.order_id, round(sum(oi.price), 2) as order_value
from orders o
join order_items oi
on o.order_id = oi.order_id
where o.order_status = 'delivered'
group by o.order_id
)
select order_id, order_value
from order_totals
where order_value > (select avg(order_value) from order_totals)
order by order_value desc;

-- Calculate category revenue and total revenue using two CTEs
with category_sales as(
select 
coalesce(t.product_category_name_english, p.product_category_name, 'Unknown') as category_name,
sum(oi.price) as total_item_revenue
from order_items oi
join orders o
on oi.order_id = o.order_id
left join products p
on oi.product_id = p.product_id
left join category_name_translation t
on p.product_category_name = t.product_category_name
where o.order_status = 'delivered'
group by category_name
), 
revenue_total as (select sum(total_item_revenue) as revenue_all_categories
from category_sales
)
select revenue_all_categories
from revenue_total;

-- Group buyers by number of delivered orders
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
SELECT 
    CASE
        WHEN delivered_orders = 1 THEN 'One order'
        WHEN delivered_orders = 2 THEN 'Two orders'
        ELSE 'Three or more orders'
    END as buyer_segment,
count(*) as buyers
from buyer_orders
group by buyer_segment
order by buyers desc;

-- Rank categories by item revenue
with category_sales as(
select 
coalesce(t.product_category_name_english, p.product_category_name, 'Unknown') as category_name,
sum(oi.price) as total_item_revenue
from order_items oi
join orders o
on oi.order_id = o.order_id
left join products p
on oi.product_id = p.product_id
left join category_name_translation t
on p.product_category_name = t.product_category_name
where o.order_status = 'delivered'
group by category_name
), 
revenue_total as (select sum(total_item_revenue) as revenue_all_categories
from category_sales
)
select category_name, 
total_item_revenue, 
dense_rank() over (order by total_item_revenue desc) as revenue_rank
from category_sales;

-- Calculate each category's share of total item revenue
with category_sales as(
select 
coalesce(t.product_category_name_english, p.product_category_name, 'Unknown') as category_name,
sum(oi.price) as total_item_revenue
from order_items oi
join orders o
on oi.order_id = o.order_id
left join products p
on oi.product_id = p.product_id
left join category_name_translation t
on p.product_category_name = t.product_category_name
where o.order_status = 'delivered'
group by category_name
), 
revenue_total as (select sum(total_item_revenue) as revenue_all_categories
from category_sales
)
select 
category_name, 
total_item_revenue, 
round(100.0 * total_item_revenue / revenue_all_categories, 2) as revenue_share_pct,
dense_rank() over (order by total_item_revenue desc) as revenue_rank
from category_sales
cross join revenue_total;

-- Calculate cumulative item revenue by month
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
sum(total_item_revenue) over (order by order_month) as cumulative_revenue
from monthly_sales
order by order_month;

-- Find the top revenue category in each state
with category_sales as(
select 
c.customer_state,
coalesce(t.product_category_name_english, p.product_category_name, 'Unknown') as category_name,
sum(oi.price) as total_item_revenue
from order_items oi
join orders o
on oi.order_id = o.order_id
join customers c
on o.customer_id = c.customer_id
left join products p
on oi.product_id = p.product_id
left join category_name_translation t
on p.product_category_name = t.product_category_name
where o.order_status = 'delivered'
group by c.customer_state, category_name
), 
ranked_categories as (
select customer_state, category_name, total_item_revenue,
dense_rank() over (partition by customer_state
order by total_item_revenue desc) as state_rank
from category_sales
)
select customer_state, category_name, total_item_revenue
from ranked_categories
where state_rank = 1
order by customer_state;