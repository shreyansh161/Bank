-- MODULE 1 | 03_funnel.sql 

USE bank_marketing;
SET SESSION div_precision_increment = 10;

-- V3.0: attempt_funnel view = one row per attempt number k (1..max), gaps filled with zeros
DROP VIEW IF EXISTS attempt_funnel;
CREATE VIEW attempt_funnel AS
WITH seq AS (
  SELECT row_id AS k FROM bank_marketing WHERE row_id <= (SELECT MAX(campaign) FROM bank_marketing)
),
a AS (
  SELECT seq.k AS k, COALESCE(x.final_clients, 0) AS final_clients, COALESCE(x.deposits, 0) AS deposits
  FROM seq
  LEFT JOIN (SELECT campaign, COUNT(*) AS final_clients, SUM(y_flag) AS deposits
             FROM bank_calls GROUP BY campaign) x ON x.campaign = seq.k
),
r AS (
  SELECT k, final_clients, deposits,
         SUM(final_clients) OVER (ORDER BY k DESC) AS reached
  FROM a
)
SELECT k, final_clients, deposits, reached,
       1.0 * deposits / reached AS marginal_p,
       SUM(deposits) OVER (ORDER BY k) AS cum_deposits,
       SUM(reached)  OVER (ORDER BY k) AS cum_calls,
       SUM(deposits) OVER (ORDER BY k DESC) AS tail_deposits,
       SUM(reached)  OVER (ORDER BY k DESC) AS tail_calls,
       SUM(final_clients) OVER () AS total_clients,
       SUM(deposits) OVER () AS total_deposits,
       SUM(reached) OVER () AS total_calls
FROM r;

-- Q2.1: Overall funnel (client level and call level)
SELECT COUNT(*) AS clients_contacted,
       SUM(campaign) AS total_calls_made,
       SUM(y_flag) AS deposits,
       ROUND(100.0 * SUM(y_flag) / COUNT(*), 2) AS conversion_per_client_pct,
       ROUND(100.0 * SUM(y_flag) / SUM(campaign), 2) AS yield_per_call_pct,
       ROUND(1.0 * SUM(campaign) / SUM(y_flag), 1) AS calls_per_deposit,
       ROUND(1.0 * SUM(campaign) / COUNT(*), 2) AS avg_calls_per_client,
       SUM(CASE WHEN campaign > 1 THEN 1 ELSE 0 END) AS clients_called_more_than_once,
       ROUND(100.0 * SUM(CASE WHEN campaign > 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS repeat_contact_share_pct,
       SUM(CASE WHEN campaign > 1 THEN campaign - 1 ELSE 0 END) AS repeat_calls
FROM bank_calls;

-- Q2.2: SUCCESS BY ATTEMPT NUMBER (the core funnel table)
--   clients_reaching_k : clients who were called at least k times
--   marginal_conv_pct  : of those reaching call k, share that said yes ON call k
--   cum_conv_per_client: deposits won within the first k calls / all clients (if calling were capped at k)
SELECT k AS attempt_no, final_clients, deposits AS deposits_won_on_call_k,
       reached AS clients_reaching_k,
       ROUND(100.0 * marginal_p, 2) AS marginal_conv_pct,
       ROUND(100.0 * ABS((marginal_p + 1.9208 / reached) / (1 + 3.8416 / reached)
             - 1.96 * SQRT(marginal_p * (1 - marginal_p) / reached + 0.9604 / (reached * reached))
               / (1 + 3.8416 / reached)), 2) AS ci95_low_pct,
       ROUND(100.0 * ((marginal_p + 1.9208 / reached) / (1 + 3.8416 / reached)
             + 1.96 * SQRT(marginal_p * (1 - marginal_p) / reached + 0.9604 / (reached * reached))
               / (1 + 3.8416 / reached)), 2) AS ci95_high_pct,
       cum_deposits, cum_calls,
       ROUND(100.0 * cum_deposits / total_clients, 2) AS cum_conv_per_client_pct,
       ROUND(100.0 * cum_deposits / total_deposits, 2) AS cum_pct_of_all_deposits,
       ROUND(100.0 * cum_calls / total_calls, 2) AS cum_pct_of_all_calls
FROM attempt_funnel
ORDER BY k;

-- Q2.3: The same funnel in readable attempt bands
SELECT CASE WHEN k <= 5 THEN CONCAT('call ', k) WHEN k <= 10 THEN 'calls 6-10'
            WHEN k <= 20 THEN 'calls 11-20' ELSE 'calls 21+' END AS attempt_band,
       SUM(deposits) AS deposits_won, SUM(reached) AS calls_made,
       ROUND(100.0 * SUM(deposits) / SUM(reached), 2) AS yield_per_call_pct,
       ROUND(1.0 * SUM(reached) / NULLIF(SUM(deposits), 0), 1) AS calls_per_deposit
FROM attempt_funnel
GROUP BY CASE WHEN k <= 5 THEN CONCAT('call ', k) WHEN k <= 10 THEN 'calls 6-10'
              WHEN k <= 20 THEN 'calls 11-20' ELSE 'calls 21+' END
ORDER BY MIN(k);

-- Q2.4: Conversion by PREVIOUS OUTCOME, with CI and a cumulative gain curve (window functions)
WITH s AS (
  SELECT poutcome, COUNT(*) AS clients, SUM(campaign) AS calls, SUM(y_flag) AS deposits,
         1.0 * SUM(y_flag) / COUNT(*) AS p
  FROM bank_calls GROUP BY poutcome
)
SELECT poutcome, clients, calls, deposits,
       ROUND(100.0 * p, 2) AS conversion_pct,
       ROUND(100.0 * ((p + 1.9208 / clients) / (1 + 3.8416 / clients)
             - 1.96 * SQRT(p * (1 - p) / clients + 0.9604 / (clients * clients)) / (1 + 3.8416 / clients)), 2) AS ci95_low_pct,
       ROUND(100.0 * ((p + 1.9208 / clients) / (1 + 3.8416 / clients)
             + 1.96 * SQRT(p * (1 - p) / clients + 0.9604 / (clients * clients)) / (1 + 3.8416 / clients)), 2) AS ci95_high_pct,
       ROUND(1.0 * calls / deposits, 1) AS calls_per_deposit,
       ROUND(100.0 * SUM(clients) OVER (ORDER BY p DESC) / SUM(clients) OVER (), 2) AS cum_pct_of_clients,
       ROUND(100.0 * SUM(deposits) OVER (ORDER BY p DESC) / SUM(deposits) OVER (), 2) AS cum_pct_of_deposits
FROM s
ORDER BY p DESC;

-- Q2.5: Conversion by CONTACT TYPE, with CI and call efficiency
WITH s AS (
  SELECT contact, COUNT(*) AS clients, SUM(campaign) AS calls, SUM(y_flag) AS deposits,
         1.0 * SUM(y_flag) / COUNT(*) AS p
  FROM bank_calls GROUP BY contact
)
SELECT contact, clients, calls, deposits, ROUND(100.0 * p, 2) AS conversion_pct,
       ROUND(100.0 * ((p + 1.9208 / clients) / (1 + 3.8416 / clients)
             - 1.96 * SQRT(p * (1 - p) / clients + 0.9604 / (clients * clients)) / (1 + 3.8416 / clients)), 2) AS ci95_low_pct,
       ROUND(100.0 * ((p + 1.9208 / clients) / (1 + 3.8416 / clients)
             + 1.96 * SQRT(p * (1 - p) / clients + 0.9604 / (clients * clients)) / (1 + 3.8416 / clients)), 2) AS ci95_high_pct,
       ROUND(100.0 * deposits / calls, 2) AS yield_per_call_pct,
       ROUND(1.0 * calls / deposits, 1) AS calls_per_deposit
FROM s
ORDER BY p DESC;

-- Q2.6: Contact type WITHIN each inferred year (checks whether the telephone gap is just a timing effect)
SELECT contact_year, contact, COUNT(*) AS clients, SUM(y_flag) AS deposits,
       ROUND(100.0 * SUM(y_flag) / COUNT(*), 2) AS conversion_pct,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY contact_year), 2) AS share_of_year_pct
FROM bank_calls
GROUP BY contact_year, contact
ORDER BY contact_year, contact;

-- Q2.7: Conversion by CALENDAR MONTH with running (cumulative) totals
WITH s AS (
  SELECT month, month_num, COUNT(*) AS clients, SUM(campaign) AS calls, SUM(y_flag) AS deposits,
         1.0 * SUM(y_flag) / COUNT(*) AS p
  FROM bank_calls GROUP BY month, month_num
)
SELECT month, clients, calls, deposits, ROUND(100.0 * p, 2) AS conversion_pct,
       ROUND(100.0 * ((p + 1.9208 / clients) / (1 + 3.8416 / clients)
             - 1.96 * SQRT(p * (1 - p) / clients + 0.9604 / (clients * clients)) / (1 + 3.8416 / clients)), 2) AS ci95_low_pct,
       ROUND(100.0 * ((p + 1.9208 / clients) / (1 + 3.8416 / clients)
             + 1.96 * SQRT(p * (1 - p) / clients + 0.9604 / (clients * clients)) / (1 + 3.8416 / clients)), 2) AS ci95_high_pct,
       ROUND(100.0 * deposits / calls, 2) AS yield_per_call_pct,
       SUM(clients) OVER (ORDER BY month_num) AS running_clients,
       SUM(deposits) OVER (ORDER BY month_num) AS running_deposits,
       ROUND(100.0 * SUM(deposits) OVER (ORDER BY month_num) / SUM(clients) OVER (ORDER BY month_num), 2) AS running_conversion_pct
FROM s
ORDER BY month_num;

-- Q2.8: Conversion over TIME (inferred year-month): running conversion and change versus previous year_mon
WITH s AS (
  SELECT year_mon, COUNT(*) AS clients, SUM(campaign) AS calls, SUM(y_flag) AS deposits,
         100.0 * SUM(y_flag) / COUNT(*) AS conv
  FROM bank_calls GROUP BY year_mon
)
SELECT year_mon, clients, calls, deposits, ROUND(conv, 2) AS conversion_pct,
       ROUND(conv - LAG(conv) OVER (ORDER BY year_mon), 2) AS change_vs_prev_period_pts,
       SUM(clients) OVER (ORDER BY year_mon) AS running_clients,
       SUM(deposits) OVER (ORDER BY year_mon) AS running_deposits,
       ROUND(100.0 * SUM(deposits) OVER (ORDER BY year_mon) / SUM(clients) OVER (ORDER BY year_mon), 2) AS running_conversion_pct,
       ROUND(100.0 * calls / SUM(calls) OVER (), 2) AS share_of_all_calls_pct,
       ROUND(100.0 * deposits / SUM(deposits) OVER (), 2) AS share_of_all_deposits_pct
FROM s
ORDER BY year_mon;

-- Q2.9: Attempt funnel WITHIN segments: marginal conversion on call k by previous outcome (calls 1-8)
WITH a AS (
  SELECT poutcome, campaign AS k, COUNT(*) AS final_clients, SUM(y_flag) AS deposits
  FROM bank_calls GROUP BY poutcome, campaign
),
r AS (
  SELECT poutcome, k, final_clients, deposits,
         SUM(final_clients) OVER (PARTITION BY poutcome ORDER BY k DESC) AS reached
  FROM a
)
SELECT poutcome, k AS attempt_no, reached AS clients_reaching_k, deposits AS deposits_won_on_call_k,
       ROUND(100.0 * deposits / reached, 2) AS marginal_conv_pct
FROM r
WHERE k <= 8
ORDER BY poutcome, k;

-- Q2.10: Attempt funnel WITHIN contact type (calls 1-8)
WITH a AS (
  SELECT contact, campaign AS k, COUNT(*) AS final_clients, SUM(y_flag) AS deposits
  FROM bank_calls GROUP BY contact, campaign
),
r AS (
  SELECT contact, k, final_clients, deposits,
         SUM(final_clients) OVER (PARTITION BY contact ORDER BY k DESC) AS reached
  FROM a
)
SELECT contact, k AS attempt_no, reached AS clients_reaching_k, deposits AS deposits_won_on_call_k,
       ROUND(100.0 * deposits / reached, 2) AS marginal_conv_pct
FROM r
WHERE k <= 8
ORDER BY contact, k;

-- Q2.11: Conversion by inferred YEAR (call volume fell sharply while conversion rose: a regime change to remember later)
SELECT contact_year, COUNT(*) AS clients, SUM(campaign) AS calls, SUM(y_flag) AS deposits,
       ROUND(100.0 * SUM(y_flag) / COUNT(*), 2) AS conversion_pct,
       ROUND(100.0 * SUM(y_flag) / SUM(campaign), 2) AS yield_per_call_pct,
       ROUND(1.0 * SUM(campaign) / COUNT(*), 2) AS avg_calls_per_client
FROM bank_calls
GROUP BY contact_year
ORDER BY contact_year;



