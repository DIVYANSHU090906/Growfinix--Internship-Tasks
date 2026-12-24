-- Query 1: Check customer signup date range

SELECT
    MIN(signup_date) AS first_signup_date,
    MAX(signup_date) AS last_signup_date,
    COUNT(*) AS total_customers
FROM customers;

-- Query 2: Monthly customer cohort size

SELECT
    DATE_TRUNC('month', signup_date)::DATE AS cohort_month,
    COUNT(*) AS total_customers
FROM customers
GROUP BY DATE_TRUNC('month', signup_date)
ORDER BY cohort_month;

-- Query 3: Monthly cohort retention analysis

WITH customer_cohorts AS (
    SELECT
        customer_id,
        DATE_TRUNC('month', signup_date)::DATE AS cohort_month
    FROM customers
),
monthly_activity AS (
    SELECT
        cc.cohort_month,
        gs.month_start::DATE AS activity_month,
        COUNT(DISTINCT cc.customer_id) AS retained_customers
    FROM customer_cohorts cc
    CROSS JOIN LATERAL GENERATE_SERIES(
        cc.cohort_month,
        DATE_TRUNC('month', DATE '2026-09-14')::DATE,
        INTERVAL '1 month'
    ) AS gs(month_start)
    INNER JOIN subscriptions s
        ON s.customer_id = cc.customer_id
       AND s.start_date < gs.month_start + INTERVAL '1 month'
       AND (
           s.end_date IS NULL
           OR s.end_date >= gs.month_start
       )
    GROUP BY cc.cohort_month, gs.month_start
),
cohort_sizes AS (
    SELECT
        cohort_month,
        COUNT(*) AS cohort_size
    FROM customer_cohorts
    GROUP BY cohort_month
)
SELECT
    ma.cohort_month,
    ma.activity_month,
    (
        EXTRACT(YEAR FROM AGE(ma.activity_month, ma.cohort_month)) * 12
        + EXTRACT(MONTH FROM AGE(ma.activity_month, ma.cohort_month))
    ) AS months_since_signup,
    cs.cohort_size,
    ma.retained_customers,
    ROUND(
        ma.retained_customers * 100.0 / cs.cohort_size,
        2
    ) AS retention_percentage
FROM monthly_activity ma
JOIN cohort_sizes cs
    ON ma.cohort_month = cs.cohort_month
ORDER BY ma.cohort_month, ma.activity_month;

-- Query 4: Monthly subscription trend

SELECT
    DATE_TRUNC('month', start_date)::DATE AS subscription_month,
    COUNT(*) AS total_subscriptions,
    COUNT(*) FILTER (
        WHERE LOWER(subscription_status) = 'active'
    ) AS active_subscriptions,
    COUNT(*) FILTER (
        WHERE LOWER(subscription_status) = 'cancelled'
    ) AS cancelled_subscriptions
FROM subscriptions
GROUP BY DATE_TRUNC('month', start_date)
ORDER BY subscription_month;

-- Query 5: Overall customer retention summary

SELECT
    COUNT(DISTINCT c.customer_id) AS total_customers,
    COUNT(DISTINCT s.customer_id) FILTER (
        WHERE LOWER(s.subscription_status) = 'active'
    ) AS active_customers,
    COUNT(DISTINCT s.customer_id) FILTER (
        WHERE LOWER(s.subscription_status) = 'cancelled'
    ) AS cancelled_customers
FROM customers c
LEFT JOIN subscriptions s
    ON c.customer_id = s.customer_id;



-- Check actual payment status values

SELECT
    payment_status,
    COUNT(*) AS total_payments
FROM payments
GROUP BY payment_status;



-- Check payment amounts by status

SELECT
    payment_status,
    COUNT(*) AS total_payments,
    MIN(amount) AS minimum_amount,
    MAX(amount) AS maximum_amount,
    SUM(amount) AS total_amount
FROM payments
GROUP BY payment_status;

SELECT
    DATE_TRUNC('month', payment_date)::DATE AS revenue_month,
    COUNT(*) AS total_payments,
    SUM(amount) AS total_revenue,
    COUNT(*) FILTER (
        WHERE LOWER(TRIM(payment_status)) = 'success'
    ) AS successful_payments
FROM payments
GROUP BY DATE_TRUNC('month', payment_date)
ORDER BY revenue_month;

-- Query 6: Monthly revenue trend (final version)

SELECT
    DATE_TRUNC('month', payment_date)::DATE AS revenue_month,

    SUM(
        CASE
            WHEN LOWER(TRIM(payment_status)) = 'success'
            THEN amount
            ELSE 0
        END
    ) AS successful_revenue,

    COUNT(
        CASE
            WHEN LOWER(TRIM(payment_status)) = 'success'
            THEN 1
        END
    ) AS successful_payments,

    COUNT(
        CASE
            WHEN LOWER(TRIM(payment_status)) IN ('failed', 'pending')
            THEN 1
        END
    ) AS unsuccessful_payments

FROM payments
GROUP BY DATE_TRUNC('month', payment_date)
ORDER BY revenue_month;



-- Query 6: Monthly revenue trend

SELECT
    DATE_TRUNC('month', payment_date)::DATE AS revenue_month,
    SUM(CASE
        WHEN payment_status ILIKE '%success%' THEN amount
        ELSE 0
    END) AS successful_revenue,
    SUM(CASE
        WHEN payment_status ILIKE '%success%' THEN 1
        ELSE 0
    END) AS successful_payments,
    SUM(CASE
        WHEN payment_status ILIKE '%failed%'
          OR payment_status ILIKE '%pending%'
        THEN 1
        ELSE 0
    END) AS unsuccessful_payments
FROM payments
GROUP BY DATE_TRUNC('month', payment_date)
ORDER BY revenue_month;



-- Query 7: Plan Performance Analysis

-- Query 7: Plan Performance Analysis

SELECT
    p.plan_name,
    COUNT(s.subscription_id) AS total_subscriptions,
    COALESCE(SUM(s.monthly_amount), 0) AS total_monthly_revenue,
    COUNT(s.subscription_id) FILTER (
        WHERE LOWER(s.subscription_status) = 'active'
    ) AS active_subscriptions,
    COUNT(s.subscription_id) FILTER (
        WHERE LOWER(s.subscription_status) = 'cancelled'
    ) AS cancelled_subscriptions
FROM plans p
LEFT JOIN subscriptions s
    ON p.plan_id = s.plan_id
GROUP BY p.plan_name
ORDER BY total_monthly_revenue DESC;

-- Query 8: Payment Status Analysis

SELECT
    payment_status,
    COUNT(*) AS total_payments,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage
FROM payments
GROUP BY payment_status
ORDER BY total_payments DESC;