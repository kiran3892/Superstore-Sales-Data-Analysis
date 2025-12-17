-- Creating sales view for analysis
create view sales as 
        select 
          o.row_id,
          o.order_id,
          o.order_date,
          o.ship_date,
          o.ship_mode,
          c.customer_id,
          c.customer_name,
          c.segment,
          c.country,
          c.city,
          c.state,
          c.postalcode,
          c.region,
          p.product_id,
          p.category,
          p.sub_category,
          p.product_name,
          o.sales
        from orders o
        inner join customers c on o.row_id = c.row_id
        inner join products p on o.row_id = p.row_id;

select * from sales;