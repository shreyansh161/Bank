-- MODULE 1 | 02_profiling.sql  
-- Goal: profile every field, the "unknown" values and the meaning of pdays = 999.

USE bank_marketing;
SET SESSION div_precision_increment = 10;

-- Q1.1: Table size, target balance and duplicate rows
SELECT COUNT(*) AS total_rows,
       SUM(y_flag) AS deposits_yes,
       ROUND(100.0 * SUM(y_flag) / COUNT(*), 2) AS yes_rate_pct,
       MIN(row_id) AS first_row_id, MAX(row_id) AS last_row_id
FROM bank_calls;

-- Q1.2: Exact duplicate rows (all 21 source columns identical, row_id ignored)
SELECT COUNT(*) AS duplicate_groups, COALESCE(SUM(cnt - 1), 0) AS extra_duplicate_rows
FROM (
  SELECT age, job, marital, education, credit_default, housing, loan, contact, month, day_of_week,
         duration, campaign, pdays, previous, poutcome, emp_var_rate, cons_price_idx,
         cons_conf_idx, euribor3m, nr_employed, y, COUNT(*) AS cnt
  FROM bank_marketing
  GROUP BY age, job, marital, education, credit_default, housing, loan, contact, month, day_of_week,
           duration, campaign, pdays, previous, poutcome, emp_var_rate, cons_price_idx,
           cons_conf_idx, euribor3m, nr_employed, y
  HAVING COUNT(*) > 1
) d;

-- Q1.3: NULL / blank check on every column (the file has no NULLs: missing data is coded 'unknown')
SELECT 'age' AS field, SUM(CASE WHEN age IS NULL THEN 1 ELSE 0 END) AS null_rows FROM bank_marketing
UNION ALL SELECT 'job', SUM(CASE WHEN job IS NULL OR job = '' THEN 1 ELSE 0 END) FROM bank_marketing
UNION ALL SELECT 'marital', SUM(CASE WHEN marital IS NULL OR marital = '' THEN 1 ELSE 0 END) FROM bank_marketing
UNION ALL SELECT 'education', SUM(CASE WHEN education IS NULL OR education = '' THEN 1 ELSE 0 END) FROM bank_marketing
UNION ALL SELECT 'credit_default', SUM(CASE WHEN credit_default IS NULL OR credit_default = '' THEN 1 ELSE 0 END) FROM bank_marketing
UNION ALL SELECT 'housing', SUM(CASE WHEN housing IS NULL OR housing = '' THEN 1 ELSE 0 END) FROM bank_marketing
UNION ALL SELECT 'loan', SUM(CASE WHEN loan IS NULL OR loan = '' THEN 1 ELSE 0 END) FROM bank_marketing
UNION ALL SELECT 'contact', SUM(CASE WHEN contact IS NULL OR contact = '' THEN 1 ELSE 0 END) FROM bank_marketing
UNION ALL SELECT 'month', SUM(CASE WHEN month IS NULL OR month = '' THEN 1 ELSE 0 END) FROM bank_marketing
UNION ALL SELECT 'day_of_week', SUM(CASE WHEN day_of_week IS NULL OR day_of_week = '' THEN 1 ELSE 0 END) FROM bank_marketing
UNION ALL SELECT 'duration', SUM(CASE WHEN duration IS NULL THEN 1 ELSE 0 END) FROM bank_marketing
UNION ALL SELECT 'campaign', SUM(CASE WHEN campaign IS NULL THEN 1 ELSE 0 END) FROM bank_marketing
UNION ALL SELECT 'pdays', SUM(CASE WHEN pdays IS NULL THEN 1 ELSE 0 END) FROM bank_marketing
UNION ALL SELECT 'previous', SUM(CASE WHEN previous IS NULL THEN 1 ELSE 0 END) FROM bank_marketing
UNION ALL SELECT 'poutcome', SUM(CASE WHEN poutcome IS NULL OR poutcome = '' THEN 1 ELSE 0 END) FROM bank_marketing
UNION ALL SELECT 'emp_var_rate', SUM(CASE WHEN emp_var_rate IS NULL THEN 1 ELSE 0 END) FROM bank_marketing
UNION ALL SELECT 'cons_price_idx', SUM(CASE WHEN cons_price_idx IS NULL THEN 1 ELSE 0 END) FROM bank_marketing
UNION ALL SELECT 'cons_conf_idx', SUM(CASE WHEN cons_conf_idx IS NULL THEN 1 ELSE 0 END) FROM bank_marketing
UNION ALL SELECT 'euribor3m', SUM(CASE WHEN euribor3m IS NULL THEN 1 ELSE 0 END) FROM bank_marketing
UNION ALL SELECT 'nr_employed', SUM(CASE WHEN nr_employed IS NULL THEN 1 ELSE 0 END) FROM bank_marketing
UNION ALL SELECT 'y', SUM(CASE WHEN y IS NULL OR y = '' THEN 1 ELSE 0 END) FROM bank_marketing;

-- Q1.4: Numeric profile with quartiles (nearest-rank percentiles built with ROW_NUMBER)
WITH long_vals AS (
  SELECT 'age' AS field, age AS v FROM bank_marketing
  UNION ALL SELECT 'duration', duration FROM bank_marketing
  UNION ALL SELECT 'campaign', campaign FROM bank_marketing
  UNION ALL SELECT 'previous', previous FROM bank_marketing
  UNION ALL SELECT 'pdays (excl. 999)', pdays FROM bank_marketing WHERE pdays <> 999
),
ranked AS (
  SELECT field, v,
         ROW_NUMBER() OVER (PARTITION BY field ORDER BY v) AS rn,
         COUNT(*) OVER (PARTITION BY field) AS n
  FROM long_vals
)
SELECT field, MAX(n) AS n_rows, MIN(v) AS min_v,
       MIN(CASE WHEN rn >= FLOOR(0.25 * (n - 1)) + 1 THEN v END) AS p25,
       MIN(CASE WHEN rn >= FLOOR(0.50 * (n - 1)) + 1 THEN v END) AS median,
       MIN(CASE WHEN rn >= FLOOR(0.75 * (n - 1)) + 1 THEN v END) AS p75,
       MIN(CASE WHEN rn >= FLOOR(0.95 * (n - 1)) + 1 THEN v END) AS p95,
       MAX(v) AS max_v, ROUND(AVG(v), 2) AS mean_v
FROM ranked
GROUP BY field
ORDER BY field;

-- Q1.5: Economic context fields (quarterly/monthly/daily national indicators, not client attributes)
SELECT 'emp_var_rate' AS field, COUNT(DISTINCT emp_var_rate) AS distinct_values, MIN(emp_var_rate) AS min_v, MAX(emp_var_rate) AS max_v, ROUND(AVG(emp_var_rate), 3) AS mean_v FROM bank_marketing
UNION ALL SELECT 'cons_price_idx', COUNT(DISTINCT cons_price_idx), MIN(cons_price_idx), MAX(cons_price_idx), ROUND(AVG(cons_price_idx), 3) FROM bank_marketing
UNION ALL SELECT 'cons_conf_idx', COUNT(DISTINCT cons_conf_idx), MIN(cons_conf_idx), MAX(cons_conf_idx), ROUND(AVG(cons_conf_idx), 3) FROM bank_marketing
UNION ALL SELECT 'euribor3m', COUNT(DISTINCT euribor3m), MIN(euribor3m), MAX(euribor3m), ROUND(AVG(euribor3m), 3) FROM bank_marketing
UNION ALL SELECT 'nr_employed', COUNT(DISTINCT nr_employed), MIN(nr_employed), MAX(nr_employed), ROUND(AVG(nr_employed), 3) FROM bank_marketing;

-- Q1.6: Every categorical field: distinct values, share and conversion for each value
WITH cat AS (
  SELECT 'job' AS field, job AS val, y_flag FROM bank_calls
  UNION ALL SELECT 'marital', marital, y_flag FROM bank_calls
  UNION ALL SELECT 'education', education, y_flag FROM bank_calls
  UNION ALL SELECT 'credit_default', credit_default, y_flag FROM bank_calls
  UNION ALL SELECT 'housing', housing, y_flag FROM bank_calls
  UNION ALL SELECT 'loan', loan, y_flag FROM bank_calls
  UNION ALL SELECT 'contact', contact, y_flag FROM bank_calls
  UNION ALL SELECT 'month', month, y_flag FROM bank_calls
  UNION ALL SELECT 'day_of_week', day_of_week, y_flag FROM bank_calls
  UNION ALL SELECT 'poutcome', poutcome, y_flag FROM bank_calls
  UNION ALL SELECT 'y', y, y_flag FROM bank_calls
)
SELECT field, val, COUNT(*) AS n_rows,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY field), 2) AS pct_of_field,
       SUM(y_flag) AS deposits, ROUND(100.0 * SUM(y_flag) / COUNT(*), 2) AS conversion_pct
FROM cat
GROUP BY field, val
ORDER BY field, n_rows DESC;

-- Q1.7: "unknown" values: how much, and does unknown behave differently from known?
WITH cat AS (
  SELECT 'job' AS field, job AS val, y_flag FROM bank_calls
  UNION ALL SELECT 'marital', marital, y_flag FROM bank_calls
  UNION ALL SELECT 'education', education, y_flag FROM bank_calls
  UNION ALL SELECT 'credit_default', credit_default, y_flag FROM bank_calls
  UNION ALL SELECT 'housing', housing, y_flag FROM bank_calls
  UNION ALL SELECT 'loan', loan, y_flag FROM bank_calls
)
SELECT field,
       SUM(CASE WHEN val = 'unknown' THEN 1 ELSE 0 END) AS unknown_rows,
       ROUND(100.0 * SUM(CASE WHEN val = 'unknown' THEN 1 ELSE 0 END) / COUNT(*), 2) AS unknown_pct,
       ROUND(100.0 * SUM(CASE WHEN val = 'unknown' THEN y_flag ELSE 0 END)
             / SUM(CASE WHEN val = 'unknown' THEN 1 ELSE 0 END), 2) AS conv_when_unknown_pct,
       ROUND(100.0 * SUM(CASE WHEN val <> 'unknown' THEN y_flag ELSE 0 END)
             / SUM(CASE WHEN val <> 'unknown' THEN 1 ELSE 0 END), 2) AS conv_when_known_pct
FROM cat
GROUP BY field
ORDER BY unknown_rows DESC;

-- Q1.8: How many 'unknown' fields does each row have? (are the gaps clustered in the same rows?)
SELECT unknown_fields, COUNT(*) AS n_rows, ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_rows,
       ROUND(100.0 * SUM(y_flag) / COUNT(*), 2) AS conversion_pct
FROM (
  SELECT y_flag,
         (CASE WHEN job = 'unknown' THEN 1 ELSE 0 END + CASE WHEN marital = 'unknown' THEN 1 ELSE 0 END
        + CASE WHEN education = 'unknown' THEN 1 ELSE 0 END + CASE WHEN credit_default = 'unknown' THEN 1 ELSE 0 END
        + CASE WHEN housing = 'unknown' THEN 1 ELSE 0 END + CASE WHEN loan = 'unknown' THEN 1 ELSE 0 END) AS unknown_fields
  FROM bank_calls
) x
GROUP BY unknown_fields
ORDER BY unknown_fields;

-- Q1.9: housing and loan: are they unknown for exactly the same clients?
SELECT SUM(CASE WHEN housing = 'unknown' AND loan = 'unknown' THEN 1 ELSE 0 END) AS both_unknown,
       SUM(CASE WHEN housing = 'unknown' AND loan <> 'unknown' THEN 1 ELSE 0 END) AS only_housing_unknown,
       SUM(CASE WHEN housing <> 'unknown' AND loan = 'unknown' THEN 1 ELSE 0 END) AS only_loan_unknown
FROM bank_calls;

-- Q1.10: What does pdays = 999 mean? Cross it with previous and poutcome
SELECT CASE WHEN pdays = 999 THEN 'pdays=999' ELSE 'pdays<999' END AS pdays_group,
       CASE WHEN previous > 0 THEN 'previous>0' ELSE 'previous=0' END AS earlier_contacts,
       poutcome, COUNT(*) AS n_rows, SUM(y_flag) AS deposits,
       ROUND(100.0 * SUM(y_flag) / COUNT(*), 2) AS conversion_pct
FROM bank_calls
GROUP BY CASE WHEN pdays = 999 THEN 'pdays=999' ELSE 'pdays<999' END,
         CASE WHEN previous > 0 THEN 'previous>0' ELSE 'previous=0' END, poutcome
ORDER BY pdays_group, earlier_contacts, poutcome;

-- Q1.11: Rule checks that define the meaning of 999 (each violation count should be read with the note)
SELECT 'pdays<999 but previous=0 (should be impossible)' AS rule_check,
       SUM(CASE WHEN pdays < 999 AND previous = 0 THEN 1 ELSE 0 END) AS rows_found FROM bank_calls
UNION ALL SELECT 'poutcome=success but pdays=999', SUM(CASE WHEN poutcome = 'success' AND pdays = 999 THEN 1 ELSE 0 END) FROM bank_calls
UNION ALL SELECT 'previous>0 but pdays=999 (999 is NOT only never contacted)', SUM(CASE WHEN previous > 0 AND pdays = 999 THEN 1 ELSE 0 END) FROM bank_calls
UNION ALL SELECT 'poutcome=nonexistent but previous>0', SUM(CASE WHEN poutcome = 'nonexistent' AND previous > 0 THEN 1 ELSE 0 END) FROM bank_calls
UNION ALL SELECT 'poutcome<>nonexistent but previous=0', SUM(CASE WHEN poutcome <> 'nonexistent' AND previous = 0 THEN 1 ELSE 0 END) FROM bank_calls
UNION ALL SELECT 'campaign < 1', SUM(CASE WHEN campaign < 1 THEN 1 ELSE 0 END) FROM bank_calls
UNION ALL SELECT 'age outside 17-98', SUM(CASE WHEN age < 17 OR age > 98 THEN 1 ELSE 0 END) FROM bank_calls
UNION ALL SELECT 'duration = 0', SUM(CASE WHEN duration = 0 THEN 1 ELSE 0 END) FROM bank_calls
UNION ALL SELECT 'duration = 0 and y = yes', SUM(CASE WHEN duration = 0 AND y = 'yes' THEN 1 ELSE 0 END) FROM bank_calls;

-- Q1.12: Recency of previous contact (pdays <> 999 only): bands and conversion
SELECT CASE WHEN pdays <= 3 THEN '1) 0-3 days' WHEN pdays <= 6 THEN '2) 4-6 days'
            WHEN pdays <= 10 THEN '3) 7-10 days' WHEN pdays <= 15 THEN '4) 11-15 days'
            ELSE '5) 16+ days' END AS days_since_previous_contact,
       COUNT(*) AS n_rows, SUM(y_flag) AS deposits, ROUND(100.0 * SUM(y_flag) / COUNT(*), 2) AS conversion_pct
FROM bank_calls
WHERE pdays <> 999
GROUP BY CASE WHEN pdays <= 3 THEN '1) 0-3 days' WHEN pdays <= 6 THEN '2) 4-6 days'
              WHEN pdays <= 10 THEN '3) 7-10 days' WHEN pdays <= 15 THEN '4) 11-15 days'
              ELSE '5) 16+ days' END
ORDER BY days_since_previous_contact;

-- Q1.13: Inferred calendar: rows per inferred year (first/last year_mon should be 2008-05 and 2010-11)
SELECT contact_year, MIN(year_mon) AS first_year_mon, MAX(year_mon) AS last_year_mon,
       MIN(row_id) AS first_row_id, MAX(row_id) AS last_row_id, COUNT(*) AS n_rows
FROM bank_calls
GROUP BY contact_year
ORDER BY contact_year;

-- Q1.14: Volume and conversion by inferred year-month (shows the file is NOT one campaign month per year)
SELECT year_mon, COUNT(*) AS n_rows, SUM(y_flag) AS deposits, ROUND(100.0 * SUM(y_flag) / COUNT(*), 2) AS conversion_pct
FROM bank_calls
GROUP BY year_mon
ORDER BY year_mon;

-- Q1.15: Call duration is a post-call field (leakage). Profile only, never used for targeting
SELECT y, COUNT(*) AS n_rows, ROUND(AVG(duration), 1) AS avg_duration_sec,
       MIN(duration) AS min_duration, MAX(duration) AS max_duration
FROM bank_calls
GROUP BY y;


