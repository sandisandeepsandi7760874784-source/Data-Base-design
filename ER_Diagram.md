# Entity Relationship (ER) Diagram

## 1. Relational ER Diagram (Mermaid Format)

Below is the formal Entity Relationship Diagram representing the normalized database structure of the E-Commerce Database.

```mermaid
erDiagram
    CUSTOMERS ||--o{ ORDERS : "places (1:N)"
    ORDERS ||--|{ ORDER_ITEMS : "contains (1:N)"
    PRODUCTS ||--o{ ORDER_ITEMS : "included_in (1:N)"

    CUSTOMERS {
        int CustomerID PK "AUTO_INCREMENT"
        string FirstName "NOT NULL"
        string LastName "NOT NULL"
        string Email "NOT NULL, UNIQUE"
        string Phone "NULL"
        string Country "NOT NULL"
        string City "NOT NULL"
        datetime CreatedAt "DEFAULT CURRENT_TIMESTAMP"
    }

    PRODUCTS {
        int ProductID PK "AUTO_INCREMENT"
        string ProductName "NOT NULL"
        string Category "NOT NULL"
        string Brand "NOT NULL"
        decimal Price "NOT NULL, CHECK >= 0"
        int StockQuantity "NOT NULL, DEFAULT 0"
    }

    ORDERS {
        int OrderID PK "AUTO_INCREMENT"
        int CustomerID FK "NOT NULL"
        datetime OrderDate "DEFAULT CURRENT_TIMESTAMP"
        string OrderStatus "DEFAULT 'Pending'"
        decimal TotalAmount "DEFAULT 0.00"
    }

    ORDER_ITEMS {
        int OrderItemID PK "AUTO_INCREMENT"
        int OrderID FK "NOT NULL"
        int ProductID FK "NOT NULL"
        int Quantity "NOT NULL, CHECK > 0"
        decimal UnitPrice "NOT NULL, CHECK >= 0"
    }
```

---

## 2. Entity & Relationship Legend

### 2.1 Primary Entities

1. **CUSTOMERS**:
   - Represents platform users who browse catalog items and submit checkout orders.
   - Primary Key: `CustomerID`

2. **PRODUCTS**:
   - Holds physical or digital merchandise catalog items offered for sale.
   - Primary Key: `ProductID`

3. **ORDERS**:
   - Header record representing a completed checkout transaction.
   - Primary Key: `OrderID`
   - Foreign Key: `CustomerID` referencing `CUSTOMERS(CustomerID)`

4. **ORDER_ITEMS**:
   - Line-item details capturing individual products, quantities, and transaction unit prices.
   - Primary Key: `OrderItemID`
   - Foreign Keys: `OrderID` referencing `ORDERS(OrderID)`, `ProductID` referencing `PRODUCTS(ProductID)`

### 2.2 Cardinality Rules

- **Customers to Orders (1 : N)**: One customer can place 0, 1, or multiple orders. Each order belongs to exactly one customer.
- **Orders to Order_Items (1 : N)**: One order contains 1 or multiple line items. Each line item belongs to exactly one order.
- **Products to Order_Items (1 : N)**: One product can appear in 0, 1, or multiple order items. Each line item references exactly one product catalog item.
