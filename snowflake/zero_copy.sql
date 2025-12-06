
-- ----------------------------------------------------------------------------
-- ZERO-COPY CLONING USE CASES
-- ----------------------------------------------------------------------------

-- Create development environment
CREATE DATABASE dev_database CLONE prod_database;

-- Create test table from production
CREATE TABLE test_schema.test_orders 
CLONE prod_schema.orders;

-- Snapshot before major change
CREATE TABLE backup_schema.orders_backup_20240101 
CLONE prod_schema.orders;