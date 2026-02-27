
CREATE TABLE sales_store (
transaction_id VARCHAR(15),
customer_id VARCHAR (15),
customer_name VARCHAR (38),
customer_age INT,
gender VARCHAR (15),
product_id VARCHAR (15),
product_name VARCHAR (15),
product_category VARCHAR (15),
quantiy INT,
pree FLOAT,s
payment_mode VARCHAR (15),
purchase_date DATE,
time_of_purchase TIME,
status VARCHAR (15)
);

select * from sales_store;
set DATEFORMAT dmy 
BULK INSERT sales_store
FROM 'C:\Users\smabb\OneDrive\Desktop\store\sales.csv '
    WITH (
         FIRSTROW=2,
         FIELDTERMINATOR=',',
         ROWTERMINATOR='\n'
    );

    --data cleaning
    select * from sales_store;
    select * into sales from sales_store;
    select * from sales;
    

    select transaction_id,count(*) from sales
    group by transaction_id 
    having count(transaction_id)>1

    with CTE AS(
    select * , row_number() over (partition by transaction_id order by transaction_id) as row_num
    from sales
)
    --delete from cte
    --where row_num=2
    select * from CTE 
    where transaction_id IN ('TXN240646','TXN342128','TXN855235','TXN981773')


    
    --corect the header value 

    EXEC sp_rename'sales.quantiy','quantity','COLUMN'
    EXEC sp_rename'sales.pree','price','COLUMN'
    EXEC sp_rename 'sales.time_of_purchase','purchase_time','COLUMN'


    --to check the data type
    select column_name,data_type 
    from INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME='sales'


    --check null
    select * from sales
    where transaction_id is null
    or
    customer_id is null
    or 
    customer_name is null
    or
    customer_age is null
    or 
    gender is null
    or
    product_id is null
    or
    product_name is null
    or
    product_category is null
    or 
    quantity is null
    or
    price is null
    or 
    payment_mode is null
    or
    purchase_date is null
    or 
    time_of_purchase is null
    
    delete from sales
    where transaction_id is null
    
    --fill null values
    select * from sales
    where customer_name='Ehsaan Ram' 
    update sales
    set customer_id='CUST9494'
    where transaction_id='TXN977900'

    select * from sales
    where customer_name='Damini Raju' 
    UPDATE sales
    set customer_id='CUST1401'
    WHERE transaction_id='TXN985663'


    select * from sales
    where customer_id='CUST1003' 
    UPDATE sales
    set customer_name='Mahika Saini',customer_age='35',gender='Male'
    WHERE customer_id='CUST1003'


    --data cleaning
    SELECT DISTINCT gender
    from sales

    update sales
    set gender='M'
    where gender ='Male'

    update sales
    set gender='F'
    where gender ='Female'

    SELECT DISTINCT payment_mode
    from sales
    update sales
    set payment_mode='Credit Card'
    where payment_mode ='CC'
 
 --DATA ANALYSIS
 --1. what are the top 5 most selling products by quantity
 
   select top 5 product_name, sum(quantity) as total_quantity_sold
   from sales 
   where status='delivered'
   group by product_name 
   order by total_quantity_sold DESC;

   --business problem : we dont which products are most in demand
   --solution: help prioritize stock and boost sales through targeted promotions
   
   --2. which products are most frequent cancelled
   
   select product_name,count(*) as total_cancelled
   from sales 
   where status='cancelled'
   GROUP by product_name
   order by total_cancelled DESC
    
   --business problem : frequent cancellation affect revenue and trust.
   --business impact : identify poor performing product to improve quality or remove from catalog
   
   

   --3.top 5 highest spending customers?
   select * from sales
   select top 5 customer_name,
     format(sum(price*quantity),'C0','en-IN') as total_Sales
   from sales
   group by customer_name
   order by total_sales DESC

   --business problem : identify vip customers
   --business impact : personalized offers,loyalty,rewards for vip customers


   --4.product category generate highest revenue
   select * from sales
   select top 5 product_category, 
   format(sum(price*quantity),'C0','en-IN') as Revenue
   from sales
   group by product_category
   order by sum(price*quantity) DESC

   --business problem solved : basically we find the top performing product categories for boosting our sales and increase our stocks

   --5. what is the return/cancellation rate per product category?
   --cancellation
   select product_category,
       format(count(CASE when status='cancelled'then 1 end)*100.0/count(*),'N3') + ' %'as cancelled_percent
        from sales
        group by product_category
        order by cancelled_percent DESC

    --return
    select product_category,
       format(count(CASE when status='returned'then 1 end)*100.0/count(*),'N3') + ' %'as returned_percent
        from sales
        group by product_category
        order by returned_percent DESC

        --business problem solved: monitor dissatisfcation trends per categories

   --6. what is most preferred payment mode?
   select *  from sales
   select payment_mode,count(payment_mode) as total_count
   from sales 
   group by payment_mode
   order by total_count
      
  --business problem: knows the payment method options
   --solution: streamline payment process , priortize upi method

   --7.how does age group affect purchasing behaviour?
    
    select 
          case
              when customer_age between 18 and 25 then '18-25'
              when customer_age between 26 and 35 then '26-35'
              when customer_age between 36 and 50 then '36-50'
              ELSE '51+'
          end as customer_age,
          format(sum(price*quantity),'C0','en-IN') as total_purchase
      from sales
      group by
          case
              when customer_age between 18 and 25 then '18-25'
              when customer_age between 26 and 35 then '26-35'
              when customer_age between 36 and 50 then '36-50'
              ELSE '51+'
          end
      order by total_purchase DESC

      --business problem : like we have to identify the customer demographics.
      --business impact : targeted marketing and product recomondation by age group.

--8. monthly sales trend ?
    select
       year(purchase_date) as Years,
       Month(purchase_date) as Months,
       FORMAT(SUM(price*quantity),'C0','en-IN') as total_sales,
       sum(quantity) as total_quantity
from sales
group by year(purchase_date),Month(purchase_date)
order by Months






