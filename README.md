# B2B SaaS Customer Health & Product Adoption Analytics

## Project Overview

This SQL portfolio project analyzes simulated B2B SaaS customer data to identify customer health trends, product adoption patterns, support risks, and renewal risk.

The project uses PostgreSQL to connect account, support ticket, and product usage data into a practical customer health reporting workflow. The final analysis produces account-level risk scores, follow-up priorities, recommended actions, and executive-style summaries.

## Business Scenario

A SaaS company wants to better understand which customers may need attention before renewal. Customer risk may come from low product adoption, unresolved support issues, high-priority tickets, upcoming renewal dates, or high contract value.

This project uses SQL to answer questions such as:

- Which customers have the highest support risk?
- Which accounts have weak product adoption?
- Which customers should Customer Success review first?
- Which industries, plan types, or customer stages show the highest risk?
- Which upcoming renewals need proactive follow-up?

## Tools Used

- PostgreSQL
- DBeaver Community
- VS Code
- SQL

## Database Tables

### accounts

Stores customer account information, including company name, industry, plan type, contract value, renewal date, and customer stage.

### support_tickets

Stores support issue data, including issue type, priority, status, created date, and resolved date.

### product_usage

Stores product adoption data by account and feature, including active users, total users, usage month, and event volume.

## Key SQL Concepts Used

- SELECT
- WHERE
- ORDER BY
- GROUP BY
- COUNT
- SUM
- AVG
- ROUND
- CASE
- JOIN
- LEFT JOIN
- Common Table Expressions (CTEs)
- COALESCE
- ROW_NUMBER
- LIMIT

## Analysis Highlights

### Customer Support Analysis

The project analyzes support ticket volume, open tickets, high-priority open tickets, and average resolution time.

Example business question:

> Which customers have unresolved high-priority support issues?

### Product Adoption Analysis

The project calculates adoption rates using active users divided by total users.

Example business question:

> Which accounts have low product adoption and may need enablement?

### Customer Health Scoring

The project creates a customer risk score using multiple signals:

- Low product adoption
- Open support tickets
- High-priority open tickets
- Upcoming renewal date
- Contract value

### Renewal Risk Review

The final renewal review query identifies upcoming renewals and recommends actions based on customer risk signals.

Example recommended actions include:

- Escalate with Support and Customer Success
- Schedule renewal and adoption review
- Review open support backlog
- Offer product training and enablement
- Continue standard monitoring

## Final Report Queries

The final analysis includes:

- Ranked customer health report by risk score
- Top 5 highest-risk customers
- Risk summary by follow-up priority
- Risk summary by industry
- Risk summary by plan type
- Risk summary by customer stage
- Executive customer health summary
- Renewal risk review list

## What This Project Demonstrates

This project demonstrates the ability to:

- Design a relational database schema
- Create realistic sample business data
- Join customer, support, and product usage data
- Use SQL to calculate business metrics
- Build customer health and risk scoring logic
- Translate raw data into practical business recommendations
- Communicate insights for customer success, product operations, and solution consulting workflows

## Portfolio Relevance

This project is designed for roles involving solution consulting, product operations, customer success analytics, and business-facing technical analysis.

It shows how SQL can be used to connect operational data with customer health decisions, especially in a B2B SaaS environment.