-- Database Table script

-- customers table
create table customers(
		row_id int primary key,
		customer_id varchar(100),
		customer_name varchar(150),
		segment	varchar(100),
		country varchar(100),
		city varchar(100),
		state varchar(100),
		postalcode int,
		region varchar(50)
);

-- products table
create table products(
		row_id int primary key,
		product_id varchar(20),
		category varchar(20),
		sub_category varchar(20),
		product_name varchar(100)
);


-- Orders Table
create table orders(
		row_id int primary key,
		order_id varchar(50),
		order_date date,
		ship_date date,
		ship_mode varchar(50),
		sales int,
		foreign key(row_id) references customers(row_id) on delete set null,
		foreign key(row_id) references products(row_id) on delete set null
);