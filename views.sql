-- ============================================================================
-- E-COMMERCE DATABASE SYSTEM
-- File: views.sql
-- Description: Creates 4 reusable database views to encapsulate complex join and
--              aggregation logic for reporting dashboards and application layers.
-- Author: Senior Database Engineer & SQL Architect
-- Engine: MySQL 8.0+
-- ============================================================================

USE ecommerce_db;

-- Drop views if they exist to allow clean re-runs
DROP VIEW IF EXISTS vw_CustomerRevenue;
DROP VIEW IF EXISTS vw_MonthlySales;
DROP VIEW IF EXISTS vw_TopProducts;
DROP VIEW IF EXISTS vw_CustomerOrders;

-- ============================================================================
-- VIEW 1: vw_CustomerRevenue
-- Description: Aggregates lifetime spending, order count, and purchase timeline per customer.
-- ============================================================================
CREATE VIEW vw_CustomerRevenue AS
SELECT 
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    c.Email,
    c.Country,
    c.City,
    COUNT(o.OrderID) AS TotalOrdersPlaced,
    COALESCE(SUM(CASE WHEN o.OrderStatus != 'Cancelled' THEN o.TotalAmount ELSE 0 END), 0.00) AS TotalLifetimeSpend,
    ROUND(COALESCE(AVG(CASE WHEN o.OrderStatus != 'Cancelled' THEN o.TotalAmount ELSE NULL END), 0.00), 2) AS AverageOrderValue,
    MAX(o.OrderDate) AS LastOrderDate
FROM Customers c
LEFT JOIN Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.FirstName, c.LastName, c.Email, c.Country, c.City;

-- ============================================================================
-- VIEW 2: vw_MonthlySales
-- Description: Encapsulates monthly financial performance metrics for time-series reporting.
-- ============================================================================
CREATE VIEW vw_MonthlySales AS
SELECT 
    DATE_FORMAT(o.OrderDate, '%Y-%m') AS SalesYearMonth,
    YEAR(o.OrderDate) AS SalesYear,
    MONTH(o.OrderDate) AS SalesMonthNumber,
    COUNT(o.OrderID) AS TotalOrderVolume,
    COUNT(DISTINCT o.CustomerID) AS ActiveBuyers,
    SUM(o.TotalAmount) AS GrossMonthlyRevenue,
    ROUND(AVG(o.TotalAmount), 2) AS AverageMonthlyOrderValue
FROM Orders o
WHERE o.OrderStatus != 'Cancelled'
GROUP BY DATE_FORMAT(o.OrderDate, '%Y-%m'), YEAR(o.OrderDate), MONTH(o.OrderDate);

-- ============================================================================
-- VIEW 3: vw_TopProducts
-- Description: Product-level analytics combining sales volume, revenue, and current stock.
-- ============================================================================
CREATE VIEW vw_TopProducts AS
SELECT 
    p.ProductID,
    p.ProductName,
    p.Category,
    p.Brand,
    p.Price AS CurrentCatalogPrice,
    p.StockQuantity AS CurrentStockLevel,
    COALESCE(SUM(oi.Quantity), 0) AS TotalUnitsSold,
    ROUND(COALESCE(SUM(oi.Quantity * oi.UnitPrice), 0.00), 2) AS TotalRevenueGenerated,
    COUNT(DISTINCT oi.OrderID) AS TotalOrdersContainingProduct
FROM Products p
LEFT JOIN Order_Items oi ON p.ProductID = oi.ProductID
LEFT JOIN Orders o ON oi.OrderID = o.OrderID AND o.OrderStatus != 'Cancelled'
GROUP BY p.ProductID, p.ProductName, p.Category, p.Brand, p.Price, p.StockQuantity;

-- ============================================================================
-- VIEW 4: vw_CustomerOrders
-- Description: Denormalized transactional order history view joining customer & order details.
-- ============================================================================
CREATE VIEW vw_CustomerOrders AS
SELECT 
    o.OrderID,
    o.OrderDate,
    o.OrderStatus,
    o.TotalAmount AS OrderTotal,
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    c.Email AS CustomerEmail,
    c.Country AS ShippingCountry,
    c.City AS ShippingCity,
    COUNT(oi.OrderItemID) AS DistinctLineItems,
    COALESCE(SUM(oi.Quantity), 0) AS TotalItemsInOrder
FROM Orders o
INNER JOIN Customers c ON o.CustomerID = c.CustomerID
LEFT JOIN Order_Items oi ON o.OrderID = oi.OrderID
GROUP BY o.OrderID, o.OrderDate, o.OrderStatus, o.TotalAmount, c.CustomerID, c.FirstName, c.LastName, c.Email, c.Country, c.City;
