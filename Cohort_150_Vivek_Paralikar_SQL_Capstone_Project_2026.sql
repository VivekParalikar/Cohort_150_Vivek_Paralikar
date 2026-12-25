-- -----------------------------------------------------------------------SQL CAPSTONE PROJECT -----------------------------------------------------------------------
/*This project revolves around an E-commerce Platform and is divided into logical phases, escalating from basic setup to advanced database administration.

Phase 1: Database Setup & Basic Commands
Goal: Test table creation, constraints, and basic data insertion.

1. Schema Design: Create a database named EcomDB. Inside it, create three tables: customers, products, and orders.
    a. Ensure customers has a unique email.
    b. products needs a price and stock_quantity.
    c. orders must link to customers (Foreign Key) and record the order_date.
2. Data Insertion: Insert at least 5 customers, 5 products, and 8 orders (ensure some customers have multiple orders).

Basic Queries:
1. Write a query to fetch all orders made by a specific customer.
2. Write an update statement to change the stock_quantity of a product after an order is placed.
3. Delete a product that has never been ordered (using a subquery).

Phase 2: Intermediate Queries & Aggregations
Goal: Test Joins, Group By, and Subqueries.

1.The Comprehensive Invoice: Write a query that joins customers, orders, and products to display a clean invoice: Order_ID, Customer_Name, Product_Name, Quantity_Ordered, and Total_Price.
2. Customer Spending: Find the total amount spent by each customer. Display the customer's name and their total spending, sorted from highest to lowest.
3. Top Selling Product: Write a query to find which product has sold the highest total quantity.
4. Subqueries/Filtering: Find all customers who have spent more than the average spending of all customers combined.


Phase 3: Advanced Concepts (Window Functions & Indexing)
Goal: Test analytical functions and performance optimization.
1. Window Functions (DENSE_RANK / RANK): *
   a. Rank the products within each category based on their price (descending). Ask them to explain the difference between RANK() and DENSE_RANK() during their submission.
2. Running Totals: For a specific customer, list all their orders with the order_date, the order_amount, and a running total of their spending using window functions.
3. Indexing for Performance: * Analyze the orders table for performance bottlenecks (e.g., frequent searches based on order_date).
a. Create an index on the order_date column and explain why indexing speeds up retrieval.

Phase 4: Programmability (Stored Procedures & Triggers)
Goal: Test business logic automation and safe transaction handling.
1. Automated Audit Trail (Trigger): Create an order_audit table. Write a trigger that automatically logs a new entry into this audit table whenever a new order is inserted (capturing order_id, action_time, and an action message).
2. Inventory Checkout (Stored Procedure): Write a Stored Procedure named PlaceOrder that takes p_customer_id, p_product_id, and p_quantity as inputs.
   a. Inside the procedure, check if the stock_quantity is sufficient.
   b. If yes, insert the order, reduce the product stock, and COMMIT.
   c. If stock is insufficient, ROLLBACK the transaction and throw an error.

Phase 5: Security & User Permissions
Goal: Test database administration fundamentals.

1. Create a new MySQL user named junior_analyst@localhost.
2. Grant this user SELECT (read-only) permissions on the products and customers tables, but no permission to alter or delete data.
3. Revoke the SELECT permission on the customers table to test that your security restrictions are working.

--------------------------------------------------- ALL THE BEST ---------------------------------------------------------------------------------------------------
---------------------------------------------------- THANK YOU --------------------------------------------------------------------------------------------------
*/
CREATE DATABASE EcommDB;
Use EcommDB;

CREATE TABLE customers (
     customer_id INT auto_increment primary key,
     customer_name VARCHAR(100) NOT NULL,
     email VARCHAR(100) unique,
     city VARCHAR(100)
); 

CREATE TABLE products (
     product_id INT auto_increment primary key,
     product_name VARCHAR(100) NOT NULL,
     category VARCHAR(100),
     price INT,
     stock_quantity INT
);

CREATE TABLE orders(
     order_id INT auto_increment primary key,
     customer_id INT,
     product_id INT,
     quantity INT,
     order_date date,
     
     FOREIGN KEY(customer_id) REFERENCES customers(customer_id),
     FOREIGN KEY(product_id) REFERENCES products(product_id)
  ); 
     
INSERT INTO customers(customer_name,email,city)
VALUES
('Amit Sharma','amit@gmail.com','Mumbai'),
('Priya Singh','priya@gmail.com','Delhi'),
('Rahul Patil','rahul@gmail.com','Pune'),
('Sneha Joshi','sneha@gmail.com','Nagpur'),
('Karan Mehta','karan@gmail.com','Bangalore');

INSERT INTO products(product_name,category,price,stock_quantity)
VALUES
('Laptop','Electronics',60000,20),
('Smartphone','Electronics',30000,40),
('Shoes','Fashion',2500,60),
('Watch','Accessories',5000,35),
('Headphones','Electronics',2000,70);

INSERT INTO orders(customer_id,product_id,quantity,order_date)
VALUES
(1,1,1,'2026-07-01'),
(1,5,2,'2026-07-02'),
(2,2,1,'2026-07-01'),
(2,3,2,'2026-07-04'),
(3,5,3,'2026-07-05'),
(4,4,1,'2026-07-03'),
(5,3,1,'2026-07-06'),
(3,2,1,'2026-07-07');

select * from customers;
select * from products;
select * from orders;

-- Phase 1 --
SELECT * FROM orders WHERE customer_id = 1;
UPDATE products SET stock_quantity = stock_quantity - 2 WHERE product_id = 5;
DELETE FROM products WHERE product_id NOT IN (SELECT product_id FROM orders);

-- Phase 2 --
SELECT o.order_id, c.customer_name, p.product_name, o.quantity, (o.quantity * p.price) AS Total_Price FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN products p ON o.product_id = p.product_id;

SELECT c.customer_name, SUM(o.quantity * p.price) AS Total_Spending FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN products p ON o.product_id = p.product_id
GROUP BY c.customer_name ORDER BY Total_Spending DESC;

SELECT p.product_name, SUM(o.quantity) AS Total_Sold FROM products p
JOIN orders o ON p.product_id = o.product_id
GROUP BY p.product_name ORDER BY Total_Sold DESC LIMIT 1;

SELECT customer_name, total_spending FROM(SELECT c.customer_name, SUM(o.quantity*p.price) AS total_spending FROM customers c
JOIN orders o ON c.customer_id=o.customer_id
JOIN products p ON o.product_id=p.product_id
GROUP BY c.customer_name
)t
WHERE total_spending > (SELECT AVG(total_amount) FROM(
SELECT SUM(o.quantity*p.price) AS total_amount FROM orders o
JOIN products p ON o.product_id=p.product_id
GROUP BY customer_id
)a
);


-- Phase 3 --

SELECT product_name, category, price,
DENSE_RANK() OVER
( PARTITION BY category ORDER BY price DESC
) AS Product_Rank FROM products;

SELECT o.order_date, (o.quantity*p.price) AS Order_Amount, SUM(o.quantity*p.price) OVER(ORDER BY o.order_date) AS Running_Total FROM orders o
JOIN products p ON o.product_id=p.product_id WHERE customer_id=1;

CREATE INDEX idx_order_date ON orders(order_date);

/* Why Indexing Improves Performance
Faster searching on order_date
Reduces full table scans
Improves filtering using WHERE
Speeds up ORDER BY operations
Improves JOIN performance when applicable */

-- Phase 4 --

CREATE TABLE order_audit
(audit_id INT AUTO_INCREMENT PRIMARY KEY,
order_id INT,
action_time DATETIME,
action_message VARCHAR(255)
);

DELIMITER //
CREATE TRIGGER trg_order_insert
AFTER INSERT
ON orders FOR EACH ROW
BEGIN
INSERT INTO order_audit (order_id,action_time,action_message)
VALUES (NEW.order_id, NOW(), 'New Order Inserted');
END //
DELIMITER ;


DELIMITER //
CREATE PROCEDURE PlaceOrder (IN p_customer_id INT, IN p_product_id INT, IN p_quantity INT )
BEGIN
DECLARE available_stock INT;
START TRANSACTION;
SELECT stock_quantity INTO available_stock FROM products WHERE product_id=p_product_id;
IF available_stock>=p_quantity THEN
INSERT INTO orders(customer_id,product_id,quantity,order_date)
VALUES(p_customer_id, p_product_id, p_quantity,CURDATE());
UPDATE products
SET stock_quantity=stock_quantity-p_quantity
WHERE product_id=p_product_id;
COMMIT;
ELSE
ROLLBACK;
SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Insufficient Stock';
END IF;
END //
DELIMITER ;

CALL PlaceOrder(2,5,3);

-- Phase 5 --

CREATE USER 'junior_analyst'@'localhost' IDENTIFIED BY 'Password@987';
CREATE USER 'junior_analyst2'@'localhost' IDENTIFIED BY 'Password@987';

SET SQL_SAFE_UPDATES = 0;
GRANT SELECT ON EcommDB.products TO 'junior_analyst'@'localhost';
GRANT SELECT ON EcommDB.customers TO 'junior_analyst'@'localhost';

REVOKE SELECT ON EcommDB.customers FROM 'junior_analyst'@'localhost';

