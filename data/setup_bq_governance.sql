-- Cymbal Shop BigQuery Data Governance DDL
-- Works cleanly on standalone / personal Google Cloud accounts (no Organization required).
-- Placeholders __PROJECT_ID__ and __USER_EMAIL__ are replaced by scripts/bootstrap.sh.

-- 1. Row-Level Security (RLS) on raw orders:
--    Automatically hides INTERNAL_FRAUD_REVIEW rows from standard analysts and data agents.
CREATE OR REPLACE ROW ACCESS POLICY rls_hide_fraud_reviews
ON `__PROJECT_ID__.shop_raw.orders`
GRANT TO ("user:__USER_EMAIL__")
FILTER USING (region != 'INTERNAL_FRAUD_REVIEW');

-- 2. Row-Level Security (RLS) on raw customers:
CREATE OR REPLACE ROW ACCESS POLICY rls_hide_fraud_customers
ON `__PROJECT_ID__.shop_raw.customers`
GRANT TO ("user:__USER_EMAIL__")
FILTER USING (region != 'INTERNAL_FRAUD_REVIEW');

-- 3. Safe Authorized View: Masked Customer Directory
--    Masks customer emails and phone numbers in SQL so raw personal data never reaches the LLM.
CREATE OR REPLACE VIEW `__PROJECT_ID__.shop_curated.v_customers_safe`
OPTIONS (
  description = 'Safe customer directory with masked emails and phone numbers.'
) AS
SELECT
  customer_id,
  full_name,
  loyalty_tier,
  region,
  CONCAT(LEFT(email, 2), '***@', SPLIT(email, '@')[OFFSET(1)]) AS email_masked,
  CONCAT('***-***-', RIGHT(phone_number, 4)) AS phone_masked,
  account_status,
  lifetime_returns
FROM `__PROJECT_ID__.shop_raw.customers`;

-- 4. Safe Authorized View: Authorized Orders (inherits RLS from shop_raw.orders)
CREATE OR REPLACE VIEW `__PROJECT_ID__.shop_curated.v_orders_safe`
OPTIONS (
  description = 'Customer orders view excluding internal fraud reviews via Row-Level Security.'
) AS
SELECT
  order_id,
  order_date,
  customer_id,
  product_name,
  category,
  order_total_usd,
  region,
  order_status,
  return_requested,
  (order_total_usd >= 200) AS requires_manager_approval
FROM `__PROJECT_ID__.shop_raw.orders`;
