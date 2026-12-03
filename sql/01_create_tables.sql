-- Creating Tables
create table customers(
	customer_id varchar(50) primary key,
    customer_unique_id varchar(50) not null, 
    customer_zip_code_prefix varchar(10),
    customer_city varchar(50),
    customer_state varchar(5)
);

create table orders(
	order_id varchar(50) primary key,
    customer_id varchar(50) not null,
    order_status varchar(20),
    order_purchase_timestamp date,
    order_approved_at date,
	order_delivered_carrier_date date,
    order_delivered_customer_date date,
    order_estimated_delivery_date date,
    
    foreign key(customer_id) 
    references customers(customer_id)
);

create table products(
	product_id varchar(50) primary key,
    product_category_name varchar(100),
    product_name_lenght int,
    product_description_lenght int,
    product_photos_qty int,
    product_weight_g int,
    product_length_cm int,
    product_height_cm int,
    product_width_cm int
);

create table category_name_translation(
	product_category_name varchar(100) primary key,
    product_category_name_english varchar(100)
);

create table order_items(
	order_id varchar(50) not null,
    order_item_id int not null,
    product_id varchar(50) not null,
    seller_id varchar(50) not null,
    shipping_limit_date date,
	price decimal(10,2),
	freight_value decimal(10,2),
    
    primary key(order_id, order_item_id),
    
    foreign key(order_id) references orders(order_id),
    foreign key(product_id) references products(product_id)
);

create table order_payments(
	order_id varchar(50),
	payment_sequential int,
	payment_type varchar(30),
	payment_installments int,
	payment_value decimal(10,2),
    
    primary key(order_id, payment_sequential),
    foreign key(order_id) references orders(order_id)
);