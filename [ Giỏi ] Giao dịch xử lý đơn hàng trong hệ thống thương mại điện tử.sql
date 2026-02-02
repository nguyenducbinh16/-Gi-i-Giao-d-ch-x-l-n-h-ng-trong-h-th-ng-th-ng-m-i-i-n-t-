DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;

CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100),
    stock INT,
    price NUMERIC(10,2)
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_name VARCHAR(100),
    total_amount NUMERIC(10,2),
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id INT REFERENCES orders(order_id),
    product_id INT REFERENCES products(product_id),
    quantity INT,
    subtotal NUMERIC(10,2)
);

INSERT INTO products (product_name, stock, price)
VALUES
('SP1', 10, 100.00),
('SP2', 5, 200.00);

DO $$
DECLARE
    v_order_id INT;
    v_total NUMERIC(10,2);
BEGIN
    BEGIN
        IF (SELECT stock FROM products WHERE product_id = 1) < 2
           OR (SELECT stock FROM products WHERE product_id = 2) < 1 THEN
            RAISE EXCEPTION 'OUT_OF_STOCK';
        END IF;

        INSERT INTO orders (customer_name, total_amount)
        VALUES ('Nguyen Van A', 0)
        RETURNING order_id INTO v_order_id;

        UPDATE products SET stock = stock - 2 WHERE product_id = 1;
        UPDATE products SET stock = stock - 1 WHERE product_id = 2;

        INSERT INTO order_items (order_id, product_id, quantity, subtotal)
        VALUES
        (v_order_id, 1, 2, 2 * (SELECT price FROM products WHERE product_id = 1)),
        (v_order_id, 2, 1, 1 * (SELECT price FROM products WHERE product_id = 2));

        SELECT SUM(subtotal) INTO v_total
        FROM order_items
        WHERE order_id = v_order_id;

        UPDATE orders SET total_amount = v_total WHERE order_id = v_order_id;

        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
    END;
END $$;

SELECT * FROM products;
SELECT * FROM orders;
SELECT * FROM order_items;

UPDATE products SET stock = 0 WHERE product_id = 1;

BEGIN;
UPDATE products SET stock = stock - 2 WHERE product_id = 1;
UPDATE products SET stock = stock - 1 WHERE product_id = 2;
COMMIT;

SELECT * FROM products;

ROLLBACK;

DO $$
DECLARE
    v_order_id INT;
BEGIN
    BEGIN
        IF (SELECT stock FROM products WHERE product_id = 1) < 2
           OR (SELECT stock FROM products WHERE product_id = 2) < 1 THEN
            RAISE EXCEPTION 'OUT_OF_STOCK';
        END IF;

        INSERT INTO orders (customer_name, total_amount)
        VALUES ('Nguyen Van A', 0)
        RETURNING order_id INTO v_order_id;

        UPDATE products SET stock = stock - 2 WHERE product_id = 1;
        UPDATE products SET stock = stock - 1 WHERE product_id = 2;

        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
    END;
END $$;

SELECT * FROM products;
SELECT * FROM orders;
SELECT * FROM order_items;
