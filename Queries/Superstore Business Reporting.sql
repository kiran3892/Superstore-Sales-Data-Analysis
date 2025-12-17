--Which customers spent the most? (Top Customers)
select
  customer_name,
  round(sum(sales),0) as Amount_spent
from sales
group by 1
order by 2 desc 
limit 10;
--Customer 'Seam Miller' has spent most i.e., $25,043/-
-- Customers 'Lela Donovan, Thais Sissman' spent lowest $ 5/- each

--Customer Segmentation: Which segment is most profitable?
select 
  segment,
  round(sum(sales),0) as total_sales
from sales
group by 1
order by 2 desc;
-- Consumer segent generated highest sales for the company followed by Corporate and Home office

-- What is the sales contribution by Region (East/West/South/Central)?
select 
  region,
  round(sum(sales),0) as Total_Sales
from sales
group by 1
order by 2 desc;
-- Region West has highest sales followed by East
-- Region south has lowest sales

-- Which shipping mode has the highest delivery time?
select
  ship_mode,
  round(avg(datediff(ship_date, order_date)),0) as delivery_time
from sales
group by 1
order by 2 asc;
--The Ship mode standard class has highest delivery time

--Year over year sales growth trend
with yearly_sales as(
select
  year(order_date) as year,
  round(sum(sales),0) as Total_sales
from sales
group by 1
order by 1
),
lag_sales as(
  select
    year,
    Total_sales,
    lag(Total_Sales) over (order by year) as prev_year_sales
  from yearly_sales
  order by 1
)
select
  year,
  Total_sales,
  prev_year_sales,
  round(((Total_sales - prev_year_sales)/prev_year_sales*100),0) as Growth_Trend
from lag_sales;
-- Sales in 2016 shown negative growth trend compared to previous year 2015
-- Sales in 2017 showed highest positive growth trend (31%) compared to previous year 2016
-- Sales in 2018 showed less postive growth trend of 20% which is 11% less than previous year growth trend.

-- Month Over Month Growth trend
with monthly_sales as(
select
  month(order_date) as month,
  date_format(order_date,'MMMM') as month_name,
  round(sum(sales),0) as Total_sales
from sales
group by 1,2
order by 1
),
lag_sales as(
  select
    month,
    month_name,
    Total_sales,
    lag(Total_Sales) over (order by month) as prev_month_sales
  from monthly_sales
  order by 1
)
select
  month,
  month_name,
  Total_sales,
  prev_month_sales,
  round(((Total_sales - prev_month_sales)/prev_month_sales*100),0) as Growth_Trend
from lag_sales;
