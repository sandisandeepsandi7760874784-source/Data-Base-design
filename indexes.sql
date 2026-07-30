-- ============================================================================
-- E-COMMERCE DATABASE SYSTEM
-- File: indexes.sql
-- Description: Index creation script for database query optimization, indexing 
--              frequently searched, filtered, and joined columns.
-- Author: Senior Database Engineer & SQL Architect
-- Engine: MySQL 8.0+
-- ============================================================================

USE ecommerce_db;

-- Drop existing indexes if re-executing
ALTER TABLE Customers DROP INDEX IF EXISTS idx_customers_email;
ALTER TABLE Orders DROP INDEX IF EXISTS idx_orders_orderdate;
ALTER TABLE Products DROP INDEX IF EXISTS idx_products_category;
ALTER TABLE Products DROP INDEX IF EXISTS idx_products_productname;
ALTER TABLE Orders DROP INDEX IF EXISTS idx_orders_customerid;
ALTER TABLE Orders DROP INDEX IF EXISTS idx_orders_customer_date;
ALTER TABLE Order_Items DROP INDEX IF EXISTS idx_order_items_productid;

-- ============================================================================
-- 1. CUSTOMERS INDEXES
-- ============================================================================

-- B-Tree index on Email for fast customer lookup during login & validation
CREATE UNIQUE INDEX idx_customers_email ON Customers(Email);

-- ============================================================================
-- 2. PRODUCTS INDEXES
-- ============================================================================

-- Index on Category to accelerate catalog filtering and category aggregates
CREATE INDEX idx_products_category ON Products(Category);

-- Index on ProductName for fast search queries and product lookups
CREATE INDEX idx_products_productname ON Products(ProductName);

-- Composite index on Category and Price for sorted category browsing
CREATE INDEX idx_products_cat_price ON Products(Category, Price);

-- ============================================================================
-- 3. ORDERS INDEXES
-- ============================================================================

-- Index on OrderDate to optimize time-series queries, monthly revenue, & date filters
CREATE INDEX idx_orders_orderdate ON Orders(OrderDate);

-- Index on CustomerID to speed up customer order history joins
CREATE INDEX idx_orders_customerid ON Orders(CustomerID);

-- Composite Index on CustomerID and OrderDate for customer ordering timeline
CREATE INDEX idx_orders_customer_date ON Orders(CustomerID, OrderDate);

-- Composite Index on OrderStatus and TotalAmount for order processing filters
CREATE INDEX idx_orders_status_total ON Orders(OrderStatus, TotalAmount);

-- ============================================================================
-- 4. ORDER_ITEMS INDEXES
-- ============================================================================

-- Index on ProductID in Order_Items for fast product sales & popularity analytics
CREATE INDEX idx_order_items_productid ON Order_Items(ProductID);

-- Composite Index on OrderID and ProductID for line-item retrieval
CREATE INDEX idx_order_items_order_prod ON Order_Items(OrderID, ProductID);
