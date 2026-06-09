CREATE DATABASE inventory_management;

CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    stock INT NOT NULL CHECK (stock >= 0)
);

CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    FOREIGN KEY (product_id) REFERENCES products(id)
);

CREATE OR REPLACE FUNCTION update_stock()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    current_stock INT;
BEGIN
    IF TG_OP = 'INSERT' THEN

        SELECT stock
        INTO current_stock
        FROM products
        WHERE id = NEW.product_id;

        IF current_stock < NEW.quantity THEN
            RAISE EXCEPTION 'Not enough stock';
        END IF;

        UPDATE products
        SET stock = stock - NEW.quantity
        WHERE id = NEW.product_id;

        RETURN NEW;

    ELSIF TG_OP = 'UPDATE' THEN

        UPDATE products
        SET stock = stock + OLD.quantity
        WHERE id = OLD.product_id;

        SELECT stock
        INTO current_stock
        FROM products
        WHERE id = NEW.product_id;

        IF current_stock < NEW.quantity THEN
            RAISE EXCEPTION 'Not enough stock';
        END IF;

        UPDATE products
        SET stock = stock - NEW.quantity
        WHERE id = NEW.product_id;

        RETURN NEW;

    ELSIF TG_OP = 'DELETE' THEN

        UPDATE products
        SET stock = stock + OLD.quantity
        WHERE id = OLD.product_id;

        RETURN OLD;

    END IF;

    RETURN NULL;
END;
$$;

CREATE TRIGGER trg_update_stock
AFTER INSERT OR UPDATE OR DELETE
ON orders
FOR EACH ROW
EXECUTE FUNCTION update_stock();

INSERT INTO products (name, stock)
VALUES
('Laptop', 50),
('Mouse', 100);

SELECT * FROM products;

INSERT INTO orders (product_id, quantity)
VALUES (1, 10);

INSERT INTO orders (product_id, quantity)
VALUES (2, 20);

SELECT * FROM products;

UPDATE orders
SET quantity = 15
WHERE id = 1;

SELECT * FROM products;

DELETE FROM orders
WHERE id = 2;

SELECT * FROM products;

SELECT * FROM orders;