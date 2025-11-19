-- Single-Row Subquery

-- Display the names of products whose prices are higher than the average price of all products in the database.

SELECT
	product_name,
    price
FROM Products
WHERE
	price > ( SELECT AVG(price) FROM Products );

-- Display all orders (sale_id and sale_date) that were placed before the registration date of the customer 'Diana Prince'.
-- First update the diana registration date
UPDATE Customers
SET registration_date = '2023-01-01'
WHERE first_name = 'Diana' AND last_name = 'Prince';

-- ANSWER
SELECT
	sale_id,
    sale_date
FROM Sales
WHERE sale_date < ( SELECT registration_date FROM Customers WHERE first_name='Diana' AND last_name='Prince');

/*
	Display the product name (product_name) and stock quantity (stock_quantity) of products that:
	- Are available (is_available = TRUE).
	- Have a price lower than the price of the product 'Laptop Pro X'.
*/

SELECT
	product_name,
    stock_quantity
FROM Products
WHERE is_available = TRUE AND price < ( SELECT price FROM Products WHERE product_name = 'Laptop Pro X');


-- Multi-Row Subquery

-- Show all orders (sale_id and total_amount) placed by customers whose country is 'USA'.

SELECT
	sale_id,
    total_amount,
    customer_id
FROM Sales
WHERE
	customer_id IN ( SELECT customer_id FROM Customers WHERE country = 'USA' );

-- Display the names of products that have never been sold (i.e., their product_id does not appear in the OrderDetails table).

SELECT
	product_id,
	product_name
FROM Products
WHERE product_id NOT IN ( SELECT DISTINCT product_id FROM orderdetails );

-- Display all orders (sale_id and sale_date) placed by customers residing in the countries 'Canada' or 'Germany'.

-- Solution 1

SELECT
	sale_id,
    sale_date
FROM Sales
WHERE
	customer_id IN (SELECT customer_id FROM Customers WHERE country = 'Canada' OR country = 'Germany');

-- Solution 2

SELECT
    sale_id,
    sale_date
FROM
    Sales
WHERE
    customer_id IN (SELECT customer_id FROM Customers WHERE country IN ('Canada', 'Germany'));

-- Display the names of products (product_name) that had no sales in November 2024.

SELECT
    product_id,
    product_name
FROM
    Products
WHERE
    product_id NOT IN (
        SELECT
            OD.product_id
        FROM
            OrderDetails AS OD
        INNER JOIN
            Sales AS S ON OD.sale_id = S.sale_id
        WHERE
            S.sale_date >= '2024-11-01'
            AND S.sale_date < '2024-12-01'
        -- روش جایگزین برای MySQL: WHERE YEAR(S.sale_date) = 2024 AND MONTH(S.sale_date) = 11
    );

-- Display the names and prices of products whose prices are higher than the minimum price in the 'Accessories' category.

-- Solution 1
SELECT
    product_name,
    price
FROM
    Products
WHERE
    price > ANY (
        -- ساب کوئری چند ردیفی: برگرداندن تمام قیمت‌های Accessories
        SELECT price
        FROM Products
        WHERE category = 'Accessories'
    );

-- Solution 2

SELECT
	product_name,
    price
FROM Products
WHERE price > (SELECT MIN(price) FROM products WHERE category='Accessories');


-- Correlated Subquery

-- Display the full names of customers (first_name, last_name) and the amount of their most recent order (total_amount).

SELECT
    C.first_name,
    C.last_name,
    (
        -- ساب کوئری مرتبط: پیدا کردن total_amount برای آخرین سفارش
        SELECT S.total_amount
        FROM Sales AS S
        WHERE S.customer_id = C.customer_id -- شرط ارتباط
        ORDER BY S.sale_date DESC -- جدیدترین سفارش
        LIMIT 1 -- فقط یک نتیجه را برگردان
    ) AS latest_order_amount
FROM
    Customers AS C
WHERE
    C.customer_id IN (SELECT customer_id FROM Sales); -- فقط مشتریانی که خرید کرده‌اند

-- Display the full name of customers (first_name, last_name) and the total order amount (total_amount) for the most recent (by date) order of each customer.
-- Note: For each customer in the outer query, the subquery must find the maximum order date for that specific customer.

SELECT
    C.first_name,
    C.last_name,
    S.sale_date,
    S.total_amount
FROM
    Sales AS S
INNER JOIN
    Customers AS C ON S.customer_id = C.customer_id
WHERE
    S.sale_date = (
        -- ساب کوئری مرتبط: پیدا کردن آخرین تاریخ سفارش برای هر مشتری
        SELECT
            MAX(sale_date)
        FROM
            Sales AS S_Inner
        WHERE
            S_Inner.customer_id = S.customer_id -- ارتباط دهنده: برای هر مشتری در کوئری بیرونی، آخرین تاریخ را در Sales بررسی کن
    );

-- Display the product name and price of all products whose price is higher than the average price of all products in their respective category.
-- Note: For each product in the outer query, the subquery must calculate the average price of the product's specific category.

SELECT
    product_name,
    category,
    price
FROM
    Products AS P_Outer
WHERE
    price > (
        -- ساب کوئری مرتبط: محاسبه میانگین قیمت برای دسته‌بندی محصول بیرونی
        SELECT
            AVG(price)
        FROM
            Products AS P_Inner
        WHERE
            P_Inner.category = P_Outer.category -- ارتباط دهنده: فقط محصولات هم‌دسته‌بندی را محاسبه کن
    );

-- Display the full names of customers who have placed only one order in the Sales table.
-- Note: The subquery must count the number of orders for the customer in the outer query.

SELECT
    first_name,
    last_name
FROM
    Customers AS C
WHERE
    1 = (
        -- ساب کوئری مرتبط: شمارش تعداد سفارشات مشتری خاص
        SELECT
            COUNT(sale_id)
        FROM
            Sales AS S
        WHERE
            S.customer_id = C.customer_id -- ارتباط دهنده: شمارش سفارشات برای این مشتری خاص
    );

-- Display products whose prices are higher than the average price in their own category.

SELECT
    product_name,
    category,
    price
FROM
    Products AS P_Outer -- کوئری بیرونی
WHERE
    price > (
        SELECT
            AVG(price)
        FROM
            Products AS P_Inner
        WHERE
            P_Inner.category = P_Outer.category -- شرط ارتباط: برای هر محصول بیرونی، میانگین دسته‌بندی خودش را محاسبه کن
    );
