-- 1. Design a reviews table

CREATE TABLE reviews (
    user_id INTEGER REFERENCES users(id),
    product_id INTEGER REFERENCES products(id),
    rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (user_id, product_id)
);

-- 2. Add a column
ALTER TABLE users
ADD COLUMN phone_number TEXT;

-- 3. Add a constraint after the fact
ALTER TABLE orders
ADD CONSTRAINT check_quantity_max
CHECK (quantity <= 10);

-- 4. Insert a product
INSERT INTO products (name, category, price, stock)
VALUES ('Studio Desk Lamp', 'Office', 45.50, 25)
RETURNING id;

-- 5. A catalog-wide price increase
UPDATE products
SET price = price * 1.10
WHERE category = 'Furniture';

SELECT id, name, category, price
FROM products
WHERE category = 'Furniture';

-- 6. Auto-cancel stale orders
UPDATE orders
SET status = 'cancelled'
WHERE status = 'pending'
  AND created_at < NOW() - INTERVAL '30 days';

-- 7. Delete, and explain the failure
SELECT
    p.id,
    p.name,
    COUNT(o.id) AS total_orders
FROM products AS p
INNER JOIN orders AS o
    ON p.id = o.product_id
GROUP BY p.id, p.name
HAVING COUNT(o.id) > 0
LIMIT 5;

DELETE FROM products
WHERE name = 'Orbit Backpack 1';

-- SQL Error [23503]: ERROR: update or delete on table "products" violates foreign key constraint 
-- "orders_product_id_fkey" on table
-- "orders"
-- Detail: Key (id)=(1) is still referenced from table "orders".

-- The deletion fails because of a foreign key constraint. 
-- The orders table references the products table through product_id, 
-- so PostgreSQL prevents deleting a product that is still referenced by existing orders. 
-- This protects referential integrity and prevents orphaned records.

-- 8. Indexing a new query pattern
SELECT *
FROM orders
WHERE status = 'pending'
ORDER BY created_at;

CREATE INDEX idx_orders_status_created_at
ON orders (status, created_at);

-- 9. A safe restock-and-order transaction
BEGIN;

-- Place an order for 2 units of product 1
INSERT INTO orders (user_id, product_id, quantity)
VALUES (1, 1, 2);

-- Decrease product 1 stock by 2
UPDATE products
SET stock = stock - 2
WHERE id = 1;

COMMIT;

SELECT *
FROM orders
WHERE user_id = 1
  AND product_id = 1
ORDER BY id DESC
LIMIT 5;

SELECT id, name, stock
FROM products
WHERE id = 1;