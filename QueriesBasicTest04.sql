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
