-- -----------------------------------------
-- CREATE AND SELECT DATABASE 
-- -----------------------------------------

CREATE DATABASE IF NOT EXISTS  online_bookstore;
USE online_bookstore;



-- -----------------------------------------
-- CLEAN UP EXISTING DATABASE OBJECTS
-- -----------------------------------------

DROP VIEW IF EXISTS vw_order_details;
DROP VIEW IF EXISTS vw_book_sales;
DROP VIEW IF EXISTS vw_customer_purchase_summary;

DROP PROCEDURE IF EXISTS usp_get_customer_orders;
DROP PROCEDURE IF EXISTS usp_get_book_sales;
DROP TRIGGER IF EXISTS trg_check_book_stock;



-- -----------------------------------------
-- CREATE TABLES
-- -----------------------------------------

DROP TABLE IF EXISTS books;
CREATE TABLE books (
             book_id INT PRIMARY KEY AUTO_INCREMENT,
             title VARCHAR(100),
             author VARCHAR(100),
             genre VARCHAR(50),
             published_year INT,
             price DECIMAL(10,2) NOT NULL CHECK (price > 0),
             stock INT NOT NULL CHECK (stock >= 0)
             );
             
DROP TABLE IF EXISTS customers;  
CREATE TABLE customers (
             customer_id INT PRIMARY KEY AUTO_INCREMENT,
			 customer_name VARCHAR(100),
			 email VARCHAR(100) UNIQUE,
             phone VARCHAR(15),
             city VARCHAR(50),
             country VARCHAR(150)
             );
             
DROP TABLE IF EXISTS orders;
CREATE TABLE orders (
             order_id INT PRIMARY KEY AUTO_INCREMENT ,
			 customer_id INT NOT NULL,
             book_id INT NOT NULL,
             order_date DATE NOT NULL,
             quantity INT NOT NULL CHECK (quantity > 0),
             total_amount DECIMAL(10, 2),
             
             -- Define Foreign Keys at the bottom for them to actually work:
             FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
             ON DELETE RESTRICT
             ON UPDATE CASCADE,
             FOREIGN KEY (book_id) REFERENCES books(book_id)
             ON DELETE RESTRICT
             ON UPDATE CASCADE
             );
             


-- -----------------------------------------
-- VERIFY TABLE STRUCTURE
-- -----------------------------------------
DESC books;
DESC customers;
DESC orders;



-- ------------------------------------------------------------------------------------
-- CREATE INDEXES
-- Improves query performance for frequently searched, joined and grouped columns.
-- ------------------------------------------------------------------------------------

-- Books Table
CREATE INDEX idx_books_author
ON books (author);

CREATE INDEX idx_books_genre
ON books (genre);

-- Customers Table
CREATE INDEX idx_customers_country
ON customers (country);

-- Orders Table
CREATE INDEX idx_orders_order_date
ON orders (order_date);

CREATE INDEX idx_orders_customer
ON orders (customer_id);

CREATE INDEX idx_orders_book
ON orders (book_id);



-- -----------------------------------------
-- Import Data into Books Table
-- Import Data into Customers Table
-- Import Data into Orders Table 
-- -----------------------------------------



-- -----------------------------------------
-- VERIFY IMPORTED DATA
-- -----------------------------------------

-- Row counts
SELECT COUNT(*) AS total_books
FROM books;

SELECT COUNT(*) AS total_customers
FROM customers;

SELECT COUNT(*) AS total_orders
FROM orders;


-- Inspect imported records
SELECT * FROM books;
SELECT * FROM customers;
SELECT * FROM orders;



-- -----------------------------------------
-- CREATE VIEWS
-- -----------------------------------------

-- View 1 : Order Details
-- Displays complete order information.

CREATE VIEW vw_order_details AS
SELECT
    o.order_id,
    o.order_date,
    c.customer_id,
    c.customer_name,
    b.book_id,
    b.title AS book_title,
    b.author,
    o.quantity,
    b.price,
    (o.quantity * b.price) AS total_amount
FROM orders o
JOIN customers c
ON o.customer_id = c.customer_id
JOIN books b
ON o.book_id = b.book_id;


-- View 2 : Book Sales Summary
-- Displays total books sold and revenue generated for each book.

CREATE VIEW vw_book_sales AS
SELECT
    b.book_id,
    b.title,
    b.author,
    SUM(o.quantity) AS total_books_sold,
    SUM(o.quantity * b.price) AS total_revenue
FROM books b
JOIN orders o
ON b.book_id = o.book_id
GROUP BY
    b.book_id,
    b.title,
    b.author;
    
    
-- View 3 : Customer Purchase Summary
-- Displays total orders, books purchased, and total spending for each customer.

CREATE VIEW vw_customer_purchase_summary AS
SELECT
    c.customer_id,
    c.customer_name,
    c.country,
    COUNT(o.order_id) AS total_orders,
    SUM(o.quantity) AS total_books_purchased,
    SUM(o.quantity * b.price) AS total_spent
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
JOIN books b
ON o.book_id = b.book_id
GROUP BY
    c.customer_id,
    c.customer_name,
    c.country;



-- -----------------------------------------
-- VERIFY VIEWS
-- -----------------------------------------

SHOW FULL TABLES
WHERE Table_type = 'VIEW'; 



-- -----------------------------------------
-- VERIFY VIEW DATA
-- -----------------------------------------

SELECT * FROM vw_order_details
LIMIT 10;

SELECT * FROM vw_book_sales
LIMIT 10;

SELECT * FROM vw_customer_purchase_summary
LIMIT 10;



-- ----------------------------------------- 
-- CREATE STORED PROCEDURES
-- -----------------------------------------

-- Procedure 1 : Get Customer Order History
-- Purpose : Returns the complete order details for a specific customer.

DELIMITER $$

CREATE PROCEDURE usp_get_customer_orders(IN p_customer_id INT)
BEGIN

    SELECT
        c.customer_id,
        c.customer_name,
        o.order_id,
        o.order_date,
        b.title AS book_title,
        b.author,
        COALESCE(o.quantity, 0) AS quantity,
        b.price,
        COALESCE(ROUND(o.quantity * b.price, 2), 0.00) AS total_amount
    FROM customers c
    LEFT JOIN orders o
        ON c.customer_id = o.customer_id
    LEFT JOIN books b
        ON o.book_id = b.book_id
    WHERE c.customer_id = p_customer_id
    ORDER BY o.order_date DESC;

END $$

DELIMITER ;


-- Procedure 2 : Get Book Sales Summary
-- Purpose : Returns the total books sold and total revenue generated for a specific book.

DELIMITER $$

CREATE PROCEDURE usp_get_book_sales(IN p_book_id INT)
BEGIN

    SELECT
        b.book_id,
        b.title,
        b.author,
        COALESCE(SUM(o.quantity), 0) AS total_books_sold,
        COALESCE(ROUND(SUM(o.quantity * b.price), 2), 0.00) AS total_revenue
    FROM books b
    LEFT JOIN orders o
        ON b.book_id = o.book_id
    WHERE b.book_id = p_book_id
    GROUP BY
        b.book_id,
        b.title,
        b.author;

END $$

DELIMITER ;



-- -----------------------------------------
-- VERIFY STORED PROCEDURES
-- -----------------------------------------

SHOW PROCEDURE STATUS
WHERE Db = 'online_bookstore';



-- ----------------------------------------- 
 -- VERIFY PROCEDURE OUTPUT
-- -----------------------------------------

CALL usp_get_customer_orders(1);
CALL usp_get_customer_orders(10);

CALL usp_get_book_sales(5); 
CALL usp_get_book_sales(15); 
 
 
 
-- -----------------------------------------
-- CREATE TRIGGER
-- -----------------------------------------

-- Trigger : Validate Stock Before Order
-- Purpose : Prevents placing an order when sufficient stock is unavailable.

DELIMITER $$

CREATE TRIGGER trg_check_book_stock
BEFORE INSERT ON orders
FOR EACH ROW
BEGIN

    DECLARE available_stock INT;

    SELECT stock
    INTO available_stock
    FROM books
    WHERE book_id = NEW.book_id;

    IF available_stock < NEW.quantity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient stock available.';
    ELSE
        UPDATE books
        SET stock = stock - NEW.quantity
        WHERE book_id = NEW.book_id;
    END IF;

END $$

DELIMITER ;



-- -----------------------------------------
-- VERIFY TRIGGER
-- -----------------------------------------

SHOW TRIGGERS;


-- Check stock before placing the order
SELECT book_id,
       title,
       stock
FROM books
WHERE book_id = 5;


/* 
Test the trigger by inserting a valid order
INSERT INTO orders
(order_id, customer_id, book_id, quantity, order_date)
VALUES
(501, 10, 5, 3, '2025-08-01');
*/


/* Verify the updated stock
SELECT book_id,
       title,
       stock
FROM books
WHERE book_id = 5;
*/



-- -----------------------------------------
-- ANALYTICAL QUERIES
-- -----------------------------------------

-- 1) Retrieve all books in the "Fantasy" genre:       
SELECT * FROM books 
WHERE genre= 'Fantasy';   


-- 2) Find books published after the year 1950:
SELECT * FROM books 
WHERE published_year>1950;


-- 3) List all customers from the Denmark:
SELECT * FROM customers 
WHERE country='Denmark';


-- 4) Show orders placed in May 2024:
SELECT * FROM orders 
WHERE order_date BETWEEN '2024-05-01' AND '2024-05-31';


-- 5) Retrieve the total stock of books available:
SELECT SUM(stock) AS total_stock
From books;


-- 6) Find the details of the most expensive book:
SELECT * FROM books
ORDER BY price DESC
LIMIT 1;

-- Alternate Way: Returns all books with the highest price.
SELECT * FROM books
WHERE price = (SELECT MAX(price) FROM books);


-- 7) Show all customers who ordered more than 2 quantity of a book:
SELECT * FROM orders 
WHERE quantity>2;


-- 8) Retrieve all orders where the total amount exceeds $20:
SELECT * FROM orders 
WHERE total_amount>20;

-- Alternate Way: Displays the highest-value orders first.
SELECT * FROM orders 
WHERE total_amount>20
ORDER BY total_amount DESC;


-- 9) List all genres available in the Books table:
SELECT DISTINCT genre FROM books;


-- 10) Find the book with the lowest stock (returns only one row).
SELECT * FROM books 
ORDER BY stock ASC
LIMIT 1;


-- 11) Find the book with the minimum stock:
SELECT * FROM books
WHERE stock = (SELECT MIN(stock) FROM books)
LIMIT 1;


-- 12) Retrieve the records for the minimum and maximum stock levels:

-- Returns one record with the minimum stock
-- and one record with the maximum stock.

(SELECT * FROM books ORDER BY stock ASC LIMIT 1) 
UNION 
(SELECT * FROM books ORDER BY stock DESC LIMIT 1);

-- Alternate Way: Returns all books with
-- the minimum and maximum stock levels.

SELECT * FROM books
WHERE stock = (SELECT MIN(stock) FROM books )
   OR stock = (SELECT MAX(stock) FROM books );
 
 
-- 13) Calculate the total revenue generated from all orders:
SELECT SUM(total_amount) As revenue
FROM orders;



-- -----------------------------------------
-- ADVANCED SQL QUERIES
-- -----------------------------------------

-- 1) Retrieve the total number of books sold for each genre:
SELECT books.genre, SUM(orders.quantity) AS total_sold
FROM books
JOIN orders ON books.book_id = orders.book_id
GROUP BY books.genre;


-- 2) Find the average price of books in the "Fantasy" genre:
SELECT AVG(price) AS average_price
FROM books
WHERE genre = 'Fantasy';


-- 3) List customers who have placed at least 2 orders:
SELECT o.customer_id, c.customer_name, COUNT(o.order_id) AS order_count
FROM orders o
JOIN customers c ON o.customer_id=c.customer_id
GROUP BY o.customer_id, c.customer_name
HAVING COUNT(order_id) >=2;


-- 4) Find the most frequently ordered book:
SELECT o.book_id, b.title, COUNT(o.order_id) AS order_count
FROM orders o
JOIN books b ON o.book_id=b.book_id
GROUP BY o.book_id, b.title
ORDER BY order_count DESC LIMIT 1;


-- 5) Show the top 3 most expensive books of 'Fantasy' Genre:
SELECT * FROM books
WHERE genre = 'Fantasy'
ORDER BY price DESC 
LIMIT 3;

/* Note:
   Instead of SELECT *, you can explicitly specify the required columns in production environments */


-- 6) Retrieve the total quantity of books sold by each author:
SELECT b.author, SUM(o.quantity) AS total_books_sold
FROM books b
JOIN orders o ON b.book_id = o.book_id
GROUP BY b.author;


-- 7) Displays customers whose total spending exceeds $30, along with their cities:
SELECT
    c.customer_id,
    c.customer_name,
    c.city,
    ROUND(SUM(o.total_amount), 2) AS total_spent
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY
    c.customer_id,
    c.customer_name,
    c.city
HAVING SUM(o.total_amount) > 30
ORDER BY total_spent DESC;


-- 8) Find the customer who spent the most on orders:
SELECT c.customer_id, c.customer_name, SUM(o.total_amount) AS total_spent
FROM orders o
JOIN customers c ON o.customer_id=c.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_spent Desc LIMIT 1;


-- 9) Calculate the stock remaining after fulfilling all orders:
SELECT b.book_id, b.title, b.stock, COALESCE(SUM(o.quantity),0) AS order_quantity,  
	b.stock- COALESCE(SUM(o.quantity),0) AS remaining_quantity
FROM books b
LEFT JOIN orders o ON b.book_id=o.book_id
GROUP BY b.book_id ORDER BY b.book_id;


-- 10) Displays the five books with the highest number of copies sold:
-- Top 5 Best-Selling Books

SELECT
    b.book_id,
    b.title,
    SUM(o.quantity) AS total_books_sold
FROM orders o
JOIN books b
    ON o.book_id = b.book_id
GROUP BY
    b.book_id,
    b.title
ORDER BY total_books_sold DESC
LIMIT 5;


-- 11) Displays customers who have spent the highest amount on book purchases:
-- Top 5 Customers by Spending

SELECT
    c.customer_id,
    c.customer_name,
    ROUND(SUM(o.quantity * b.price),2) AS total_spent
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN books b
    ON o.book_id = b.book_id
GROUP BY
    c.customer_id,
    c.customer_name
ORDER BY total_spent DESC
LIMIT 5;


-- 12) Displays total revenue generated each month:
-- Monthly Revenue Analysis

SELECT
    DATE_FORMAT(o.order_date,'%Y-%m') AS sales_month,
    ROUND(SUM(o.quantity * b.price),2) AS monthly_revenue
FROM orders o
JOIN books b
    ON o.book_id = b.book_id
GROUP BY sales_month
ORDER BY sales_month;


-- 13) Displays the average revenue generated per order:
-- Average Order Value

SELECT
    ROUND(AVG(o.quantity * b.price),2) AS average_order_value
FROM orders o
JOIN books b
    ON o.book_id = b.book_id;
    

-- 14) Displays the author whose books generated the highest revenue:
-- Highest Revenue Generating Author

SELECT
    b.author,
    ROUND(SUM(o.quantity * b.price),2) AS total_revenue
FROM orders o
JOIN books b
    ON o.book_id = b.book_id
GROUP BY
    b.author
ORDER BY total_revenue DESC
LIMIT 1;
