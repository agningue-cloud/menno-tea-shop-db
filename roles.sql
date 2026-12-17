-- ============================================================
-- roles.sql: roles and test users for the Menno Tea Ecommerce database
-- Group:  Ali Gningue
-- Schema: cosc366_gningue
-- HOW TO RUN: import the database export FIRST (the GRANTs need the
-- tables, the view vw_order_summary and the procedure sp_add_order_item
-- to exist), then run this whole file as root.
-- Test accounts (passwords are intentional, for reviewers):
--   proj_reader / Reader-Pass1!   role reporting_ro
--   proj_clerk  / Clerk-Pass1!    role data_entry
--   proj_app    / App-Pass1!      role storefront_app
-- ============================================================
USE cosc366_gningue;

-- Clean re-run: drop users first, then roles
DROP USER IF EXISTS 'proj_reader'@'localhost';
DROP USER IF EXISTS 'proj_clerk'@'localhost';
DROP USER IF EXISTS 'proj_app'@'localhost';
DROP ROLE IF EXISTS reporting_ro;
DROP ROLE IF EXISTS data_entry;
DROP ROLE IF EXISTS storefront_app;

-- ------------------------------------------------------------
-- ROLE 1: reporting_ro  (read-only analyst)
-- Needs: read sales data. No writes anywhere.
-- Gets the VIEW instead of the Customer table, so personal details
-- are only visible through the view's chosen columns.
-- ------------------------------------------------------------
CREATE ROLE reporting_ro;
GRANT SELECT ON cosc366_gningue.vw_order_summary TO reporting_ro;
GRANT SELECT ON cosc366_gningue.`Order Item`     TO reporting_ro;
GRANT SELECT ON cosc366_gningue.Payment          TO reporting_ro;
GRANT SELECT ON cosc366_gningue.Product          TO reporting_ro;

-- ------------------------------------------------------------
-- ROLE 2: data_entry  (order-entry clerk)
-- Needs: create and fix customers, orders and shipments; look up
-- products; add order items only through the stored procedure.
-- No DELETE anywhere, no access to Payment, Cart or Wishlist.
-- ------------------------------------------------------------
CREATE ROLE data_entry;
GRANT SELECT, INSERT, UPDATE ON cosc366_gningue.Customer   TO data_entry;
GRANT SELECT, INSERT, UPDATE ON cosc366_gningue.`Order`    TO data_entry;
GRANT SELECT, INSERT, UPDATE ON cosc366_gningue.Shipment   TO data_entry;
GRANT SELECT                 ON cosc366_gningue.Product    TO data_entry;
GRANT SELECT                 ON cosc366_gningue.`Order Item` TO data_entry;
GRANT EXECUTE ON PROCEDURE cosc366_gningue.sp_add_order_item TO data_entry;

-- ------------------------------------------------------------
-- ROLE 3: storefront_app  (customer-facing website)
-- Needs: show products, let shoppers manage their cart and wishlist.
-- Cannot change products or prices, cannot read customers or payments.
-- ------------------------------------------------------------
CREATE ROLE storefront_app;
GRANT SELECT ON cosc366_gningue.Product TO storefront_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON cosc366_gningue.Cart     TO storefront_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON cosc366_gningue.Wishlist TO storefront_app;

-- ============================================================
-- STEP 3: ONE USER PER ROLE (+ turn the role on by default)
-- ============================================================
CREATE USER 'proj_reader'@'localhost' IDENTIFIED BY 'Reader-Pass1!';
GRANT reporting_ro TO 'proj_reader'@'localhost';
SET DEFAULT ROLE reporting_ro TO 'proj_reader'@'localhost';

CREATE USER 'proj_clerk'@'localhost' IDENTIFIED BY 'Clerk-Pass1!';
GRANT data_entry TO 'proj_clerk'@'localhost';
SET DEFAULT ROLE data_entry TO 'proj_clerk'@'localhost';

CREATE USER 'proj_app'@'localhost' IDENTIFIED BY 'App-Pass1!';
GRANT storefront_app TO 'proj_app'@'localhost';
SET DEFAULT ROLE storefront_app TO 'proj_app'@'localhost';