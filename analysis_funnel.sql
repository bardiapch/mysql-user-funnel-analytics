USE user_funnel_demo;

-- 1) Overall funnel
WITH base AS (
    SELECT user_id FROM users
),
kyc AS (
    SELECT DISTINCT user_id
    FROM kyc_verifications
    WHERE status = 'approved'
),
deposit AS (
    SELECT DISTINCT user_id
    FROM deposits
),
bettors AS (
    SELECT DISTINCT user_id
    FROM bets
)
SELECT
    (SELECT COUNT(*) FROM base)    AS signed_up_users,
    (SELECT COUNT(*) FROM kyc)     AS kyc_approved_users,
    (SELECT COUNT(*) FROM deposit) AS depositors,
    (SELECT COUNT(*) FROM bettors) AS bettors_count;

-- 2) Funnel by acquisition channel
WITH user_base AS (
    SELECT user_id, acquisition_channel
    FROM users
),
kyc AS (
    SELECT DISTINCT user_id
    FROM kyc_verifications
    WHERE status = 'approved'
),
deposit AS (
    SELECT DISTINCT user_id
    FROM deposits
),
bettors AS (
    SELECT DISTINCT user_id
    FROM bets
)
SELECT
    ub.acquisition_channel,
    COUNT(DISTINCT ub.user_id) AS signed_up,
    COUNT(DISTINCT CASE WHEN k.user_id IS NOT NULL THEN ub.user_id END) AS kyc_approved,
    COUNT(DISTINCT CASE WHEN d.user_id IS NOT NULL THEN ub.user_id END) AS depositors,
    COUNT(DISTINCT CASE WHEN b.user_id IS NOT NULL THEN ub.user_id END) AS bettors,
    ROUND(
        COUNT(DISTINCT CASE WHEN d.user_id IS NOT NULL THEN ub.user_id END)
        * 100.0 / NULLIF(COUNT(DISTINCT ub.user_id), 0),
        2
    ) AS signup_to_deposit_conv_pct,
    ROUND(
        COUNT(DISTINCT CASE WHEN b.user_id IS NOT NULL THEN ub.user_id END)
        * 100.0 / NULLIF(COUNT(DISTINCT ub.user_id), 0),
        2
    ) AS signup_to_bet_conv_pct
FROM user_base ub
LEFT JOIN kyc k     ON ub.user_id = k.user_id
LEFT JOIN deposit d ON ub.user_id = d.user_id
LEFT JOIN bettors b ON ub.user_id = b.user_id
GROUP BY ub.acquisition_channel
ORDER BY signed_up DESC;

-- 3) Time to first deposit by acquisition channel
WITH first_deposit AS (
    SELECT
        u.user_id,
        u.acquisition_channel,
        u.signup_date,
        MIN(d.deposit_time) AS first_deposit_time
    FROM users u
    JOIN deposits d ON u.user_id = d.user_id
    GROUP BY u.user_id, u.acquisition_channel, u.signup_date
)
SELECT
    acquisition_channel,
    COUNT(*) AS depositing_users,
    ROUND(AVG(TIMESTAMPDIFF(DAY, signup_date, first_deposit_time)), 2)
        AS avg_days_to_first_deposit
FROM first_deposit
GROUP BY acquisition_channel
ORDER BY avg_days_to_first_deposit;

-- 4) High-value users by total stake
WITH stakes AS (
    SELECT
        user_id,
        SUM(stake_amount) AS total_stake
    FROM bets
    GROUP BY user_id
)
SELECT
    s.user_id,
    u.acquisition_channel,
    s.total_stake,
    RANK() OVER (ORDER BY s.total_stake DESC) AS stake_rank
FROM stakes s
JOIN users u ON u.user_id = s.user_id
ORDER BY stake_rank
LIMIT 10;
