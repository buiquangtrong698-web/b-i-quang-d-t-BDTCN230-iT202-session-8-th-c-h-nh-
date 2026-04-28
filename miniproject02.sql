CREATE DATABASE salesmanagement;
USE salesmanagement;

-- tạo bảng
CREATE TABLE customers (
    customer_id VARCHAR(20) PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    customer_email VARCHAR(50) NOT NULL UNIQUE,
    gender VARCHAR(10) NOT NULL CHECK (gender IN ('male','female')),
    date_of_birth DATE NOT NULL
);

CREATE TABLE categories (
    category_id VARCHAR(20) PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE products (
    product_id VARCHAR(20) PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    product_price DECIMAL(12,2) NOT NULL CHECK (product_price > 0),
    category_id VARCHAR(20),
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

CREATE TABLE orders (
    order_id VARCHAR(20) PRIMARY KEY,
    order_date DATE NOT NULL,
    customer_id VARCHAR(20),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_details (
    order_details_id VARCHAR(20) PRIMARY KEY,
    order_id VARCHAR(20),
    product_id VARCHAR(20),
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(12,2) NOT NULL CHECK (unit_price > 0),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- thêm dữ liệu
INSERT INTO customers (customer_id, customer_name, customer_email, gender, date_of_birth)
VALUES
('c01','nguyen van a','a@gmail.com','male','2000-05-10'),
('c02','tran thi b','b@gmail.com','female','1999-08-21'),
('c03','le van c','c@gmail.com','male','2001-03-15'),
('c04','pham thi d','d@gmail.com','female','1998-12-01'),
('c05','hoang van e','e@gmail.com','male','2002-07-07');

INSERT INTO categories (category_id, category_name)
VALUES
('cat01','điện thoại'),
('cat02','laptop'),
('cat03','phụ kiện'),
('cat04','tablet'),
('cat05','đồng hồ');

INSERT INTO products (product_id, product_name, product_price, category_id) 
VALUES
('p01','iphone 13',15000000,'cat01'),
('p02','samsung s22',14000000,'cat01'),
('p03','macbook air',25000000,'cat02'),
('p04','tai nghe sony',2000000,'cat03'),
('p05','ipad gen 9',10000000,'cat04');

INSERT INTO orders (order_id, order_date, customer_id)
VALUES
('o01','2024-01-10','c01'),
('o02','2024-02-15','c02'),
('o03','2024-03-20','c03'),
('o04','2024-04-05','c04'),
('o05','2024-05-12','c05');

INSERT INTO order_details (order_details_id, order_id, product_id, quantity, unit_price) 
VALUES
('d001','o01','p01',1,15000000),
('d002','o01','p04',2,2000000),
('d003','o02','p02',1,14000000),
('d004','o02','p05',1,10000000),
('d005','o03','p03',1,25000000),
('d006','o04','p04',3,2000000),
('d007','o05','p01',1,15000000),
('d008','o05','p05',2,10000000);

-- hiển thị khách hàng và giới tính 
SELECT customer_name, customer_email,
    CASE
        WHEN gender = 'male' THEN 'nam'
        ELSE 'nữ'
    END AS 'giới tính'
FROM customers;

-- 3 khách hàng trẻ nhất
SELECT *
FROM customers
ORDER BY YEAR(CURDATE()) - YEAR(date_of_birth) ASC
LIMIT 3;

-- danh sách đơn hàng và tên khách
SELECT o.order_id, o.order_date, c.customer_name
FROM orders o
JOIN customers c 
ON o.customer_id = c.customer_id;

-- số sản phẩm theo danh mục
SELECT c.category_name, COUNT(p.product_id) AS total_products
FROM categories c
LEFT JOIN products p 
ON c.category_id = p.category_id
GROUP BY c.category_id, c.category_name
HAVING COUNT(p.product_id) >= 2;

-- sản phẩm có giá > trung bình
SELECT *
FROM products
WHERE product_price > (SELECT AVG(product_price) FROM products);

-- khách hàng chưa từng mua
SELECT *
FROM customers
WHERE customer_id NOT IN (SELECT customer_id FROM orders);

-- danh mục có doanh thu > 120% trung bình đơn hàng
SELECT category_id
FROM (
    SELECT p.category_id, SUM(od.quantity * od.unit_price) AS revenue
    FROM order_details od
    JOIN products p ON od.product_id = p.product_id
    GROUP BY p.category_id
) t
WHERE t.revenue > (
    SELECT AVG(s.total_rev) * 1.2
    FROM (
        SELECT SUM(quantity * unit_price) AS total_rev
        FROM order_details
        GROUP BY order_id
    ) s
);

-- sản phẩm đắt nhất từng danh mục
SELECT *
FROM products p
WHERE product_price = (
    SELECT MAX(p2.product_price)
    FROM products p2
    WHERE p2.category_id = p.category_id
);

-- khách hàng mua sản phẩm thuộc danh mục điện thoại
SELECT DISTINCT c.customer_name
FROM customers c
WHERE c.customer_id IN (
    SELECT o.customer_id
    FROM orders o
    WHERE o.order_id IN (
        SELECT od.order_id
        FROM order_details od
        WHERE od.product_id IN (
            SELECT p.product_id
            FROM products p
            WHERE p.category_id IN (
                SELECT category_id
                FROM categories
                WHERE category_name = 'điện thoại'
            )
        )
    )
);