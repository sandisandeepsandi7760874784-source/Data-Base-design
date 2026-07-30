-- ============================================================================
-- E-COMMERCE DATABASE SYSTEM
-- File: constraints.sql
-- Description: Independent DDL script managing database integrity constraints,
--              including Foreign Keys, Unique Keys, and Check Constraints.
-- Author: Senior Database Engineer & SQL Architect
-- Engine: MySQL 8.0+
-- ============================================================================

USE ecommerce_db;

-- ============================================================================
-- 1. CUSTOMERS TABLE INTEGRITY CONSTRAINTS
-- ============================================================================

-- Ensure email addresses follow standard email structure pattern
ALTER TABLE Customers
ADD CONSTRAINT chk_email_format CHECK (Email LIKE '%@%.%');

-- ============================================================================
-- 2. PRODUCTS TABLE INTEGRITY CONSTRAINTS
-- ============================================================================

-- Ensure non-negative pricing logic
ALTER TABLE Products
ADD CONSTRAINT chk_product_price CHECK (Price >= 0);

-- Ensure non-negative stock counts
ALTER TABLE Products
ADD CONSTRAINT chk_product_stock CHECK (StockQuantity >= 0);

-- ============================================================================
-- 3. ORDERS TABLE INTEGRITY CONSTRAINTS & FOREIGN KEYS
-- ============================================================================

-- Foreign key linking orders to valid customers with cascading updates/deletes
ALTER TABLE Orders
ADD CONSTRAINT fk_orders_customers
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
    ON DELETE CASCADE ON UPDATE CASCADE;

-- Enforce strict enumerated status values
ALTER TABLE Orders
ADD CONSTRAINT chk_order_status
    CHECK (OrderStatus IN ('Pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled'));

-- Enforce non-negative order total amounts
ALTER TABLE Orders
ADD CONSTRAINT chk_order_total
    CHECK (TotalAmount >= 0);

-- ============================================================================
-- 4. ORDER_ITEMS TABLE INTEGRITY CONSTRAINTS & FOREIGN KEYS
-- ============================================================================

-- Foreign key linking line items to order header
ALTER TABLE Order_Items
ADD CONSTRAINT fk_items_orders
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
    ON DELETE CASCADE ON UPDATE CASCADE;

-- Foreign key linking line items to product catalog (prevents deleting active catalog items)
ALTER TABLE Order_Items
ADD CONSTRAINT fk_items_products
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
    ON DELETE RESTRICT ON UPDATE CASCADE;

-- Enforce strictly positive quantities (> 0)
ALTER TABLE Order_Items
ADD CONSTRAINT chk_item_quantity CHECK (Quantity > 0);

-- Enforce non-negative unit purchase prices
ALTER TABLE Order_Items
ADD CONSTRAINT chk_item_price CHECK (UnitPrice >= 0);

-- Enforce product uniqueness per order line item
ALTER TABLE Order_Items
ADD CONSTRAINT uk_order_product UNIQUE (OrderID, ProductID);
