USE db_design;
-- SET SQL_SAFE_UPDATES = 0;
-- SET FOREIGN_KEY_CHECKS = 0;
-- ==========
-- changing datatype from sqlalchemy import from text to varchar for better memory usage
ALTER TABLE customers 
	MODIFY customer_id VARCHAR(40),
    MODIFY customer VARCHAR(50),
    MODIFY contact_last_name VARCHAR(32),
    MODIFY contact_first_name VARCHAR(32),
    MODIFY phone_number VARCHAR(20);
    
ALTER TABLE address
	MODIFY customer_id VARCHAR(40),
    MODIFY territory VARCHAR(32),
    MODIFY country VARCHAR(32),
    MODIFY state VARCHAR(32),
    MODIFY city VARCHAR(32),
    MODIFY postal_code VARCHAR(32),
    MODIFY address_1 VARCHAR(75),
    MODIFY address_2 VARCHAR(75);
    
ALTER TABLE orders
	MODIFY customer_id VARCHAR(40),
    MODIFY order_status VARCHAR(32);
    
ALTER TABLE product
	MODIFY product_id VARCHAR(10),
    MODIFY product_line VARCHAR(20);
    
ALTER TABLE orderitem
	MODIFY product_id VARCHAR(10),
    MODIFY customer_id VARCHAR(40),
    MODIFY deal_size VARCHAR(6);
    
ALTER TABLE orderitem MODIFY customer_id VARCHAR(40) AFTER product_id;
    
ALTER TABLE orderline
	MODIFY product_id VARCHAR(10);

-- ==========
-- add table relationships
	-- primary key
ALTER TABLE customers ADD CONSTRAINT PRIMARY KEY (customer_id);
ALTER TABLE address ADD CONSTRAINT PRIMARY KEY (address_id);
ALTER TABLE orders ADD CONSTRAINT PRIMARY KEY (order_id);
ALTER TABLE orderitem ADD CONSTRAINT PRIMARY KEY (order_id, product_id);
ALTER TABLE product ADD CONSTRAINT PRIMARY KEY (product_id);
ALTER TABLE orderline ADD CONSTRAINT PRIMARY KEY (order_line, product_id);

	-- foreign key
ALTER TABLE customers ADD CONSTRAINT FOREIGN KEY (address_id) REFERENCES address(address_id); 
ALTER TABLE address ADD CONSTRAINT FOREIGN KEY (customer_id) REFERENCES customers(customer_id);
ALTER TABLE orders ADD CONSTRAINT FOREIGN KEY (customer_id) REFERENCES customers(customer_id);
ALTER TABLE orderitem ADD CONSTRAINT FOREIGN KEY (customer_id) REFERENCES customers(customer_id);
ALTER TABLE orderitem ADD CONSTRAINT FOREIGN KEY (order_id) REFERENCES orders(order_id);
ALTER TABLE orderitem ADD CONSTRAINT FOREIGN KEY (product_id) REFERENCES product(product_id);
ALTER TABLE orderline ADD CONSTRAINT FOREIGN KEY (product_id) REFERENCES product(product_id);




-- create a new total_quantity column for the order table and order size (small, medium, large)
ALTER TABLE orders ADD COLUMN total_quantity BIGINT;

	-- temporary table 
CREATE TEMPORARY TABLE IF NOT EXISTS units AS (
WITH total_units (order_id, quantity) AS
	(
	SELECT
		order_id,
		SUM(quantity) OVER (PARTITION BY order_id)
	FROM orderitem
    )
SELECT DISTINCT
	order_id,
    quantity
FROM total_units
);

	-- update with a join
UPDATE orders o
JOIN units u
	ON o.order_id = u.order_id
SET o.total_quantity = u.quantity;

SELECT * FROM orders ORDER BY total_quantity DESC;

-- ==========
-- stored procedures
	-- order status
CREATE PROCEDURE unshipped_orders()
	SELECT *
    FROM orders
    WHERE order_status != 'Shipped';

-- ------
-- quick metrics check for the most recent year of data
CREATE PROCEDURE recent_year_metrics()
SELECT
	ROUND(SUM(total_sales),2) AS
		total_sales,
	SUM(total_quantity) AS
		total_quantity,
	ROUND(MAX(total_sales),2) AS
		max_sales,
    MAX(total_quantity) AS
		biggest_order,
	ROUND(MIN(total_sales),2) AS
		min_sales,
    MIN(total_quantity) AS
		smallest_order,
	ROUND(AVG(total_sales),2) AS
		ave_sales,
    ROUND(AVG(total_quantity),2) AS
		avg_order
FROM orders
WHERE year_id = (SELECT MAX(year_id) FROM orders);

-- ---------
CREATE PROCEDURE recent_month_metrics()
SELECT
	ROUND(SUM(total_sales),2) AS
		total_sales,
	SUM(total_quantity) AS
		total_quantity,
	ROUND(MAX(total_sales), 2) AS
		max_sales,
    MAX(total_quantity) AS
		biggest_order,
	ROUND(MIN(total_sales),2) AS
		min_sales,
    MIN(total_quantity) AS
		smallest_order,
	ROUND(AVG(total_sales),2) AS
		ave_sales,
    ROUND(AVG(total_quantity),2) AS
		avg_order
FROM orders
WHERE year_id = (SELECT MAX(year_id) FROM orders)
	AND month_id = (SELECT MAX(month_id) FROM orders WHERE year_id = (SELECT MAX(year_id) FROM orders));



-- --------
-- summary of customers for the USA - the biggest market
CREATE PROCEDURE USA_customer_summary()
	WITH CTE_USA_customer (customer, customer_id, address_id, country) AS
		(
			SELECT
				c.customer,
				c.customer_id,
				a.address_id, 
				a.country
			FROM customers c
			JOIN address a 
				ON c.customer_id = a.customer_id
			WHERE a.country = 'USA'
			),
		CTE_USA_orders (customer_id, order_count) AS
			(
			SELECT DISTINCT
				customer_id,
				COUNT(order_id) OVER (PARTITION BY customer_id)
					AS order_count
			FROM orders
			GROUP BY customer_id, order_id
			)
	SELECT
		c.customer,
		c.customer_id,
		o.order_count,
		c.address_id,
		c.country
	FROM CTE_USA_customer c
	JOIN CTE_USA_orders o
		ON c.customer_id = o.customer_id;


CALL USA_customer_summary();

CALL unshipped_orders();


SELECT * FROM product;



-- drop total and deal size from orderitem table to conform to 3NF where there should be no transitive dependencies
	-- small <2500 
    -- 
ALTER TABLE orderitem 
	DROP total,
    DROP deal_size;
    

    
    