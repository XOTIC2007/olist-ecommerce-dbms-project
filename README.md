# Olist E-Commerce DBMS Mini Project (MySQL + Power BI)

An end-to-end Database Management Systems (DBMS) mini project built with **MySQL 8.0** and **Power BI Desktop** using the Brazilian E-Commerce Public Dataset by Olist.

## Dashboard Preview

> Replace this line with your Power BI screenshot after uploading it to `assets/dashboard.png`:
> `![Power BI Dashboard](assets/dashboard.png)`

## Project Contents

| File / Folder | Description |
|---|---|
| `olist_ecommerce.sql` | Complete MySQL schema (7 relational tables), `LOAD DATA LOCAL INFILE` import script, row-count verification, and Monthly Sales MoM growth query (`WITH` CTE + `LAG()`). |
| `dbms mini project.pbix` | Power BI Desktop report connected to the `olist_ecommerce` MySQL database. |
| `stats_for_powerbi/` | Pre-computed statistical summary CSVs (`descriptive_statistics.csv`, `monthly_statistical_summary.csv`). |

## Database Schema (7 Tables)

- **Categories** (`product_category_name` PK) — Maps Portuguese category names to English.
- **Customers** (`customer_id` PK) — Customer location details (zip prefix, city, state).
- **Products** (`product_id` PK) — Product category, dimensions, weight, and metadata.
- **Orders** (`order_id` PK, `customer_id` FK) — Order lifecycle status and timestamps.
- **Order_Items** (`order_id`, `order_item_id` PK, FK → Orders, Products) — Item pricing and freight.
- **Payments** (`order_id`, `payment_sequential` PK, FK → Orders) — Payment method, installments, value.
- **Reviews** (`order_id` FK → Orders) — Customer review scores (1–5) and comments.

### Verified Data Summary (Sep 2016 – Oct 2018)

| Metric | Value |
|---|---|
| Total Orders | 99,441 (98,207 excluding `canceled` & `unavailable`) |
| Total Revenue (Valid) | R$ 15,739,137.01 |
| Avg Order Value (AOV) | R$ 160.26 |
| Avg Review Score | 4.09 / 5.00 (99,224 reviews) |
| Late Delivery Rate | 8.11% (7,826 / 96,470 delivered orders) |

## Power BI Visuals

- **Revenue Trend (Line Chart):** `order_purchase_timestamp` vs `Sum of payment_value`, filtered to exclude `canceled` and `unavailable` orders.
- **Payment Methods (Donut Chart):** Revenue share across `credit_card`, `boleto`, `voucher`, and `debit_card`.
- **Top Customer States (Bar Chart):** Distinct order counts by `customer_state`.
- **Top Product Categories (Treemap):** Revenue breakdown by `product_category_name`.

## How to Run Locally

1. Download the [Olist Brazilian E-Commerce Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) from Kaggle.
2. In MySQL Workbench, enable `OPT_LOCAL_INFILE=1` under **Connection → Advanced → Others**.
3. Update the CSV folder paths in `olist_ecommerce.sql` to match your local dataset folder and execute the script.
4. Open `dbms mini project.pbix` in Power BI Desktop and click **Home → Refresh**.
