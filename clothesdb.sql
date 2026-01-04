-- DATABASE SETUP
DROP DATABASE IF EXISTS inventory_system;
CREATE DATABASE inventory_system;
USE inventory_system;


-- TABLE CREATION

-- Roles
CREATE TABLE roles (
    role_id INT AUTO_INCREMENT PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL
);

-- Users
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    role_id INT NOT NULL,
    FOREIGN KEY (role_id) REFERENCES roles(role_id)
);

-- Categories
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL,
    description TEXT
);

-- Products
CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(150) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    size ENUM('small','medium','large') NOT NULL,
    quantity INT NOT NULL,
    category_id INT NOT NULL,
    created_by INT NOT NULL,
    FOREIGN KEY (category_id) REFERENCES categories(category_id),
    FOREIGN KEY (created_by) REFERENCES users(user_id)
);

-- Orders
CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    order_status ENUM('pending','approved','rejected') DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

-- Order Items (junction table)
CREATE TABLE order_items (
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);


-- INSERT DATA

-- Roles
INSERT INTO roles (role_name) VALUES ('admin'), ('user');

-- Users
INSERT INTO users (full_name, email, role_id) VALUES
('Alice Manager', 'alice@clothingx.com', 1),
('Bob Shopper', 'bob@gmail.com', 2);

-- Categories
INSERT INTO categories (category_name, description) VALUES
('Tops', 'T-Shirts and Shirts'),
('Bottoms', 'Jeans, Trousers, and Skirts');

-- Products (after users & categories exist)
INSERT INTO products (product_name, price, size, quantity, category_id, created_by) VALUES
('Vintage Graphic Tee', 25.00, 'medium', 50, 1, 1),
('Slim Fit Jeans', 60.00, 'small', 20, 2, 1),
('Oversized Hoodie', 45.00, 'large', 15, 1, 1);

-- Orders (after users exist)
INSERT INTO orders (user_id, order_status) VALUES (2, 'pending');

-- Order Items (after products & orders exist)
INSERT INTO order_items (order_id, product_id, quantity) VALUES
(1, 1, 1),
(1, 2, 1);


-- QUERIES

-- Who ordered what
SELECT u.full_name, o.order_id, o.order_status
FROM users u
JOIN orders o ON u.user_id = o.user_id;

-- Restock products (update only products, avoid JOIN for compatibility)
UPDATE products
SET quantity = quantity + 10
WHERE category_id = 1;

-- Rename category separately
UPDATE categories
SET category_name = 'Upper Wear'
WHERE category_id = 1;

-- Cancel order items
DELETE FROM order_items
WHERE order_id = 1;

-- Full order view
SELECT u.full_name, o.order_id, p.product_name, p.size, o.order_status
FROM users u
JOIN orders o ON u.user_id = o.user_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id;
