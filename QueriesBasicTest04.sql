/*
  NOTES FOR JOIN
  When chaining tables, always follow the shortest path to reach the required columns.
  If you want to view information from A and C together, but A is not directly connected to C, you must also include the intermediate table B.
  Example: To join Customers with Products (as in Challenge 1), you cannot connect them directly—you must use intermediate tables:
      Customers→Sales→OrderDetails→Products
  Therefore, to display the customer name alongside the product name, you need all four tables.

  Tips 1) Do I need columns from at least two different tables to answer the query?  
  Example 1) To display the customer name and order amount, you need the columns first_name (from Customers) and total_amount (from Sales).  

  Tips2) Do I want to filter based on a column that does not exist in my main table?  
  Example 2) If you want to filter sales by the customer's country name, you must join the Sales table with the Customers table.  

  Tips 3) Do I want to perform calculations (such as SUM or COUNT) on one table, but group the results by a column from another table?  
  Example 3) To count the number of sales per product, you must join these two tables together.

  General rule: For a successful JOIN, you must always match the PK column of one table with the corresponding FK column in the other table.
*/

-- Examples

/*
  1) Write a query that displays the customer's full name (first_name and last_name) and the total sales amount (total_amount)
    for all orders where the payment status is 'Paid' and they have not yet been delivered (is_delivered is FALSE).
*/

SELECT 
    C.first_name, 
    C.last_name, 
    S.total_amount
FROM 
    Customers AS C
INNER JOIN 
    Sales AS S ON C.customer_id = S.customer_id
WHERE 
    S.payment_status = 'Paid' 
    AND S.is_delivered = FALSE;

/*
  2) Write a query that displays the customer's full name (first_name and last_name) and the name of the product (product_name) purchased by that customer.
*/

SELECT 
    C.first_name, 
    C.last_name, 
    P.product_name
FROM 
    Customers AS C
INNER JOIN 
    Sales AS S ON C.customer_id = S.customer_id
INNER JOIN 
    OrderDetails AS OD ON S.sale_id = OD.sale_id -- ارتباط فروش (سفارش) به جزئیات
INNER JOIN 
    Products AS P ON OD.product_id = P.product_id; -- ارتباط جزئیات به محصول

/*
  NOTES FOR 2
  Your query for linking customers to sales (using customer_id) was entirely correct. The main issue was with how the OrderDetails table was joined:
  Incomplete join: You did not include the Products table in your query, even though the product_name column comes from that table.
  Incorrect join condition: You attempted to join OrderDetails directly to Sales via product_id, but product_id does not exist in the Sales table (the main orders table).
  Correct join: The OrderDetails table should:
  Be joined to the Sales table using sale_id.
  Be joined to the Products table using product_id.
*/

/*
  3) List users who have made no purchases.
*/

-- Method 1) Using Subquery
SELECT
    customer_id,
    first_name,
    last_name,
    email
FROM
    Customers
WHERE
    customer_id NOT IN (
        SELECT DISTINCT customer_id FROM Sales
    );

-- Method 2) Using Left Join
SELECT
    C.customer_id,
    C.first_name,
    C.last_name,
    C.email
FROM
    Customers AS C
LEFT JOIN
    Sales AS S ON C.customer_id = S.customer_id
WHERE
    S.sale_id IS NULL; -- اگر sale_id متناظری در Sales نباشد، LEFT JOIN آن را NULL قرار می‌دهد

/*
  4) Write a query that displays the product name (product_name) and the total number of times that product was sold (sum of quantity from the OrderDetails table),
but only for products whose inventory quantity (stock_quantity) is less than 50.
*/

SELECT
    P.product_name,
    SUM(OD.quantity) AS TotalQuantitySold
FROM
    Products AS P
INNER JOIN
    OrderDetails AS OD ON P.product_id = OD.product_id
WHERE
    P.stock_quantity < 50 -- شرط فیلتر بر اساس موجودی (قبل از Group By)
GROUP BY
    P.product_name;

/*
  5) Write a query that displays the customer's full name, order date (sale_date),
    and total order amount (total_amount) for all orders made by customers whose country is 'USA'
    and whose average total order amount (average total_amount) exceeds $50.

NOTE FOR 5: You need to first calculate and filter the average sales per customer,
            then join this result with the original orders of 'USA' customers. (Using a subquery in the FROM or WHERE clause is required.)
GOAL: The goal of the challenge was to find customers whose average total sales exceed $50, and then display all orders from these customers.
*/

-- Solution 1 (INNER JOIN ANLONG SUB QUERY)

SELECT
    C.first_name,
    C.last_name,
    S.sale_date,
    S.total_amount
FROM
    Customers AS C
INNER JOIN
    Sales AS S ON C.customer_id = S.customer_id
INNER JOIN (
    -- ساب کوئری: یافتن customer_id هایی که میانگین فروششان بالای 50 است
    SELECT
        customer_id,
        AVG(total_amount) AS avg_sales_amount
    FROM
        Sales
    GROUP BY
        customer_id
    HAVING
        AVG(total_amount) > 50
) AS FilteredCustomers ON C.customer_id = FilteredCustomers.customer_id -- اتصال بر اساس customer_id
WHERE
    C.country = 'USA'; -- فیلتر نهایی بر اساس کشور

-- Solution 2 ( Window Finctions)

SELECT
    first_name,
    last_name,
    sale_date,
    is_delivered
FROM (
    SELECT
        C.first_name,
        C.last_name,
        S.sale_date,
        S.is_delivered,
        S.total_amount,
        -- تابع پنجره‌ای: به هر سفارش یک رتبه (شماره سطر) در گروه مشتریان می‌دهد
        ROW_NUMBER() OVER(PARTITION BY C.customer_id ORDER BY S.sale_date DESC) as rn
    FROM
        Customers AS C
    INNER JOIN
        Sales AS S ON C.customer_id = S.customer_id
    WHERE
        C.country = 'USA'
        AND S.total_amount > 100
) AS RankedSales
WHERE
    rn = 1; -- فقط رکورد با رتبه 1 (جدیدترین تاریخ) را انتخاب کنSELECT
    first_name,
    last_name,
    sale_date,
    is_delivered
FROM (
    SELECT
        C.first_name,
        C.last_name,
        S.sale_date,
        S.is_delivered,
        S.total_amount,
        -- تابع پنجره‌ای: به هر سفارش یک رتبه (شماره سطر) در گروه مشتریان می‌دهد
        ROW_NUMBER() OVER(PARTITION BY C.customer_id ORDER BY S.sale_date DESC) as rn
    FROM
        Customers AS C
    INNER JOIN
        Sales AS S ON C.customer_id = S.customer_id
    WHERE
        C.country = 'USA'
        AND S.total_amount > 100
) AS RankedSales
WHERE
    rn = 1; -- فقط رکورد با رتبه 1 (جدیدترین تاریخ) را انتخاب کن

/*
  My Wrong Query for 5
    SELECT C.first_name, C.last_name, S.sale_date, SUM(S.total_amount)
    FROM Customers AS C
    WHERE C.country = 'USA'
    INNER JOIN Sales AS S ON C.customer_id = S.customer_id
    GROUP BY S.sale_id
    HAVING AVG(total_amount) > 50

    GOAL:
    The goal of the challenge was to find customers whose average total sales exceed $50, and then display all orders from these customers.

    Wrong 1) I tried to calculate and filter AVG(total_amount) directly in the main query: HAVING AVG(total_amount) > 50
    Correct Way 1) : To calculate the average for each customer, you must first group by customer_id or first_name/last_name (GROUP BY), and then apply the filter (HAVING).

    Wrong 2) I used SUM(S.total_amount) in the SELECT clause.
    Correct Way 2) When you are looking to display details of individual orders (such as sale_date and total_amount for each order),
                you should not apply an aggregate function (such as SUM or AVG) to total_amount.

    Wrong 3) I used GROUP BY S.sale_id.
    Correct Way 3) Although using sale_id as the primary key is logically correct, when you want to view all order records, you should not use GROUP BY.
                    GROUP BY is intended for aggregating data (e.g., calculating averages).
    Wrong 4) I aggregated the column S.total_amount using SUM in the SELECT statement.
    Correct Way 4) If you do not GROUP BY the main query, you can select all columns related to the order (S.sale_date and S.total_amount) without aggregation to see the details of each order.
    

  NOTS FOR 5
  Tips1 ) In SQL, the JOIN clause must immediately follow the FROM clause or the previous JOIN. The WHERE clause always comes after all JOINs.
  Tips 2) Since you want the information for each individual order (the date and amount of each order), you should not sum the total_amount.
  Tips 3) GROUP BY sale_id is meaningless because sale_id is a primary key and groups each record individually.
  Tips 4) You cannot filter the overall AVG(total_amount) in the main query.
  First, you must calculate the average for each customer (using GROUP BY customer_id), then filter (using HAVING), and finally join the results back to the main query.
*/

-- Several queries similar to query 5

/*
  Like 5 - 1) Write a query that displays the product names (product_name) and unit prices (price) for all products that belong to categories whose total revenue (sum of subtotal in OrderDetails) exceeds $1000.
*/

SELECT
    P.product_name,
    P.price
FROM
    Products AS P
INNER JOIN (
    -- ساب کوئری: یافتن نام دسته‌بندی‌هایی که مجموع درآمدشان بالای 1000 است
    SELECT
        P_sub.category
    FROM
        Products AS P_sub
    INNER JOIN
        OrderDetails AS OD ON P_sub.product_id = OD.product_id
    GROUP BY
        P_sub.category
    HAVING
        SUM(OD.subtotal) > 1000
) AS HighRevenueCategories ON P.category = HighRevenueCategories.category;

/*
  Like 5 - 2) Write a query that displays the full name of the customer (first_name and last_name) and the registration date (registration_date) for customers who:
              a) Registered after the date '2023-10-01'.
              b) Have a total order amount (sum of total_amount in Sales) exceeding $500.
*/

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

/*
  Like 5 - 2) Write a query that displays the product name (product_name) and stock quantity (stock_quantity) for all products where:  
              1. Their stock quantity is less than 25.  
              2. The average number of units sold per sale (average quantity in OrderDetails) for that product is greater than 1.
*/

SELECT
    P.product_name,
    P.stock_quantity
FROM
    Products AS P
INNER JOIN (
    -- ساب کوئری: یافتن product_id هایی که متوسط فروش واحد آنها > 1 است
    SELECT
        product_id
    FROM
        OrderDetails
    GROUP BY
        product_id
    HAVING
        AVG(quantity) > 1 -- شرط تجمیعی مورد نیاز: متوسط تعداد واحد > 1
) AS HighAvgSales ON P.product_id = HighAvgSales.product_id -- اتصال بر اساس شناسه محصول
WHERE
    P.stock_quantity < 25; -- شرط فیلتر موجودی: ساده و غیرتجمیعی
