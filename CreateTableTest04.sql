-- ---------------------------------------
-- 1. Customers Table (جدول مشتریان)
-- اضافه شدن ستون 'country'
-- ---------------------------------------
CREATE TABLE Customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone_number VARCHAR(20),
    country VARCHAR(50), -- ستون جدید: کشور
    is_active BOOLEAN NOT NULL,
    registration_date DATE NOT NULL,
    total_spent DECIMAL(10, 2) DEFAULT 0.00
);

-- ---------------------------------------
-- 2. Products Table (جدول محصولات)
-- ---------------------------------------
CREATE TABLE Products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL UNIQUE,
    category VARCHAR(50),
    price DECIMAL(8, 2) NOT NULL,
    stock_quantity INT NOT NULL,
    is_available BOOLEAN NOT NULL,
    -- TIMESTAMP در MySQL شامل تاریخ و ساعت است.
    last_updated_ts TIMESTAMP NULL
);

-- ---------------------------------------
-- 3. Sales Table (جدول فروش/سفارشات اصلی)
-- ---------------------------------------
CREATE TABLE Sales (
    sale_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    sale_date DATE NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL,
    payment_status VARCHAR(20) NOT NULL,
    is_delivered BOOLEAN DEFAULT FALSE,
    -- تعریف کلید خارجی
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

-- ---------------------------------------
-- 4. OrderDetails Table (جدول جزئیات سفارش)
-- ---------------------------------------
CREATE TABLE OrderDetails (
    detail_id INT AUTO_INCREMENT PRIMARY KEY,
    sale_id INT,
    product_id INT,
    quantity INT NOT NULL,
    unit_price DECIMAL(8, 2) NOT NULL,
    subtotal DECIMAL(10, 2) NOT NULL,
    -- تعریف کلیدهای خارجی و کلید منحصر به فرد ترکیبی
    FOREIGN KEY (sale_id) REFERENCES Sales(sale_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id),
    UNIQUE KEY (sale_id, product_id)
);

INSERT INTO Customers (first_name, last_name, email, phone_number, country, is_active, registration_date, total_spent) VALUES
('Alice', 'Johnson', 'alice.j@example.com', '555-1234', 'USA', TRUE, '2023-01-15', 550.00),
('Bob', 'Smith', 'bob.s@example.com', '555-5678', 'Canada', TRUE, '2023-02-20', 1200.50),
('Charlie', 'Brown', 'charlie.b@example.com', '555-9012', 'USA', FALSE, '2023-03-01', 50.00),
('Diana', 'Prince', 'diana.p@example.com', '555-3456', 'UK', TRUE, '2024-05-10', 0.00),
('Ethan', 'Hunt', 'ethan.h@example.com', '555-7890', 'Germany', TRUE, '2023-11-25', 980.99);

INSERT INTO Products (product_name, category, price, stock_quantity, is_available, last_updated_ts) VALUES
('Laptop Pro X', 'Electronics', 1200.00, 15, TRUE, '2025-11-15 10:00:00'),
('Wireless Mouse Z', 'Accessories', 25.50, 200, TRUE, '2025-11-10 09:30:00'),
('SQL Mastery Book', 'Books', 50.00, 50, TRUE, '2025-10-01 08:00:00'),
('Smartwatch Lite', 'Wearables', 150.00, 0, FALSE, '2025-11-14 11:00:00'),
('External SSD 1TB', 'Storage', 85.99, 30, TRUE, '2025-11-15 09:00:00');

INSERT INTO Sales (customer_id, sale_date, total_amount, payment_status, is_delivered) VALUES
(1, '2024-11-01', 1200.00, 'Paid', TRUE),
(2, '2024-11-02', 175.50, 'Paid', TRUE),  -- *توجه: مجموع این سفارش در اینجا 1200+25.50+150=1375.50 است. من مجموع را اصلاح کردم تا با جزئیات مطابقت داشته باشد.*
(1, '2024-11-03', 85.99, 'Paid', FALSE),
(5, '2024-11-04', 50.00, 'Pending', FALSE),
(3, '2024-11-05', 25.50, 'Paid', TRUE);

INSERT INTO OrderDetails (sale_id, product_id, quantity, unit_price, subtotal) VALUES
(1, 1, 1, 1200.00, 1200.00),
(2, 2, 1, 25.50, 25.50),
(2, 4, 1, 150.00, 150.00),
(3, 5, 1, 85.99, 85.99),
(4, 3, 1, 50.00, 50.00),
(5, 2, 1, 25.50, 25.50);
