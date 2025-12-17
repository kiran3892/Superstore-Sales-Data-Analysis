--1.Total order, total orders, total customers, total products, total Sales
select 
count(distinct(order_id)) as Total_Orders,
count(distinct(customer_id)) as Total_Customers,
count(distinct(product_id)) as Total_Products,
round(sum(sales),2) as Total_Sales 
from sales; 
-- Total orders were 4922
-- Total customers were 793
-- Total products were 1861
-- Total Sales were Rs.22,61,536.78/-

-- 2. Top 10 Cities generating highest sales
select  
  distinct city, 
  round(sum(sales),2) as Total_Sales 
from sales 
group by city
order by Total_Sales desc
limit 10; 
-- Top 10 cities with highest sales were New York City, Los Angeles, Seattle, San Francisco, Philadelphia, Houston, Chicago, San Diego, Jacksonville, Detroit

--3.Which product categories generate the highest sales?
select
  distinct(category), 
  round(sum(sales),2) as Total_Sales 
from sales 
group by category
order by Total_Sales desc;
-- Product categories with highest sales were Technology followed by Furniture, Office Supplies

-- 4.Which sub-categories are most frequently sold?
select
  distinct(sub_category) as Sub_category, 
  count(*) as Frequency
from sales 
group by 1
order by 2 desc;
-- Binders has highest frequency of ordering
-- Copiers has lowest frequency of ordering


-- 5.What is the average order value (AOV)?
select 
  round(avg(sales),2) as Average_Order_Value 
from sales;
-- Average order value is $.230.77/-

-- How many orders were shipped in each ship mode?
SELECT 
  ship_mode,
  count(*) as orders_per_mode
from sales
group by 1
order by 2 desc;
-- Highest orders were shippned through Standard Class (5859) followed by Second Class (1902), First Class (1501), Same Day (538).

-- Which states generate the most revenue?
select
  state,
  round(sum(sales),0) as sales
from sales
group by 1
order by 2 desc;
-- California generated high revenue
-- North Dakota generated least revenue

-- What is the monthly trend of sales?
select
  month(order_date) as Month,
  date_format(order_date, 'MMMM') as Month_Name,
  round(sum(sales),0) as Total_sales
from sales
group by 1,2
order by 3 desc;
--Highest sales were happened in November followed by December, September and October
--Indicating year end quarter is the busiest quarter for sales

-- Average duration between ordering & shipping?
select
  round(avg(datediff(ship_date, order_date)),0) as Average_shipping_time
from sales;
-- Average shipping time is 4 days

-- Company sales performance over years
select
  year(order_date) as Year,
  round(sum(sales),0) as Total_sales
from sales
group by 1
order by 1 asc, 2 desc;