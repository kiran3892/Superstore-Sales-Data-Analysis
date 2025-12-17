-- What is the Customer Lifetime Value (CLV) for each customer?
with customer_particulars as (
  select
  distinct(customer_id),
  customer_name,
  round(avg(sales),0) as Average_purchase_value,
  count(*) as purchase_freqency,
  max(order_date) as last_order,
  min(order_date) as first_order,
  round(datediff(max(order_date), min(order_date))/365,2) as active_years
from sales
group by 1,2
order by 1
)
select
  customer_id,
  customer_name,
  Average_purchase_value,
  purchase_freqency,
  active_years,
  round((Average_purchase_value * purchase_freqency * active_years),0) as Customer_lifespan_value_CLV
from customer_particulars
order by Customer_lifespan_value_CLV desc;
-- Customer 'Sean Miller' has highest CLV $89,423/-

-- Which product needs a price increase (high demand + low profit)?
with product_details as (
  select
  distinct(product_name) as product_name,
  count(*) as ordering_frequency,
  round(sum(sales),0) as total_sales
from sales
group by 1
),
quartiles as (
  select
    product_name,
    ordering_frequency,
    ntile(4) over (order by ordering_frequency desc) as orders_quartile,
    total_sales,
    ntile(4) over (order by total_sales desc) as sales_quartile
from product_details
)
select
  product_name,
  orders_quartile,
  sales_quartile
from quartiles
where orders_quartile = 1 and sales_quartile = 4
order by 1;
-- A total of 35 products were found to be having high demand but low profit.
-- Increasing prices of these products will increase profit margins.

--Basket Analysis: Which products are often ordered together? (Order ID–level analysis)
select
  s1.order_id,
  s1.product_name as product_1,
  s2.product_name as product_2
from sales s1
join sales s2 on s1.order_id = s2.order_id
      and s1.product_name < s2.product_name
order by 1
limit 100;

-- Region-level seasonality patterns in sales.
select * 
from (select
            distinct region,
            month(order_date) as month,
            date_format(order_date, 'MMMM') as month_name,
            round(sum(sales),0) as total_sales,
            rank() over (partition by region order by round(sum(sales),0) desc) as montly_sales_rank
            from sales
            group by 1,2,3
            order by 1, 4 desc)
where montly_sales_rank = 1
order by 1,2;

-- Monthly Sales Forecasting (simple SQL trend-based approximation)?
with monthly_sales as (
  select
  year(order_date) as year,
  month(order_date) as month,
  date_format(order_date, 'MMMM') as month_name,
  round(sum(sales),0) as total_sales
from sales
group by 1,2,3
order by 1,2
),
lag_sales as (
  select
    year,
    month,
    month_name,
    total_sales,
    coalesce(lag(total_sales) over (partition by month_name order by total_sales),0) as previous_month_sales
  from monthly_sales
),growth_trend as (
select 
*,
round(try_divide(total_sales - previous_month_sales,previous_month_sales)*100,0) as monthly_growth_trend
from lag_sales
order by 2
)
select
    month_name,
    round(avg(total_sales),0) as Average_monthly_sales,
    round(avg(monthly_growth_trend),0) as avg_growth_trend,
    round((avg(total_sales) * (1+(avg(monthly_growth_trend)/100))),0) as next_year_montly_forecast_sales
from growth_trend
where monthly_growth_trend is not null
group by 1;

-- Identify customers who stopped buying (churn detection Year wise) 
with customer_active_days as (
  select
    year(order_date) as year,
    customer_name,
    datediff(max(order_date), min(order_date)) as active_days
  from sales
  group by 1,2
),
status as(
  select
    year,
    customer_name,
    active_days,
    case when active_days > 180 then 'Inactive'
    else 'active' 
    end as status
  from customer_active_days
)
select
  year,
  status,
  count(*) as customers
from status
group by 1,2
order by 1;

-- Detect outliers in sales using Z-score/IQR in SQL.
-- METHOD 1: Z-Score Method (Most Common)
          -- Z score = (Sample value - Sample Mean)/Standard Deviation
          -- if Z Score > +_ 3 Indicated Outliers
with sales_sd as (
  select
    distinct product_id,
    product_name,
    round(sum(sales),0) as total_sales,
    (select round(avg(sales),0) from sales) as Avg_sales,
    (select round(stddev(sales),2) from sales) as sd_sales
  from sales
  group by 1,2
  order by 1
),
z_score as (
  select
    product_id,
    product_name,
    total_sales,
    Avg_sales,
    sd_sales,
    round(((total_sales - Avg_sales)/sd_sales),1) as z_score
  from sales_sd
)
select 
  product_id,
  product_name,
  z_score,
  case when z_score >= 3 then 'Outlier'
  else 'Normal'
  end as status
from z_score
order by 1;

-- METHOD 2: Inter Quartile Range (IQR) Method (Business-Friendly & Robust)
            -- Using Percentile_approx () function
            -- Percentile_approx('column_name', 0.25) = q1 Gives 25% distribution of values Also called as Lower bound (Low value)
            -- Percentile_approx('column_name', 0.50) = q2 Gives 50% distribution of values Also called as Median (Regular) most of the data located here
            -- Percentile_approx('column_name', 0.75) = q3 Gives 75% distribution of values Also called as Upper bound (High value)
            -- (Q1 - 1.5*IQR) results lowest possible sale value
            -- (Q3 + 1.5*IQR) results highest possible sale value
            -- IQR = q3-q1
select
  order_id,
  sales
from (
  select
    order_id, 
    sales,
    round(percentile_approx(sales,0.25),2) as Q1,
    round(percentile_approx(sales,0.75),2) as Q3,
    round((percentile_approx(sales,0.75) - percentile_approx(sales,0.25)),2) as IQR
  from sales
  group by 1,2) q 
where sales < (Q1 - 1.5*IQR) or sales > (Q3 + 1.5*IQR)
order by 2 desc;

-- Contribution Margin: Sales % contribution of each category to total revenue.
with category_sales as (
  select
  distinct category,
  round(sum(sales),0) as category_sales,
  (select round(sum(sales),0) from sales) as total_sales
from sales
group by 1
order by 1
)
select 
  category,
  category_sales,
  total_sales,
  round((category_sales/total_sales)*100,0) as contribution_margin
from category_sales
order by 4 desc;

-- Pareto Analysis:Top 20% customers contributing to 80% sales.
with customers_amount as (
  select
  customer_name,
  round(sum(sales),0) as order_amount,
  (select round(sum(sales),0) from sales) as store_total_sales
from sales
group by 1
order by 2 desc
),
contribution as 
(
  select
    customer_name,
    order_amount,
    store_total_sales,
    round((order_amount/store_total_sales)*100,3) as contribution
  from customers_amount
),
lag_contribution as (
  select
    customer_name,
    order_amount,
    store_total_sales,
    contribution,
    round(sum(contribution) over (order by contribution desc),3) as cumulative_contribution
  from contribution
)
select
 * from lag_contribution
 where cumulative_contribution <=80 
 order by 2 desc;


-- RFM Analysis (Recency, Frequency, Monetary) in SQL.
-- Method 1. RFM using CONCAT() function
with rfm as (
  select
      customer_id,
      customer_name,
      datediff(now(), max(order_date)) as recency,
      count(*) as frequency,
      round(sum(sales),0) as monetary
  from sales
  group by 1,2
  order by 1
  ),
  rfm_ntiles as 
  (
    select
        customer_id,
        customer_name,
        recency,
        ntile(5) over (order by recency desc) as r_score,
        frequency,
        ntile(5) over (order by frequency desc) as f_score,
        monetary,
        ntile(5) over (order by monetary desc) as m_score
    from rfm
  ),
  rfm_score as (
    select
      customer_id,
      customer_name,
      concat(r_score, f_score, m_score) as rfm_score
    from rfm_ntiles
  )
  select
    customer_id,
    customer_name,
    rfm_score,
    case when rfm_score = 111 then 'lost customer'
    when rfm_score = 155 then 'customer at risk'
    when rfm_score = 355 then 'potential loyal customer'
    when rfm_score = 455 then 'loyal customers'
    when rfm_score > 554 then 'champion customer'
    else 'regular'
    end as status
  from rfm_score
  order by 3 desc;


-- Method 2. RFM using multiplying RFM
with rfm as (
  select
      customer_id,
      customer_name,
      datediff(now(), max(order_date)) as recency,
      count(*) as frequency,
      round(sum(sales),0) as monetary
  from sales
  group by 1,2
  order by 1
  ),
  rfm_ntiles as 
  (
    select
        customer_id,
        customer_name,
        recency,
        ntile(5) over (order by recency desc) as r_score,
        frequency,
        ntile(5) over (order by frequency desc) as f_score,
        monetary,
        ntile(5) over (order by monetary desc) as m_score
    from rfm
  ),
  rfm_score as (
    select
      customer_id,
      customer_name,
      (r_score*100 + f_score*10 + m_score) as rfm_score
    from rfm_ntiles
  )
  select
    customer_id,
    customer_name,
    rfm_score,
    case when rfm_score = 111 then 'lost customer'
    when rfm_score = 155 then 'customer at risk'
    when rfm_score = 355 then 'potential loyal customer'
    when rfm_score = 455 then 'loyal customers'
    when rfm_score > 554 then 'champion customer'
    else 'regular'
    end as status
  from rfm_score
  order by 3 desc;
