# 🛒 Portfolio-Quality E-Commerce Database System (MySQL)

[![MySQL](https://img.shields.io/badge/MySQL-8.0%2B-blue.svg?logo=mysql&logoColor=white)](https://www.mysql.com/)
[![SQL Architecture](https://img.shields.io/badge/Database-Normalized_3NF-success.svg)](#database-design--normalization)
[![Portfolio Ready](https://img.shields.io/badge/Portfolio-Data_Analyst%2FSQL_Developer-purple.svg)](#project-overview)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

A complete, production-grade **E-Commerce Database System** engineered in **MySQL 8.0+**. Designed by a Senior Database Engineer, this project demonstrates real-world relational schema design, 3rd Normal Form (3NF) normalization, constraint integrity, performance indexing, database views, and 20+ analytical SQL business queries utilizing advanced constructs like Common Table Expressions (CTEs), Window Functions, multi-table joins, and aggregate functions.

---

## 📌 Project Overview

Modern e-commerce platforms handle thousands of concurrent customer checkouts, inventory updates, and real-time revenue analytics. This project provides a robust, end-to-end database design that models:

- **Customer Profiles**: Registered users across multiple countries with profile metrics.
- **Product Catalog & Inventory**: Multi-category merchandise catalog with real-time inventory tracking.
- **Order Headers**: Order lifecycle states (`Pending`, `Processing`, `Shipped`, `Delivered`, `Cancelled`), timestamps, and transaction sums.
- **Order Items Bridge**: Multi-line order purchasing with historical snapshot pricing.

---

## 📁 Project Structure

```text
ecommerce-database/
│
├── database/
│   ├── schema.sql           # Database creation & table DDL with constraints
│   ├── insert_data.sql      # Data script populating 30 Customers, 40 Products, 60 Orders, 150 Items
│   ├── business_queries.sql # 20 analytical queries (CTEs, Window Functions, Joins, Aggregates)
│   ├── views.sql            # 4 business views (vw_CustomerRevenue, vw_MonthlySales, etc.)
│   ├── indexes.sql          # Performance optimization B-Tree & Unique indexes
│   └── constraints.sql      # Explicit modular constraint declarations
│
├── docs/
│   ├── ER_Diagram.png       # Visual Entity-Relationship diagram image
│   ├── ER_Diagram.md        # Mermaid relational diagram & entity legend
│   ├── Database_Design.md   # In-depth architectural & normalization analysis (1NF - 3NF)
│   └── Screenshots/         # Query execution visual proof
│
├── sample_data/
│   └── ecommerce_dataset.csv # Combined denormalized dataset for BI tools (Excel / Power BI)
│
├── README.md                # Comprehensive project documentation
└── .gitignore               # OS and IDE ignore rules
```

---

## 🖼️ Database Design & ER Diagram

The database architecture is designed in 3rd Normal Form (3NF) to eliminate data redundancy and prevent insert/update/delete anomalies.

![ER Diagram](docs/ER_Diagram.png)

### Entity Cardinality Summary

| Parent Entity | Child Entity | Relationship | Description |
| :--- | :--- | :--- | :--- |
| **Customers** | **Orders** | `1 : N` | A customer can place zero or multiple orders. |
| **Orders** | **Order_Items** | `1 : N` | An order header contains one or more item lines. |
| **Products** | **Order_Items** | `1 : N` | A catalog product can be purchased in multiple orders. |
| **Orders** | **Products** | `M : N` | Mediated via the `Order_Items` bridge table. |

---

## 📐 Normalization Deep-Dive

For complete architectural details, see [Database_Design.md](docs/Database_Design.md).

### 1️⃣ First Normal Form (1NF)
- All table attributes contain atomic (indivisible) values.
- Primary key explicitly defined on every table (`CustomerID`, `ProductID`, `OrderID`, `OrderItemID`).
- Eliminates repeating groups (e.g., product lists inside single string fields).

### 2️⃣ Second Normal Form (2NF)
- Meets all 1NF rules.
- Line items are separated from order headers into `Order_Items`, eliminating partial key dependencies on composite keys. All non-key attributes depend on the complete primary key.

### 3️⃣ Third Normal Form (3NF)
- Meets all 2NF rules.
- Eliminates transitive dependencies. For instance, customer address and contact data reside solely in `Customers` and are linked via `CustomerID` foreign keys inside `Orders`.

### ❓ Why `Order_Items` is Required
1. **Resolves Many-to-Many (M:N) Relationship**: Connects `Orders` and `Products`.
2. **Historical Price Preservation**: Catalog prices change over time; `Order_Items.UnitPrice` records the exact price paid at transaction time.
3. **Granular Basket Analytics**: Enables line-item quantity tracking and multi-product basket analysis.

---

## 🚀 How to Run the Project

### Prerequisites
- **MySQL Server 8.0+** or **MySQL Workbench** / **DBeaver** installed locally.
- Command-line access or any standard SQL client.

### Step-by-Step Execution

#### Option 1: Using MySQL Command Line Client (CLI)

```bash
# 1. Clone or navigate to the project directory
cd ecommerce-database

# 2. Log in to MySQL server
mysql -u root -p

# 3. Run scripts in sequential order
SOURCE database/schema.sql;
SOURCE database/insert_data.sql;
SOURCE database/indexes.sql;
SOURCE database/views.sql;
SOURCE database/business_queries.sql;
```

#### Option 2: Using MySQL Workbench
1. Open MySQL Workbench and connect to your database instance.
2. Open and execute `database/schema.sql` (Click ⚡ execute).
3. Open and execute `database/insert_data.sql`.
4. Open and execute `database/indexes.sql` and `database/views.sql`.
5. Open `database/business_queries.sql` to run and inspect individual analytical queries.

---

## 📊 Business Analytics Queries & Showcase

The query suite in `database/business_queries.sql` includes **20 analytical queries** designed to answer core e-commerce business questions.

### Featured Query Showcase

#### 🏆 Top 10 High-Value Customers (Window Function: `DENSE_RANK()`)
```sql
WITH CustomerSpendCTE AS (
    SELECT 
        c.CustomerID,
        CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
        c.Country,
        SUM(o.TotalAmount) AS TotalSpent,
        DENSE_RANK() OVER (ORDER BY SUM(o.TotalAmount) DESC) AS SpendRank
    FROM Customers c
    INNER JOIN Orders o ON c.CustomerID = o.CustomerID
    WHERE o.OrderStatus != 'Cancelled'
    GROUP BY c.CustomerID, c.FirstName, c.LastName, c.Country
)
SELECT SpendRank, CustomerID, CustomerName, Country, TotalSpent
FROM CustomerSpendCTE
WHERE SpendRank <= 10;
```

#### 📈 Month-over-Month (MoM) Growth Rate (Window Function: `LAG()`)
```sql
WITH MonthlyRevenueCTE AS (
    SELECT 
        DATE_FORMAT(OrderDate, '%Y-%m') AS SalesMonth,
        SUM(TotalAmount) AS MonthlyRevenue
    FROM Orders
    WHERE OrderStatus != 'Cancelled'
    GROUP BY DATE_FORMAT(OrderDate, '%Y-%m')
)
SELECT 
    SalesMonth,
    ROUND(MonthlyRevenue, 2) AS CurrentMonthRevenue,
    ROUND(LAG(MonthlyRevenue, 1) OVER (ORDER BY SalesMonth ASC), 2) AS PreviousMonthRevenue,
    ROUND(
        ((MonthlyRevenue - LAG(MonthlyRevenue, 1) OVER (ORDER BY SalesMonth ASC)) / 
        LAG(MonthlyRevenue, 1) OVER (ORDER BY SalesMonth ASC)) * 100.0, 2
    ) AS MoM_Growth_Percentage
FROM MonthlyRevenueCTE;
```

#### 🥇 Best-Selling Product per Category (Partitioned Windowing)
```sql
WITH RankedCategoryProducts AS (
    SELECT 
        p.Category,
        p.ProductID,
        p.ProductName,
        SUM(oi.Quantity) AS TotalQuantitySold,
        SUM(oi.Quantity * oi.UnitPrice) AS TotalProductRevenue,
        ROW_NUMBER() OVER (
            PARTITION BY p.Category 
            ORDER BY SUM(oi.Quantity) DESC
        ) AS CategoryRank
    FROM Products p
    INNER JOIN Order_Items oi ON p.ProductID = oi.ProductID
    INNER JOIN Orders o ON oi.OrderID = o.OrderID
    WHERE o.OrderStatus != 'Cancelled'
    GROUP BY p.Category, p.ProductID, p.ProductName
)
SELECT Category, ProductID, ProductName, TotalQuantitySold, ROUND(TotalProductRevenue, 2) AS Revenue
FROM RankedCategoryProducts
WHERE CategoryRank = 1;
```

### Complete Query Directory (20 Queries)

| # | Query Title | Core SQL Concepts Used |
|---|:---|:---|
| 1 | **Total Platform Revenue** | `SUM()`, `COUNT()`, `WHERE` |
| 2 | **Revenue by Customer** | `INNER JOIN`, `GROUP BY`, `ORDER BY` |
| 3 | **Top 10 High-Value Customers** | `CTE`, `DENSE_RANK() OVER()` |
| 4 | **Top Selling Products** | `INNER JOIN`, `SUM()`, `LIMIT` |
| 5 | **Revenue by Category & Share %** | `GROUP BY`, Aggregate Subquery |
| 6 | **Monthly Revenue Trend** | `DATE_FORMAT()`, `AVG()`, Time-Series |
| 7 | **Average Order Value (AOV) by Status** | `AVG()`, `CASE` Statements |
| 8 | **Regional Revenue by Country** | Multi-table Aggregation, `DISTINCT` |
| 9 | **Customers with No Orders (Leads)** | `LEFT JOIN`, `IS NULL` Filtering |
| 10 | **Best Selling Product in Each Category** | `CTE`, `ROW_NUMBER() OVER(PARTITION BY)` |
| 11 | **Highest Value Individual Orders** | `ORDER BY DESC`, `LIMIT` |
| 12 | **Total Products & Units Sold** | `SUM()`, `COUNT(DISTINCT)` |
| 13 | **Daily Revenue Timeline** | `DATE()`, `DAYNAME()`, Grouping |
| 14 | **Month-over-Month Revenue Growth %** | `CTE`, `LAG() OVER()`, Growth Math |
| 15 | **Yearly Revenue Summary** | `YEAR()`, Aggregate Metrics |
| 16 | **Average Product Price by Category** | `AVG()`, `MIN()`, `MAX()` |
| 17 | **Customer Purchasing Cohort Segmentation**| Derived Table Subquery, `CASE` |
| 18 | **Highest Spending Country** | `GROUP BY`, `ORDER BY DESC LIMIT 1` |
| 19 | **Most Popular Product by Order Volume** | `COUNT(DISTINCT OrderID)`, `LIMIT 1` |
| 20 | **Products Never Ordered (Dead Stock)** | `LEFT JOIN`, Unordered Catalog Detection |

---

## 👁️ Database Views

`database/views.sql` creates 4 reusable virtual tables to streamline analytics:

1. `vw_CustomerRevenue`: Aggregates customer total spend, order counts, average order value, and last purchase date.
2. `vw_MonthlySales`: Monthly summary of sales volume, active buyer counts, and revenue totals.
3. `vw_TopProducts`: Product sales metrics, inventory levels, and gross generated revenue.
4. `vw_CustomerOrders`: Denormalized order header view enriched with customer contact details.

---

## ⚡ Indexing & Optimization

`database/indexes.sql` provides performance optimization for high-cardinality lookups:
- `idx_customers_email` (`UNIQUE B-Tree`): Fast authentication lookup.
- `idx_orders_orderdate` (`B-Tree`): Accelerates time-series queries.
- `idx_orders_customerid` (`B-Tree`): Speeds up customer order joins.
- `idx_products_category` (`B-Tree`): Speeds up catalog filtering.
- `idx_order_items_productid` (`B-Tree`): Speeds up product sales aggregation.

---

## 📄 License

This project is open-source and available under the [MIT License](LICENSE).
