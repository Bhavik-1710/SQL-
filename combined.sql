use online_food_delivery;

~~1.Get the top 5 customers bases on total orders placed
~~we need name of the customers and total orders, (customers and Orders - count rows with group by customers id & order by desc & limit for top 5)

select c.customer_name, count(o.order_id) as Total_orders
from customers c join orders o
on c.customer_id = o.customer_id
group by c.customer_name, c.customer_id
order by Total_orders desc
limit 5;

~~2.show total amount spent by each customer
(customer Name, Customer id, Total amount( od.quantity * mi. price), group by customer_id & need order table

select c.customer_name, c.customer_id, sum(mi.price*od.quantity) as Total_spend_amount
from customers c join orders o
on c.customer_id = o.customer_id
join order_details od
on o.order_id = od.order_id
join menu_item mi
on od.item_id = mi.item_id
group by c.customer_name, c.customer_id
order by Total_spend_amount desc;

~~3. which rest has served highest number of customers
Rest name, for no of customer count(distinct customer_id) group by rest name, join cutsomer with order and with rest

select r.rest_name, r.rest_id, count(distinct o.customer_id) as Unique_customers
from restaurant r join orders o
on r.rest_id = o.rest_id
group by r.rest_name, r.rest_id
order by Unique_customers desc;


limit 1;

~~4.Find top 3 most frequently ordered items.

select od.item_id, mi.item_name, count(od.order_details_id) as no_of_items_orderd
from order_details od join menu_item mi
on od.item_id = mi.item_id
group by od.item_id, mi.item_id
order by count(od.order_details_id)
limit 3;

~~5.Get list of customers who have placed more than 3 orders.

select c.customer_id, c.customer_name, count(o.order_id) as no_of_order_placed
from customers c join orders o
on c.customer_id = o.customer_id
group by c.customer_id, c.customer_name
having  no_of_order_placed > 3
order by no_of_order_placed;


~~6.Find average quantity per order per restaurant

select r.rest_name, o.order_id, avg(od.quantity) as average_qty
from restaurant r join orders o
on r.rest_id = o.rest_id
join order_details od
on o.order_id = od.order_id
group by r.rest_name, o.order_id;

~~7.List customers and the restaurant theyve orderd from more than once 

select c.customer_name, r.rest_name, count(o.order_id) as No_of_order
from customers c join orders o
on c.customer_id = o.customer_id
join restaurant r
on o.rest_id = r.rest_id
group by c.customer_name, r.rest_name 
having  count(o.order_id) > 1;

~~8.Identify the top 3 revenue generating restaurant.

select r.rest_name, sum(od.quantity*mi.price) as revenue
from restaurant r join menu_item mi
on r.rest_id = mi.rest_id
join order_details od
on mi.item_id = od.item_id
group by r.rest_name
order by revenue desc
limit 3;



use online_food_delivery;

\\procedure - made of several steps, it can update, insert, delete and bring result as per input

~~orders for specific customers

delimiter //
create procedure orderbycust (in cust_id int)
begin
select *
from orders 
where customer_id = cust_id;
end //
delimiter ;

call orderbycust (30);

~~ customers in specific city

delimiter //
create procedure custbycity (in city_name varchar(5))
begin
select *
from customers
where city = city_name;
end //
delimiter ;

call custbycity ('Delhi');

~~ best selling menu items 

delimiter //
create procedure bestsellingitems (in limit_num int)
begin
select mi.item_name, sum(od.quantity*mi.price) as total_sold
from menu_item mi join order_details od
on mi.item_id = od.item_id
group by mi.item_name
order by total_sold desc
limit limit_num;
end //
delimiter ;

call bestsellingitems(5);

~~rest in specific city

delimiter //
create procedure restcity ( in city_name varchar(10))
begin 
select r.rest_id, r.rest_name, r.city
from restaurant r
where r.city = city_name;
end //
delimiter ;

call restcity ('Delhi');

delimiter //
create procedure towdatesrev (in start_date date, in end_date date)
begin
select sum(mi.price*od.quantity) as total_rev
from orders o join order_details od
on o.order_id = od.order_id
join menu_item mi
on od.item_id = mi.item_id
where o.order_date between start_date AND end_date;
end //
delimiter ;

call towdatesrev ('2024-01-01', '2024-01-31');

DROP PROCEDURE towdatesrev;

delimiter //
create procedure topcust (in limit_num int)
begin
select c.customer_name, count(o.order_id) as total_orders
from customers c join orders o 
on c.customer_id = o.customer_id
group by c.customer_name
order by total_orders desc	
limit limit_num;
end //
delimiter ;

call topcust ('5');

~~orders for specific rest

delimiter //
create procedure specificrestdetails (in restaurant_id_no int)
begin
select order_id, customer_id, rest_id, order_date
from orders
where rest_id = restaurant_id_no;
end //
delimiter ;

call specificrestdetails (25);


~~order_date for each customers 

delimiter //
create procedure earlierorderdate ()
begin
select customer_id, min(order_date) as first_order
from orders
group by customer_id;
end //
delimiter ;

call earlierorderdate ();
use online_food_delivery;

~~customer sign up catagory 

select customer_id, customer_name, signup_date,	
case
when signup_date <= '2023-12-31' then 'Early bid'
when signup_date between '2024-01-01' and '2024-12-31' then 'Regular'
when signup_date between '2025-01-01' and '2025-12-31' then 'New'
end as catagory
from customers;

~~customers with maximum orders

select c.customer_id, c.customer_name, count(o.order_id) as maximum_orders
from customers c join orders o
on c.customer_id = o.customer_id
group by c.customer_id , c.customer_name
having count(o.order_id) = (select max(no_of_orders)
from (select customer_id, count(order_id) as no_of_orders
from orders
group by customer_id) as total_orders);

~~show menu items priced above average price

select item_id, item_name, price 
from menu_item
group by item_id, item_name
having price > 
(select avg(price) as avg_price
from menu_item);



~~rest having more than avg items

select rest_id, count(item_id) as items_count
from menu_item
group by rest_id
having count(item_id) > (select avg(no_of_items)
from (select count(item_id) as no_of_items
from menu_item
group by rest_id) as avg_items);

~~monthly order summary having order count more than 50

with monthly_orders as 
(select month(order_date) as Month_NO, count(order_id) as no_of_orders
from orders
group by month(order_date))

select *
from monthly_orders
having no_of_orders > 50
order by Month_NO;
use online_food_delivery;

~~rest size catagory

select rest_id, count(item_id) as no_of_items,
case
when count(item_id) < 5 then 'Small'
when count(item_id) between 5 and 10 then 'Medium'
when count(item_id) > 10 then 'Large'
end
as rest_catagory
from menu_item
group by rest_id;  

~~order per coustomers and rank them

with order_per_cust as
(select customer_id, count(order_id) as total_orders
from orders
group by customer_id)

select customer_id, total_orders, rank() over (order by total_orders desc) as ranking
from order_per_cust;

~~top 3 rest by revenue

create temporary table restbyrev as
select r.rest_id, r.rest_name, sum(od.quantity*mi.price) as total_rev
from restaurant r join menu_item mi
on r.rest_id = mi.rest_id
join order_details od
on mi.item_id = od.item_id
group by r.rest_id, r.rest_name;

select *
from restbyrev
order by total_rev desc
limit 3;

~~store orderd last 7 days

create temporary table daywiseorders as
select *
from orders
order by order_date desc; 

select *, dense_rank () over (order by order_date desc) as days
from orders;

~~total spend per customers

create view per_customer_spend as
select c.customer_id, c.customer_name, sum(od.quantity*mi.price) as total_spend
from customers c join orders o
on c.customer_id = o.customer_id
join order_details od
on o.order_id = od.order_id
join menu_item mi
on od.item_id = mi.item_id
group by c.customer_id, c.customer_name
order by sum(od.quantity*mi.price) desc ;

select *
from per_customer_spend;


use online_food_delivery;

~~ count orders placed by metro vs non metro customers

select *, case
when city in ( 'Delhi', 'Mumbai', 'Kolkata', 'Chennai') then 'Metro_city'
else 'Non_metro'
end as city_catagory
from customers
group by city_catagory;

select count(distinct customer_id)
from customers;use Online_food_delivery;

~~Theme : SQL Logic mastery: smart decisions with case whens

if marks are greater than 90 = excellent, greater than 70 = good, other than = need improvement;
select students name, marks, performance (not given directly in table) for this we need to apply case when condition.
case 
when marks > 90 - then "excellent"
when marks > 70 - then "good"
else "need improvement"
end
as performance;

we can use it inside select, order by,  group by, having, any aggregate function.

~~1. tag customers base on the city, if they are from mumbai city or delhi city tag them as metro city, unless all other tag them as non metro.
(cutsomer_id, customer name, city, taging)

select customer_id, customer_name, city,
	case
	when city = 'mumbai' then 'Metro_customer'
	when city = 'Delhi' then 'Metro_customer'
	else 'Non_metro' 
	end
	as city_type
from customers;

~~2. count orders placed by metro vs non metro customers
city type, count(order_id) as total orders placed , group by metro adn non metro 

select 
case
when c.city in ('Delhi', 'Mumbai', 'Chennai', 'Kolkata') then 'Metro'
else 'Non_Metro'
end
as Customer_type, count(*) as total_orders
from orders o join customers c
on o.customer_id = c.customer_id
group by 
case
when c.city in ('Delhi', 'Mumbai', 'Chennai', 'Kolkata') then 'Metro'
else 'Non_Metro'
end;

~~3. high vs low order value based on total price
order_id, total price, high vs low condition

select o.order_id, sum(mi.price*od.quantity) as Order_value, 
case
when sum(mi.price*od.quantity) > 1000 then 'High_Value'
else 'Low_Value'
end 
as Order_catagory
from orders o join order_details od
on o.order_id = od.order_id
join menu_item mi
on od.item_id = mi.item_id
group by o.order_id;

~~4.Conditional Count – How Many High Value Orders (ABOVE ₹500) & low value orders (BELOW ₹500) \\need to discuss

select  
case
when sum(mi.price*od.quantity) > 500 then 'High_Value'
else 'Low_Value'
end 
as Order_catagory, count(*) as total_orders
from orders o join order_details od
on o.order_id = od.order_id
join menu_item mi
on od.item_id = mi.item_id
group by 
case
when sum(mi.price*od.quantity) > 500 then 'High_Value'
else 'Low_Value'
end ;

~~5.:Categorize Restaurants Based on Year of Registration as an old or new partner (BEFORE 2025 AS OLD PARTNER) 

select rest_id, rest_name, reg_date,
case
when date (reg_date) > '2025-01-01' then 'New_partner'
else 'Old_partner'
end
as Partner_catagory
from restaurant;

~~6.Tag Each Item as "Premium", "Standard", or "Economy" Based on Price ( Price > ₹500 → 'Premium' , ₹201 to ₹500 → 'Standard' , ≤ ₹200 → 'Economy' )

select item_name, price, 
case
when price > 500 then 'Premium'
when price between 201 and  500 then 'Standard'
when price <= 200 then 'Economy'
else 'null'
end
as Price_catagory
from menu_item;

~~7. Reward Tier to customers Based on Number of Orders Placed (( >= 10 ) Gold, (BETWEEN 5 AND 9 ) Silver, (<9) Bronze) 

select customer_id, count(order_id) as no_of_orders, 
case 
when count(order_id) >= '10' then 'Gold'
when count(order_id) between 5 and 9 then 'Silver'
when count(order_id) < '10' then 'Bronze'
else 'Unkown'
end 
as Customer_catagory
from orders
group by customer_id;

~~8. Classify Customers as "Active", "Moderate", or "Inactive" Based on Signup Year (If signed up in 2025 → 'Active' ,   in 2024 → 'Moderate ,  Else → 'Inactive)

select customer_id, customer_name, signup_date,
case
when  year(signup_date) = '2025' then 'Active'
when  year(signup_date) = '2024' then 'Moderate'
else 'Inactive'
end
as Customer_status
from customers;use online_food_delivery;

~~1. find the customers who placed more orders then the average no of orders per customers.

select customer_id, customer_name
from customers
where customer_id in (select customer_id
from orders
group by customer_id
having count(order_id)> 

(select avg(order_count)
from (select customer_id, count(order_id) as order_count
from orders
group by customer_id) as customer_orders));

~~2. show me the customers who never orderd from the restaurant located in their city;
\\output view ~ customers_id , Customre_name, city, will use not exists and in that we will find the customers who has placed from their own city
\\select 1 is only for check the condition, while select * will fetch all the data which havey for engine to load.
\\not exists will use when we need to check data row by row

select customer_id, customer_name, city
from customers c
where not exists 
(select 1
from orders o join restaurant r
on o.rest_id = r.rest_id
where c.customer_id = o.customer_id and c.city = r.city);

~~3.for each city, list restaurant with the highest total revenue
\\ city, rest_name, total revenue, for highest we need to use order by

select r.rest_name, r.city 
from restaurant r
where (r.rest_id, r.city) in (
select r.rest_id, r2.city
from restaurant r2 join orders o
on r2.rest_id = o.rest_id
join order_details od
on o.order_id = o.order_id
join menu_item mi
on od.item_id = mi.item_id
group by r2.rest_id, r2.city
having sum(mi.price*od.quantity) = 
(
select max(total_revenue)
from (select r3.city as city_name, r3.rest_id, sum(mi.price*od.quantity) as total_revenue
from restaurant r3 join orders o
on r3.rest_id = o.rest_id
join order_details od
on o.order_id = od.order_id
join menu_item mi
on od.item_id = mi.item_id 
group by r3.city, r3.rest_id) as city_revenues
where city_revenues.city_name = r2.city)
);

\\chat gpt solution
WITH CityRevenue AS (
    SELECT
        r.city,
        r.rest_name,
        SUM(mi.price * od.quantity) AS total_revenue,
        ROW_NUMBER() OVER(PARTITION BY r.city ORDER BY SUM(mi.price * od.quantity) DESC) AS rank_num
    FROM
        restaurant r
    JOIN
        orders o ON r.rest_id = o.rest_id
    JOIN
        order_details od ON o.order_id = od.order_id
    JOIN
        menu_item mi ON od.item_id = mi.item_id
    GROUP BY
        r.city, r.rest_name
)
SELECT
    city,
    rest_name,
    total_revenue
FROM
    CityRevenue
WHERE
    rank_num = 1;

~~4.Top 5 Most Expensive Menu Items
\\item_name, price

select item_name, max(price)
from menu_item
group by item_name
order by max(price) desc
limit 5;

~~5.Find the restaurant with the highest average item price
\\rest_name, group by rest, highest avg item price

select r.rest_name , r.city, avg(mi.price) as avgerage_price
from restaurant r join menu_item mi
on r.rest_id = mi.rest_id
group by r.rest_name, r.city
order by avg(mi.price) desc;

~~6. Find all restaurants that have received more orders than the average number of orders per restaurant.

select r.rest_name, count(o.order_id) total_orders
from restaurant r join orders o
on r.rest_id = o.rest_id
group by r.rest_name
having count(order_id)  > (select avg(T.total_orders)
from (select count(order_id) as total_orders
from orders 
group by rest_id
) as T);



\\avg no of orders per restaurant
select avg(T.total_orders)
from (select count(order_id) as total_orders
from orders 
group by rest_id
) as T;

~~7. List the most frequently ordered menu item (overall), and how many times it was ordered.

select mi.item_id, mi.item_name, count(od.item_id) as no_of_time_orders, sum(od.quantity) as no_of_quantity_orderd
from menu_item mi join order_details od
on mi.item_id = od.item_id
group by mi.item_id, mi.item_name
order by sum(od.quantity) desc;

~~8.: Customers with more than 2 total orders

select c.customer_id, c.customer_name, count(o.order_id) as no_od_orders
from customers c join orders o
on c.customer_id = o.customer_id
group by c.customer_id, c.customer_name
having count(o.order_id) > 2;


use online_food_delivery;

\\window functions, you can calculate specific part of table, ranking, % , 
\\we can mention inside select, order by , cte and sub query
\\we can not write in where, group by, having clauses.

~~1. first order of each customer.
\\customer_id, name,  rest_id, order_id, order_date (which one is first one only)
\\we can create group of customers & we provide row number, so we can fetch easily , 

select *
from 
(select  order_id, customer_id, rest_id, order_date, row_number() over (partition by customer_id order by order_date) as row_num
from orders) as result
where row_num = 1;

~~2. Top 2 most expensive item in each restaurant
\\rest_id, item_id, item_name, price, rank for top 2

select *
from (select rest_id, item_id, item_name, price, rank() over (partition by rest_id order by price desc) as item_rank
from menu_item m) as sub
where item_rank <= 2; 

~~3. find the frequent diners using ntile.
\\customer_id, count(order_id), 

select customer_id, count(order_id) as total_orders, ntile(4) over (order by count(order_id) desc) as quartile
from orders
group by customer_id;

~~4.Assign a Serial Number to All Orders  (Gives a unique number to every order in order of date.)

select *, row_number() over (order by order_date ) as serical_numb 
from orders;

~~5. Get First Item in the Menu per restaurant  (Find the alphabetically first item per restaurant.) 

select *
from (select *, rank() over (partition by rest_id order by item_name) as item_rank
from menu_item) as ranking
where item_rank = 1;

~~6. Total Number of Orders Each Customer Placed ( Show total orders per customer without collapsing rows.) 

select * , count(order_id) over(partition by customer_id ) as order_count
from orders;

~~7.Restaurant with Highest Price Menu Item ,1 per restaurant ---(Find the most expensive item in each restaurant.) 

select *
from (select *, rank() over(partition by item_name order by price desc) as item_rank
from menu_item) as ranking
where item_rank = 1;

~~8.Average Price of Items for Each Restaurant (Compare item price to restaurants average price.) ;

select *, avg(price) over(partition by rest_id ) as avg_price, price - avg(price) over(partition by rest_id ) as price_diff
from menu_item;








use online_food_delivery;

~~1. to get customers last order date
c_id, o_id, o_date (last order date)

\\window fucntion - here we getting detailed result without loosing any row

select customer_id, order_id, max(order_date) over (partition by customer_id) as Last_order_date
from orders;

\\using group by - here we get result in single row

select customer_id, max(order_date) as last_order_date
from orders
group by customer_id;

~~2.identify repreat customers(who have more than 1 order)
\\when we want allorder details at that time use window function
select *
from (select customer_id, order_id, order_date, count(order_id) over (partition by customer_id) as total_orders
from orders) as sub
where total_orders > 1;

select customer_id, count(order_id) as total_orders
from orders
group by customer_id
having count(order_id) > 1;

~~3. get previous and next item orderd by each customers

\\leg() will use to find previous one and lead() will use for next one

select customer_id, order_id, order_date, 
lag(order_id) over (partition by customer_id order by order_date) as prev_order_id,
lead(order_id) over (partition by customer_id order by order_date) as next_order_id
from orders;

~~ Query 1:Previous Order Date for Each Customer ( Compare each order’s date to the previous one for that customer.)

select customer_id, order_id, order_date, lag(order_date) over (partition by customer_id order by order_id) as prev_order_date,
from orders;

~~  Query 2: Next Order Date for Each Customer (Look ahead to see when the customer placed their next order.)

select customer_id, order_id, order_date, lead(order_date) over (partition by customer_id order by order_id) as next_order_date
from orders;

~~ Query 3 : Find the Cheapest Item per Restaurant

select rest_id, item_name, price
from (select rest_id, item_id, item_name, price, row_number() over (partition by rest_id order by price) as rate
from menu_item) as ranking
where rate = 1;

~~ Query 4:Percentile Bucket for Customers (Top/Bottom Tiers) -   (Divide customers into 5 groups (like top 20%, bottom 20%, etc.).)

select customer_id, total_spending, 
case 
when Bucket = 1 then 'Top 20%'
when Bucket = 2 then 'upper-middle 20%'
when Bucket = 3 then 'middle 20%'
when Bucket = 4 then 'lower-middle 20%'
when Bucket = 5 then 'bottom 20%'
end
as Customer_tier
from(select o.customer_id, sum(mi.price*od.quantity) as total_spending, ntile(5) over (order by sum(mi.price*od.quantity) desc) as Bucket
from orders o join order_details od
on o.order_id = od.order_id 
join menu_item mi
on od.item_id = mi.item_id
group by o.customer_id) as customer_spending;

~~ Query 5: Rank Restaurants by Total Revenue  Without Gaps (restaurants with the same revenue should have the same rank, without skipping numbers.)

select r.rest_id. r.rest_name, total_revenue, dense_rank() over (order by total_revenue desc) as ranking
from (select r.rest_id. r.rest_name,sum(mi.price*od.quantity) as total_revenue
from restaurant r join menu_item mi
on r.rest_id = mi.rest_id
join order_details od
on mi.item_id = od.item_id
group by r.rest_id, r.rest_name) as rest_ranking;


use online_food_delivery;

~~1. customers total spend

create view customer_total_spend as
select c.customer_id, c.customer_name, sum(mi.price*od.quantity) as total_spend
from customers c join orders o
on c.customer_id = o.customer_id
join order_details od
on o.order_id = od.order_id
join menu_item mi
on od.item_id = mi.item_id
group by c.customer_id, c.customer_name;

~~filter customers - big spenders > /-

select *
from customer_total_spend
where total_spend > 1000;

~~2. customer order count

create view customer_order_count as 
select c.customer_id, c.customer_name, count(o.order_id) as order_count
from customers c join orders o
on c.customer_id = o.customer_id
group by c.customer_id, c.customer_name; 

~~frequent buyers > 5

select *
from customer_order_count
where order_count > 5;

~~3. most orderd items

create view most_orderd_items as 
select mi.item_id, mi.item_name, sum(od.quantity) as total_order_quantity
from menu_item mi join order_details od
on mi.item_id = od.item_id
group by mi.item_id, mi.item_name
order by total_order_quantity desc;

~~top 3 most loved items

select *
from most_orderd_items
limit 3;

 Query 1: Create a SQL view named avg_spend_per_order that displays each order’s ID, the customer ID, and the total spend for that order. 

create view avg_spend_per_order as
select o.order_id, o.customer_id, sum(mi.price*od.quantity) as average_spend
from orders o join order_details od
on o.order_id = od.order_id 
join menu_item mi
on od.item_id = mi.item_id
group by o.order_id, o.customer_id;

~~list of customers whose average per order is > 2500

select *
from avg_spend_per_order
where average_spend > 2500;

Query 2: Create a SQL view named restaurant_performance that displays each restaurant’s ID, name, total number of orders, and total revenue

create view restaurant_performance as
select r.rest_id, r.rest_name, count(o.order_id) as total_no_of_orders, sum(mi.price*od.quantity) as total_revenue
from orders o join order_details od
on o.order_id = od.order_id 
join menu_item mi
on od.item_id = mi.item_id
join restaurant r
on mi.rest_id = r.rest_id
group by r.rest_id, r.rest_name;


select *
from restaurant_performance;

~~list of restaurant whose No-of orders > 25 and total revenue > 35000

select *
from restaurant_performance;
where total_no_of_orders > 25 and total_revenue > 35000;

Query 3 : Create a SQL view named city_customer_spending that displays each city and the total amount spent by customers from that city. 

create view city_customer_spending as

select c.city, sum(mi.price*od.quantity) as total_spend
from customers c join orders o
on c.customer_id = o.customer_id
join order_details od
on o.order_id = od.order_id
join menu_item mi
on od.item_id = mi.item_id
group by c.city
order by total_spend desc;

~~top 5 city in total_spending

select *
from city_customer_spending
limit 5;

Query 4:Create a SQL view named top_high_value_orders that displays the top 5 highest-value orders. The view should include the order ID,
 customer name, order date, and the total order value.

create view top_high_value_orders as 
select o.order_id, c.customer_name, o.order_date, sum(mi.price*od.quantity) as total_order_value
from customers c join orders o
on c.customer_id = o.customer_id
join order_details od
on o.order_id = od.order_id
join menu_item mi
on od.item_id = mi.item_id
group by o.order_id, c.customer_name
order by total_order_value desc;

~~top high value orders during 2024
select *
from top_high_value_orders
where order_date between '2024-01-01' and '2024-12-01';

Query 5: Create a SQL view named customers_without_orders that lists all customers who have never placed an order. The view should include the
 customer ID, name, email, city, and signup date

create view customers_without_orders as
select *
from customers
where customer_id not in (select customer_id from orders);

~~list of customers from Kolkata, mumbai, delhi who has not placed any orders

select *
from customers_without_orders
where city in ('Kolkata', 'Mumbai', 'Delhi');









 
 \\derive tables - sub query, when we use use sub query in form() statment, we can not save derive table, query end then table end we can not re use.
\\temporary tables- session end then temp table end, syntax-create temp table as 123
\\in view we can store our table permanatly, in temp table we can store for perticular session, in derive table we can not store table

use online_food_delivery;

~~1. find top 3 customers bases on total spending, use temporary table

create temporary table temp_total_spending as
select c.customer_id, c.customer_name, sum(mi.price*od.quantity) as total_spend
from customers c join orders o
on c.customer_id = o.customer_id
join order_details od
on o.order_id = od.order_id
join menu_item mi
on od.item_id = mi.item_id
group by c.customer_id, c.customer_name;

select *
from temp_total_spending
order by total_spend desc
limit 3;

~~2. top 3 rest by revenue

create temporary table rest_total_rev
select r.rest_id, r.rest_name, sum(mi.price*od.quantity) as total_revenue
from restaurant r join orders o
on r.rest_id = o.rest_id
join order_details od
on o.order_id = od.order_id
join menu_item mi
on od.item_id = mi.item_id
group by r.rest_id, r.rest_name;

select *
from rest_total_rev
order by total_revenue desc
limit 3;

~~3. explore customers who orderd from 5+ different restaurants

create temporary table temp_cust_rest
select customer_id, count(distinct rest_id) as dist_rest
from orders
group by customer_id; 

select c.customer_id, c.customer_name, t.dist_rest
from temp_cust_rest t join customers c 
on t.customer_id = c.customer_id
where t.dist_rest >= 5
order by t.dist_rest desc, c.customer_name;

create temporary table cust_order_count
select c.customer_id, c.customer_name,count(o.order_id) as order_count
from customers c join orders o
on c.customer_id = o.customer_id
group by c.customer_id, c.customer_name;

select *
from cust_order_count
where order_count > 2
order by order_count desc;	

create temporary table rest_rev
select r.rest_id, r.rest_name, sum(mi.price*od.quantity) as total_rev
from restaurant r join orders o
on r.rest_id = o.rest_id
join order_details od
on o.order_id = od.order_id
join menu_item mi
on od.item_id = mi.item_id
group by r.rest_id, r.rest_name;

select *
from rest_rev
where total_rev > '20000';

create temporary table high_value_orders
select o.order_id, sum(mi.price*od.quantity) as order_value
from orders o join order_details od
on o.order_id = od.order_id
join menu_item mi
on od.item_id = mi.item_id
group by o.order_id;

select *
from high_value_orders
where order_value > '1000';

create temporary table popular_items
select mi.item_id, mi.item_name, sum(od.quantity) as quantity_sold
from order_details od join menu_item mi
on od.item_id = mi.item_id
group by mi.item_id, mi.item_name;

select *
from popular_items
where quantity_sold > 5;

create temporary table big_cart
select od.order_id, count(od.item_id) as no_of_items
from order_details od
group by od.order_id;

select *
from big_cart
where no_of_items > 5;


create temporary table bid_cart_1
select od.order_id, sum(od.quantity) as quantity_sold
from order_details od
group by od.order_id;


select *
from bid_cart_1
where quantity_sold > 5;use online_food_delivery;

~~1.total orders per customers

with orders_per_customer as
(select o.customer_id, count(*) as total_orders
from orders o
group by o.customer_id)

select c.customer_name, opc.total_orders
from orders_per_customer opc join customers c
on opc.customer_id = c.customer_id
order by opc.total_orders desc;

~~2. first order date per customer

with first_orders as 
(select o.customer_id, min(o.order_date) as first_order_date
from orders o 
group by o.customer_id)

select c.customer_name, f.first_order_date
from first_orders f join customers c
on f.customer_id = c.customer_id
order by f.first_order_date;

~~3. no of menu items per restaurant

with item_per_rest as
(select m.rest_id, count(*) as item_count
from menu_item m
group by m.rest_id)

select r.rest_name, i.item_count
from item_per_rest i join restaurant r
on i.rest_id = r.rest_id
order by i.item_count desc;

~~1. top 5 most selling items by quantity

with item_qty as 
(select od.item_id, sum(od.quantity) as quantity_sold
from order_details od
group by od.item_id)

select mi.item_id, mi.item_name, i.quantity_sold
from item_qty i join menu_item mi
on i.item_id = mi.item_id
group by mi.item_id, mi.item_name
order by i.quantity_sold desc
limit 5;

~~2.customers who has never orderd

with active_customers as
(select o.customer_id
from orders o)

select c.customer_id
from customers c left join active_customers ac
on c.customer_id = ac.customer_id
where ac.customer_id is null;

~~3. active customers list who has placed at least one order


with active_customers as
(select o.customer_id
from orders o)

select c.customer_id
from customers c join active_customers ac
on c.customer_id = ac.customer_id
where c.customer_id = ac.customer_id
group by c.customer_id;

~~4. items sold per day (quantity)

with day_items as 
(select date(o.order_date) as dates, sum(od.quantity) as item_sold
from orders o join order_details od
on o.order_id = od.order_id
group by date(o.order_date))

select *
from day_items
order by item_sold desc; 

~~5. average items price per restaurant

with avg_price as 
(select mi.rest_id, avg(mi.price) as average_item_price
from menu_item mi
group by mi.rest_id)

select *
from avg_price 
order by average_item_price desc;use online_food_delivery;

~~ customers who orded from more than 2 restaurants 

with cust_rest_count as 
(select customer_id, count(distinct rest_id) as rest_count
from orders
group by customer_id)

select c.customer_name, rest_count
from cust_rest_count cr join customers c
on cr.customer_id = c.customer_id
where rest_count > 2;

~~ orders placed on weekends
\\dayofweek function will help us to get day no, where 1 = sunday, and 7 = saturday

with weekend_orders as
(select order_id, order_date, dayofweek(order_date) as day_num
from orders)

select order_id, order_date
from weekend_orders
where day_num in (1,7);

~~ chepast item in each rest

with minimum_price as
(select rest_id, min(price) as min_price
from menu_item
group by rest_id)

select r.rest_name, mi.item_name, mi.price
from minimum_price mp join menu_item mi 
on mi.rest_id = mp.rest_id
join restaurant r
on r.rest_id = mi.rest_id;

~~menu items that were not orderd

with item_orderd as 
(select mi.item_id, mi.item_name
from menu_item mi)

select od.item_id, i.item_name
from order_details od  left join item_orderd i
on od.item_id = i.item_id
where od.item_id = null;

~~orders with more than 3 items

with big_orders as 
(select order_id, sum(quantity) as quantity_orders
from order_details
group by order_id)

select order_id, quantity_orders
from big_orders
where quantity_orders > 3;	

~~one-time-customer

with one_time_cust as 
(select customer_id, count(order_id) as no_of_orders
from orders
group by customer_id)

select customer_id, no_of_orders
from one_time_cust
where no_of_orders = 1;

~~ restaurant revenue leaderboard

with rest_rev as 
(select r.rest_id, r.rest_name, sum(od.quantity * mi.price) as rest_rev
from restaurant r join menu_item mi
on r.rest_id = mi.rest_id
join order_details od
on mi.item_id = od.item_id
group by r.rest_id, r.rest_name)

select rest_name, rest_rev, rank() over (order by rest_rev desc) as rest_rank
from rest_rev; 

~~customers who has orders from more than 3 rest

with cust_rest_count as 
(select customer_id, count(distinct rest_id) as rest_count
from orders
group by customer_id)

select c.customer_name, rest_count
from cust_rest_count cr join customers c
on cr.customer_id = c.customer_id
where rest_count > 3;
