
# Olist E-commerce Customer Analytics

## Project Objective

Analyze which customers, products, and purchasing behaviors generate the most revenue.

Sao Paulo was the largest market by item revenue, and health and beauty was the highest-revenue product category. Revenue was spread across many buyers: the 10 highest-spending buyers accounted for just 0.51% of item revenue. Most buyers placed only one delivered order during the period.

## Dataset

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

The analysis uses six tables from the Olist dataset.

| Table | What it contains |
|---|---|
| orders | Order ID, customer ID, order status, and purchase date |
| customers | Customer IDs, unique buyer IDs, cities, and states |
| order_items | One row per order item, with its product ID, price, and freight cost |
| products | Product IDs and their original category names |
| category_name_translation | English translations of product category names |
| order_payments | Payment method, payment amount, and number of installments |

Orders were linked to customers using customer_id. Repeat buyers were identified using customer_unique_id, which allows the same person to be recognized across orders. Item revenue was calculated from item prices in delivered orders. Payments were analyzed separately because an order can contain several items and have multiple payment records.

## Database Schema

![Olist database schema](images/olist_erd.png)

## Table creation
[View table creation code](sql/01_create_tables.sql)

## Data cleaning

Replaced the placeholder date `1900-01-01` with `NULL` in the order approval, carrier handoff, and customer delivery dates.

[View data cleaning code](sql/update_datasets.sql)

## Data validation

Checked for duplicate primary keys and missing values, counted orders by status, and reviewed the purchase date range and item prices. Also counted distinct order and customer IDs.

[View data validation code](sql/02_data_validation.sql)

## Basic KPIs

[View KPI queries](sql/03_basic_kpis.sql)

The dataset contains 99,441 orders and 96,096 unique buyers across all order statuses.
Of these orders, 96,478 were delivered and 625 were canceled.

For this analysis, item revenue is the sum of item prices for delivered orders
(`order_status = 'delivered'`), excluding freight charges.

The following averages are also calculated for delivered orders:

- Average order value: total item revenue divided by the number of delivered orders.
- Average items per order: total number of order items divided by the number of delivered orders.
- Average freight cost per order: total freight charges divided by the number of delivered orders.

### Delivered order metrics

| KPI | Result |
|---|---:|
| Total item revenue, excluding freight (BRL) | 13,221,498.11 |
| Average order value, excluding freight (BRL) | 137.04 |
| Average items per order | 1.14 |
| Average freight cost per order (BRL) | 22.79 |

## Sales over time

Revenue is grouped by purchase date and includes only delivered orders. In November 2017, item revenue reached BRL 987,765.37, up BRL 339,517.72 from October. It then fell to BRL 726,033.19 in December.

Monthly changes are calculated between consecutive months in the results. For example, November 2016 is missing from the delivered-order data, so the December 2016 change is measured against October 2016.

## Customer and geographic analysis

[View customer analysis queries](sql/04_customer_analysis.sql)

Among buyers with at least one delivered order, 2,801 placed two or more delivered orders, or approximately 3% of buyers. Most buyers therefore had only one delivered order during the period covered by the dataset.

The geographic analysis compares states by unique buyers, delivered orders, and item revenue. Cities are ranked by delivered orders within each city-state pair.

- Sao Paulo (SP) led all states in item revenue. Its 39,156 unique buyers placed 40,501 delivered orders, generating BRL 5,067,633.16.
- The city of Sao Paulo ranked first with 15,045 delivered orders, followed by Rio de Janeiro with 6,601.
- The 10 highest-spending buyers accounted for BRL 67,565.60, or 0.51% of total item revenue from delivered orders.

## Product and category analysis

[View product analysis queries](sql/05_product_analysis.sql)

- **Sales volume:** Bed, bath, and table products led with 10,953 items sold in delivered orders, followed by health and beauty (9,465) and sports and leisure (8,431).
- **Item revenue:** Health and beauty ranked first at BRL 1,233,131.72, followed by watches and gifts (BRL 1,166,176.98). Bed, bath, and table products ranked third at BRL 1,023,434.76 despite leading in units sold.
- **Average item price:** Computers had the highest average price at BRL 1,098.92 per item.
- **Revenue check:** Item revenue across all categories totaled BRL 13,221,498.11, matching the total reported in Basic KPIs.

## Payment analysis

[View payment analysis queries](sql/06_payment_analysis.sql)

- Credit cards were the most common payment method, used in 74,304 delivered orders, followed by bank slips (19,191 orders).
- Credit card payments totaled BRL 12,101,094.88 across 74,586 payment records, with an average of BRL 162.24 per payment.
- Paying in full was the most common credit card option (24,759 payment records), followed by two installments (12,075) and three installments (10,164).


## Advanced SQL analysis

[View advanced SQL queries](sql/07_advanced_analysis.sql)

- **Repeat purchases:** Among buyers with delivered orders, 90,557 placed one order, 2,573 placed exactly two, and 228 placed three or more.
- **Revenue share:** Health and beauty accounted for 9.33% of total item revenue, followed by watches and gifts (8.82%) and bed, bath, and table products (7.74%).


## SQL skills used

- Combined order, customer, product, and payment data using JOIN and LEFT JOIN.
- Used GROUP BY to get the revenue per category and HAVING to filter the buyers with more than one delivered order.
- Used CTEs (WITH) to calculate order totals and a subquery to find orders above the average order value.
- Used CASE to segment buyers by purchase frequency.
- Employed DENSE_RANK() to rank categories by revenue and PARTITION BY to identify the top category in each state.
- Compared each month's revenue with revenue from the previous available month using LAG(). Calculated cumulative revenue using SUM() OVER.

## Key findings

- Delivered orders generated BRL 13,221,498.11 in item revenue, excluding freight.
- The state of Sao Paulo had the highest item revenue at BRL 5,067,633.16 and the highest number of delivered orders at 40,501.
- Health and beauty was the top category by total item revenue (BRL 1,233,131.72), while bed, bath and table was the top category by volume (10,953 items sold).
- Most buyers had one delivered order in the period. There were 90,557 buyers with one, 2,573 with two and 228 with three or more.
- The 10 buyers who paid the most generated BRL 67,565.60 in item revenue.
- The most popular payment method was credit card, with 74,304 delivered orders. Bank slips came second and were used in 19,191 orders.

## Limitations

- Sales metrics are based on delivered orders only. The monthly revenue is summed by the month when customers placed orders.
- Repeat purchases are counted only in the time frame of the data. A buyer with one order in this period may have had other orders before or after this period.
- We ranked categories by item revenue. We cannot identify the most profitable categories without data on product costs.
- A customer can use more than one payment method for an order. Thus, summing order counts by payment methods can double count orders.
