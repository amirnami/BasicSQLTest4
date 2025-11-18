-- Single-Row Subquery

-- 1) Display the names of products whose prices are higher than the average price of all products in the database.

SELECT
	product_name,
    price
FROM Products
WHERE
	price > ( SELECT AVG(price) FROM Products );
