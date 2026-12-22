-- Create the source-data namespace if it does not already exist.
-- This does not inspect, drop, or recreate any tables.
CREATE SCHEMA IF NOT EXISTS raw;

COMMENT ON SCHEMA raw IS
    'Olist source tables imported from the Brazilian E-Commerce Public Dataset.';
