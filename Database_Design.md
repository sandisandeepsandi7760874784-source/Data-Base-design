# E-Commerce Database Architecture & Design Specification

## 1. Executive Summary

This document details the database architecture, entity relationships, normalization analysis, indexing strategy, and data integrity principles for the portfolio **E-Commerce Database System** created for MySQL 8.0+.

The primary goal of this schema is to support transactional e-commerce operations (OLTP)—such as user registrations, product catalog browsing, cart checkouts, and order processing—while simultaneously enabling high-performance analytical queries (OLAP) for executive decision-making.

---

## 2. Relational Schema Architecture

The database consists of 4 core tables:

```
[ Customers ] 1 ──── < Places > ──── N [ Orders ] 1 ──── < Contains > ──── N [ Order_Items ] N ──── < References > ──── 1 [ Products ]
```

### 2.1 Entity Relationship Summary

| Primary Table | Foreign Table | Relationship | Cardinality | Join Keys |
| :--- | :--- | :--- | :--- | :--- |
| `Customers` | `Orders` | One-to-Many | 1 : N | `Customers.CustomerID = Orders.CustomerID` |
| `Orders` | `Order_Items` | One-to-Many | 1 : N | `Orders.OrderID = Order_Items.OrderID` |
| `Products` | `Order_Items` | One-to-Many | 1 : N | `Products.ProductID = Order_Items.ProductID` |
| `Orders` | `Products` | Many-to-Many | M : N | Mediated via `Order_Items` bridge table |

---

## 3. Data Dictionary & Field Specifications

### 3.1 `Customers` Table
Stores profile information, contact metadata, and geographical locations of registered users.

| Column | Data Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `CustomerID` | `INT` | PRIMARY KEY, AUTO_INCREMENT | Unique identifier for each customer |
| `FirstName` | `VARCHAR(50)` | NOT NULL | Customer first name |
| `LastName` | `VARCHAR(50)` | NOT NULL | Customer last name |
| `Email` | `VARCHAR(100)` | NOT NULL, UNIQUE, CHECK | Unique contact email address |
| `Phone` | `VARCHAR(20)` | NULL | Contact telephone number |
| `Country` | `VARCHAR(50)` | NOT NULL | Primary country for shipping/taxation |
| `City` | `VARCHAR(50)` | NOT NULL | Primary city location |
| `CreatedAt` | `DATETIME` | NOT NULL, DEFAULT CURRENT_TIMESTAMP | Customer registration timestamp |

### 3.2 `Products` Table
Contains catalog items, category classifications, unit list prices, and stock inventory counts.

| Column | Data Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `ProductID` | `INT` | PRIMARY KEY, AUTO_INCREMENT | Unique identifier for each product |
| `ProductName` | `VARCHAR(100)`| NOT NULL | Display name of the product |
| `Category` | `VARCHAR(50)` | NOT NULL | Merchandise category (e.g., Electronics) |
| `Brand` | `VARCHAR(50)` | NOT NULL | Brand or manufacturer name |
| `Price` | `DECIMAL(10,2)`| NOT NULL, CHECK (Price >= 0) | Catalog unit price |
| `StockQuantity`| `INT` | NOT NULL, DEFAULT 0, CHECK (StockQuantity >= 0) | Current warehouse inventory count |

### 3.3 `Orders` Table
Stores header-level transaction records, timestamp, lifecycle status, and order total.

| Column | Data Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `OrderID` | `INT` | PRIMARY KEY, AUTO_INCREMENT | Unique transaction order number |
| `CustomerID` | `INT` | NOT NULL, FK (Customers) | Link to purchasing customer |
| `OrderDate` | `DATETIME` | NOT NULL, DEFAULT CURRENT_TIMESTAMP | Order creation timestamp |
| `OrderStatus` | `VARCHAR(20)` | NOT NULL, DEFAULT 'Pending', CHECK | Status ('Pending','Processing','Shipped','Delivered','Cancelled') |
| `TotalAmount` | `DECIMAL(10,2)`| NOT NULL, DEFAULT 0.00, CHECK (TotalAmount >= 0) | Total aggregated order monetary value |

### 3.4 `Order_Items` Table
Bridge table storing line-item level quantities and historical unit purchase prices.

| Column | Data Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `OrderItemID` | `INT` | PRIMARY KEY, AUTO_INCREMENT | Unique line-item entry ID |
| `OrderID` | `INT` | NOT NULL, FK (Orders) | Reference to parent order header |
| `ProductID` | `INT` | NOT NULL, FK (Products) | Reference to purchased catalog product |
| `Quantity` | `INT` | NOT NULL, CHECK (Quantity > 0) | Number of units purchased |
| `UnitPrice` | `DECIMAL(10,2)`| NOT NULL, CHECK (UnitPrice >= 0) | Snapshot price per unit at purchase time |

---

## 4. Normalization Deep-Dive (1NF to 3NF)

Database normalization is a systematic design technique used to organize database tables, minimize data redundancy, and eliminate insertion, update, and deletion anomalies.

### 4.1 First Normal Form (1NF)

**Requirements for 1NF:**
1. Each column contains only atomic (indivisible) values.
2. There are no repeating groups or arrays stored in single columns (e.g., storing a comma-separated list of items `"Laptop, Headphones"` in `Orders`).
3. Each table has a designated Primary Key.

**Demonstration in Schema:**
- In `Customers`, name fields are separated into `FirstName` and `LastName`, and address details into `Country` and `City`.
- Instead of listing multiple ordered items inside the `Orders` table, line items are extracted into individual atomic rows within `Order_Items`.

### 4.2 Second Normal Form (2NF)

**Requirements for 2NF:**
1. Meets all 1NF criteria.
2. Every non-key column is fully functionally dependent on the entire Primary Key (no partial dependencies).

**Demonstration in Schema:**
- In non-normalized designs, line items might be stored with a composite key `(OrderID, ProductID)`. If customer attributes (e.g., `CustomerName`, `ShippingAddress`) were kept on the line item table, they would depend *only* on `OrderID`, creating a partial key dependency.
- By separating transaction headers (`Orders`) from line items (`Order_Items`), `TotalAmount` and `OrderStatus` depend strictly on `OrderID`, while `Quantity` and `UnitPrice` in `Order_Items` depend strictly on `OrderItemID`.

### 4.3 Third Normal Form (3NF)

**Requirements for 3NF:**
1. Meets all 2NF criteria.
2. Contains no transitive dependencies (non-key attributes must depend *only* on the candidate key and not on other non-key attributes).

**Demonstration in Schema:**
- In `Orders`, we store `CustomerID` as a foreign key rather than copying customer attributes like `Email`, `Country`, or `City`. Customer details depend solely on `CustomerID`, preventing transitive dependencies inside `Orders`.
- If a customer changes their email or city, updating a single record in `Customers` automatically updates all analytical reporting without risk of stale copies in historical order records.

### 4.4 Necessity of `Order_Items` Bridge Table

Why is `Order_Items` essential?
1. **Resolves Many-to-Many (M:N) Relationship**: An order can contain multiple products, and a single product can be purchased across hundreds of orders. Relational databases cannot natively represent M:N relationships directly with foreign keys without a junction table.
2. **Historical Price Preservation**: Product catalog list prices (`Products.Price`) fluctuate over time due to promotions or inflation. Storing `Order_Items.UnitPrice` snapshots the exact price paid at transaction time, preserving financial accuracy regardless of future catalog price adjustments.
3. **Line-Item Granularity**: Enables analytical queries on quantity per item, revenue per product, and cross-category basket analysis.

---

## 5. Indexing & Query Performance Optimization

To guarantee high sub-second response times as dataset size grows into millions of rows, strategic indexes were built:

1. `idx_customers_email` (`UNIQUE INDEX` on `Customers.Email`): Speeds up customer profile lookup during authentication ($O(\log N)$ lookup speed).
2. `idx_orders_orderdate` (`B-Tree` on `Orders.OrderDate`): Optimizes time-series queries, monthly revenue aggregation, and date range filtering.
3. `idx_orders_customerid` (`B-Tree` on `Orders.CustomerID`): Accelerates table joins between `Customers` and `Orders`.
4. `idx_products_category` (`B-Tree` on `Products.Category`): Speeds up category filtering and category revenue groupings.
5. `idx_order_items_productid` (`B-Tree` on `Order_Items.ProductID`): Speeds up top-selling product aggregation joins.

---

## 6. Integrity Rules & Cascading Rules

- `ON DELETE CASCADE` on `Orders(CustomerID)`: Deleting a customer record cleanly cleans up associated staging orders.
- `ON DELETE RESTRICT` on `Order_Items(ProductID)`: Prevents accidental deletion of catalog products that have active transactional order histories, safeguarding historical revenue data.
- `CHECK` Constraints: Enforces non-negative prices, positive purchase quantities, valid email string formats, and constrained status states (`Pending`, `Processing`, `Shipped`, `Delivered`, `Cancelled`).
