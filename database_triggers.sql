USE db_design;

-- ==========
-- trigger
	-- update MSRP

-- change tracking (example changing the MSRP)

-- audit table for product table
CREATE TABLE IF NOT EXISTS product_msrp_audit (
	product_id VARCHAR(10) NOT NULL,
    product_line VARCHAR(20) NOT NULL,
    old_msrp BIGINT NOT NULL,
    new_msrp BIGINT NOT NULL,
    updated_by VARCHAR(128) NOT NULL,
    updated_at DATETIME NOT NULL
);


-- changing the msrp trigger
DELIMITER $$
CREATE TRIGGER tblTriggerMSRPAudit 
	AFTER UPDATE ON product
	FOR EACH ROW
BEGIN 
	IF OLD.msrp != NEW.msrp THEN
		INSERT INTO product_msrp_audit (product_id, product_line, old_msrp, new_msrp, updated_by, updated_at)
		VALUES (OLD.product_id, OLD.product_line, OLD.msrp, NEW.msrp, USER(), NOW());
	END IF;
END $$
DELIMITER ;



UPDATE product SET msrp = 100 WHERE product_id = 'S10_1678';


SELECT * FROM product_msrp_audit;

-- ====== customer address change
CREATE TABLE IF NOT EXISTS customer_address_audit (
		address_id BIGINT,
        customer_id VARCHAR(40),
        old_territory VARCHAR(32),
        new_territory VARCHAR(32),
        old_country VARCHAR(32),
        new_country VARCHAR(32),
        old_state VARCHAR(32),
        new_state VARCHAR(32),
        old_city VARCHAR(32),
        new_city VARCHAR(32),
        old_postal_code VARCHAR(32),
        new_postal_code VARCHAR(32),
        old_address_1 VARCHAR(75),
        new_address_1 VARCHAR(75),
        old_address_2 VARCHAR(75),
        new_address_2 VARCHAR(75)
        );
        
DELIMITER $$        
CREATE TRIGGER tblTriggerCustomerAddressAudit 
	AFTER UPDATE ON address
	FOR EACH ROW
BEGIN
	DECLARE territory_new VARCHAR(32);
    DECLARE country_new VARCHAR(32);
    DECLARE	state_new VARCHAR(32);
    DECLARE city_new VARCHAR(32);
    DECLARE postal_code_new VARCHAR(32);
    DECLARE add1_new VARCHAR(75);
    DECLARE add2_new VARCHAR(75);
    
	IF OLD.territory != NEW.territory THEN
		SET @territory_new = NEW.territory;
	ELSE
		SET @territory_new = ' ';
	END IF;
    
	IF OLD.country != NEW.country THEN
		SET @country_new = NEW.country;
	ELSE
		SET @country_new = ' ';
	END IF;
    
	IF OLD.state != NEW.state THEN
		SET @state_new = NEW.state;
	ELSE 
		SET @state_new = ' ';
	END IF;
    
	IF OLD.city != NEW.city THEN
		SET @city_new = NEW.city;
	ELSE 
		SET @city_new = ' ';
	END IF;
    
	IF OLD.postal_code != NEW.postal_code THEN
		SET @postal_code_new = NEW.postal_code;
	ELSE
		SET @postal_code_new = ' ';
	END IF;
    
	IF OLD.address_1 != NEW.address_1 THEN
		SET @add1_new = NEW.address_1;
	ELSE 
		SET @add1_new = ' ';
	END IF;
    
    IF OLD.address_1 != NEW.address_2 THEN
		SET @add2_new = NEW.address_2;
	ELSE 
		SET @add2_new = ' ';
	END IF;
    
    INSERT INTO customer_address_audit (address_id, customer_id, old_territory, new_territory, old_country, 
		new_country, old_state, new_state, old_city, new_city, old_postal_code, new_postal_code, 
        old_address_1, new_address_1, old_address_2, new_address_2)
	VALUES (OLD.address_id, OLD.customer_id, OLD.territory, @territory_new, OLD.country, 
    @country_new, OLD.state, @state_new, OLD.city, @city_new, OLD.postal_code, @postal_code_new, 
    OLD.address_1, @add1_new, OLD.address_2, @add2_new);
    
END $$
DELIMITER ;
		
SELECT * FROM address WHERE address_id = 1;


UPDATE address 
	SET territory = 'NA', country = 'USA', state = 'CA', city = 'San Diego', 
    postal_code = '92101', address_1 = '2361 Montezuma Road', address_2 = '#1'
WHERE address_id = 1;

SELECT * FROM customer_address_audit;


