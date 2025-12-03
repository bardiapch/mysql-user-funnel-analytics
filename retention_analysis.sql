-- retention_analysis.sql
-- Retention & Cohort Analysis in MySQL


USE user_funnel_demo;

------------------------------------------------------------
-- 1) Create retention-specific tables (safe to re-run)
------------------------------------------------------------

DROP TABLE IF EXISTS user_activity_retention;
DROP TABLE IF EXISTS users_retention;

-- Users for retention/cohort analysis
CREATE TABLE users_retention (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    signup_date DATE NOT NULL,
    country VARCHAR(50),
    acquisition_channel VARCHAR(50) -- Paid Ads, Organic, Referral, etc.
);

-- User activity (logins, bets, deposits, etc.)
CREATE TABLE user_activity_retention (
    activity_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    activity_date DATE NOT NULL,
    activity_type VARCHAR(30), -- e.g. 'login', 'bet', 'deposit'
    CONSTRAINT fk_ret_user FOREIGN KEY (user_id) REFERENCES users_retention(user_id)
);

------------------------------------------------------------
-- 2) Seed sample data for cohorts and activity
------------------------------------------------------------

-- USERS (3 cohorts: Jan, Feb, Mar)
INSERT INTO users_retention (signup_date, country, acquisition_channel) VALUES
('2025-01-05', 'Canada', 'Paid Ads'),    -- 1
('2025-01-10', 'Canada', 'Organic'),     -- 2
('2025-01-15', 'USA',    'Referral'),    -- 3
('2025-02-02', 'Canada', 'Paid Ads'),    -- 4
('2025-02-06', 'Canada', 'Affiliate'),   -- 5
('2025-02-20', 'USA',    'Organic'),     -- 6
('2025-03-01', 'Canada', 'Paid Ads'),    -- 7
('2025-03-03', 'Canada', 'Organic'),     -- 8
('2025-03-10', 'Canada', 'Referral');    -- 9

-- USER ACTIVITY (logins/bets across following months)
INSERT INTO user_activity_retention (user_id, activity_date, activity_type) VALUES
-- User 1 (Jan cohort): active Jan, Feb
(1, '2025-01-06', 'login'),
(1, '2025-01-12', 'bet'),
(1, '2025-02-03', 'login'),

-- User 2 (Jan cohort): active Jan only
(2, '2025-01-11', 'login'),

-- User 3 (Jan cohort): active Jan, Mar
(3, '2025-01-16', 'login'),
(3, '2025-03-05', 'bet'),

-- User 4 (Feb cohort): active Feb, Mar
(4, '2025-02-05', 'login'),
(4, '2025-03-02', 'login'),

-- User 5 (Feb cohort): active Feb only
(5, '2025-02-07', 'login'),

-- User 6 (Feb cohort): no activity (churn immediately)

-- User 7 (Mar cohort): active Mar only
(7, '2025-03-02', 'login'),
(7, '2025-03-08', 'bet'),

-- User 8 (Mar cohort): active Mar, Apr
(8, '2025-03-03', 'login'),
(8, '2025-04-01', 'login'),

-- User 9 (Mar cohort): one activity in Mar
(9, '2025-03-10', 'login');

------------------------------------------------------------
-- 3) Cohort retention counts: M0, M1, M2
------------------------------------------------------------

WITH cohort AS (
    SELECT
        user_id,
        DATE_FORMAT(signup_date, '%Y-%m-01') AS cohort_month
    FROM users_retention
),
activity_months AS (
    SELECT
        a.user_id,
        DATE_FORMAT(a.activity_date, '%Y-%m-01') AS activity_month
    FROM user_activity_retention a
    GROUP BY a.user_id, DATE_FORMAT(a.activity_date, '%Y-%m-01')
),
joined AS (
    SELECT
        c.user_id,
        c.cohort_month,
        am.activity_month,
        TIMESTAMPDIFF(
            MONTH,
            c.cohort_month,
            am.activity_month
        ) AS month_offset
    FROM cohort c
    JOIN activity_months am ON c.user_id = am.user_id
)
SELECT
    cohort_month,
    COUNT(DISTINCT CASE WHEN month_offset = 0 THEN user_id END) AS m0_users,
    COUNT(DISTINCT CASE WHEN month_offset = 1 THEN user_id END) AS m1_retained_users,
    COUNT(DISTINCT CASE WHEN month_offset = 2 THEN user_id END) AS m2_retained_users
FROM joined
GROUP BY cohort_month
ORDER BY cohort_month;

------------------------------------------------------------
-- 4) Cohort retention rates (percentage)
------------------------------------------------------------

WITH cohort AS (
    SELECT
        user_id,
        DATE_FORMAT(signup_date, '%Y-%m-01') AS cohort_month
    FROM users_retention
),
activity_months AS (
    SELECT
        a.user_id,
        DATE_FORMAT(a.activity_date, '%Y-%m-01') AS activity_month
    FROM user_activity_retention a
    GROUP BY a.user_id, DATE_FORMAT(a.activity_date, '%Y-%m-01')
),
joined AS (
    SELECT
        c.user_id,
        c.cohort_month,
        am.activity_month,
        TIMESTAMPDIFF(
            MONTH,
            c.cohort_month,
            am.activity_month
        ) AS month_offset
    FROM cohort c
    JOIN activity_months am ON c.user_id = am.user_id
),
cohort_sizes AS (
    SELECT
        cohort_month,
        COUNT(DISTINCT user_id) AS cohort_size
    FROM cohort
    GROUP BY cohort_month
),
retention AS (
    SELECT
        cohort_month,
        COUNT(DISTINCT CASE WHEN month_offset = 0 THEN user_id END) AS m0_users,
        COUNT(DISTINCT CASE WHEN month_offset = 1 THEN user_id END) AS m1_users,
        COUNT(DISTINCT CASE WHEN month_offset = 2 THEN user_id END) AS m2_users
    FROM joined
    GROUP BY cohort_month
)
SELECT
    r.cohort_month,
    cs.cohort_size,
    r.m0_users,
    ROUND(r.m0_users * 100.0 / cs.cohort_size, 2) AS m0_retention_pct,
    r.m1_users,
    ROUND(r.m1_users * 100.0 / cs.cohort_size, 2) AS m1_retention_pct,
    r.m2_users,
    ROUND(r.m2_users * 100.0 / cs.cohort_size, 2) AS m2_retention_pct
FROM retention r
JOIN cohort_sizes cs USING (cohort_month)
ORDER BY r.cohort_month;
