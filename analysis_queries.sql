-- B2B SaaS Customer Health & Product Adoption Analytics
-- File: analysis_queries.sql
-- Purpose: Contains SQL analysis queries for customer health, product adoption, support risk, and renewal risk.

-- Query 1: View all customer accounts
SELECT *
FROM accounts;

-- Query 2: View key account details
SELECT
    company_name,
    industry,
    plan_type,
    contract_value,
    renewal_date,
    customer_stage
FROM accounts;

-- Query 3: Find Enterprise customer accounts
SELECT
    company_name,
    industry,
    contract_value,
    renewal_date,
    customer_stage
FROM accounts
WHERE plan_type = 'Enterprise';

-- Query 4: Rank accounts by highest contract value
SELECT
    company_name,
    industry,
    plan_type,
    contract_value,
    customer_stage
FROM accounts
ORDER BY contract_value DESC;

-- Query 5: Find at-risk accounts by nearest renewal date
SELECT
    company_name,
    industry,
    plan_type,
    contract_value,
    renewal_date
FROM accounts
WHERE customer_stage = 'At Risk'
ORDER BY renewal_date ASC;

-- Query 6: Count accounts by customer stage
SELECT
    customer_stage,
    COUNT(*) AS account_count
FROM accounts
GROUP BY customer_stage
ORDER BY account_count DESC;

-- Query 7: Summarize contract value by plan type
SELECT
    plan_type,
    COUNT(*) AS account_count,
    SUM(contract_value) AS total_contract_value,
    AVG(contract_value) AS average_contract_value
FROM accounts
GROUP BY plan_type
ORDER BY total_contract_value DESC;

-- Query 8: Find high-value accounts that are at risk
SELECT
    company_name,
    industry,
    plan_type,
    contract_value,
    renewal_date,
    customer_stage
FROM accounts
WHERE customer_stage = 'At Risk'
  AND contract_value >= 50000
ORDER BY contract_value DESC;

-- Query 9: Segment accounts by contract value
SELECT
    company_name,
    industry,
    plan_type,
    contract_value,
    CASE
        WHEN contract_value >= 100000 THEN 'High Value'
        WHEN contract_value >= 50000 THEN 'Mid Value'
        ELSE 'Low Value'
    END AS value_segment
FROM accounts
ORDER BY contract_value DESC;

-- Query 10: Find accounts renewing within a target date range
SELECT
    company_name,
    industry,
    plan_type,
    contract_value,
    renewal_date,
    customer_stage
FROM accounts
WHERE renewal_date BETWEEN DATE '2026-05-01' AND DATE '2026-08-31'
ORDER BY renewal_date ASC;

-- Query 11: Find accounts in target industries
SELECT
    company_name,
    industry,
    plan_type,
    contract_value,
    renewal_date,
    customer_stage
FROM accounts
WHERE industry IN ('Healthcare', 'Technology', 'Financial Services')
ORDER BY industry ASC, contract_value DESC;

-- Query 12: Find accounts that may need customer success attention
SELECT
    company_name,
    industry,
    plan_type,
    contract_value,
    renewal_date,
    customer_stage
FROM accounts
WHERE customer_stage = 'At Risk'
   OR (
        contract_value >= 75000
        AND renewal_date BETWEEN DATE '2026-05-01' AND DATE '2026-09-30'
   )
ORDER BY renewal_date ASC;

-- Query 13: View support tickets with account names
SELECT
    a.company_name,
    a.industry,
    a.plan_type,
    st.issue_type,
    st.priority,
    st.status,
    st.created_date,
    st.resolved_date
FROM support_tickets st
JOIN accounts a
    ON st.account_id = a.account_id
ORDER BY a.company_name, st.created_date;

-- Query 14: Count support tickets by account
SELECT
    a.company_name,
    a.industry,
    a.plan_type,
    COUNT(st.ticket_id) AS total_tickets
FROM accounts a
JOIN support_tickets st
    ON a.account_id = st.account_id
GROUP BY
    a.company_name,
    a.industry,
    a.plan_type
ORDER BY total_tickets DESC;

-- Query 15: Find open support tickets by account
SELECT
    a.company_name,
    a.industry,
    a.plan_type,
    a.customer_stage,
    st.issue_type,
    st.priority,
    st.status,
    st.created_date
FROM support_tickets st
JOIN accounts a
    ON st.account_id = a.account_id
WHERE st.status = 'Open'
ORDER BY
    a.company_name,
    st.created_date;

-- Query 16: Count open tickets by account
SELECT
    a.company_name,
    a.industry,
    a.plan_type,
    COUNT(st.ticket_id) AS open_ticket_count
FROM accounts a
JOIN support_tickets st
    ON a.account_id = st.account_id
WHERE st.status = 'Open'
GROUP BY
    a.company_name,
    a.industry,
    a.plan_type
ORDER BY open_ticket_count DESC;

-- Query 17: Find high-priority open tickets by account
SELECT
    a.company_name,
    a.industry,
    a.plan_type,
    a.customer_stage,
    st.issue_type,
    st.priority,
    st.status,
    st.created_date
FROM support_tickets st
JOIN accounts a
    ON st.account_id = a.account_id
WHERE st.status = 'Open'
  AND st.priority = 'High'
ORDER BY
    a.company_name,
    st.created_date;

-- Query 18: Count high-priority open tickets by account
SELECT
    a.company_name,
    a.industry,
    a.plan_type,
    COUNT(st.ticket_id) AS high_priority_open_tickets
FROM accounts a
JOIN support_tickets st
    ON a.account_id = st.account_id
WHERE st.status = 'Open'
  AND st.priority = 'High'
GROUP BY
    a.company_name,
    a.industry,
    a.plan_type
ORDER BY high_priority_open_tickets DESC;

-- Query 19: Count tickets by priority and customer stage
SELECT
    a.customer_stage,
    st.priority,
    COUNT(st.ticket_id) AS ticket_count
FROM accounts a
JOIN support_tickets st
    ON a.account_id = st.account_id
GROUP BY
    a.customer_stage,
    st.priority
ORDER BY
    a.customer_stage,
    ticket_count DESC;

-- Query 20: Calculate resolution time for resolved tickets
SELECT
    a.company_name,
    a.industry,
    a.plan_type,
    st.issue_type,
    st.priority,
    st.status,
    st.created_date,
    st.resolved_date,
    st.resolved_date - st.created_date AS days_to_resolve
FROM support_tickets st
JOIN accounts a
    ON st.account_id = a.account_id
WHERE st.resolved_date IS NOT NULL
ORDER BY
    days_to_resolve DESC,
    a.company_name;

-- Query 21: Average resolution time by issue type
SELECT
    st.issue_type,
    COUNT(st.ticket_id) AS resolved_ticket_count,
    AVG(st.resolved_date - st.created_date) AS avg_days_to_resolve
FROM support_tickets st
WHERE st.resolved_date IS NOT NULL
GROUP BY
    st.issue_type
ORDER BY avg_days_to_resolve DESC;

-- Query 22: Average resolution time by account
SELECT
    a.company_name,
    a.industry,
    a.plan_type,
    COUNT(st.ticket_id) AS resolved_ticket_count,
    ROUND(AVG(st.resolved_date - st.created_date), 2) AS avg_days_to_resolve
FROM accounts a
JOIN support_tickets st
    ON a.account_id = st.account_id
WHERE st.resolved_date IS NOT NULL
GROUP BY
    a.company_name,
    a.industry,
    a.plan_type
ORDER BY avg_days_to_resolve DESC;

-- Query 23: Find renewing accounts with open support tickets
SELECT
    a.company_name,
    a.industry,
    a.plan_type,
    a.contract_value,
    a.renewal_date,
    a.customer_stage,
    st.issue_type,
    st.priority,
    st.status,
    st.created_date
FROM accounts a
JOIN support_tickets st
    ON a.account_id = st.account_id
WHERE st.status = 'Open'
  AND a.renewal_date BETWEEN '2026-04-01' AND '2026-06-30'
ORDER BY
    a.renewal_date,
    CASE
        WHEN st.priority = 'High' THEN 1
        WHEN st.priority = 'Medium' THEN 2
        WHEN st.priority = 'Low' THEN 3
        ELSE 4
    END,
    a.contract_value DESC;

-- Query 24: Count tickets for every account using LEFT JOIN
SELECT
    a.company_name,
    a.industry,
    a.plan_type,
    a.customer_stage,
    COUNT(st.ticket_id) AS total_tickets
FROM accounts a
LEFT JOIN support_tickets st
    ON a.account_id = st.account_id
GROUP BY
    a.company_name,
    a.industry,
    a.plan_type,
    a.customer_stage
ORDER BY
    total_tickets DESC,
    a.company_name;

    -- Query 25: Create a support risk summary by account
SELECT
    a.company_name,
    a.industry,
    a.plan_type,
    a.contract_value,
    a.renewal_date,
    a.customer_stage,
    COUNT(st.ticket_id) AS total_tickets,
    SUM(CASE WHEN st.status = 'Open' THEN 1 ELSE 0 END) AS open_tickets,
    SUM(CASE WHEN st.status = 'Open' AND st.priority = 'High' THEN 1 ELSE 0 END) AS high_priority_open_tickets
FROM accounts a
JOIN support_tickets st
    ON a.account_id = st.account_id
GROUP BY
    a.company_name,
    a.industry,
    a.plan_type,
    a.contract_value,
    a.renewal_date,
    a.customer_stage
ORDER BY
    high_priority_open_tickets DESC,
    open_tickets DESC,
    a.contract_value DESC;

-- Query 26: Add a support risk level by account
SELECT
    a.company_name,
    a.industry,
    a.plan_type,
    a.contract_value,
    a.renewal_date,
    a.customer_stage,
    COUNT(st.ticket_id) AS total_tickets,
    SUM(CASE WHEN st.status = 'Open' THEN 1 ELSE 0 END) AS open_tickets,
    SUM(CASE WHEN st.status = 'Open' AND st.priority = 'High' THEN 1 ELSE 0 END) AS high_priority_open_tickets,
    CASE
        WHEN SUM(CASE WHEN st.status = 'Open' AND st.priority = 'High' THEN 1 ELSE 0 END) >= 1
            THEN 'High Support Risk'
        WHEN SUM(CASE WHEN st.status = 'Open' THEN 1 ELSE 0 END) >= 2
            THEN 'Medium Support Risk'
        ELSE 'Low Support Risk'
    END AS support_risk_level
FROM accounts a
JOIN support_tickets st
    ON a.account_id = st.account_id
GROUP BY
    a.company_name,
    a.industry,
    a.plan_type,
    a.contract_value,
    a.renewal_date,
    a.customer_stage
ORDER BY
    high_priority_open_tickets DESC,
    open_tickets DESC,
    a.contract_value DESC;

-- Query 27: Find accounts with no support tickets
SELECT
    a.company_name,
    a.industry,
    a.plan_type,
    a.customer_stage
FROM accounts a
LEFT JOIN support_tickets st
    ON a.account_id = st.account_id
WHERE st.ticket_id IS NULL
ORDER BY
    a.company_name;

-- Query 28: Find accounts with no open support tickets
SELECT
    a.company_name,
    a.industry,
    a.plan_type,
    a.customer_stage
FROM accounts a
LEFT JOIN support_tickets st
    ON a.account_id = st.account_id
   AND st.status = 'Open'
WHERE st.ticket_id IS NULL
ORDER BY
    a.company_name;

-- Query 29: Find accounts with no high-priority open tickets
SELECT
    a.company_name,
    a.industry,
    a.plan_type,
    a.customer_stage
FROM accounts a
LEFT JOIN support_tickets st
    ON a.account_id = st.account_id
   AND st.status = 'Open'
   AND st.priority = 'High'
WHERE st.ticket_id IS NULL
ORDER BY
    a.company_name;


-- Query 30: View product usage with account names
SELECT
    a.company_name,
    a.industry,
    a.plan_type,
    a.customer_stage,
    pu.feature_name,
    pu.usage_month,
    pu.active_users,
    pu.total_users,
    pu.events_count
FROM product_usage pu
JOIN accounts a
    ON pu.account_id = a.account_id
ORDER BY
    a.company_name,
    pu.feature_name;

-- Query 31: Calculate product adoption rate by account and feature
SELECT
    a.company_name,
    a.industry,
    a.plan_type,
    a.customer_stage,
    pu.feature_name,
    pu.active_users,
    pu.total_users,
    ROUND((pu.active_users::numeric / pu.total_users) * 100, 2) AS adoption_rate_percent,
    pu.events_count
FROM product_usage pu
JOIN accounts a
    ON pu.account_id = a.account_id
ORDER BY
    adoption_rate_percent DESC,
    a.company_name;

-- Query 32: Average product adoption rate by account
SELECT
    a.company_name,
    a.industry,
    a.plan_type,
    a.customer_stage,
    COUNT(pu.usage_id) AS tracked_features,
    ROUND(AVG((pu.active_users::numeric / pu.total_users) * 100), 2) AS avg_adoption_rate_percent,
    SUM(pu.events_count) AS total_events
FROM accounts a
JOIN product_usage pu
    ON a.account_id = pu.account_id
GROUP BY
    a.company_name,
    a.industry,
    a.plan_type,
    a.customer_stage
ORDER BY
    avg_adoption_rate_percent DESC,
    total_events DESC;

-- Query 33: Find accounts with low average product adoption
SELECT
    a.company_name,
    a.industry,
    a.plan_type,
    a.customer_stage,
    COUNT(pu.usage_id) AS tracked_features,
    ROUND(AVG((pu.active_users::numeric / pu.total_users) * 100), 2) AS avg_adoption_rate_percent,
    SUM(pu.events_count) AS total_events
FROM accounts a
JOIN product_usage pu
    ON a.account_id = pu.account_id
GROUP BY
    a.company_name,
    a.industry,
    a.plan_type,
    a.customer_stage
HAVING AVG((pu.active_users::numeric / pu.total_users) * 100) < 40
ORDER BY
    avg_adoption_rate_percent ASC;


-- Query 34: Average adoption rate by feature
SELECT
    pu.feature_name,
    COUNT(DISTINCT pu.account_id) AS account_count,
    ROUND(AVG((pu.active_users::numeric / pu.total_users) * 100), 2) AS avg_adoption_rate_percent,
    SUM(pu.events_count) AS total_events
FROM product_usage pu
GROUP BY
    pu.feature_name
ORDER BY
    avg_adoption_rate_percent DESC,
    total_events DESC;

-- Query 35: Find low-adoption features by account
SELECT
    a.company_name,
    a.industry,
    a.plan_type,
    a.customer_stage,
    pu.feature_name,
    pu.active_users,
    pu.total_users,
    ROUND((pu.active_users::numeric / pu.total_users) * 100, 2) AS adoption_rate_percent,
    pu.events_count
FROM product_usage pu
JOIN accounts a
    ON pu.account_id = a.account_id
WHERE (pu.active_users::numeric / pu.total_users) * 100 < 40
ORDER BY
    adoption_rate_percent ASC,
    a.company_name;


-- Query 36: Find high-value accounts with low average product adoption
SELECT
    a.company_name,
    a.industry,
    a.plan_type,
    a.contract_value,
    a.renewal_date,
    a.customer_stage,
    COUNT(pu.usage_id) AS tracked_features,
    ROUND(AVG((pu.active_users::numeric / pu.total_users) * 100), 2) AS avg_adoption_rate_percent,
    SUM(pu.events_count) AS total_events
FROM accounts a
JOIN product_usage pu
    ON a.account_id = pu.account_id
GROUP BY
    a.company_name,
    a.industry,
    a.plan_type,
    a.contract_value,
    a.renewal_date,
    a.customer_stage
HAVING AVG((pu.active_users::numeric / pu.total_users) * 100) < 50
ORDER BY
    a.contract_value DESC,
    avg_adoption_rate_percent ASC;


-- Query 37: Combine product adoption and support risk by account
WITH adoption_summary AS (
    SELECT
        account_id,
        COUNT(usage_id) AS tracked_features,
        ROUND(AVG((active_users::numeric / total_users) * 100), 2) AS avg_adoption_rate_percent,
        SUM(events_count) AS total_events
    FROM product_usage
    GROUP BY account_id
),
support_summary AS (
    SELECT
        account_id,
        COUNT(ticket_id) AS total_tickets,
        COUNT(CASE WHEN status = 'Open' THEN 1 END) AS open_tickets,
        COUNT(CASE WHEN status = 'Open' AND priority = 'High' THEN 1 END) AS high_priority_open_tickets
    FROM support_tickets
    GROUP BY account_id
)
SELECT
    a.company_name,
    a.industry,
    a.plan_type,
    a.contract_value,
    a.renewal_date,
    a.customer_stage,
    ad.tracked_features,
    ad.avg_adoption_rate_percent,
    ad.total_events,
    ss.total_tickets,
    ss.open_tickets,
    ss.high_priority_open_tickets
FROM accounts a
LEFT JOIN adoption_summary ad
    ON a.account_id = ad.account_id
LEFT JOIN support_summary ss
    ON a.account_id = ss.account_id
ORDER BY
    ad.avg_adoption_rate_percent ASC,
    ss.high_priority_open_tickets DESC,
    a.contract_value DESC;


-- Query 38: Add a customer health category by account
WITH adoption_summary AS (
    SELECT
        account_id,
        COUNT(usage_id) AS tracked_features,
        ROUND(AVG((active_users::numeric / total_users) * 100), 2) AS avg_adoption_rate_percent,
        SUM(events_count) AS total_events
    FROM product_usage
    GROUP BY account_id
),
support_summary AS (
    SELECT
        account_id,
        COUNT(ticket_id) AS total_tickets,
        COUNT(CASE WHEN status = 'Open' THEN 1 END) AS open_tickets,
        COUNT(CASE WHEN status = 'Open' AND priority = 'High' THEN 1 END) AS high_priority_open_tickets
    FROM support_tickets
    GROUP BY account_id
)
SELECT
    a.company_name,
    a.industry,
    a.plan_type,
    a.contract_value,
    a.renewal_date,
    a.customer_stage,
    ad.avg_adoption_rate_percent,
    ad.total_events,
    ss.total_tickets,
    ss.open_tickets,
    ss.high_priority_open_tickets,
    CASE
        WHEN ad.avg_adoption_rate_percent < 40
             AND ss.high_priority_open_tickets > 0 THEN 'Critical Risk'
        WHEN ad.avg_adoption_rate_percent < 50
             OR ss.open_tickets >= 2 THEN 'At Risk'
        WHEN ad.avg_adoption_rate_percent < 65
             OR ss.total_tickets >= 3 THEN 'Needs Monitoring'
        ELSE 'Healthy'
    END AS customer_health_category
FROM accounts a
LEFT JOIN adoption_summary ad
    ON a.account_id = ad.account_id
LEFT JOIN support_summary ss
    ON a.account_id = ss.account_id
ORDER BY
    CASE
        WHEN ad.avg_adoption_rate_percent < 40
             AND ss.high_priority_open_tickets > 0 THEN 1
        WHEN ad.avg_adoption_rate_percent < 50
             OR ss.open_tickets >= 2 THEN 2
        WHEN ad.avg_adoption_rate_percent < 65
             OR ss.total_tickets >= 3 THEN 3
        ELSE 4
    END,
    a.contract_value DESC;


-- Query 39: Create an at-risk customer follow-up list
WITH adoption_summary AS (
    SELECT
        account_id,
        COUNT(usage_id) AS tracked_features,
        ROUND(AVG((active_users::numeric / total_users) * 100), 2) AS avg_adoption_rate_percent,
        SUM(events_count) AS total_events
    FROM product_usage
    GROUP BY account_id
),
support_summary AS (
    SELECT
        account_id,
        COUNT(ticket_id) AS total_tickets,
        COUNT(CASE WHEN status = 'Open' THEN 1 END) AS open_tickets,
        COUNT(CASE WHEN status = 'Open' AND priority = 'High' THEN 1 END) AS high_priority_open_tickets
    FROM support_tickets
    GROUP BY account_id
),
customer_health AS (
    SELECT
        a.company_name,
        a.industry,
        a.plan_type,
        a.contract_value,
        a.renewal_date,
        a.customer_stage,
        ad.avg_adoption_rate_percent,
        ad.total_events,
        ss.total_tickets,
        ss.open_tickets,
        ss.high_priority_open_tickets,
        CASE
            WHEN ad.avg_adoption_rate_percent < 40
                 AND ss.high_priority_open_tickets > 0 THEN 'Critical Risk'
            WHEN ad.avg_adoption_rate_percent < 50
                 OR ss.open_tickets >= 2 THEN 'At Risk'
            WHEN ad.avg_adoption_rate_percent < 65
                 OR ss.total_tickets >= 3 THEN 'Needs Monitoring'
            ELSE 'Healthy'
        END AS customer_health_category
    FROM accounts a
    LEFT JOIN adoption_summary ad
        ON a.account_id = ad.account_id
    LEFT JOIN support_summary ss
        ON a.account_id = ss.account_id
)
SELECT
    company_name,
    industry,
    plan_type,
    contract_value,
    renewal_date,
    customer_stage,
    avg_adoption_rate_percent,
    total_events,
    total_tickets,
    open_tickets,
    high_priority_open_tickets,
    customer_health_category
FROM customer_health
WHERE customer_health_category IN ('Critical Risk', 'At Risk')
ORDER BY
    CASE
        WHEN customer_health_category = 'Critical Risk' THEN 1
        WHEN customer_health_category = 'At Risk' THEN 2
        ELSE 3
    END,
    contract_value DESC;


-- Query 40: Add recommended follow-up actions for at-risk customers
WITH adoption_summary AS (
    SELECT
        account_id,
        COUNT(usage_id) AS tracked_features,
        ROUND(AVG((active_users::numeric / total_users) * 100), 2) AS avg_adoption_rate_percent,
        SUM(events_count) AS total_events
    FROM product_usage
    GROUP BY account_id
),
support_summary AS (
    SELECT
        account_id,
        COUNT(ticket_id) AS total_tickets,
        COUNT(CASE WHEN status = 'Open' THEN 1 END) AS open_tickets,
        COUNT(CASE WHEN status = 'Open' AND priority = 'High' THEN 1 END) AS high_priority_open_tickets
    FROM support_tickets
    GROUP BY account_id
),
customer_health AS (
    SELECT
        a.company_name,
        a.industry,
        a.plan_type,
        a.contract_value,
        a.renewal_date,
        a.customer_stage,
        ad.avg_adoption_rate_percent,
        ad.total_events,
        ss.total_tickets,
        ss.open_tickets,
        ss.high_priority_open_tickets,
        CASE
            WHEN ad.avg_adoption_rate_percent < 40
                 AND ss.high_priority_open_tickets > 0 THEN 'Critical Risk'
            WHEN ad.avg_adoption_rate_percent < 50
                 OR ss.open_tickets >= 2 THEN 'At Risk'
            WHEN ad.avg_adoption_rate_percent < 65
                 OR ss.total_tickets >= 3 THEN 'Needs Monitoring'
            ELSE 'Healthy'
        END AS customer_health_category
    FROM accounts a
    LEFT JOIN adoption_summary ad
        ON a.account_id = ad.account_id
    LEFT JOIN support_summary ss
        ON a.account_id = ss.account_id
)
SELECT
    company_name,
    industry,
    plan_type,
    contract_value,
    renewal_date,
    customer_stage,
    avg_adoption_rate_percent,
    open_tickets,
    high_priority_open_tickets,
    customer_health_category,
    CASE
        WHEN customer_health_category = 'Critical Risk' THEN 'Immediate escalation with Support and Customer Success'
        WHEN avg_adoption_rate_percent < 50
             AND renewal_date BETWEEN '2026-04-01' AND '2026-06-30' THEN 'Schedule renewal and adoption review'
        WHEN open_tickets >= 2 THEN 'Review open support backlog'
        WHEN avg_adoption_rate_percent < 50 THEN 'Offer product training and enablement'
        ELSE 'Monitor account'
    END AS recommended_action
FROM customer_health
WHERE customer_health_category IN ('Critical Risk', 'At Risk')
ORDER BY
    CASE
        WHEN customer_health_category = 'Critical Risk' THEN 1
        WHEN customer_health_category = 'At Risk' THEN 2
        ELSE 3
    END,
    contract_value DESC;


-- Query 41: Create a customer risk score by account
WITH adoption_summary AS (
    SELECT
        account_id,
        COUNT(usage_id) AS tracked_features,
        ROUND(AVG((active_users::numeric / total_users) * 100), 2) AS avg_adoption_rate_percent,
        SUM(events_count) AS total_events
    FROM product_usage
    GROUP BY account_id
),
support_summary AS (
    SELECT
        account_id,
        COUNT(ticket_id) AS total_tickets,
        COUNT(CASE WHEN status = 'Open' THEN 1 END) AS open_tickets,
        COUNT(CASE WHEN status = 'Open' AND priority = 'High' THEN 1 END) AS high_priority_open_tickets
    FROM support_tickets
    GROUP BY account_id
),
customer_health AS (
    SELECT
        a.company_name,
        a.industry,
        a.plan_type,
        a.contract_value,
        a.renewal_date,
        a.customer_stage,
        COALESCE(ad.avg_adoption_rate_percent, 0) AS avg_adoption_rate_percent,
        COALESCE(ad.total_events, 0) AS total_events,
        COALESCE(ss.total_tickets, 0) AS total_tickets,
        COALESCE(ss.open_tickets, 0) AS open_tickets,
        COALESCE(ss.high_priority_open_tickets, 0) AS high_priority_open_tickets
    FROM accounts a
    LEFT JOIN adoption_summary ad
        ON a.account_id = ad.account_id
    LEFT JOIN support_summary ss
        ON a.account_id = ss.account_id
),
risk_scoring AS (
    SELECT
        company_name,
        industry,
        plan_type,
        contract_value,
        renewal_date,
        customer_stage,
        avg_adoption_rate_percent,
        total_events,
        total_tickets,
        open_tickets,
        high_priority_open_tickets,
        (
            CASE
                WHEN avg_adoption_rate_percent < 40 THEN 35
                WHEN avg_adoption_rate_percent < 50 THEN 25
                WHEN avg_adoption_rate_percent < 65 THEN 10
                ELSE 0
            END
            +
            CASE
                WHEN high_priority_open_tickets > 0 THEN 30
                WHEN open_tickets >= 2 THEN 20
                WHEN open_tickets = 1 THEN 10
                ELSE 0
            END
            +
            CASE
                WHEN renewal_date BETWEEN '2026-04-01' AND '2026-06-30' THEN 20
                ELSE 0
            END
            +
            CASE
                WHEN contract_value >= 100000 THEN 15
                WHEN contract_value >= 50000 THEN 10
                ELSE 5
            END
        ) AS customer_risk_score
    FROM customer_health
)
SELECT
    company_name,
    industry,
    plan_type,
    contract_value,
    renewal_date,
    customer_stage,
    avg_adoption_rate_percent,
    total_events,
    total_tickets,
    open_tickets,
    high_priority_open_tickets,
    customer_risk_score,
    CASE
        WHEN customer_risk_score >= 80 THEN 'Immediate Priority'
        WHEN customer_risk_score >= 60 THEN 'High Priority'
        WHEN customer_risk_score >= 40 THEN 'Medium Priority'
        ELSE 'Low Priority'
    END AS follow_up_priority
FROM risk_scoring
ORDER BY
    customer_risk_score DESC,
    contract_value DESC;


-- Query 42: Rank customer accounts by risk score
WITH adoption_summary AS (
    SELECT
        account_id,
        COUNT(usage_id) AS tracked_features,
        ROUND(AVG((active_users::numeric / total_users) * 100), 2) AS avg_adoption_rate_percent,
        SUM(events_count) AS total_events
    FROM product_usage
    GROUP BY account_id
),
support_summary AS (
    SELECT
        account_id,
        COUNT(ticket_id) AS total_tickets,
        COUNT(CASE WHEN status = 'Open' THEN 1 END) AS open_tickets,
        COUNT(CASE WHEN status = 'Open' AND priority = 'High' THEN 1 END) AS high_priority_open_tickets
    FROM support_tickets
    GROUP BY account_id
),
customer_health AS (
    SELECT
        a.company_name,
        a.industry,
        a.plan_type,
        a.contract_value,
        a.renewal_date,
        a.customer_stage,
        COALESCE(ad.avg_adoption_rate_percent, 0) AS avg_adoption_rate_percent,
        COALESCE(ad.total_events, 0) AS total_events,
        COALESCE(ss.total_tickets, 0) AS total_tickets,
        COALESCE(ss.open_tickets, 0) AS open_tickets,
        COALESCE(ss.high_priority_open_tickets, 0) AS high_priority_open_tickets
    FROM accounts a
    LEFT JOIN adoption_summary ad
        ON a.account_id = ad.account_id
    LEFT JOIN support_summary ss
        ON a.account_id = ss.account_id
),
risk_scoring AS (
    SELECT
        company_name,
        industry,
        plan_type,
        contract_value,
        renewal_date,
        customer_stage,
        avg_adoption_rate_percent,
        total_events,
        total_tickets,
        open_tickets,
        high_priority_open_tickets,
        (
            CASE
                WHEN avg_adoption_rate_percent < 40 THEN 35
                WHEN avg_adoption_rate_percent < 50 THEN 25
                WHEN avg_adoption_rate_percent < 65 THEN 10
                ELSE 0
            END
            +
            CASE
                WHEN high_priority_open_tickets > 0 THEN 30
                WHEN open_tickets >= 2 THEN 20
                WHEN open_tickets = 1 THEN 10
                ELSE 0
            END
            +
            CASE
                WHEN renewal_date BETWEEN '2026-04-01' AND '2026-06-30' THEN 20
                ELSE 0
            END
            +
            CASE
                WHEN contract_value >= 100000 THEN 15
                WHEN contract_value >= 50000 THEN 10
                ELSE 5
            END
        ) AS customer_risk_score
    FROM customer_health
)
SELECT
    ROW_NUMBER() OVER (
        ORDER BY customer_risk_score DESC, contract_value DESC
    ) AS risk_rank,
    company_name,
    industry,
    plan_type,
    contract_value,
    renewal_date,
    customer_stage,
    avg_adoption_rate_percent,
    open_tickets,
    high_priority_open_tickets,
    customer_risk_score,
    CASE
        WHEN customer_risk_score >= 80 THEN 'Immediate Priority'
        WHEN customer_risk_score >= 60 THEN 'High Priority'
        WHEN customer_risk_score >= 40 THEN 'Medium Priority'
        ELSE 'Low Priority'
    END AS follow_up_priority
FROM risk_scoring
ORDER BY
    risk_rank;

-- Query 43: Show the top 5 highest-risk customers
WITH adoption_summary AS (
    SELECT
        account_id,
        COUNT(usage_id) AS tracked_features,
        ROUND(AVG((active_users::numeric / total_users) * 100), 2) AS avg_adoption_rate_percent,
        SUM(events_count) AS total_events
    FROM product_usage
    GROUP BY account_id
),
support_summary AS (
    SELECT
        account_id,
        COUNT(ticket_id) AS total_tickets,
        COUNT(CASE WHEN status = 'Open' THEN 1 END) AS open_tickets,
        COUNT(CASE WHEN status = 'Open' AND priority = 'High' THEN 1 END) AS high_priority_open_tickets
    FROM support_tickets
    GROUP BY account_id
),
customer_health AS (
    SELECT
        a.company_name,
        a.industry,
        a.plan_type,
        a.contract_value,
        a.renewal_date,
        a.customer_stage,
        COALESCE(ad.avg_adoption_rate_percent, 0) AS avg_adoption_rate_percent,
        COALESCE(ad.total_events, 0) AS total_events,
        COALESCE(ss.total_tickets, 0) AS total_tickets,
        COALESCE(ss.open_tickets, 0) AS open_tickets,
        COALESCE(ss.high_priority_open_tickets, 0) AS high_priority_open_tickets
    FROM accounts a
    LEFT JOIN adoption_summary ad
        ON a.account_id = ad.account_id
    LEFT JOIN support_summary ss
        ON a.account_id = ss.account_id
),
risk_scoring AS (
    SELECT
        company_name,
        industry,
        plan_type,
        contract_value,
        renewal_date,
        customer_stage,
        avg_adoption_rate_percent,
        total_events,
        total_tickets,
        open_tickets,
        high_priority_open_tickets,
        (
            CASE
                WHEN avg_adoption_rate_percent < 40 THEN 35
                WHEN avg_adoption_rate_percent < 50 THEN 25
                WHEN avg_adoption_rate_percent < 65 THEN 10
                ELSE 0
            END
            +
            CASE
                WHEN high_priority_open_tickets > 0 THEN 30
                WHEN open_tickets >= 2 THEN 20
                WHEN open_tickets = 1 THEN 10
                ELSE 0
            END
            +
            CASE
                WHEN renewal_date BETWEEN '2026-04-01' AND '2026-06-30' THEN 20
                ELSE 0
            END
            +
            CASE
                WHEN contract_value >= 100000 THEN 15
                WHEN contract_value >= 50000 THEN 10
                ELSE 5
            END
        ) AS customer_risk_score
    FROM customer_health
)
SELECT
    company_name,
    industry,
    plan_type,
    contract_value,
    renewal_date,
    customer_stage,
    avg_adoption_rate_percent,
    open_tickets,
    high_priority_open_tickets,
    customer_risk_score,
    CASE
        WHEN customer_risk_score >= 80 THEN 'Immediate Priority'
        WHEN customer_risk_score >= 60 THEN 'High Priority'
        WHEN customer_risk_score >= 40 THEN 'Medium Priority'
        ELSE 'Low Priority'
    END AS follow_up_priority
FROM risk_scoring
ORDER BY
    customer_risk_score DESC,
    contract_value DESC
LIMIT 5;


-- Query 44: Summarize customer risk by follow-up priority
WITH adoption_summary AS (
    SELECT
        account_id,
        COUNT(usage_id) AS tracked_features,
        ROUND(AVG((active_users::numeric / total_users) * 100), 2) AS avg_adoption_rate_percent,
        SUM(events_count) AS total_events
    FROM product_usage
    GROUP BY account_id
),
support_summary AS (
    SELECT
        account_id,
        COUNT(ticket_id) AS total_tickets,
        COUNT(CASE WHEN status = 'Open' THEN 1 END) AS open_tickets,
        COUNT(CASE WHEN status = 'Open' AND priority = 'High' THEN 1 END) AS high_priority_open_tickets
    FROM support_tickets
    GROUP BY account_id
),
customer_health AS (
    SELECT
        a.company_name,
        a.industry,
        a.plan_type,
        a.contract_value,
        a.renewal_date,
        a.customer_stage,
        COALESCE(ad.avg_adoption_rate_percent, 0) AS avg_adoption_rate_percent,
        COALESCE(ad.total_events, 0) AS total_events,
        COALESCE(ss.total_tickets, 0) AS total_tickets,
        COALESCE(ss.open_tickets, 0) AS open_tickets,
        COALESCE(ss.high_priority_open_tickets, 0) AS high_priority_open_tickets
    FROM accounts a
    LEFT JOIN adoption_summary ad
        ON a.account_id = ad.account_id
    LEFT JOIN support_summary ss
        ON a.account_id = ss.account_id
),
risk_scoring AS (
    SELECT
        company_name,
        industry,
        plan_type,
        contract_value,
        renewal_date,
        customer_stage,
        avg_adoption_rate_percent,
        total_events,
        total_tickets,
        open_tickets,
        high_priority_open_tickets,
        (
            CASE
                WHEN avg_adoption_rate_percent < 40 THEN 35
                WHEN avg_adoption_rate_percent < 50 THEN 25
                WHEN avg_adoption_rate_percent < 65 THEN 10
                ELSE 0
            END
            +
            CASE
                WHEN high_priority_open_tickets > 0 THEN 30
                WHEN open_tickets >= 2 THEN 20
                WHEN open_tickets = 1 THEN 10
                ELSE 0
            END
            +
            CASE
                WHEN renewal_date BETWEEN '2026-04-01' AND '2026-06-30' THEN 20
                ELSE 0
            END
            +
            CASE
                WHEN contract_value >= 100000 THEN 15
                WHEN contract_value >= 50000 THEN 10
                ELSE 5
            END
        ) AS customer_risk_score
    FROM customer_health
),
risk_labeled AS (
    SELECT
        *,
        CASE
            WHEN customer_risk_score >= 80 THEN 'Immediate Priority'
            WHEN customer_risk_score >= 60 THEN 'High Priority'
            WHEN customer_risk_score >= 40 THEN 'Medium Priority'
            ELSE 'Low Priority'
        END AS follow_up_priority,
        CASE
            WHEN customer_risk_score >= 80 THEN 1
            WHEN customer_risk_score >= 60 THEN 2
            WHEN customer_risk_score >= 40 THEN 3
            ELSE 4
        END AS priority_sort
    FROM risk_scoring
)
SELECT
    follow_up_priority,
    COUNT(*) AS account_count,
    SUM(contract_value) AS total_contract_value,
    ROUND(AVG(avg_adoption_rate_percent), 2) AS avg_adoption_rate_percent,
    SUM(open_tickets) AS total_open_tickets,
    SUM(high_priority_open_tickets) AS total_high_priority_open_tickets
FROM risk_labeled
GROUP BY
    follow_up_priority,
    priority_sort
ORDER BY
    priority_sort;

-- Query 45: Summarize customer risk by industry
WITH adoption_summary AS (
    SELECT
        account_id,
        COUNT(usage_id) AS tracked_features,
        ROUND(AVG((active_users::numeric / total_users) * 100), 2) AS avg_adoption_rate_percent,
        SUM(events_count) AS total_events
    FROM product_usage
    GROUP BY account_id
),
support_summary AS (
    SELECT
        account_id,
        COUNT(ticket_id) AS total_tickets,
        COUNT(CASE WHEN status = 'Open' THEN 1 END) AS open_tickets,
        COUNT(CASE WHEN status = 'Open' AND priority = 'High' THEN 1 END) AS high_priority_open_tickets
    FROM support_tickets
    GROUP BY account_id
),
customer_health AS (
    SELECT
        a.company_name,
        a.industry,
        a.plan_type,
        a.contract_value,
        a.renewal_date,
        a.customer_stage,
        COALESCE(ad.avg_adoption_rate_percent, 0) AS avg_adoption_rate_percent,
        COALESCE(ad.total_events, 0) AS total_events,
        COALESCE(ss.total_tickets, 0) AS total_tickets,
        COALESCE(ss.open_tickets, 0) AS open_tickets,
        COALESCE(ss.high_priority_open_tickets, 0) AS high_priority_open_tickets
    FROM accounts a
    LEFT JOIN adoption_summary ad
        ON a.account_id = ad.account_id
    LEFT JOIN support_summary ss
        ON a.account_id = ss.account_id
),
risk_scoring AS (
    SELECT
        company_name,
        industry,
        plan_type,
        contract_value,
        renewal_date,
        customer_stage,
        avg_adoption_rate_percent,
        total_events,
        total_tickets,
        open_tickets,
        high_priority_open_tickets,
        (
            CASE
                WHEN avg_adoption_rate_percent < 40 THEN 35
                WHEN avg_adoption_rate_percent < 50 THEN 25
                WHEN avg_adoption_rate_percent < 65 THEN 10
                ELSE 0
            END
            +
            CASE
                WHEN high_priority_open_tickets > 0 THEN 30
                WHEN open_tickets >= 2 THEN 20
                WHEN open_tickets = 1 THEN 10
                ELSE 0
            END
            +
            CASE
                WHEN renewal_date BETWEEN '2026-04-01' AND '2026-06-30' THEN 20
                ELSE 0
            END
            +
            CASE
                WHEN contract_value >= 100000 THEN 15
                WHEN contract_value >= 50000 THEN 10
                ELSE 5
            END
        ) AS customer_risk_score
    FROM customer_health
)
SELECT
    industry,
    COUNT(*) AS account_count,
    SUM(contract_value) AS total_contract_value,
    ROUND(AVG(customer_risk_score), 2) AS avg_customer_risk_score,
    ROUND(AVG(avg_adoption_rate_percent), 2) AS avg_adoption_rate_percent,
    SUM(open_tickets) AS total_open_tickets,
    SUM(high_priority_open_tickets) AS total_high_priority_open_tickets
FROM risk_scoring
GROUP BY
    industry
ORDER BY
    avg_customer_risk_score DESC,
    total_contract_value DESC;



-- Query 46: Summarize customer risk by plan type
WITH adoption_summary AS (
    SELECT
        account_id,
        COUNT(usage_id) AS tracked_features,
        ROUND(AVG((active_users::numeric / total_users) * 100), 2) AS avg_adoption_rate_percent,
        SUM(events_count) AS total_events
    FROM product_usage
    GROUP BY account_id
),
support_summary AS (
    SELECT
        account_id,
        COUNT(ticket_id) AS total_tickets,
        COUNT(CASE WHEN status = 'Open' THEN 1 END) AS open_tickets,
        COUNT(CASE WHEN status = 'Open' AND priority = 'High' THEN 1 END) AS high_priority_open_tickets
    FROM support_tickets
    GROUP BY account_id
),
customer_health AS (
    SELECT
        a.company_name,
        a.industry,
        a.plan_type,
        a.contract_value,
        a.renewal_date,
        a.customer_stage,
        COALESCE(ad.avg_adoption_rate_percent, 0) AS avg_adoption_rate_percent,
        COALESCE(ad.total_events, 0) AS total_events,
        COALESCE(ss.total_tickets, 0) AS total_tickets,
        COALESCE(ss.open_tickets, 0) AS open_tickets,
        COALESCE(ss.high_priority_open_tickets, 0) AS high_priority_open_tickets
    FROM accounts a
    LEFT JOIN adoption_summary ad
        ON a.account_id = ad.account_id
    LEFT JOIN support_summary ss
        ON a.account_id = ss.account_id
),
risk_scoring AS (
    SELECT
        company_name,
        industry,
        plan_type,
        contract_value,
        renewal_date,
        customer_stage,
        avg_adoption_rate_percent,
        total_events,
        total_tickets,
        open_tickets,
        high_priority_open_tickets,
        (
            CASE
                WHEN avg_adoption_rate_percent < 40 THEN 35
                WHEN avg_adoption_rate_percent < 50 THEN 25
                WHEN avg_adoption_rate_percent < 65 THEN 10
                ELSE 0
            END
            +
            CASE
                WHEN high_priority_open_tickets > 0 THEN 30
                WHEN open_tickets >= 2 THEN 20
                WHEN open_tickets = 1 THEN 10
                ELSE 0
            END
            +
            CASE
                WHEN renewal_date BETWEEN '2026-04-01' AND '2026-06-30' THEN 20
                ELSE 0
            END
            +
            CASE
                WHEN contract_value >= 100000 THEN 15
                WHEN contract_value >= 50000 THEN 10
                ELSE 5
            END
        ) AS customer_risk_score
    FROM customer_health
)
SELECT
    plan_type,
    COUNT(*) AS account_count,
    SUM(contract_value) AS total_contract_value,
    ROUND(AVG(customer_risk_score), 2) AS avg_customer_risk_score,
    ROUND(AVG(avg_adoption_rate_percent), 2) AS avg_adoption_rate_percent,
    SUM(open_tickets) AS total_open_tickets,
    SUM(high_priority_open_tickets) AS total_high_priority_open_tickets
FROM risk_scoring
GROUP BY
    plan_type
ORDER BY
    avg_customer_risk_score DESC,
    total_contract_value DESC;


-- Query 47: Summarize customer risk by customer stage
WITH adoption_summary AS (
    SELECT
        account_id,
        COUNT(usage_id) AS tracked_features,
        ROUND(AVG((active_users::numeric / total_users) * 100), 2) AS avg_adoption_rate_percent,
        SUM(events_count) AS total_events
    FROM product_usage
    GROUP BY account_id
),
support_summary AS (
    SELECT
        account_id,
        COUNT(ticket_id) AS total_tickets,
        COUNT(CASE WHEN status = 'Open' THEN 1 END) AS open_tickets,
        COUNT(CASE WHEN status = 'Open' AND priority = 'High' THEN 1 END) AS high_priority_open_tickets
    FROM support_tickets
    GROUP BY account_id
),
customer_health AS (
    SELECT
        a.company_name,
        a.industry,
        a.plan_type,
        a.contract_value,
        a.renewal_date,
        a.customer_stage,
        COALESCE(ad.avg_adoption_rate_percent, 0) AS avg_adoption_rate_percent,
        COALESCE(ad.total_events, 0) AS total_events,
        COALESCE(ss.total_tickets, 0) AS total_tickets,
        COALESCE(ss.open_tickets, 0) AS open_tickets,
        COALESCE(ss.high_priority_open_tickets, 0) AS high_priority_open_tickets
    FROM accounts a
    LEFT JOIN adoption_summary ad
        ON a.account_id = ad.account_id
    LEFT JOIN support_summary ss
        ON a.account_id = ss.account_id
),
risk_scoring AS (
    SELECT
        company_name,
        industry,
        plan_type,
        contract_value,
        renewal_date,
        customer_stage,
        avg_adoption_rate_percent,
        total_events,
        total_tickets,
        open_tickets,
        high_priority_open_tickets,
        (
            CASE
                WHEN avg_adoption_rate_percent < 40 THEN 35
                WHEN avg_adoption_rate_percent < 50 THEN 25
                WHEN avg_adoption_rate_percent < 65 THEN 10
                ELSE 0
            END
            +
            CASE
                WHEN high_priority_open_tickets > 0 THEN 30
                WHEN open_tickets >= 2 THEN 20
                WHEN open_tickets = 1 THEN 10
                ELSE 0
            END
            +
            CASE
                WHEN renewal_date BETWEEN '2026-04-01' AND '2026-06-30' THEN 20
                ELSE 0
            END
            +
            CASE
                WHEN contract_value >= 100000 THEN 15
                WHEN contract_value >= 50000 THEN 10
                ELSE 5
            END
        ) AS customer_risk_score
    FROM customer_health
)
SELECT
    customer_stage,
    COUNT(*) AS account_count,
    SUM(contract_value) AS total_contract_value,
    ROUND(AVG(customer_risk_score), 2) AS avg_customer_risk_score,
    ROUND(AVG(avg_adoption_rate_percent), 2) AS avg_adoption_rate_percent,
    SUM(open_tickets) AS total_open_tickets,
    SUM(high_priority_open_tickets) AS total_high_priority_open_tickets
FROM risk_scoring
GROUP BY
    customer_stage
ORDER BY
    avg_customer_risk_score DESC,
    total_contract_value DESC;


-- Query 48: Create a final customer health report by account
WITH adoption_summary AS (
    SELECT
        account_id,
        COUNT(usage_id) AS tracked_features,
        ROUND(AVG((active_users::numeric / total_users) * 100), 2) AS avg_adoption_rate_percent,
        SUM(events_count) AS total_events
    FROM product_usage
    GROUP BY account_id
),
support_summary AS (
    SELECT
        account_id,
        COUNT(ticket_id) AS total_tickets,
        COUNT(CASE WHEN status = 'Open' THEN 1 END) AS open_tickets,
        COUNT(CASE WHEN status = 'Open' AND priority = 'High' THEN 1 END) AS high_priority_open_tickets
    FROM support_tickets
    GROUP BY account_id
),
customer_health AS (
    SELECT
        a.company_name,
        a.industry,
        a.plan_type,
        a.contract_value,
        a.renewal_date,
        a.customer_stage,
        COALESCE(ad.tracked_features, 0) AS tracked_features,
        COALESCE(ad.avg_adoption_rate_percent, 0) AS avg_adoption_rate_percent,
        COALESCE(ad.total_events, 0) AS total_events,
        COALESCE(ss.total_tickets, 0) AS total_tickets,
        COALESCE(ss.open_tickets, 0) AS open_tickets,
        COALESCE(ss.high_priority_open_tickets, 0) AS high_priority_open_tickets
    FROM accounts a
    LEFT JOIN adoption_summary ad
        ON a.account_id = ad.account_id
    LEFT JOIN support_summary ss
        ON a.account_id = ss.account_id
),
risk_scoring AS (
    SELECT
        company_name,
        industry,
        plan_type,
        contract_value,
        renewal_date,
        customer_stage,
        tracked_features,
        avg_adoption_rate_percent,
        total_events,
        total_tickets,
        open_tickets,
        high_priority_open_tickets,
        (
            CASE
                WHEN avg_adoption_rate_percent < 40 THEN 35
                WHEN avg_adoption_rate_percent < 50 THEN 25
                WHEN avg_adoption_rate_percent < 65 THEN 10
                ELSE 0
            END
            +
            CASE
                WHEN high_priority_open_tickets > 0 THEN 30
                WHEN open_tickets >= 2 THEN 20
                WHEN open_tickets = 1 THEN 10
                ELSE 0
            END
            +
            CASE
                WHEN renewal_date BETWEEN '2026-04-01' AND '2026-06-30' THEN 20
                ELSE 0
            END
            +
            CASE
                WHEN contract_value >= 100000 THEN 15
                WHEN contract_value >= 50000 THEN 10
                ELSE 5
            END
        ) AS customer_risk_score
    FROM customer_health
)
SELECT
    ROW_NUMBER() OVER (
        ORDER BY customer_risk_score DESC, contract_value DESC
    ) AS risk_rank,
    company_name,
    industry,
    plan_type,
    contract_value,
    renewal_date,
    customer_stage,
    tracked_features,
    avg_adoption_rate_percent,
    total_events,
    total_tickets,
    open_tickets,
    high_priority_open_tickets,
    customer_risk_score,
    CASE
        WHEN customer_risk_score >= 80 THEN 'Immediate Priority'
        WHEN customer_risk_score >= 60 THEN 'High Priority'
        WHEN customer_risk_score >= 40 THEN 'Medium Priority'
        ELSE 'Low Priority'
    END AS follow_up_priority,
    CASE
        WHEN customer_risk_score >= 80 THEN 'Escalate with Support and Customer Success'
        WHEN avg_adoption_rate_percent < 50
             AND renewal_date BETWEEN '2026-04-01' AND '2026-06-30' THEN 'Schedule renewal and adoption review'
        WHEN open_tickets >= 2 THEN 'Review open support backlog'
        WHEN avg_adoption_rate_percent < 50 THEN 'Offer product training and enablement'
        ELSE 'Continue standard monitoring'
    END AS recommended_action
FROM risk_scoring
ORDER BY
    risk_rank;

-- Query 49: Create an executive customer health summary
WITH adoption_summary AS (
    SELECT
        account_id,
        COUNT(usage_id) AS tracked_features,
        ROUND(AVG((active_users::numeric / total_users) * 100), 2) AS avg_adoption_rate_percent,
        SUM(events_count) AS total_events
    FROM product_usage
    GROUP BY account_id
),
support_summary AS (
    SELECT
        account_id,
        COUNT(ticket_id) AS total_tickets,
        COUNT(CASE WHEN status = 'Open' THEN 1 END) AS open_tickets,
        COUNT(CASE WHEN status = 'Open' AND priority = 'High' THEN 1 END) AS high_priority_open_tickets
    FROM support_tickets
    GROUP BY account_id
),
customer_health AS (
    SELECT
        a.company_name,
        a.industry,
        a.plan_type,
        a.contract_value,
        a.renewal_date,
        a.customer_stage,
        COALESCE(ad.tracked_features, 0) AS tracked_features,
        COALESCE(ad.avg_adoption_rate_percent, 0) AS avg_adoption_rate_percent,
        COALESCE(ad.total_events, 0) AS total_events,
        COALESCE(ss.total_tickets, 0) AS total_tickets,
        COALESCE(ss.open_tickets, 0) AS open_tickets,
        COALESCE(ss.high_priority_open_tickets, 0) AS high_priority_open_tickets
    FROM accounts a
    LEFT JOIN adoption_summary ad
        ON a.account_id = ad.account_id
    LEFT JOIN support_summary ss
        ON a.account_id = ss.account_id
),
risk_scoring AS (
    SELECT
        company_name,
        industry,
        plan_type,
        contract_value,
        renewal_date,
        customer_stage,
        tracked_features,
        avg_adoption_rate_percent,
        total_events,
        total_tickets,
        open_tickets,
        high_priority_open_tickets,
        (
            CASE
                WHEN avg_adoption_rate_percent < 40 THEN 35
                WHEN avg_adoption_rate_percent < 50 THEN 25
                WHEN avg_adoption_rate_percent < 65 THEN 10
                ELSE 0
            END
            +
            CASE
                WHEN high_priority_open_tickets > 0 THEN 30
                WHEN open_tickets >= 2 THEN 20
                WHEN open_tickets = 1 THEN 10
                ELSE 0
            END
            +
            CASE
                WHEN renewal_date BETWEEN '2026-04-01' AND '2026-06-30' THEN 20
                ELSE 0
            END
            +
            CASE
                WHEN contract_value >= 100000 THEN 15
                WHEN contract_value >= 50000 THEN 10
                ELSE 5
            END
        ) AS customer_risk_score
    FROM customer_health
),
risk_labeled AS (
    SELECT
        *,
        CASE
            WHEN customer_risk_score >= 80 THEN 'Immediate Priority'
            WHEN customer_risk_score >= 60 THEN 'High Priority'
            WHEN customer_risk_score >= 40 THEN 'Medium Priority'
            ELSE 'Low Priority'
        END AS follow_up_priority
    FROM risk_scoring
)
SELECT
    COUNT(*) AS total_accounts,
    SUM(contract_value) AS total_contract_value,
    ROUND(AVG(customer_risk_score), 2) AS avg_customer_risk_score,
    ROUND(AVG(avg_adoption_rate_percent), 2) AS avg_adoption_rate_percent,
    SUM(total_events) AS total_product_events,
    SUM(total_tickets) AS total_support_tickets,
    SUM(open_tickets) AS total_open_tickets,
    SUM(high_priority_open_tickets) AS total_high_priority_open_tickets,
    COUNT(CASE WHEN follow_up_priority = 'Immediate Priority' THEN 1 END) AS immediate_priority_accounts,
    COUNT(CASE WHEN follow_up_priority = 'High Priority' THEN 1 END) AS high_priority_accounts
FROM risk_labeled;


-- Query 50: Create a renewal risk review list
WITH adoption_summary AS (
    SELECT
        account_id,
        COUNT(usage_id) AS tracked_features,
        ROUND(AVG((active_users::numeric / total_users) * 100), 2) AS avg_adoption_rate_percent,
        SUM(events_count) AS total_events
    FROM product_usage
    GROUP BY account_id
),
support_summary AS (
    SELECT
        account_id,
        COUNT(ticket_id) AS total_tickets,
        COUNT(CASE WHEN status = 'Open' THEN 1 END) AS open_tickets,
        COUNT(CASE WHEN status = 'Open' AND priority = 'High' THEN 1 END) AS high_priority_open_tickets
    FROM support_tickets
    GROUP BY account_id
),
customer_health AS (
    SELECT
        a.company_name,
        a.industry,
        a.plan_type,
        a.contract_value,
        a.renewal_date,
        a.customer_stage,
        COALESCE(ad.tracked_features, 0) AS tracked_features,
        COALESCE(ad.avg_adoption_rate_percent, 0) AS avg_adoption_rate_percent,
        COALESCE(ad.total_events, 0) AS total_events,
        COALESCE(ss.total_tickets, 0) AS total_tickets,
        COALESCE(ss.open_tickets, 0) AS open_tickets,
        COALESCE(ss.high_priority_open_tickets, 0) AS high_priority_open_tickets
    FROM accounts a
    LEFT JOIN adoption_summary ad
        ON a.account_id = ad.account_id
    LEFT JOIN support_summary ss
        ON a.account_id = ss.account_id
),
risk_scoring AS (
    SELECT
        company_name,
        industry,
        plan_type,
        contract_value,
        renewal_date,
        customer_stage,
        tracked_features,
        avg_adoption_rate_percent,
        total_events,
        total_tickets,
        open_tickets,
        high_priority_open_tickets,
        (
            CASE
                WHEN avg_adoption_rate_percent < 40 THEN 35
                WHEN avg_adoption_rate_percent < 50 THEN 25
                WHEN avg_adoption_rate_percent < 65 THEN 10
                ELSE 0
            END
            +
            CASE
                WHEN high_priority_open_tickets > 0 THEN 30
                WHEN open_tickets >= 2 THEN 20
                WHEN open_tickets = 1 THEN 10
                ELSE 0
            END
            +
            CASE
                WHEN renewal_date BETWEEN '2026-04-01' AND '2026-06-30' THEN 20
                ELSE 0
            END
            +
            CASE
                WHEN contract_value >= 100000 THEN 15
                WHEN contract_value >= 50000 THEN 10
                ELSE 5
            END
        ) AS customer_risk_score
    FROM customer_health
),
risk_labeled AS (
    SELECT
        *,
        CASE
            WHEN customer_risk_score >= 80 THEN 'Immediate Priority'
            WHEN customer_risk_score >= 60 THEN 'High Priority'
            WHEN customer_risk_score >= 40 THEN 'Medium Priority'
            ELSE 'Low Priority'
        END AS follow_up_priority
    FROM risk_scoring
)
SELECT
    company_name,
    industry,
    plan_type,
    contract_value,
    renewal_date,
    renewal_date - DATE '2026-03-01' AS days_until_renewal,
    customer_stage,
    avg_adoption_rate_percent,
    open_tickets,
    high_priority_open_tickets,
    customer_risk_score,
    follow_up_priority,
    CASE
        WHEN high_priority_open_tickets > 0 THEN 'Resolve urgent support issue before renewal'
        WHEN avg_adoption_rate_percent < 50 THEN 'Schedule adoption review before renewal'
        WHEN open_tickets > 0 THEN 'Review open support items before renewal'
        ELSE 'Prepare standard renewal check-in'
    END AS renewal_review_action
FROM risk_labeled
WHERE renewal_date BETWEEN '2026-04-01' AND '2026-06-30'
ORDER BY
    customer_risk_score DESC,
    days_until_renewal ASC,
    contract_value DESC;