-- Add English category names
select p.product_id, p.product_category_name, t.product_category_name_english
from products p
left join category_name_translation t
on p.product_category_name = t.product_category_name;

-- Rank categories by number of items sold
select 
coalesce(t.product_category_name_english, p.product_category_name, 'Unknown') as category_name,
count(*) as items_sold
from order_items oi
join orders o
on oi.order_id = o.order_id
left join products p
on oi.product_id = p.product_id
left join category_name_translation t
on p.product_category_name = t.product_category_name
where o.order_status = 'delivered'
group by category_name
order by items_sold desc;

-- Calculate item revenue by category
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
order by total_item_revenue desc; 

-- Calculate average item price by category
select 
coalesce(t.product_category_name_english, p.product_category_name, 'Unknown') as category_name,
round(avg(oi.price), 2) as average_item_price
from order_items oi
join orders o
on oi.order_id = o.order_id
left join products p
on oi.product_id = p.product_id
left join category_name_translation t
on p.product_category_name = t.product_category_name
where o.order_status = 'delivered'
group by category_name
order by average_item_price desc; 

-- Rank categories by average freight cost per item
select 
coalesce(t.product_category_name_english, p.product_category_name, 'Unknown') as category_name,
round(avg(oi.freight_value), 2) as average_freight_per_item,
count(*) as items_sold
from order_items oi
join orders o
on oi.order_id = o.order_id
left join products p
on oi.product_id = p.product_id
left join category_name_translation t
on p.product_category_name = t.product_category_name
where o.order_status = 'delivered'
group by category_name
order by average_freight_per_item desc; 

-- Check total revenue across all categories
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
) 
select sum(total_item_revenue) as revenue_all_categories
from category_sales;