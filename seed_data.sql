-- B2B SaaS Customer Health & Product Adoption Analytics
-- File: seed_data.sql
-- Purpose: Loads simulated B2B SaaS account, support ticket, and product usage data.

TRUNCATE TABLE product_usage, support_tickets, accounts RESTART IDENTITY;

INSERT INTO accounts
(company_name, industry, plan_type, contract_value, renewal_date, customer_stage)
VALUES
('Northstar Health', 'Healthcare', 'Enterprise', 95000.00, '2026-09-15', 'Active'),
('Summit Logistics', 'Logistics', 'Professional', 42000.00, '2026-07-01', 'Active'),
('BrightPath Education', 'Education', 'Professional', 38000.00, '2026-11-20', 'Onboarding'),
('Apex Financial Group', 'Financial Services', 'Enterprise', 120000.00, '2026-06-30', 'Active'),
('Greenfield Manufacturing', 'Manufacturing', 'Professional', 56000.00, '2026-10-10', 'At Risk'),
('Clearwater Legal', 'Legal Services', 'Starter', 18000.00, '2026-08-05', 'Active'),
('UrbanCare Clinics', 'Healthcare', 'Enterprise', 105000.00, '2026-05-31', 'At Risk'),
('CloudPeak Software', 'Technology', 'Professional', 64000.00, '2026-12-15', 'Active');

INSERT INTO support_tickets
(account_id, issue_type, priority, status, created_date, resolved_date)
VALUES
(1, 'Login Issue', 'High', 'Resolved', '2026-04-10', '2026-04-11'),
(1, 'Workflow Configuration', 'Medium', 'Open', '2026-05-02', NULL),
(2, 'Reporting Question', 'Low', 'Resolved', '2026-03-18', '2026-03-20'),
(3, 'Onboarding Delay', 'High', 'Open', '2026-05-08', NULL),
(3, 'Training Request', 'Medium', 'Open', '2026-05-12', NULL),
(4, 'Integration Issue', 'High', 'Resolved', '2026-04-22', '2026-04-25'),
(4, 'Billing Question', 'Low', 'Resolved', '2026-05-01', '2026-05-03'),
(5, 'Workflow Configuration', 'High', 'Open', '2026-05-05', NULL),
(5, 'Performance Issue', 'High', 'Open', '2026-05-09', NULL),
(5, 'Reporting Question', 'Medium', 'Resolved', '2026-04-01', '2026-04-04'),
(6, 'Billing Question', 'Low', 'Resolved', '2026-04-15', '2026-04-16'),
(7, 'Integration Issue', 'High', 'Open', '2026-05-03', NULL),
(7, 'Performance Issue', 'High', 'Open', '2026-05-06', NULL),
(7, 'Workflow Configuration', 'Medium', 'Open', '2026-05-10', NULL),
(8, 'Feature Request', 'Low', 'Resolved', '2026-03-28', '2026-04-02'),
(8, 'Reporting Question', 'Medium', 'Resolved', '2026-04-18', '2026-04-20');

INSERT INTO product_usage (
    account_id,
    feature_name,
    usage_month,
    active_users,
    total_users,
    events_count
)
VALUES
    (1, 'Dashboard Analytics', '2026-05-01', 42, 60, 850),
    (1, 'Workflow Automation', '2026-05-01', 28, 60, 430),
    (1, 'API Integration', '2026-05-01', 18, 60, 210),

    (2, 'Dashboard Analytics', '2026-05-01', 35, 50, 720),
    (2, 'Workflow Automation', '2026-05-01', 22, 50, 390),
    (2, 'Reporting', '2026-05-01', 30, 50, 510),

    (3, 'Dashboard Analytics', '2026-05-01', 12, 45, 180),
    (3, 'Workflow Automation', '2026-05-01', 8, 45, 95),
    (3, 'API Integration', '2026-05-01', 5, 45, 60),

    (4, 'Dashboard Analytics', '2026-05-01', 55, 70, 1100),
    (4, 'Workflow Automation', '2026-05-01', 48, 70, 940),
    (4, 'Reporting', '2026-05-01', 40, 70, 760),

    (5, 'Dashboard Analytics', '2026-05-01', 20, 40, 310),
    (5, 'Workflow Automation', '2026-05-01', 14, 40, 220),
    (5, 'API Integration', '2026-05-01', 9, 40, 120),

    (6, 'Dashboard Analytics', '2026-05-01', 26, 35, 480),
    (6, 'Workflow Automation', '2026-05-01', 19, 35, 330),
    (6, 'Reporting', '2026-05-01', 24, 35, 410),

    (7, 'Dashboard Analytics', '2026-05-01', 10, 30, 150),
    (7, 'Workflow Automation', '2026-05-01', 6, 30, 80),
    (7, 'API Integration', '2026-05-01', 4, 30, 50),

    (8, 'Dashboard Analytics', '2026-05-01', 32, 45, 690),
    (8, 'Workflow Automation', '2026-05-01', 25, 45, 520),
    (8, 'Reporting', '2026-05-01', 29, 45, 610);