# Menno Tea Shop: E-Commerce Database

A normalized MySQL database for a tea shop's online store, with sample data, reporting views, a stored procedure, and role-based access control. Final project for COSC 366 Database Design at Goshen College (Fall 2026).

## ER diagram

![ER diagram](docs/er-diagram.png)

## What's inside

| Part | Details |
|---|---|
| **8 tables** | Customer, Product, Order, Order Item, Payment, Shipment, Cart, Wishlist |
| **Keys** | Primary keys on every table; composite keys on Order Item, Cart and Wishlist; foreign keys with `ON DELETE / ON UPDATE CASCADE`; unique email and SKU |
| **2 views** | `vw_order_summary` (orders with customer and shipping city/state) and `vw_customer_order_summary` (each order line with customer and product) |
| **Stored procedure** | `sp_add_order_item`: adds an item to an order at the current price and lowers the product's stock |
| **3 roles** | `reporting_ro` (read-only analyst), `data_entry` (order clerk, no deletes), `storefront_app` (website: products, cart and wishlist only) |

## Files

- `menno_tea_shop.sql`: creates the database `cosc366_gningue` with all tables, sample data, views and the procedure
- `roles.sql`: creates the 3 roles and one test user per role
- `docs/er-diagram.png`: ER diagram from MySQL Workbench

## How to run

Requires **MySQL 8.0** (roles need MySQL 8).

**Option A: MySQL Workbench**

1. Open MySQL Workbench and connect to your local server as `root`.
2. **File → Open SQL Script…** → choose `menno_tea_shop.sql` → click the ⚡ (Execute) button.
3. Do the same with `roles.sql`. Run it *after* step 2, because it grants access to tables, a view and a procedure that must already exist.
4. Click the refresh icon in the **Schemas** panel; `cosc366_gningue` appears.

**Option B: command line**

```bash
git clone https://github.com/agningue-cloud/menno-tea-shop-db.git
cd menno-tea-shop-db
mysql -u root -p < menno_tea_shop.sql
mysql -u root -p < roles.sql
```

## Try it

```sql
USE cosc366_gningue;

-- Orders with customer and shipping location
SELECT * FROM vw_order_summary;

-- Add 1 keyboard (product 2) to order 5; stock drops from 75 to 74
CALL sp_add_order_item(5, 2, 1);
SELECT product_id, description, stock FROM Product WHERE product_id = 2;
```

**Test the roles:** log in as a test user (for example `mysql -u proj_reader -p`; the passwords are listed at the top of `roles.sql`). These are local test accounts for reviewers only. `proj_reader` can read `vw_order_summary`, but `SELECT * FROM Customer;` is denied.

## Author

Alioune (Ali) Gningue, Computer Science student at Goshen College
[LinkedIn](https://www.linkedin.com/in/ali-gningue-a46015438/) · [GitHub](https://github.com/agningue-cloud)
