--SELECT *
--FROM customers;

-- Query 2: Filter customers by country

--SELECT *
--FROM customers
--WHERE country = 'India';

-- Query 3: Sort customers by signup date

--SELECT *
--FROM customers
--ORDER BY signup_date DESC;

-- Query 4: Count customers by country

--SELECT
    --country,
    ---COUNT(*) AS total_customers
--FROM customers
--GROUP BY country
--ORDER BY total_customers DESC;

-- Query 5: Subscription revenue summary

--SELECT
   -- COUNT(*) AS total_subscriptions,
   -- SUM(monthly_amount) AS total_monthly_revenue,
   -- AVG(monthly_amount) AS average_monthly_amount,
   -- MAX(monthly_amount) AS highest_monthly_amount,
   -- MIN(monthly_amount) AS lowest_monthly_amount
--FROM subscriptions;

-- Query 6: Customer and subscription details

--SELECT
   -- c.customer_id,
    --c.customer_name,
    --c.country,
    --s.subscription_id,
    --s.subscription_status,
    --s.monthly_amount
--FROM customers c
--INNER JOIN subscriptions s
  --  ON c.customer_id = s.customer_id;

-- Query 7: Customer subscription plan analysis

--SELECT
  --  c.customer_name,
    --c.country,
    --p.plan_name,
    --p.monthly_price,
    --s.subscription_status,
    --s.monthly_amount
--FROM customers c
--INNER JOIN subscriptions s
  --  ON c.customer_id = s.customer_id
--INNER JOIN plans p
  --  ON s.plan_id = p.plan_id;

-- Query 8: Complete customer subscription and payment analysis

--SELECT
    --c.customer_name,
    --p.plan_name,
    --s.subscription_status,
    --s.monthly_amount,
    --pay.payment_date,
    --pay.amount AS payment_amount,
   -- pay.payment_status,
    --pay.payment_method
--FROM customers c
--INNER JOIN subscriptions s
  --  ON c.customer_id = s.customer_id
--INNER JOIN plans p
  --  ON s.plan_id = p.plan_id
--INNER JOIN payments pay
  --  ON s.subscription_id = pay.subscription_id;

-- Query 9: Active subscription analysis

--SELECT
  --  subscription_status,
    --COUNT(*) AS total_subscriptions,
    --SUM(monthly_amount) AS total_monthly_revenue
--FROM subscriptions
--WHERE subscription_status = 'active'
--GROUP BY subscription_status;

-- Query 10: Payment status analysis

SELECT
    payment_status,
    COUNT(*) AS total_payments,
    SUM(amount) AS total_payment_amount
FROM payments
GROUP BY payment_status
ORDER BY total_payments DESC;