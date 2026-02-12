-- Exported from QuickDBD: https://www.quickdatabasediagrams.com/
-- NOTE! If you have used non-SQL datatypes in your design, you will have to change these here.


CREATE TABLE `Customers` (
    `customer_id` int  NOT NULL ,
    -- company
    `customer` string  NOT NULL ,
    `contact_last_name` varchar(50)  NOT NULL ,
    `contact_first_name` varchar(50)  NOT NULL ,
    `phone_number` string  NOT NULL ,
    `address_id` int  NOT NULL ,
    PRIMARY KEY (
        `customer_id`
    )
);

CREATE TABLE `Address` (
    `address_id` int  NOT NULL ,
    `territory` string  NOT NULL ,
    `country` string  NOT NULL ,
    `state` string  NULL ,
    `city` string  NOT NULL ,
    `postal_code` string  NULL ,
    `address_1` string  NOT NULL ,
    `address_2` string  NULL ,
    PRIMARY KEY (
        `address_id`
    )
);

CREATE TABLE `Orders` (
    `order_id` int  NOT NULL ,
    `order_status` string  NOT NULL ,
    `customer_id` int  NOT NULL ,
    `order_date` datetime  NOT NULL ,
    `total_sales` money  NOT NULL ,
    `qtr_id` int  NOT NULL ,
    `month_id` int  NOT NULL ,
    `year_id` int  NOT NULL ,
    `deal_size` string  NOT NULL ,
    PRIMARY KEY (
        `order_id`
    )
);

CREATE TABLE `OrderItem` (
    `row_id` int  NOT NULL ,
    `order_id` int  NOT NULL ,
    `customer_id` int  NOT NULL ,
    `product_id` int  NOT NULL ,
    `quantity` int  NOT NULL ,
    PRIMARY KEY (
        `row_id`
    )
);

CREATE TABLE `OrderLine` (
    `order_line` int  NOT NULL ,
    `product_id` int  NOT NULL ,
    PRIMARY KEY (
        `order_line`
    )
);

CREATE TABLE `Product` (
    `product_id` int  NOT NULL ,
    `product_line` varchar(200)  NOT NULL ,
    `msrp` money  NOT NULL ,
    `price_each` money  NOT NULL ,
    PRIMARY KEY (
        `product_id`
    ),
    CONSTRAINT `uc_Product_product_line` UNIQUE (
        `product_line`
    )
);

ALTER TABLE `Customers` ADD CONSTRAINT `fk_Customers_address_id` FOREIGN KEY(`address_id`)
REFERENCES `Address` (`address_id`);

ALTER TABLE `Orders` ADD CONSTRAINT `fk_Orders_customer_id` FOREIGN KEY(`customer_id`)
REFERENCES `Customers` (`customer_id`);

ALTER TABLE `OrderItem` ADD CONSTRAINT `fk_OrderItem_order_id` FOREIGN KEY(`order_id`)
REFERENCES `Orders` (`order_id`);

ALTER TABLE `OrderItem` ADD CONSTRAINT `fk_OrderItem_customer_id` FOREIGN KEY(`customer_id`)
REFERENCES `Customers` (`customer_id`);

ALTER TABLE `OrderItem` ADD CONSTRAINT `fk_OrderItem_product_id` FOREIGN KEY(`product_id`)
REFERENCES `Product` (`product_id`);

ALTER TABLE `OrderLine` ADD CONSTRAINT `fk_OrderLine_product_id` FOREIGN KEY(`product_id`)
REFERENCES `Product` (`product_id`);

CREATE INDEX `idx_Customers_customer`
ON `Customers` (`customer`);

