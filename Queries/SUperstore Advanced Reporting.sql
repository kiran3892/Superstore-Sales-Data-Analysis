-- Identify best performing city for each region
select
  region,
  city,
  total_sales,
  rank
from (
select
  region,
  city,
  round(sum(sales)) as total_sales,
  rank() over (partition by region order by round(sum(sales)) desc) as rank
from sales
group by 1,2
order by 1, 3 desc)
where rank = 1
order by 1;
-- New york city from East region has more sales followed by Los Ageles from west region
-- Jacksonville from South region has highest sales 44713
--Houston from central region has highest sales

-- Identify worst performing city region wise based on sales.
select
  region,
  city,
  total_sales,
  rank
from (
select
  region,
  city,
  round(sum(sales)) as total_sales,
  dense_rank() over (partition by region order by round(sum(sales)) asc) as rank
from sales
group by 1,2
order by 1, 3 asc)
where rank <= 5
order by 1;


--What are the top 5 products driving overall company Sales?
select
product_name,
product_sales,
Total_sales,
round((product_sales*100/Total_sales),0) as percent_contribution
from (select
      product_name,
      round(sum(sales),0) as product_sales,
      (select round(sum(sales),0) from sales) as Total_sales
      from sales
      group by 1
      order by 2 desc
      limit 5);

-- Delivery performance score by region. 
--(standard delivery scores: <=3 days-100 score, between 4 & 5 - 80score, between 5 & 7 - 60 score, >7 - 40 score)
select
region,
delivery_days,
case when delivery_days <= 3 then '100'
when delivery_days between 4 and 5  then '80'
when delivery_days between 6 and 7 then '60'
when delivery_days >7 then '40'
else '20'
end as delivery_score
from (select
      region,
      round(avg(date_diff(ship_date, order_date)),0) as delivery_days
      from sales
      group by 1);
-- All regions have similar delivery scores


-- Customer distribution:Largest customer clusters by city/segment.
select
city,
count(distinct customer_id) as number_of_customers
from sales
group by 1
order by 2 desc;
--New York city has more customers 349