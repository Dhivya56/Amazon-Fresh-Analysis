create database project;
select * from project.customers;
select * from project.orderdetails;
select * from project.orders;
select * from project.products;
select * from project.reviews;
select * from project.suppliers;
Use Project;

#Task 1: Create an ER diagram for the Amazon Fresh database to understand the relationships between tables (e.g., Customers, Products, Orders).
#Task 2: Identify the primary keys and foreign keys for each table and describe their relationships.

alter table project.orders
add constraint  primary Key(OrderID);

alter table project.products
add constraint primary key(ProductID);

alter table project.customers
add constraint primary key(CustomerID);

alter table project.suppliers
add constraint primary key(SupplierID);

alter table project.reviews
add constraint primary key(ReviewID);

alter table project.produCts
add CategoryID varchar(50);

#Task 3: Write a query to:
#o Retrieve all customers from a specific city.

select * from project.customers
where city = "Maddoxhaven";

#o Fetch all products under the "Fruits" category.

select * from project.products
where category = "Fruits";

#Task 4: Write DDL statements to recreate the Customers table with the following constraints:
#o CustomerID as the primary key.
#o Ensure Age cannot be null and must be greater than 18.
#o Add a unique constraint for Name.

create table project.customer1(
CustomerID varchar(50) Primary Key,
Name varchar(50) Unique,
Age int Not Null , check(Age >=18),
Gender varchar(50),
City varchar(50),
State varchar(50),
Country varchar(50),
SignupDate varchar(50),
PrimeMember varchar(50));
select * from project.customer1;

#Task 5: Insert 3 new rows into the Products table using INSERT statements.

insert into project.products(ProductID, ProductName, Category, SubCategory, PricePerUnit, StockQuantity, SupplierID) values
("b8a16df8-38c0-462d-888d-9c5e42704268","Black Fruit","Fruits","Sub-Fruits-2",376,35,"46b1ce1c-f956-4c83-8ffb-b00e7bf490b1"),
("455b7097-b656-49b8-9cf2-a98d71d3ba89","We Snacks", "Snacks","Sub-Snacks-3", 436, 45, "1d344858-3396-49cf-be1a-6fe391841b4b"),
("089d2e9f-0785-4cb7-85dd-b002fee30c9f","Profit Baker", "Bakery", "Sub-Bakery-4", 987, 50, "d22c6d75-89a6-442c-aaa6-a0e3d4763f0f");

delete from project.products where ProductID = "089d2e9f-0785-4cb7-85dd-b002fee30c9d";
delete from project.products where ProductID = "455b7097-b656-49b8-9cf2-a98d71d3ba88";
delete from project.products where ProductID = "b8a16df8-38c0-462d-888d-9c5e42704267" and StockQuantity=35;
select* from project.products  where ProductID = "b8a16df8-38c0-462d-888d-9c5e42704267";

#Task 6: Update the stock quantity of a product where ProductID matches a specific ID.

update project.products
set StockQuantity = 754
where ProductID = "d2a3e556-244b-4a92-a5c9-e68099bd71ff";

set sql_safe_updates=0;

#Task 7: Delete a supplier from the Suppliers table where their city matches a specific value.

delete from project.suppliers
where city ="Thomasstad";

# Task 8: Use SQL constraints to:
#o Add a CHECK constraint to ensure that ratings in the Reviews table are between 1 and 5.

alter table project.reviews
add check (rating >=1 and rating <= 5);       

#o Add a DEFAULT constraint for the PrimeMember column in the Customers table (default value: "No")

alter table project.customers
modify PrimeMember varchar(50)
 default "No";         

#Task 9: Write queries using:
#o WHERE clause to find orders placed after 2024-01-01.
select * from project.orders
where OrderDate < 2024-01-01;

#o HAVING clause to list products with average ratings greater than 4.
select  b.ProductID,ProductName, avg(Rating) from project.reviews as AverageRating
inner join project.products as b
on averagerating.ProductID = b.ProductID 
group by ProductID
Having avg(Rating)>4;

#o GROUP BY and ORDER BY clauses to rank products by total sales.

select CustomerID, OrderAmount, rank() over(partition by c.ProductID
order by OrderAmount desc) as RankNo from project. orders as a
inner join project.orderdetails as b
on a.OrderID = b.OrderID
inner join project.products as c
on b.ProductID = c.ProductID;


#Task 10: Identifying High-Value Customers
#Scenario:Amazon Fresh wants to identify top customers based on their total spending. We will:
#1. Calculate each customer's total spending.

select customerID, (orderAmount + DeliveryFee) as spent from project.orders;

select a.Name, sum(OrderAmount + DeliveryFee)  as spent from Project.customers as a
inner join project.orders as b
on a.customerID = b.customerID
group by a.customerID;


#2. Rank customers based on their spending.

select CustomerID, (OrderAmount + DeliveryFee)  as spent ,
rank() over(partition by CustomerID
order by (OrderAmount + DeliveryFee)  desc) as RankNo from project.orders;

#3. Identify customers who have spent more than ₹5,000.

select CustomerID, (OrderAmount + DeliveryFee) as spent from project.orders
where (OrderAmount + DeliveryFee)  > 5000;

# Task 11: Use SQL to:
#o Join the Orders and OrderDetails tables to calculate total revenue per order.

select *,((Quantity * UnitPrice)- Discount) as revenue from project.OrderDetails as a
inner join project.orders as b
on a.OrderID = b.OrderID;

#o Identify customers who placed the most orders in a specific time period.

select * from project.orders
where OrderDate = "2025-01-01";

#o Find the supplier with the most products in stock.

select ProductID, ProductName, StockQuantity, SupplierID from project.products
where StockQuantity > 0;

#ask 12: Normalize the Products table to 3NF:
#o Separate product categories and subcategories into a new table.
create table project.categories(
ProductID varchar(50) Not Null Primary Key,
Category varchar(50),
Subcategory varchar(50));

alter table project.Categories
add CategoryID varchar(50);

alter table project.categories
add constraint primary key(CategoryID);

#o Create foreign keys to maintain relationships.

alter table project.categories
add constraint foreign key(ProductID)
References project.products(ProductID);

#Task 13 Write a subquery to:
#o Identify the top 3 products based on sales revenue.

select ProductName, revenue from
(select b.ProductName,sum((Quantity*UnitPrice)- Discount) as revenue 
from project.OrderDetails as a
inner join project.products as b
on a.ProductID = b.ProductID
group by b.ProductName
order by revenue desc limit 3)
as top3Products; 

#o Find customers who haven’t placed any orders yet

select * from project.customers
where CustomerID not in (select distinct CustomerID from project.orders);

# Task 14: Provide actionable insights:
#o Which cities have the highest concentration of Prime members?
select city,count(PrimeMember) from project.customers
group by city;

#o What are the top 3 most frequently ordered categories?

select Category, count(b.OrderID) from project.products as a
inner join project.orderdetails as b
on a.productID = b.ProductID
group by Category
order by count(b.OrderID) desc
limit 3;






