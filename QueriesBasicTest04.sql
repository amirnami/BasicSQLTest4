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

