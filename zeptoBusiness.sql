create database zepto_sql_project;
use zepto_sql_project;

create table zepto (
sku_id SERIAL PRIMARY KEY,
category VARCHAR(120),
name VARCHAR(150) NOT NULL,
mrp NUMERIC(8,2),
discountPercent NUMERIC(5,2),
availableQunatity INTEGER,
discountedSellingPrice NUMERIC(8,2),
weightInGms INT,
outOfStock BOOLEAN,
quantity INTEGER
);

 -- data exploration-----
 
 -- count of rows--
select count(*) from zepto;

-- sample data--
select * from zepto limit 10;

-- null values-----------------------
select * from zepto where 
category IS NULL 
OR 
name IS NULL 
OR 
mrp IS NULL 
OR discountPercent IS NULL 
OR availableQunatity IS NULL 
OR discountedSellingPrice IS NULL 
OR weightInGms IS NULL 
OR outOfStock IS NULL 
OR quantity IS NULL ;

-- different Product Categories------------
SELECT DISTINCT category from zepto order by category;

-- PROUDUCT in stock and out of stock
select count(*) as InStock from zepto where outOfStock=1;
select count(*) as OutOfStock from zepto where outOfStock =0;

select outOfStock ,count(*) as quantity from zepto group by outOfStock; 
-- OR----------------------
select case
when outOfStock = 1 then 'Instock'
else 'outOfStock' end as Stock_status, count(*) as quantity
from zepto group by Stock_status;

-- Product name present multiple times 
Select Z.name,count(*) as number_of_sku from zepto Z group by z.name having count(z.name)>1 order by z.name;

-- DATA CLEANING -----------------------------------------------------------------

select * from zepto where mrp=0 or discountedSellingPrice=0;

SET SQL_SAFE_UPDATES = 0;

DELETE FROM zepto where mrp=0;

-- convert paise to rupees ----------------------
update zepto 
set mrp=mrp/100.0,
discountedSellingPrice=discountedSellingPrice/100.0;

select * from zepto;

-- ---------------BUSINESS CASE STUDIES -----------------------------------------------------
 -- 1 Find the top 10 best value products based on the discount %age.
  select distinct name,mrp,discountPercent from zepto order by discountPercent desc limit 10;

-- 2 what are the product with high mrp but out of stock.
select distinct name ,mrp,
case when outofstock=1 then 'yes' else 'no' end as outofstock from zepto where outofStock =1 order by mrp desc;

-- 3 calculate estimated revenue for each category.
select category, sum(discountedSellingPrice *availableQunatity)as Total_revenue from zepto group by category order by total_revenue;


-- 4 find all products with mrp >500 and discount <10%.
select distinct name ,mrp,discountPercent from zepto where mrp>500 and discountPercent < 10 order by mrp desc ,discountPercent asc;

-- 5 identify the top 5 categories offering the highest average disc %age.
select category ,round(avg(discountPercent),2) as avgdisc from zepto group by category order by avgdisc desc limit 5;

-- 6 find the price per gram for products above 100g and sort by best value.
 select distinct name ,round(sum(discountedSellingPrice / weightInGms),2) as pricePerGm from zepto where weightInGms >= 100 group by name order by pricePerGm;
 
 -- 7 group the products into categories like low,midium,bulk.
  select name,weightInGms,case
  when weightInGms <=250 THEN 'low' 
  when weightInGms > 250 and weightInGms <1000 then 'medium'
  else 'bulk' end as categories
  from zepto ;
  
  -- 8 what is the total inventory weight per category.
   select category ,sum(weightInGms * availableQunatity) as totalInvWeight from zepto group by category order by totalInvWeight desc;