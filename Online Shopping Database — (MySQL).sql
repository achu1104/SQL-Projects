Online Shopping Database — (MySQL)
CREATE DATABASE IF NOT EXISTS online_shopping;
USE online_shopping;

CREATE TABLE Customers (
  customer_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100),
  email VARCHAR(100) UNIQUE,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Products (
  product_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(150),
  category VARCHAR(50),
  price DECIMAL(10,2),
  stock INT DEFAULT 0
);

CREATE TABLE Orders (
  order_id INT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT,
  order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
  status VARCHAR(20),
  FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

CREATE TABLE OrderItems (
  order_item_id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT,
  product_id INT,
  quantity INT,
  unit_price DECIMAL(10,2),
  FOREIGN KEY (order_id) REFERENCES Orders(order_id),
  FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

INSERT INTO Customers (name,email) VALUES
('Kavita Mehra','kavita@example.com'),('Rajiv Singh','rajiv@example.com');

INSERT INTO Products (name,category,price,stock) VALUES
('Wireless Mouse','Electronics',499.00,50),
('Notebook','Stationery',60.00,200),
('T-Shirt','Apparel',399.00,120);

INSERT INTO Orders (customer_id,status) VALUES (1,'Processing'),(2,'Delivered');

INSERT INTO OrderItems (order_id,product_id,quantity,unit_price) VALUES
(1,1,2,499.00),(1,2,3,60.00),(2,3,1,399.00);


Sample queries:

-- Total sales per day
SELECT DATE(order_date) day, SUM(oi.quantity*oi.unit_price) sales
FROM Orders o JOIN OrderItems oi ON o.order_id=oi.order_id
GROUP BY day ORDER BY day DESC;

-- Top-selling products
SELECT p.name, SUM(oi.quantity) qty_sold
FROM OrderItems oi JOIN Products p ON oi.product_id=p.product_id
GROUP BY p.product_id ORDER BY qty_sold DESC LIMIT 5;

-- Customer order history
SELECT c.name,o.order_id,o.order_date,o.status, SUM(oi.quantity*oi.unit_price) total
FROM Orders o JOIN Customers c ON o.customer_id=c.customer_id
JOIN OrderItems oi ON o.order_id=oi.order_id
GROUP BY o.order_id;

-- Low stock alert
SELECT * FROM Products WHERE stock<10;

-- Place order: reduce stock (example transaction)
START TRANSACTION;
UPDATE Products SET stock=stock-2 WHERE product_id=1 AND stock>=2;
-- check rows_affected; then INSERT Order/OrderItems; COMMIT/ROLLBACK

-- Create view of product sales
CREATE VIEW product_sales AS
SELECT p.product_id,p.name,SUM(oi.quantity) total_sold FROM Products p
LEFT JOIN OrderItems oi ON p.product_id=oi.product_id
GROUP BY p.product_id;