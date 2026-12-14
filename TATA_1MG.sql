use tata1mg_db;


#Q.1 total orders , deliver orders , revenue and AOV of oct 2026

select count(order_id) total_orders from orders 
where year(order_datetime) = 2026 and month(order_datetime) = 10;

select count(order_id) delivered_orders from orders where order_status = "Delivered";
select sum(order_value) revenue from orders where order_status = "Delivered";
select round(sum(order_value)/count(order_id),2 )average_order_value from orders;



#Q.2 list the top 10 cities by number of orders , with each city % share of all orders 
# top 10 cities by total orders  % , share of these cities of total numbers 


select * from cities;

select cities.city_name ,
count(orders.order_id) total_orders,
concat(round ((count(orders.order_id) / (select count(order_id) from orders))*100 , 2), "%")  percent_total_orders
from cities 
join customers
on cities.city_id = customers.city_id
join orders 
on customers.customer_id = orders.customer_id
group by cities.city_name
order by total_orders desc limit 10; 



#Q.3 For each express city.find the % of express orders deliverd after 60 minutes 

with cte1 as (select  cities.city_name, timestampdiff(minute , orders.order_datetime , orders.delivered_datetime) minutes_taken
from cities join customers
using(city_id)
join orders 
using(customer_id)
where orders.delivery_type = "Express")

select city_name,
 concat(round((sum(minutes_taken > 60) / count(minutes_taken)) * 100 ,2 ) , "%") late_orders
 from cte1 
group by city_name
order by late_orders desc limit 10 ;



#Q.4 compare Fever & Cold Sales in sep-oct 2026 with sep-oct 2025. by region with YoY growth % 

select * from products;
select * from orders;
select * from order_items;

with cte1 as (select cities.city_name,
orders.order_datetime,
order_items.quantity * order_items.unit_price as sales
from cities join customers 
using(city_id)
join orders 
using(customer_id)
join order_items 
using(order_id)
join products 
using(product_id)
where products.category = "Fever & Cold"
and order_items.item_status = "fulfilled" ),

cte2025 as (
    select city_name, sum(sales) as sales_25
    from cte1
    where order_datetime >= '2025-09-01' and order_datetime <= '2025-10-31'
    group by city_name
),
cte2026 as (
    select city_name, sum(sales) as sales_26
    from cte1
    where order_datetime >= '2026-09-01' and order_datetime <= '2026-10-31'
    group by city_name
)
select cte2025.city_name, cte2025.sales_25, cte2026.sales_26,
concat(round(((cte2026.sales_26-cte2025.sales_25)/cte2025.sales_25) *100,2), "%") YOY_growth
from cte2025
join cte2026 using (city_name)
order by YOY_growth desc limit 10;

















