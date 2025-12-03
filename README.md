# MySQL User Funnel & Conversion Analysis (FanDuel-Style)

This mini-project simulates an **online gaming / casino platform** and analyzes the user funnel from:

`Signup → KYC Approval → First Deposit → First Bet`

It is designed to showcase my **SQL skills for a Data Analyst role**, especially in a product and gaming analytics context (e.g., companies like FanDuel).

---

## 🎯 Objectives

- Practice real-world SQL on a structured dataset
- Analyze a user funnel and acquisition channels
- Work with KYC, deposits, and betting activity
- Use aggregations, CTEs, and window functions in MySQL

---

## 🧱 Database Structure (MySQL)

The schema is defined in `schema_mysql.sql` and contains four tables:

### `users`
- `user_id` (PK)
- `signup_date`
- `country`
- `acquisition_channel` (Paid Ads, Organic, Referral, Affiliate)

### `kyc_verifications`
- `kyc_id` (PK)
- `user_id` (FK → users)
- `verified_at`
- `status` (approved, rejected, pending)

### `deposits`
- `deposit_id` (PK)
- `user_id` (FK → users)
- `amount`
- `deposit_time`
- `payment_method`

### `bets`
- `bet_id` (PK)
- `user_id` (FK → users)
- `bet_time`
- `stake_amount`
- `game_type` (Casino, Sportsbook, etc.)

All data in `seed_mysql.sql` is **synthetic**, created purely for learning and demonstration.

---

## 🔍 Analyses Included (`analysis_funnel.sql`)

1. **Overall Funnel Metrics**

   How many users:
   - Signed up  
   - Were KYC-approved  
   - Made at least one deposit  
   - Placed at least one bet  

2. **Funnel by Acquisition Channel**

   For each `acquisition_channel`:
   - Users signed up  
   - Users KYC-approved  
   - Users who deposited  
   - Users who bet  
   - Conversion % from signup → deposit  
   - Conversion % from signup → bet  

3. **Time to First Deposit**

   For users who deposited:
   - Average days between signup and first deposit  
   - Grouped by acquisition channel  

4. **High-Value Users (Total Stake)**

   - Sum of stake amount per user  
   - Rank users by total stake using a window function  
   - Identify the top bettors and their acquisition channels  

---

## 🛠 Tech & Skills Demonstrated

- **SQL (MySQL)**  
  - `JOIN`, `LEFT JOIN`  
  - `GROUP BY`, `CASE WHEN`  
  - CTEs (`WITH` clauses)  
  - Window functions (`RANK() OVER (...)`)  
  - Date/time functions (`TIMESTAMPDIFF`, `MIN`, `AVG`)

- **Analytics Concepts**  
  - User funnel analysis  
  - Acquisition channel performance  
  - Conversion rates  
  - Time-to-event metrics (time to first deposit)  
  - High-value user identification  

---

## ▶ How to Run

1. Open **MySQL Workbench** (or any MySQL client).
2. Run the schema file:

   ```sql
   SOURCE schema_mysql.sql;

--------------------------------------------------------------------

📘 Retention & Cohort Analysis (MySQL)

This project expands the analytics environment inside the user_funnel_demo database by introducing retention and cohort-based performance analysis. It simulates how gaming or subscription-based companies measure user engagement over time to understand activation, churn, and long-term value.

🎯 Objective

To analyze how different user cohorts (grouped by signup month) behave over time and measure retention rates across Month 0, Month 1, and Month 2.

🧱 Dataset Overview

Two new tables are created and stored in retention_analysis.sql:

1. users_retention

Contains signup data for each user:

user_id

signup_date

country

acquisition_channel

2. user_activity_retention

Logs monthly activity events (logins, bets, deposits, etc.):

activity_id

user_id

activity_date

activity_type

The dataset includes 3 cohorts:

January 2025

February 2025

March 2025

Each cohort has varied patterns of engagement, churn, and return behaviors.
