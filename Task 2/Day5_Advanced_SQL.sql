-- Query 1: CTE to summarise subscription status

WITH subscription_summary AS (
    SELECT
        subscription_status,
        COUNT(*) AS total_subscriptions,
        AVG(monthly_amount) AS average_monthly_amount
    FROM subscriptions
    GROUP BY subscription_status
)
SELECT *
FROM subscription_summary
ORDER BY total_subscriptions DESC;

-- Query 2: CTE for revenue by subscription plan

WITH plan_revenue AS (
    SELECT
        p.plan_name,
        COUNT(s.subscription_id) AS total_subscriptions,
        SUM(s.monthly_amount) AS total_monthly_revenue
    FROM plans p
    INNER JOIN subscriptions s
        ON p.plan_id = s.plan_id
    GROUP BY p.plan_name
)
SELECT *
FROM plan_revenue
ORDER BY total_monthly_revenue DESC;
-- Query 3: Calculate Monthly Recurring Revenue (MRR)

SELECT
    SUM(monthly_amount) AS monthly_recurring_revenue
FROM subscriptions
WHERE LOWER(subscription_status) = 'active';

-- Query 4: Estimate average customer lifetime in months

SELECT
    AVG(monthly_amount) AS average_monthly_revenue,
    AVG(
        EXTRACT(YEAR FROM AGE(end_date, start_date)) * 12
        + EXTRACT(MONTH FROM AGE(end_date, start_date))
    ) AS average_lifetime_months
FROM subscriptions
WHERE end_date IS NOT NULL;

-- Query 5: Calculate estimated Customer Lifetime Value

SELECT
    ROUND(
        AVG(monthly_amount) *
        AVG(
            EXTRACT(YEAR FROM AGE(end_date, start_date)) * 12
            + EXTRACT(MONTH FROM AGE(end_date, start_date))
        ),
        2
    ) AS estimated_clv
FROM subscriptions
WHERE end_date IS NOT NULL;

-- Query 6: Subscription churn analysis

SELECT
    COUNT(*) AS total_subscriptions,
    COUNT(*) FILTER (
        WHERE LOWER(subscription_status) = 'cancelled'
    ) AS cancelled_subscriptions,
    ROUND(
        COUNT(*) FILTER (
            WHERE LOWER(subscription_status) = 'cancelled'
        ) * 100.0 / COUNT(*),
        2
    ) AS churn_rate_percentage
FROM subscriptions;

-- Query 7: Churn analysis by subscription plan

SELECT
    p.plan_name,
    COUNT(s.subscription_id) AS total_subscriptions,
    COUNT(*) FILTER (
        WHERE LOWER(s.subscription_status) = 'cancelled'
    ) AS cancelled_subscriptions,
    ROUND(
        COUNT(*) FILTER (
            WHERE LOWER(s.subscription_status) = 'cancelled'
        ) * 100.0 / COUNT(s.subscription_id),
        2
    ) AS churn_rate_percentage
FROM plans p
INNER JOIN subscriptions s
    ON p.plan_id = s.plan_id
GROUP BY p.plan_name
ORDER BY churn_rate_percentage DESC;

-- Query 8: Subscription status breakdown

SELECT
    subscription_status,
    COUNT(*) AS total_subscriptions,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage_of_total
FROM subscriptions
GROUP BY subscription_status
ORDER BY total_subscriptions DESC;

-- Query 9: Revenue impact of cancelled subscriptions

SELECT
    COUNT(*) AS cancelled_subscriptions,
    SUM(monthly_amount) AS lost_monthly_revenue,
    ROUND(AVG(monthly_amount), 2) AS average_cancelled_subscription_value
FROM subscriptions
WHERE LOWER(subscription_status) = 'cancelled';

-- Query 10: Average subscription lifetime before cancellation

SELECT
    p.plan_name,
    COUNT(s.subscription_id) AS cancelled_subscriptions,
    ROUND(
        AVG(s.end_date - s.start_date),
        2
    ) AS average_days_before_cancellation
FROM subscriptions s
INNER JOIN plans p
    ON s.plan_id = p.plan_id
WHERE LOWER(s.subscription_status) = 'cancelled'
  AND s.end_date IS NOT NULL
GROUP BY p.plan_name
ORDER BY average_days_before_cancellation ASC;