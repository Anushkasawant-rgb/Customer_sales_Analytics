# Customer & Sales Analytics using SQL (MySQL)

## Project overview
An end-to-end SQL portfolio project using a fictional e-commerce dataset. The goal is to analyze customer behavior, sales performance, product/category performance, and order trends to support business decisions.

## Dataset
Four CSV files are included:
- `customers.csv` — 300 customers
- `orders.csv` — 800 orders
- `products.csv` — 24 products
- `order_items.csv` — order line items

All records are synthetic and created for learning/portfolio use. Revenue calculations include **Delivered** orders only unless a query explicitly analyzes another status.

## Tools
- MySQL 8.0+
- MySQL Workbench
- GitHub

## Database setup
1. Open MySQL Workbench and connect to your local MySQL server.
2. Open and run `01_create_database.sql`.
3. Import the four CSV files into their matching tables using **Table Data Import Wizard**:
   - Right-click the `customers` table → Table Data Import Wizard → select `customers.csv`.
   - Repeat for `orders`, `products`, and `order_items`.
   - Confirm that the CSV header row is treated as column names and date columns are imported as `DATE`.
4. Open and run `02_analysis_queries.sql`.

Import parent tables before child tables to satisfy foreign keys: `customers`, `products`, `orders`, then `order_items`.

## Business questions answered
1. What is total delivered revenue?
2. How many delivered orders and customers are there?
3. Who are the top 10 customers by revenue?
4. Which products sell the most units?
5. Which categories generate the most revenue?
6. How does revenue change month by month?
7. Which cities generate the most revenue?
8. Who are repeat customers?
9. What is the average order value (AOV)?
10. Which customers have never ordered?
11. What is the cancellation rate?
12. What is each customer's lifetime spend?
13. Which products rank highest within each category?
14. What is month-over-month revenue growth?
15. Are there data-quality issues?

## SQL concepts demonstrated
SELECT, filtering, sorting, GROUP BY, HAVING, aggregate functions, INNER JOIN, LEFT JOIN, CASE, CTEs, subqueries, date functions, NULLIF, LAG(), DENSE_RANK(), and data-quality checks.

## Suggested GitHub repository structure
```text
customer-sales-analytics-sql/
├── data/
│   ├── customers.csv
│   ├── orders.csv
│   ├── products.csv
│   └── order_items.csv
├── sql/
│   ├── 01_create_database.sql
│   └── 02_analysis_queries.sql
└── README.md
```
For a polished repository, move the CSV files into `data/` and SQL files into `sql/` before uploading, or keep the simple root layout and update this README.

## Next improvement
Export the monthly revenue, city-wise revenue, category revenue, and top customers query results. Build a small Power BI or Excel dashboard and add screenshots to this repository.

## Important
This is a synthetic practice dataset, not real company data. Do not describe it as professional client work.
