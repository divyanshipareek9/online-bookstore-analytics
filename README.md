# 📚 Online Bookstore Analytics

### SQL Database & Power BI Business Intelligence Project

An end-to-end data analytics project that combines **MySQL database development,
SQL analysis, and Power BI visualization** to analyze online bookstore sales,
customers, inventory, pricing, and revenue performance.

---

## 📌 Project Overview

The **Online Bookstore Analytics** project simulates the operations of an online
bookstore using a relational database and an interactive business intelligence
dashboard.

The project demonstrates the complete workflow from **relational database
design and SQL development to business analysis and dashboard visualization**.

It includes:

- Relational database design using MySQL
- Data import and validation
- Primary and foreign key relationships
- Data integrity constraints
- Indexing for query performance
- SQL analytical queries
- Reusable database views
- Stored procedures
- Business-rule enforcement using triggers
- Entity Relationship (ER) modeling
- Interactive Power BI dashboard
- Business-focused KPIs and visual analysis

---

## 🎯 Project Objectives

- Design and implement a relational database for an online bookstore.
- Manage books, customers, and order transactions efficiently.
- Apply SQL concepts used in real-world database systems.
- Analyze sales, customers, inventory, pricing, and revenue.
- Create reusable SQL views and stored procedures.
- Implement a trigger for inventory validation and stock management.
- Build an interactive Power BI dashboard for business reporting.
- Present analytical findings in a clear and decision-oriented format.

---

## 🛠️ Technologies Used

| Technology | Purpose |
|------------|---------|
| **MySQL** | Relational database design, data management, and SQL analysis |
| **MySQL Workbench** | SQL development, database modeling, and ER diagram creation |
| **SQL** | Database creation, querying, analysis, views, procedures, and triggers |
| **Power BI** | Interactive dashboards, KPIs, and business visualization |
| **CSV** | Source data import into database tables |
| **Git & GitHub** | Version control and project portfolio |

---

# 🗂️ Database Schema

The database contains three relational tables:

| Table | Description |
|-------|-------------|
| **books** | Stores book information including title, author, genre, published year, price, and available stock. |
| **customers** | Stores customer information including name, email, phone, city, and country. |
| **orders** | Stores order transactions and connects customers with books through foreign keys. |

### Database Relationships

- One **customer** can place multiple orders.
- One **book** can appear in multiple orders.
- The **orders** table acts as the central transactional table connecting customers and books.
- Foreign key constraints maintain referential integrity between the tables.

---

# 🧩 Entity Relationship Diagram

The ER diagram represents the relational structure of the database and
illustrates the relationships between `books`, `customers`, and `orders`.

![Online Bookstore ER Diagram](er-diagram/online_bookstore_er_diagram.png)

---

# 📊 Power BI Dashboard

The project includes a **two-page interactive Power BI dashboard** designed
to provide an executive-level overview of bookstore performance along with
customer, catalog, inventory, and pricing analysis.

## Page 1 — Executive Sales Dashboard

The first page focuses on overall sales and customer performance.

### KPIs

- **Total Revenue:** 75.63K
- **Total Orders:** 500
- **Total Customers:** 500
- **Average Order Value:** 151.26
- **Books Sold:** 3K

### Visualizations

- Monthly Revenue Trend
- Monthly Order Volume
- Top 10 Best-Selling Books
- Revenue by Genre
- Customer Count by Country

### Dashboard Preview

![Executive Sales Dashboard](screenshots/executive-sales-dashboard.png)

---

## Page 2 — Customer, Catalog & Inventory Analysis

The second page focuses on the bookstore's catalog, inventory,
customer distribution, and pricing.

### KPIs

- **Total Books:** 500
- **Total Stock:** 25K
- **Average Book Price:** 27.37

### Visualizations

- Stock Available by Genre
- Customers by Genre
- Book Catalog by Genre
- Average Book Price by Genre

### Dashboard Preview

![Customer, Catalog & Inventory Analysis](screenshots/customer-catalog-inventory.png)

---

## 📅 Data Coverage

**Data as of:** 07 Dec 2024

The dashboard uses the bookstore dataset to analyze sales and inventory
performance across the available order period.

---

# 💡 Key Business Insights

The dashboard provides several business-focused insights:

- Total revenue generated is **75.63K** across **500 orders**.
- The average order value is **151.26**.
- Approximately **3K books** have been sold.
- **Romance** generates the highest revenue among the analyzed genres.
- **Science Fiction** represents the largest share of the bookstore catalog.
- **Mystery** has the highest customer count by genre.
- Total available stock is approximately **25K books**.
- Average book prices across genres remain relatively close, ranging from
  approximately **26 to 29**.

---

# ⚙️ SQL Implementation

The SQL project demonstrates practical database development and analytical
SQL techniques.

## Database Design

The project creates the following tables:

- `books`
- `customers`
- `orders`

The `orders` table contains foreign keys referencing both `customers` and
`books`.

---

## 🚀 SQL Features

### 1. DDL & Database Design

- Database creation
- Table creation
- Primary keys
- Foreign keys
- Constraints
- Data types

### 2. Indexing

Indexes are created on frequently searched, joined, and grouped columns,
including:

- `books.author`
- `books.genre`
- `customers.country`
- `orders.order_date`
- `orders.customer_id`
- `orders.book_id`

### 3. Views

The project includes three reusable analytical views:

| View | Purpose |
|------|---------|
| `vw_order_details` | Provides detailed order information with customer and book details. |
| `vw_book_sales` | Summarizes books sold and revenue by book. |
| `vw_customer_purchase_summary` | Provides customer-level order, purchase, and spending summaries. |

### 4. Stored Procedures

| Procedure | Purpose |
|-----------|---------|
| `usp_get_customer_orders` | Returns order history for a selected customer. |
| `usp_get_book_sales` | Returns sales and revenue information for a selected book. |

### 5. Trigger

| Trigger | Purpose |
|---------|---------|
| `trg_check_book_stock` | Validates available stock before an order is inserted and updates inventory after a valid order. |

---

# 📈 Analytical SQL

The project includes SQL queries covering:

### Sales & Revenue Analysis

- Total revenue
- Total books sold
- High-value orders
- Revenue by book
- Revenue by genre

### Customer Analysis

- Customer order history
- Customers with multiple orders
- Customer spending
- Top customers by spending
- Customers by country

### Inventory Analysis

- Total stock
- Lowest-stock books
- Highest-stock books
- Remaining stock after orders
- Stock analysis by genre

### Book Analysis

- Books by genre
- Most expensive books
- Lowest-stock books
- Top-selling books
- Books published after a specific year
- Average book price by genre

### SQL Concepts Demonstrated

- `SELECT`
- `WHERE`
- `ORDER BY`
- `GROUP BY`
- `HAVING`
- `DISTINCT`
- `LIMIT`
- Aggregate functions
- `JOIN`
- Subqueries
- `UNION`
- Views
- Stored procedures
- Triggers
- Indexes
- Conditional logic

---

## 📁 Project Structure

```text
online-bookstore-analytics/
│
├── README.md
│
├── power-bi/
│   └── online_bookstore_dashboard.pbix
│
├── sql/
│   └── online_bookstore.sql
│
├── er-diagram/
│   ├── online_bookstore_er_diagram.png
│   └── online_bookstore_er_diagram.pdf
│
├── dashboard-report/
│   └── online_bookstore_dashboard.pdf
│
├── screenshots/
│   ├── executive-sales-dashboard.png
│   ├── customer-catalog-inventory.png
│   └── power-bi-data-model.png
│
└── dataset/
    ├── books.csv
    ├── customers.csv
    └── orders.csv

