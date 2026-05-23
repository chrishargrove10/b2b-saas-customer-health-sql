-- B2B SaaS Customer Health & Product Adoption Analytics
-- File: schema.sql
-- Purpose: Creates the database tables used for customer, support, and product adoption analysis.

DROP TABLE IF EXISTS product_usage;
DROP TABLE IF EXISTS support_tickets;
DROP TABLE IF EXISTS accounts;

CREATE TABLE accounts (
    account_id SERIAL PRIMARY KEY,
    company_name VARCHAR(100) NOT NULL,
    industry VARCHAR(50),
    plan_type VARCHAR(30),
    contract_value NUMERIC(10,2),
    renewal_date DATE,
    customer_stage VARCHAR(30)
);

CREATE TABLE support_tickets (
    ticket_id SERIAL PRIMARY KEY,
    account_id INTEGER NOT NULL REFERENCES accounts(account_id),
    issue_type VARCHAR(50),
    priority VARCHAR(20),
    status VARCHAR(30),
    created_date DATE,
    resolved_date DATE
);

CREATE TABLE product_usage (
    usage_id SERIAL PRIMARY KEY,
    account_id INTEGER NOT NULL REFERENCES accounts(account_id),
    feature_name VARCHAR(50),
    usage_month DATE,
    active_users INTEGER,
    total_users INTEGER,
    events_count INTEGER
);