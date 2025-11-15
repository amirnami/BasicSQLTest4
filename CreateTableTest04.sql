CREATE TABLE Customers (
    customer_id PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone_number VARCHAR(20),
    is_active BOOLEAN NOT NULL,
    registration_date DATE NOT NULL,
    total_spent NUMERIC(10, 2) DEFAULT 0.00
);

CREATE TABLE Products (
    product_id PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL UNIQUE,
    category VARCHAR(50),
    price NUMERIC(8, 2) NOT NULL,
    stock_quantity INTEGER NOT NULL,
    is_available BOOLEAN NOT NULL,
    last_updated_ts TIMESTAMP WITHOUT TIME ZONE
);

CREATE TABLE Sales (
    sale_id PRIMARY KEY,
    customer_id INTEGER REFERENCES Customers(customer_id),
    sale_date DATE NOT NULL,
    total_amount NUMERIC(10, 2) NOT NULL,
    payment_status VARCHAR(20) NOT NULL,
    is_delivered BOOLEAN DEFAULT FALSE
);

CREATE TABLE OrderDetails (
    detail_id PRIMARY KEY,
    sale_id INTEGER REFERENCES Sales(sale_id),
    product_id INTEGER REFERENCES Products(product_id),
    quantity INTEGER NOT NULL,
    unit_price NUMERIC(8, 2) NOT NULL,
    subtotal NUMERIC(10, 2) NOT NULL,
    UNIQUE (sale_id, product_id) -- جلوگیری از تکرار محصول در یک سفارش
);

INSERT INTO Customers (first_name, last_name, email, phone_number, is_active, registration_date, total_spent) VALUES
('Alice', 'Johnson', 'alice.j@example.com', '555-1234', TRUE, '2023-01-15', 550.00),
('Bob', 'Smith', 'bob.s@example.com', '555-5678', TRUE, '2023-02-20', 1200.50),
('Charlie', 'Brown', 'charlie.b@example.com', '555-9012', FALSE, '2023-03-01', 50.00),
('Diana', 'Prince', 'diana.p@example.com', '555-3456', TRUE, '2024-05-10', 0.00),
('Ethan', 'Hunt', 'ethan.h@example.com', '555-7890', TRUE, '2023-11-25', 980.99);

INSERT INTO Products (product_name, category, price, stock_quantity, is_available, last_updated_ts) VALUES
('Laptop Pro X', 'Electronics', 1200.00, 15, TRUE, '2025-11-15 10:00:00'),
('Wireless Mouse Z', 'Accessories', 25.50, 200, TRUE, '2025-11-10 09:30:00'),
('SQL Mastery Book', 'Books', 50.00, 50, TRUE, '2025-10-01 08:00:00'),
('Smartwatch Lite', 'Wearables', 150.00, 0, FALSE, '2025-11-14 11:00:00'),
('External SSD 1TB', 'Storage', 85.99, 30, TRUE, '2025-11-15 09:00:00');

INSERT INTO Sales (customer_id, sale_date, total_amount, payment_status, is_delivered) VALUES
(1, '2024-11-01', 1200.00, 'Paid', TRUE), -- Alice (Laptop Pro X)
(2, '2024-11-02', 176.50, 'Paid', TRUE),  -- Bob (Mouse Z + Smartwatch Lite)
(1, '2024-11-03', 85.99, 'Paid', FALSE),  -- Alice (External SSD 1TB)
(5, '2024-11-04', 50.00, 'Pending', FALSE), -- Ethan (SQL Mastery Book)
(3, '2024-11-05', 25.50, 'Paid', TRUE);  -- Charlie (Mouse Z)

INSERT INTO OrderDetails (sale_id, product_id, quantity, unit_price, subtotal) VALUES
(1, 1, 1, 1200.00, 1200.00), -- Sale 1: Laptop Pro X
(2, 2, 1, 25.50, 25.50),     -- Sale 2: Wireless Mouse Z
(2, 4, 1, 150.00, 150.00),    -- Sale 2: Smartwatch Lite
(3, 5, 1, 85.99, 85.99),     -- Sale 3: External SSD 1TB
(4, 3, 1, 50.00, 50.00),     -- Sale 4: SQL Mastery Book
(5, 2, 1, 25.50, 25.50);     -- Sale 5: Wireless Mouse Z
