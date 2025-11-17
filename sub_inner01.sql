/*
  Like 5 - 2) Write a query that displays the full name of the customer (first_name and last_name) and the registration date (registration_date) for customers who:
              a) Registered after the date '2023-10-01'.
              b) Have a total order amount (sum of total_amount in Sales) exceeding $500.
*/

-- Solution 1

SELECT
    C.first_name,
    C.last_name,
    C.registration_date
FROM
    Customers AS C
INNER JOIN (
    -- ساب کوئری: یافتن customer_id هایی که مجموع فروششان بالای 500 است
    SELECT
        customer_id,
        SUM(total_amount) AS total_customer_spent
    FROM
        Sales
    GROUP BY
        customer_id
    HAVING
        SUM(total_amount) > 100
) AS HighSpenders ON C.customer_id = HighSpenders.customer_id -- اتصال بر اساس customer_id
WHERE
    C.registration_date > '2020-05-10'; -- فیلتر بر اساس تاریخ ثبت‌نام

-- Solution 2

WITH HighSpender AS (
    SELECT
        customer_id,
        SUM(total_amount) AS TotalAmount
    FROM Sales
    GROUP BY customer_id
    HAVING SUM(total_amount) > 100
)
SELECT 
    C.first_name,
    C.last_name,
    C.registration_date,
    HS.TotalAmount
FROM Customers AS C
INNER JOIN HighSpender AS HS 
    ON C.customer_id = HS.customer_id
WHERE C.registration_date > '2020-05-10';
