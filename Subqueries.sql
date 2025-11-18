-- Single-Row Subquery

-- Display the names of products whose prices are higher than the average price of all products in the database.

SELECT
	product_name,
    price
FROM Products
WHERE
	price > ( SELECT AVG(price) FROM Products );


-- Multi-Row Subquery

-- Show all orders (sale_id and total_amount) placed by customers whose country is 'USA'.

SELECT
	sale_id,
    total_amount,
    customer_id
FROM Sales
WHERE
	customer_id IN ( SELECT customer_id FROM Customers WHERE country = 'USA' );
