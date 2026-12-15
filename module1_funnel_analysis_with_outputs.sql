-- ==========================================================================
-- MODULE 1 SUBMISSION: Bank Telemarketing Funnel Analytics
-- Data Profiling & Funnel in SQL | every query is followed by its output
-- Outputs below were produced by running these exact queries on MySQL 8.3.0 (bank-additional-full.csv, 41,188 rows)
-- ==========================================================================

-- ##### FILE: create_view.sql #####

USE bank_marketing;
DROP VIEW IF EXISTS bank_calls;
-- (statement executed)

CREATE VIEW bank_calls AS
WITH m AS (
  SELECT b.*,
         CASE month WHEN 'jan' THEN 1 WHEN 'feb' THEN 2 WHEN 'mar' THEN 3 WHEN 'apr' THEN 4
                    WHEN 'may' THEN 5 WHEN 'jun' THEN 6 WHEN 'jul' THEN 7 WHEN 'aug' THEN 8
                    WHEN 'sep' THEN 9 WHEN 'oct' THEN 10 WHEN 'nov' THEN 11 WHEN 'dec' THEN 12 END AS month_num
  FROM bank_marketing b
),
t AS (
  SELECT m.*,
         CASE WHEN month_num < LAG(month_num) OVER (ORDER BY row_id) THEN 1 ELSE 0 END AS new_year_flag
  FROM m
),
u AS (
  SELECT t.*, 2008 + SUM(new_year_flag) OVER (ORDER BY row_id) AS contact_year
  FROM t
)
SELECT u.*,
       CASE WHEN y = 'yes' THEN 1 ELSE 0 END AS y_flag,
       CASE WHEN month_num < 10 THEN CONCAT(contact_year, '-0', month_num)
            ELSE CONCAT(contact_year, '-', month_num) END AS year_mon
FROM u;
-- (statement executed)


-- ##### FILE: profiling.sql #####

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
-- OUTPUT Q1.1 (1 rows):
-- total_rows | deposits_yes | yes_rate_pct | first_row_id | last_row_id
-- -----------+--------------+--------------+--------------+------------
-- 41188      | 4640         | 11.27        | 1            | 41188      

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
-- OUTPUT Q1.2 (1 rows):
-- duplicate_groups | extra_duplicate_rows
-- -----------------+---------------------
-- 12               | 12                  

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
-- OUTPUT Q1.3 (21 rows):
-- field          | null_rows
-- ---------------+----------
-- age            | 0        
-- job            | 0        
-- marital        | 0        
-- education      | 0        
-- credit_default | 0        
-- housing        | 0        
-- loan           | 0        
-- contact        | 0        
-- month          | 0        
-- day_of_week    | 0        
-- duration       | 0        
-- campaign       | 0        
-- pdays          | 0        
-- previous       | 0        
-- poutcome       | 0        
-- emp_var_rate   | 0        
-- cons_price_idx | 0        
-- cons_conf_idx  | 0        
-- euribor3m      | 0        
-- nr_employed    | 0        
-- y              | 0        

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
-- OUTPUT Q1.4 (5 rows):
-- field             | n_rows | min_v | p25 | median | p75 | p95 | max_v | mean_v
-- ------------------+--------+-------+-----+--------+-----+-----+-------+-------
-- age               | 41188  | 17    | 32  | 38     | 47  | 58  | 98    | 40.02 
-- campaign          | 41188  | 1     | 1   | 2      | 3   | 7   | 56    | 2.57  
-- duration          | 41188  | 0     | 102 | 180    | 319 | 752 | 4918  | 258.29
-- pdays (excl. 999) | 1515   | 0     | 3   | 6      | 7   | 14  | 27    | 6.01  
-- previous          | 41188  | 0     | 0   | 0      | 0   | 1   | 7     | 0.17  

-- Q1.5: Economic context fields (quarterly/monthly/daily national indicators, not client attributes)
SELECT 'emp_var_rate' AS field, COUNT(DISTINCT emp_var_rate) AS distinct_values, MIN(emp_var_rate) AS min_v, MAX(emp_var_rate) AS max_v, ROUND(AVG(emp_var_rate), 3) AS mean_v FROM bank_marketing
UNION ALL SELECT 'cons_price_idx', COUNT(DISTINCT cons_price_idx), MIN(cons_price_idx), MAX(cons_price_idx), ROUND(AVG(cons_price_idx), 3) FROM bank_marketing
UNION ALL SELECT 'cons_conf_idx', COUNT(DISTINCT cons_conf_idx), MIN(cons_conf_idx), MAX(cons_conf_idx), ROUND(AVG(cons_conf_idx), 3) FROM bank_marketing
UNION ALL SELECT 'euribor3m', COUNT(DISTINCT euribor3m), MIN(euribor3m), MAX(euribor3m), ROUND(AVG(euribor3m), 3) FROM bank_marketing
UNION ALL SELECT 'nr_employed', COUNT(DISTINCT nr_employed), MIN(nr_employed), MAX(nr_employed), ROUND(AVG(nr_employed), 3) FROM bank_marketing;
-- OUTPUT Q1.5 (5 rows):
-- field          | distinct_values | min_v  | max_v  | mean_v  
-- ---------------+-----------------+--------+--------+---------
-- emp_var_rate   | 10              | -3.4   | 1.4    | 0.082   
-- cons_price_idx | 26              | 92.201 | 94.767 | 93.576  
-- cons_conf_idx  | 26              | -50.8  | -26.9  | -40.503 
-- euribor3m      | 316             | 0.634  | 5.045  | 3.621   
-- nr_employed    | 11              | 4963.6 | 5228.1 | 5167.036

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
-- OUTPUT Q1.6 (55 rows):
-- field          | val                 | n_rows | pct_of_field | deposits | conversion_pct
-- ---------------+---------------------+--------+--------------+----------+---------------
-- contact        | cellular            | 26144  | 63.47        | 3853     | 14.74         
-- contact        | telephone           | 15044  | 36.53        | 787      | 5.23          
-- credit_default | no                  | 32588  | 79.12        | 4197     | 12.88         
-- credit_default | unknown             | 8597   | 20.87        | 443      | 5.15          
-- credit_default | yes                 | 3      | 0.01         | 0        | 0             
-- day_of_week    | thu                 | 8623   | 20.94        | 1045     | 12.12         
-- day_of_week    | mon                 | 8514   | 20.67        | 847      | 9.95          
-- day_of_week    | wed                 | 8134   | 19.75        | 949      | 11.67         
-- day_of_week    | tue                 | 8090   | 19.64        | 953      | 11.78         
-- day_of_week    | fri                 | 7827   | 19           | 846      | 10.81         
-- education      | university.degree   | 12168  | 29.54        | 1670     | 13.72         
-- education      | high.school         | 9515   | 23.1         | 1031     | 10.84         
-- education      | basic.9y            | 6045   | 14.68        | 473      | 7.82          
-- education      | professional.course | 5243   | 12.73        | 595      | 11.35         
-- education      | basic.4y            | 4176   | 10.14        | 428      | 10.25         
-- education      | basic.6y            | 2292   | 5.56         | 188      | 8.2           
-- education      | unknown             | 1731   | 4.2          | 251      | 14.5          
-- education      | illiterate          | 18     | 0.04         | 4        | 22.22         
-- housing        | yes                 | 21576  | 52.38        | 2507     | 11.62         
-- housing        | no                  | 18622  | 45.21        | 2026     | 10.88         
-- housing        | unknown             | 990    | 2.4          | 107      | 10.81         
-- job            | admin.              | 10422  | 25.3         | 1352     | 12.97         
-- job            | blue-collar         | 9254   | 22.47        | 638      | 6.89          
-- job            | technician          | 6743   | 16.37        | 730      | 10.83         
-- job            | services            | 3969   | 9.64         | 323      | 8.14          
-- job            | management          | 2924   | 7.1          | 328      | 11.22         
-- job            | retired             | 1720   | 4.18         | 434      | 25.23         
-- job            | entrepreneur        | 1456   | 3.54         | 124      | 8.52          
-- job            | self-employed       | 1421   | 3.45         | 149      | 10.49         
-- job            | housemaid           | 1060   | 2.57         | 106      | 10            
-- job            | unemployed          | 1014   | 2.46         | 144      | 14.2          
-- job            | student             | 875    | 2.12         | 275      | 31.43         
-- job            | unknown             | 330    | 0.8          | 37       | 11.21         
-- loan           | no                  | 33950  | 82.43        | 3850     | 11.34         
-- loan           | yes                 | 6248   | 15.17        | 683      | 10.93         
-- loan           | unknown             | 990    | 2.4          | 107      | 10.81         
-- marital        | married             | 24928  | 60.52        | 2532     | 10.16         
-- marital        | single              | 11568  | 28.09        | 1620     | 14            
-- marital        | divorced            | 4612   | 11.2         | 476      | 10.32         
-- marital        | unknown             | 80     | 0.19         | 12       | 15            
-- month          | may                 | 13769  | 33.43        | 886      | 6.43          
-- month          | jul                 | 7174   | 17.42        | 649      | 9.05          
-- month          | aug                 | 6178   | 15           | 655      | 10.6          
-- month          | jun                 | 5318   | 12.91        | 559      | 10.51         
-- month          | nov                 | 4101   | 9.96         | 416      | 10.14         
-- month          | apr                 | 2632   | 6.39         | 539      | 20.48         
-- month          | oct                 | 718    | 1.74         | 315      | 43.87         
-- month          | sep                 | 570    | 1.38         | 256      | 44.91         
-- month          | mar                 | 546    | 1.33         | 276      | 50.55         
-- month          | dec                 | 182    | 0.44         | 89       | 48.9          
-- poutcome       | nonexistent         | 35563  | 86.34        | 3141     | 8.83          
-- poutcome       | failure             | 4252   | 10.32        | 605      | 14.23         
-- poutcome       | success             | 1373   | 3.33         | 894      | 65.11         
-- y              | no                  | 36548  | 88.73        | 0        | 0             
-- y              | yes                 | 4640   | 11.27        | 4640     | 100           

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
-- OUTPUT Q1.7 (6 rows):
-- field          | unknown_rows | unknown_pct | conv_when_unknown_pct | conv_when_known_pct
-- ---------------+--------------+-------------+-----------------------+--------------------
-- credit_default | 8597         | 20.87       | 5.15                  | 12.88              
-- education      | 1731         | 4.2         | 14.5                  | 11.12              
-- housing        | 990          | 2.4         | 10.81                 | 11.28              
-- loan           | 990          | 2.4         | 10.81                 | 11.28              
-- job            | 330          | 0.8         | 11.21                 | 11.27              
-- marital        | 80           | 0.19        | 15                    | 11.26              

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
-- OUTPUT Q1.8 (6 rows):
-- unknown_fields | n_rows | pct_rows | conversion_pct
-- ---------------+--------+----------+---------------
-- 0              | 30488  | 74.02    | 12.66         
-- 1              | 9034   | 21.93    | 6.95          
-- 2              | 1338   | 3.25     | 9.72          
-- 3              | 306    | 0.74     | 7.52          
-- 4              | 20     | 0.05     | 0             
-- 5              | 2      | 0        | 0             

-- Q1.9: housing and loan: are they unknown for exactly the same clients?
SELECT SUM(CASE WHEN housing = 'unknown' AND loan = 'unknown' THEN 1 ELSE 0 END) AS both_unknown,
       SUM(CASE WHEN housing = 'unknown' AND loan <> 'unknown' THEN 1 ELSE 0 END) AS only_housing_unknown,
       SUM(CASE WHEN housing <> 'unknown' AND loan = 'unknown' THEN 1 ELSE 0 END) AS only_loan_unknown
FROM bank_calls;
-- OUTPUT Q1.9 (1 rows):
-- both_unknown | only_housing_unknown | only_loan_unknown
-- -------------+----------------------+------------------
-- 990          | 0                    | 0                

-- Q1.10: What does pdays = 999 mean? Cross it with previous and poutcome
SELECT CASE WHEN pdays = 999 THEN 'pdays=999' ELSE 'pdays<999' END AS pdays_group,
       CASE WHEN previous > 0 THEN 'previous>0' ELSE 'previous=0' END AS earlier_contacts,
       poutcome, COUNT(*) AS n_rows, SUM(y_flag) AS deposits,
       ROUND(100.0 * SUM(y_flag) / COUNT(*), 2) AS conversion_pct
FROM bank_calls
GROUP BY CASE WHEN pdays = 999 THEN 'pdays=999' ELSE 'pdays<999' END,
         CASE WHEN previous > 0 THEN 'previous>0' ELSE 'previous=0' END, poutcome
ORDER BY pdays_group, earlier_contacts, poutcome;
-- OUTPUT Q1.10 (4 rows):
-- pdays_group | earlier_contacts | poutcome    | n_rows | deposits | conversion_pct
-- ------------+------------------+-------------+--------+----------+---------------
-- pdays<999   | previous>0       | failure     | 142    | 73       | 51.41         
-- pdays<999   | previous>0       | success     | 1373   | 894      | 65.11         
-- pdays=999   | previous=0       | nonexistent | 35563  | 3141     | 8.83          
-- pdays=999   | previous>0       | failure     | 4110   | 532      | 12.94         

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
-- OUTPUT Q1.11 (9 rows):
-- rule_check                                                 | rows_found
-- -----------------------------------------------------------+-----------
-- pdays<999 but previous=0 (should be impossible)            | 0         
-- poutcome=success but pdays=999                             | 0         
-- previous>0 but pdays=999 (999 is NOT only never contacted) | 4110      
-- poutcome=nonexistent but previous>0                        | 0         
-- poutcome<>nonexistent but previous=0                       | 0         
-- campaign < 1                                               | 0         
-- age outside 17-98                                          | 0         
-- duration = 0                                               | 4         
-- duration = 0 and y = yes                                   | 0         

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
-- OUTPUT Q1.12 (5 rows):
-- days_since_previous_contact | n_rows | deposits | conversion_pct
-- ----------------------------+--------+----------+---------------
-- 1) 0-3 days                 | 541    | 353      | 65.25         
-- 2) 4-6 days                 | 576    | 381      | 66.15         
-- 3) 7-10 days                | 194    | 117      | 60.31         
-- 4) 11-15 days               | 166    | 96       | 57.83         
-- 5) 16+ days                 | 38     | 20       | 52.63         

-- Q1.13: Inferred calendar: rows per inferred year (first/last year_mon should be 2008-05 and 2010-11)
SELECT contact_year, MIN(year_mon) AS first_year_mon, MAX(year_mon) AS last_year_mon,
       MIN(row_id) AS first_row_id, MAX(row_id) AS last_row_id, COUNT(*) AS n_rows
FROM bank_calls
GROUP BY contact_year
ORDER BY contact_year;
-- OUTPUT Q1.13 (3 rows):
-- contact_year | first_year_mon | last_year_mon | first_row_id | last_row_id | n_rows
-- -------------+----------------+---------------+--------------+-------------+-------
-- 2008         | 2008-05        | 2008-12       | 1            | 27690       | 27690 
-- 2009         | 2009-03        | 2009-12       | 27691        | 39130       | 11440 
-- 2010         | 2010-03        | 2010-11       | 39131        | 41188       | 2058  

-- Q1.14: Volume and conversion by inferred year-month (shows the file is NOT one campaign month per year)
SELECT year_mon, COUNT(*) AS n_rows, SUM(y_flag) AS deposits, ROUND(100.0 * SUM(y_flag) / COUNT(*), 2) AS conversion_pct
FROM bank_calls
GROUP BY year_mon
ORDER BY year_mon;
-- OUTPUT Q1.14 (26 rows):
-- year_mon | n_rows | deposits | conversion_pct
-- ---------+--------+----------+---------------
-- 2008-05  | 7763   | 240      | 3.09          
-- 2008-06  | 4374   | 188      | 4.3           
-- 2008-07  | 6685   | 407      | 6.09          
-- 2008-08  | 5175   | 271      | 5.24          
-- 2008-10  | 67     | 42       | 62.69         
-- 2008-11  | 3616   | 190      | 5.25          
-- 2008-12  | 10     | 1        | 10            
-- 2009-03  | 282    | 126      | 44.68         
-- 2009-04  | 2458   | 442      | 17.98         
-- 2009-05  | 5794   | 524      | 9.04          
-- 2009-06  | 715    | 264      | 36.92         
-- 2009-07  | 178    | 66       | 37.08         
-- 2009-08  | 770    | 264      | 34.29         
-- 2009-09  | 267    | 106      | 39.7          
-- 2009-10  | 447    | 180      | 40.27         
-- 2009-11  | 357    | 168      | 47.06         
-- 2009-12  | 172    | 88       | 51.16         
-- 2010-03  | 264    | 150      | 56.82         
-- 2010-04  | 174    | 97       | 55.75         
-- 2010-05  | 212    | 122      | 57.55         
-- 2010-06  | 229    | 107      | 46.72         
-- 2010-07  | 311    | 176      | 56.59         
-- 2010-08  | 233    | 120      | 51.5          
-- 2010-09  | 303    | 150      | 49.5          
-- 2010-10  | 204    | 93       | 45.59         
-- 2010-11  | 128    | 58       | 45.31         

-- Q1.15: Call duration is a post-call field (leakage). Profile only, never used for targeting
SELECT y, COUNT(*) AS n_rows, ROUND(AVG(duration), 1) AS avg_duration_sec,
       MIN(duration) AS min_duration, MAX(duration) AS max_duration
FROM bank_calls
GROUP BY y;
-- OUTPUT Q1.15 (2 rows):
-- y   | n_rows | avg_duration_sec | min_duration | max_duration
-- ----+--------+------------------+--------------+-------------
-- no  | 36548  | 220.8            | 0            | 4918        
-- yes | 4640   | 553.2            | 37           | 4199        


-- ##### FILE: funnel.sql #####

-- MODULE 1 | 03_funnel.sql 
USE bank_marketing;
SET SESSION div_precision_increment = 10;
-- V3.0: attempt_funnel view = one row per attempt number k (1..max), gaps filled with zeros
DROP VIEW IF EXISTS attempt_funnel;
-- (statement executed)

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
-- (statement executed)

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
-- OUTPUT Q2.1 (1 rows):
-- clients_contacted | total_calls_made | deposits | conversion_per_client_pct | yield_per_call_pct | calls_per_deposit | avg_calls_per_client | clients_called_more_than_once | repeat_contact_share_pct | repeat_calls
-- ------------------+------------------+----------+---------------------------+--------------------+-------------------+----------------------+-------------------------------+--------------------------+-------------
-- 41188             | 105754           | 4640     | 11.27                     | 4.39               | 22.8              | 2.57                 | 23546                         | 57.17                    | 64566       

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
-- OUTPUT Q2.2 (56 rows):
-- attempt_no | final_clients | deposits_won_on_call_k | clients_reaching_k | marginal_conv_pct | ci95_low_pct | ci95_high_pct | cum_deposits | cum_calls | cum_conv_per_client_pct | cum_pct_of_all_deposits | cum_pct_of_all_calls
-- -----------+---------------+------------------------+--------------------+-------------------+--------------+---------------+--------------+-----------+-------------------------+-------------------------+---------------------
-- 1          | 17642         | 2300                   | 41188              | 5.58              | 5.37         | 5.81          | 2300         | 41188     | 5.58                    | 49.57                   | 38.95               
-- 2          | 10570         | 1211                   | 23546              | 5.14              | 4.87         | 5.43          | 3511         | 64734     | 8.52                    | 75.67                   | 61.21               
-- 3          | 5341          | 574                    | 12976              | 4.42              | 4.08         | 4.79          | 4085         | 77710     | 9.92                    | 88.04                   | 73.48               
-- 4          | 2651          | 249                    | 7635               | 3.26              | 2.89         | 3.68          | 4334         | 85345     | 10.52                   | 93.41                   | 80.7                
-- 5          | 1599          | 120                    | 4984               | 2.41              | 2.02         | 2.87          | 4454         | 90329     | 10.81                   | 95.99                   | 85.41               
-- 6          | 979           | 75                     | 3385               | 2.22              | 1.77         | 2.77          | 4529         | 93714     | 11                      | 97.61                   | 88.62               
-- 7          | 629           | 38                     | 2406               | 1.58              | 1.15         | 2.16          | 4567         | 96120     | 11.09                   | 98.43                   | 90.89               
-- 8          | 400           | 17                     | 1777               | 0.96              | 0.6          | 1.53          | 4584         | 97897     | 11.13                   | 98.79                   | 92.57               
-- 9          | 283           | 17                     | 1377               | 1.23              | 0.77         | 1.97          | 4601         | 99274     | 11.17                   | 99.16                   | 93.87               
-- 10         | 225           | 12                     | 1094               | 1.1               | 0.63         | 1.91          | 4613         | 100368    | 11.2                    | 99.42                   | 94.91               
-- 11         | 177           | 12                     | 869                | 1.38              | 0.79         | 2.4           | 4625         | 101237    | 11.23                   | 99.68                   | 95.73               
-- 12         | 125           | 3                      | 692                | 0.43              | 0.15         | 1.27          | 4628         | 101929    | 11.24                   | 99.74                   | 96.38               
-- 13         | 92            | 4                      | 567                | 0.71              | 0.27         | 1.8           | 4632         | 102496    | 11.25                   | 99.83                   | 96.92               
-- 14         | 69            | 1                      | 475                | 0.21              | 0.04         | 1.18          | 4633         | 102971    | 11.25                   | 99.85                   | 97.37               
-- 15         | 51            | 2                      | 406                | 0.49              | 0.14         | 1.78          | 4635         | 103377    | 11.25                   | 99.89                   | 97.75               
-- 16         | 51            | 0                      | 355                | 0                 | 0            | 1.07          | 4635         | 103732    | 11.25                   | 99.89                   | 98.09               
-- 17         | 58            | 4                      | 304                | 1.32              | 0.51         | 3.33          | 4639         | 104036    | 11.26                   | 99.98                   | 98.38               
-- 18         | 33            | 0                      | 246                | 0                 | 0            | 1.54          | 4639         | 104282    | 11.26                   | 99.98                   | 98.61               
-- 19         | 26            | 0                      | 213                | 0                 | 0            | 1.77          | 4639         | 104495    | 11.26                   | 99.98                   | 98.81               
-- 20         | 30            | 0                      | 187                | 0                 | 0            | 2.01          | 4639         | 104682    | 11.26                   | 99.98                   | 98.99               
-- 21         | 24            | 0                      | 157                | 0                 | 0            | 2.39          | 4639         | 104839    | 11.26                   | 99.98                   | 99.13               
-- 22         | 17            | 0                      | 133                | 0                 | 0            | 2.81          | 4639         | 104972    | 11.26                   | 99.98                   | 99.26               
-- 23         | 16            | 1                      | 116                | 0.86              | 0.15         | 4.72          | 4640         | 105088    | 11.27                   | 100                     | 99.37               
-- 24         | 15            | 0                      | 100                | 0                 | 0            | 3.7           | 4640         | 105188    | 11.27                   | 100                     | 99.46               
-- 25         | 8             | 0                      | 85                 | 0                 | 0            | 4.32          | 4640         | 105273    | 11.27                   | 100                     | 99.55               
-- 26         | 8             | 0                      | 77                 | 0                 | 0            | 4.75          | 4640         | 105350    | 11.27                   | 100                     | 99.62               
-- 27         | 11            | 0                      | 69                 | 0                 | 0            | 5.27          | 4640         | 105419    | 11.27                   | 100                     | 99.68               
-- 28         | 8             | 0                      | 58                 | 0                 | 0            | 6.21          | 4640         | 105477    | 11.27                   | 100                     | 99.74               
-- 29         | 10            | 0                      | 50                 | 0                 | 0            | 7.14          | 4640         | 105527    | 11.27                   | 100                     | 99.79               
-- 30         | 7             | 0                      | 40                 | 0                 | 0            | 8.76          | 4640         | 105567    | 11.27                   | 100                     | 99.82               
-- 31         | 7             | 0                      | 33                 | 0                 | 0            | 10.43         | 4640         | 105600    | 11.27                   | 100                     | 99.85               
-- 32         | 4             | 0                      | 26                 | 0                 | 0            | 12.87         | 4640         | 105626    | 11.27                   | 100                     | 99.88               
-- 33         | 4             | 0                      | 22                 | 0                 | 0            | 14.87         | 4640         | 105648    | 11.27                   | 100                     | 99.9                
-- 34         | 3             | 0                      | 18                 | 0                 | 0            | 17.59         | 4640         | 105666    | 11.27                   | 100                     | 99.92               
-- 35         | 5             | 0                      | 15                 | 0                 | 0            | 20.39         | 4640         | 105681    | 11.27                   | 100                     | 99.93               
-- 36         | 0             | 0                      | 10                 | 0                 | 0            | 27.75         | 4640         | 105691    | 11.27                   | 100                     | 99.94               
-- 37         | 1             | 0                      | 10                 | 0                 | 0            | 27.75         | 4640         | 105701    | 11.27                   | 100                     | 99.95               
-- 38         | 0             | 0                      | 9                  | 0                 | 0            | 29.92         | 4640         | 105710    | 11.27                   | 100                     | 99.96               
-- 39         | 1             | 0                      | 9                  | 0                 | 0            | 29.92         | 4640         | 105719    | 11.27                   | 100                     | 99.97               
-- 40         | 2             | 0                      | 8                  | 0                 | 0            | 32.44         | 4640         | 105727    | 11.27                   | 100                     | 99.97               
-- 41         | 1             | 0                      | 6                  | 0                 | 0            | 39.03         | 4640         | 105733    | 11.27                   | 100                     | 99.98               
-- 42         | 2             | 0                      | 5                  | 0                 | 0            | 43.45         | 4640         | 105738    | 11.27                   | 100                     | 99.98               
-- 43         | 2             | 0                      | 3                  | 0                 | 0            | 56.15         | 4640         | 105741    | 11.27                   | 100                     | 99.99               
-- 44         | 0             | 0                      | 1                  | 0                 | 0            | 79.35         | 4640         | 105742    | 11.27                   | 100                     | 99.99               
-- 45         | 0             | 0                      | 1                  | 0                 | 0            | 79.35         | 4640         | 105743    | 11.27                   | 100                     | 99.99               
-- 46         | 0             | 0                      | 1                  | 0                 | 0            | 79.35         | 4640         | 105744    | 11.27                   | 100                     | 99.99               
-- 47         | 0             | 0                      | 1                  | 0                 | 0            | 79.35         | 4640         | 105745    | 11.27                   | 100                     | 99.99               
-- 48         | 0             | 0                      | 1                  | 0                 | 0            | 79.35         | 4640         | 105746    | 11.27                   | 100                     | 99.99               
-- 49         | 0             | 0                      | 1                  | 0                 | 0            | 79.35         | 4640         | 105747    | 11.27                   | 100                     | 99.99               
-- 50         | 0             | 0                      | 1                  | 0                 | 0            | 79.35         | 4640         | 105748    | 11.27                   | 100                     | 99.99               
-- 51         | 0             | 0                      | 1                  | 0                 | 0            | 79.35         | 4640         | 105749    | 11.27                   | 100                     | 100                 
-- 52         | 0             | 0                      | 1                  | 0                 | 0            | 79.35         | 4640         | 105750    | 11.27                   | 100                     | 100                 
-- 53         | 0             | 0                      | 1                  | 0                 | 0            | 79.35         | 4640         | 105751    | 11.27                   | 100                     | 100                 
-- 54         | 0             | 0                      | 1                  | 0                 | 0            | 79.35         | 4640         | 105752    | 11.27                   | 100                     | 100                 
-- 55         | 0             | 0                      | 1                  | 0                 | 0            | 79.35         | 4640         | 105753    | 11.27                   | 100                     | 100                 
-- 56         | 1             | 0                      | 1                  | 0                 | 0            | 79.35         | 4640         | 105754    | 11.27                   | 100                     | 100                 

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
-- OUTPUT Q2.3 (8 rows):
-- attempt_band | deposits_won | calls_made | yield_per_call_pct | calls_per_deposit
-- -------------+--------------+------------+--------------------+------------------
-- call 1       | 2300         | 41188      | 5.58               | 17.9             
-- call 2       | 1211         | 23546      | 5.14               | 19.4             
-- call 3       | 574          | 12976      | 4.42               | 22.6             
-- call 4       | 249          | 7635       | 3.26               | 30.7             
-- call 5       | 120          | 4984       | 2.41               | 41.5             
-- calls 6-10   | 159          | 10039      | 1.58               | 63.1             
-- calls 11-20  | 26           | 4314       | 0.6                | 165.9            
-- calls 21+    | 1            | 1072       | 0.09               | 1072             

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
-- OUTPUT Q2.4 (3 rows):
-- poutcome    | clients | calls | deposits | conversion_pct | ci95_low_pct | ci95_high_pct | calls_per_deposit | cum_pct_of_clients | cum_pct_of_deposits
-- ------------+---------+-------+----------+----------------+--------------+---------------+-------------------+--------------------+--------------------
-- success     | 1373    | 2483  | 894      | 65.11          | 62.55        | 67.59         | 2.8               | 3.33               | 19.27              
-- failure     | 4252    | 8526  | 605      | 14.23          | 13.21        | 15.31         | 14.1              | 13.66              | 32.31              
-- nonexistent | 35563   | 94745 | 3141     | 8.83           | 8.54         | 9.13          | 30.2              | 100                | 100                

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
-- OUTPUT Q2.5 (2 rows):
-- contact   | clients | calls | deposits | conversion_pct | ci95_low_pct | ci95_high_pct | yield_per_call_pct | calls_per_deposit
-- ----------+---------+-------+----------+----------------+--------------+---------------+--------------------+------------------
-- cellular  | 26144   | 62877 | 3853     | 14.74          | 14.31        | 15.17         | 6.13               | 16.3             
-- telephone | 15044   | 42877 | 787      | 5.23           | 4.89         | 5.6           | 1.84               | 54.5             

-- Q2.6: Contact type WITHIN each inferred year (checks whether the telephone gap is just a timing effect)
SELECT contact_year, contact, COUNT(*) AS clients, SUM(y_flag) AS deposits,
       ROUND(100.0 * SUM(y_flag) / COUNT(*), 2) AS conversion_pct,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY contact_year), 2) AS share_of_year_pct
FROM bank_calls
GROUP BY contact_year, contact
ORDER BY contact_year, contact;
-- OUTPUT Q2.6 (6 rows):
-- contact_year | contact   | clients | deposits | conversion_pct | share_of_year_pct
-- -------------+-----------+---------+----------+----------------+------------------
-- 2008         | cellular  | 13976   | 800      | 5.72           | 50.47            
-- 2008         | telephone | 13714   | 539      | 3.93           | 49.53            
-- 2009         | cellular  | 10498   | 2090     | 19.91          | 91.77            
-- 2009         | telephone | 942     | 138      | 14.65          | 8.23             
-- 2010         | cellular  | 1670    | 963      | 57.66          | 81.15            
-- 2010         | telephone | 388     | 110      | 28.35          | 18.85            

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
-- OUTPUT Q2.7 (10 rows):
-- month | clients | calls | deposits | conversion_pct | ci95_low_pct | ci95_high_pct | yield_per_call_pct | running_clients | running_deposits | running_conversion_pct
-- ------+---------+-------+----------+----------------+--------------+---------------+--------------------+-----------------+------------------+-----------------------
-- mar   | 546     | 1203  | 276      | 50.55          | 46.37        | 54.72         | 22.94              | 546             | 276              | 50.55                 
-- apr   | 2632    | 5125  | 539      | 20.48          | 18.98        | 22.06         | 10.52              | 3178            | 815              | 25.65                 
-- may   | 13769   | 33593 | 886      | 6.43           | 6.04         | 6.86          | 2.64               | 16947           | 1701             | 10.04                 
-- jun   | 5318    | 16338 | 559      | 10.51          | 9.72         | 11.36         | 3.42               | 22265           | 2260             | 10.15                 
-- jul   | 7174    | 22677 | 649      | 9.05           | 8.4          | 9.73          | 2.86               | 29439           | 2909             | 9.88                  
-- aug   | 6178    | 16474 | 655      | 10.6           | 9.86         | 11.39         | 3.98               | 35617           | 3564             | 10.01                 
-- sep   | 570     | 1011  | 256      | 44.91          | 40.88        | 49.02         | 25.32              | 36187           | 3820             | 10.56                 
-- oct   | 718     | 1110  | 315      | 43.87          | 40.28        | 47.52         | 28.38              | 36905           | 4135             | 11.2                  
-- nov   | 4101    | 7830  | 416      | 10.14          | 9.26         | 11.11         | 5.31               | 41006           | 4551             | 11.1                  
-- dec   | 182     | 393   | 89       | 48.9           | 41.74        | 56.11         | 22.65              | 41188           | 4640             | 11.27                 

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
-- OUTPUT Q2.8 (26 rows):
-- year_mon | clients | calls | deposits | conversion_pct | change_vs_prev_period_pts | running_clients | running_deposits | running_conversion_pct | share_of_all_calls_pct | share_of_all_deposits_pct
-- ---------+---------+-------+----------+----------------+---------------------------+-----------------+------------------+------------------------+------------------------+--------------------------
-- 2008-05  | 7763    | 19505 | 240      | 3.09           |                           | 7763            | 240              | 3.09                   | 18.44                  | 5.17                     
-- 2008-06  | 4374    | 14685 | 188      | 4.3            | 1.21                      | 12137           | 428              | 3.53                   | 13.89                  | 4.05                     
-- 2008-07  | 6685    | 21631 | 407      | 6.09           | 1.79                      | 18822           | 835              | 4.44                   | 20.45                  | 8.77                     
-- 2008-08  | 5175    | 14702 | 271      | 5.24           | -0.85                     | 23997           | 1106             | 4.61                   | 13.9                   | 5.84                     
-- 2008-10  | 67      | 67    | 42       | 62.69          | 57.45                     | 24064           | 1148             | 4.77                   | 0.06                   | 0.91                     
-- 2008-11  | 3616    | 6913  | 190      | 5.25           | -57.43                    | 27680           | 1338             | 4.83                   | 6.54                   | 4.09                     
-- 2008-12  | 10      | 10    | 1        | 10             | 4.75                      | 27690           | 1339             | 4.84                   | 0.01                   | 0.02                     
-- 2009-03  | 282     | 708   | 126      | 44.68          | 34.68                     | 27972           | 1465             | 5.24                   | 0.67                   | 2.72                     
-- 2009-04  | 2458    | 4758  | 442      | 17.98          | -26.7                     | 30430           | 1907             | 6.27                   | 4.5                    | 9.53                     
-- 2009-05  | 5794    | 13688 | 524      | 9.04           | -8.94                     | 36224           | 2431             | 6.71                   | 12.94                  | 11.29                    
-- 2009-06  | 715     | 1252  | 264      | 36.92          | 27.88                     | 36939           | 2695             | 7.3                    | 1.18                   | 5.69                     
-- 2009-07  | 178     | 389   | 66       | 37.08          | 0.16                      | 37117           | 2761             | 7.44                   | 0.37                   | 1.42                     
-- 2009-08  | 770     | 1328  | 264      | 34.29          | -2.79                     | 37887           | 3025             | 7.98                   | 1.26                   | 5.69                     
-- 2009-09  | 267     | 448   | 106      | 39.7           | 5.41                      | 38154           | 3131             | 8.21                   | 0.42                   | 2.28                     
-- 2009-10  | 447     | 680   | 180      | 40.27          | 0.57                      | 38601           | 3311             | 8.58                   | 0.64                   | 3.88                     
-- 2009-11  | 357     | 686   | 168      | 47.06          | 6.79                      | 38958           | 3479             | 8.93                   | 0.65                   | 3.62                     
-- 2009-12  | 172     | 383   | 88       | 51.16          | 4.1                       | 39130           | 3567             | 9.12                   | 0.36                   | 1.9                      
-- 2010-03  | 264     | 495   | 150      | 56.82          | 5.66                      | 39394           | 3717             | 9.44                   | 0.47                   | 3.23                     
-- 2010-04  | 174     | 367   | 97       | 55.75          | -1.07                     | 39568           | 3814             | 9.64                   | 0.35                   | 2.09                     
-- 2010-05  | 212     | 400   | 122      | 57.55          | 1.8                       | 39780           | 3936             | 9.89                   | 0.38                   | 2.63                     
-- 2010-06  | 229     | 401   | 107      | 46.72          | -10.82                    | 40009           | 4043             | 10.11                  | 0.38                   | 2.31                     
-- 2010-07  | 311     | 657   | 176      | 56.59          | 9.87                      | 40320           | 4219             | 10.46                  | 0.62                   | 3.79                     
-- 2010-08  | 233     | 444   | 120      | 51.5           | -5.09                     | 40553           | 4339             | 10.7                   | 0.42                   | 2.59                     
-- 2010-09  | 303     | 563   | 150      | 49.5           | -2                        | 40856           | 4489             | 10.99                  | 0.53                   | 3.23                     
-- 2010-10  | 204     | 363   | 93       | 45.59          | -3.92                     | 41060           | 4582             | 11.16                  | 0.34                   | 2                        
-- 2010-11  | 128     | 231   | 58       | 45.31          | -0.28                     | 41188           | 4640             | 11.27                  | 0.22                   | 1.25                     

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
-- OUTPUT Q2.9 (24 rows):
-- poutcome    | attempt_no | clients_reaching_k | deposits_won_on_call_k | marginal_conv_pct
-- ------------+------------+--------------------+------------------------+------------------
-- failure     | 1          | 4252               | 322                    | 7.57             
-- failure     | 2          | 2125               | 156                    | 7.34             
-- failure     | 3          | 945                | 65                     | 6.88             
-- failure     | 4          | 520                | 35                     | 6.73             
-- failure     | 5          | 296                | 16                     | 5.41             
-- failure     | 6          | 181                | 5                      | 2.76             
-- failure     | 7          | 91                 | 3                      | 3.3              
-- failure     | 8          | 52                 | 1                      | 1.92             
-- nonexistent | 1          | 35563              | 1491                   | 4.19             
-- nonexistent | 2          | 20772              | 794                    | 3.82             
-- nonexistent | 3          | 11782              | 410                    | 3.48             
-- nonexistent | 4          | 7010               | 188                    | 2.68             
-- nonexistent | 5          | 4631               | 95                     | 2.05             
-- nonexistent | 6          | 3173               | 60                     | 1.89             
-- nonexistent | 7          | 2301               | 33                     | 1.43             
-- nonexistent | 8          | 1720               | 16                     | 0.93             
-- success     | 1          | 1373               | 487                    | 35.47            
-- success     | 2          | 649                | 261                    | 40.22            
-- success     | 3          | 249                | 99                     | 39.76            
-- success     | 4          | 105                | 26                     | 24.76            
-- success     | 5          | 57                 | 9                      | 15.79            
-- success     | 6          | 31                 | 10                     | 32.26            
-- success     | 7          | 14                 | 2                      | 14.29            
-- success     | 8          | 5                  | 0                      | 0                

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
-- OUTPUT Q2.10 (16 rows):
-- contact   | attempt_no | clients_reaching_k | deposits_won_on_call_k | marginal_conv_pct
-- ----------+------------+--------------------+------------------------+------------------
-- cellular  | 1          | 26144              | 1948                   | 7.45             
-- cellular  | 2          | 14385              | 1020                   | 7.09             
-- cellular  | 3          | 7708               | 465                    | 6.03             
-- cellular  | 4          | 4404               | 202                    | 4.59             
-- cellular  | 5          | 2820               | 99                     | 3.51             
-- cellular  | 6          | 1822               | 51                     | 2.8              
-- cellular  | 7          | 1245               | 28                     | 2.25             
-- cellular  | 8          | 886                | 10                     | 1.13             
-- telephone | 1          | 15044              | 352                    | 2.34             
-- telephone | 2          | 9161               | 191                    | 2.08             
-- telephone | 3          | 5268               | 109                    | 2.07             
-- telephone | 4          | 3231               | 47                     | 1.45             
-- telephone | 5          | 2164               | 21                     | 0.97             
-- telephone | 6          | 1563               | 24                     | 1.54             
-- telephone | 7          | 1161               | 10                     | 0.86             
-- telephone | 8          | 891                | 7                      | 0.79             

-- Q2.11: Conversion by inferred YEAR (call volume fell sharply while conversion rose: a regime change to remember later)
SELECT contact_year, COUNT(*) AS clients, SUM(campaign) AS calls, SUM(y_flag) AS deposits,
       ROUND(100.0 * SUM(y_flag) / COUNT(*), 2) AS conversion_pct,
       ROUND(100.0 * SUM(y_flag) / SUM(campaign), 2) AS yield_per_call_pct,
       ROUND(1.0 * SUM(campaign) / COUNT(*), 2) AS avg_calls_per_client
FROM bank_calls
GROUP BY contact_year
ORDER BY contact_year;
-- OUTPUT Q2.11 (3 rows):
-- contact_year | clients | calls | deposits | conversion_pct | yield_per_call_pct | avg_calls_per_client
-- -------------+---------+-------+----------+----------------+--------------------+---------------------
-- 2008         | 27690   | 77513 | 1339     | 4.84           | 1.73               | 2.8                 
-- 2009         | 11440   | 24320 | 2228     | 19.48          | 9.16               | 2.13                
-- 2010         | 2058    | 3921  | 1073     | 52.14          | 27.37              | 1.91                


-- ##### FILE: attempt_cutoff.sql #####

-- MODULE 1 | 04_attempt_cutoff.sql  
-- So the answer is shown two ways:
--   (A) data-driven benchmark: the campaign's own average yield per call (no cost assumption needed)
--   (B) sensitivity: the cutoff for a range of break-even rates, so any cost/value assumption can be read off.
USE bank_marketing;
SET SESSION div_precision_increment = 10;
-- Q3.1: Benchmark = average yield per call of the whole campaign
SELECT MAX(total_deposits) AS total_deposits, MAX(total_calls) AS total_calls,
       ROUND(100.0 * MAX(total_deposits) / MAX(total_calls), 3) AS avg_yield_per_call_pct
FROM attempt_funnel;
-- OUTPUT Q3.1 (1 rows):
-- total_deposits | total_calls | avg_yield_per_call_pct
-- ---------------+-------------+-----------------------
-- 4640           | 105754      | 4.388                 

-- Q3.2: Efficiency frontier: what happens if calling is capped after attempt k?
SELECT k AS cap_after_call, 
       ROUND(100.0 * marginal_p, 2) AS marginal_conv_pct_on_this_call,
       ROUND(100.0 * LEAD(marginal_p) OVER (ORDER BY k), 2) AS marginal_conv_pct_on_next_call,
       cum_deposits AS deposits_kept,
       total_deposits - cum_deposits AS deposits_lost,
       ROUND(100.0 * (total_deposits - cum_deposits) / total_deposits, 2) AS deposits_lost_pct,
       cum_calls AS calls_made,
       total_calls - cum_calls AS calls_saved,
       ROUND(100.0 * (total_calls - cum_calls) / total_calls, 2) AS calls_saved_pct,
       ROUND(1.0 * (total_calls - cum_calls) / NULLIF(total_deposits - cum_deposits, 0), 1) AS calls_saved_per_deposit_lost
FROM attempt_funnel
WHERE k <= 15
ORDER BY k;
-- OUTPUT Q3.2 (15 rows):
-- cap_after_call | marginal_conv_pct_on_this_call | marginal_conv_pct_on_next_call | deposits_kept | deposits_lost | deposits_lost_pct | calls_made | calls_saved | calls_saved_pct | calls_saved_per_deposit_lost
-- ---------------+--------------------------------+--------------------------------+---------------+---------------+-------------------+------------+-------------+-----------------+-----------------------------
-- 1              | 5.58                           | 5.14                           | 2300          | 2340          | 50.43             | 41188      | 64566       | 61.05           | 27.6                        
-- 2              | 5.14                           | 4.42                           | 3511          | 1129          | 24.33             | 64734      | 41020       | 38.79           | 36.3                        
-- 3              | 4.42                           | 3.26                           | 4085          | 555           | 11.96             | 77710      | 28044       | 26.52           | 50.5                        
-- 4              | 3.26                           | 2.41                           | 4334          | 306           | 6.59              | 85345      | 20409       | 19.3            | 66.7                        
-- 5              | 2.41                           | 2.22                           | 4454          | 186           | 4.01              | 90329      | 15425       | 14.59           | 82.9                        
-- 6              | 2.22                           | 1.58                           | 4529          | 111           | 2.39              | 93714      | 12040       | 11.38           | 108.5                       
-- 7              | 1.58                           | 0.96                           | 4567          | 73            | 1.57              | 96120      | 9634        | 9.11            | 132                         
-- 8              | 0.96                           | 1.23                           | 4584          | 56            | 1.21              | 97897      | 7857        | 7.43            | 140.3                       
-- 9              | 1.23                           | 1.1                            | 4601          | 39            | 0.84              | 99274      | 6480        | 6.13            | 166.2                       
-- 10             | 1.1                            | 1.38                           | 4613          | 27            | 0.58              | 100368     | 5386        | 5.09            | 199.5                       
-- 11             | 1.38                           | 0.43                           | 4625          | 15            | 0.32              | 101237     | 4517        | 4.27            | 301.1                       
-- 12             | 0.43                           | 0.71                           | 4628          | 12            | 0.26              | 101929     | 3825        | 3.62            | 318.8                       
-- 13             | 0.71                           | 0.21                           | 4632          | 8             | 0.17              | 102496     | 3258        | 3.08            | 407.3                       
-- 14             | 0.21                           | 0.49                           | 4633          | 7             | 0.15              | 102971     | 2783        | 2.63            | 397.6                       
-- 15             | 0.49                           |                                | 4635          | 5             | 0.11              | 103377     | 2377        | 2.25            | 475.4                       

-- Q3.3: Cutoff under criterion (A): last call whose marginal conversion is still >= the campaign average yield
SELECT MIN(k) - 1 AS cutoff_attempt_benchmark,
       (SELECT ROUND(100.0 * MAX(total_deposits) / MAX(total_calls), 3) FROM attempt_funnel) AS benchmark_yield_pct
FROM attempt_funnel
WHERE marginal_p < (SELECT 1.0 * MAX(total_deposits) / MAX(total_calls) FROM attempt_funnel);
-- OUTPUT Q3.3 (1 rows):
-- cutoff_attempt_benchmark | benchmark_yield_pct
-- -------------------------+--------------------
-- 3                        | 4.388              

-- Q3.4: Cutoff under criterion (B): sensitivity to the break-even rate (cost per call / value per deposit)
--   first_drop     : first call whose own marginal conversion falls below the break-even rate (cutoff = the call before)
--   ci_confident   : first call whose 95% UPPER bound is below break-even (statistically confident it is not worth it)
--                    NULL means no call is confidently below that rate (too few calls at high attempt numbers)
--   A cutoff of 0 means even the first call (5.58%) is below break-even, so no calling is justified at that rate.
WITH b AS (
  SELECT 0.01 AS thr UNION ALL SELECT 0.02 UNION ALL SELECT 0.03 UNION ALL SELECT 0.04
  UNION ALL SELECT 0.0439 UNION ALL SELECT 0.05 UNION ALL SELECT 0.075 UNION ALL SELECT 0.10
),
v AS (
  SELECT k, marginal_p, reached,
         ((marginal_p + 1.9208 / reached) / (1 + 3.8416 / reached)
          + 1.96 * SQRT(marginal_p * (1 - marginal_p) / reached + 0.9604 / (reached * reached)) / (1 + 3.8416 / reached)) AS upper_p
  FROM attempt_funnel
)
SELECT ROUND(100.0 * thr, 2) AS break_even_pct,
       ROUND(1.0 / thr, 1) AS deposit_worth_this_many_calls,
       MIN(CASE WHEN marginal_p < thr THEN k END) - 1 AS cutoff_first_drop,
       MIN(CASE WHEN upper_p < thr THEN k END) - 1 AS cutoff_ci_confident
FROM b CROSS JOIN v
GROUP BY thr
ORDER BY thr;
-- OUTPUT Q3.4 (8 rows):
-- break_even_pct | deposit_worth_this_many_calls | cutoff_first_drop | cutoff_ci_confident
-- ---------------+-------------------------------+-------------------+--------------------
-- 1              | 100                           | 7                 |                    
-- 2              | 50                            | 6                 | 7                  
-- 3              | 33.3                          | 4                 | 4                  
-- 4              | 25                            | 3                 | 3                  
-- 4.39           | 22.8                          | 3                 | 3                  
-- 5              | 20                            | 2                 | 2                  
-- 7.5            | 13.3                          | 0                 | 0                  
-- 10             | 10                            | 0                 | 0                  

-- Q3.5: What each first_drop cutoff would have saved and cost (actual outcomes of the existing data)
WITH b AS (
  SELECT 0.01 AS thr UNION ALL SELECT 0.02 UNION ALL SELECT 0.03 UNION ALL SELECT 0.04
  UNION ALL SELECT 0.0439 UNION ALL SELECT 0.05 UNION ALL SELECT 0.075 UNION ALL SELECT 0.10
),
c AS (
  SELECT thr, MIN(CASE WHEN marginal_p < thr THEN k END) - 1 AS cutoff
  FROM b CROSS JOIN attempt_funnel
  GROUP BY thr
)
SELECT ROUND(100.0 * c.thr, 2) AS break_even_pct, c.cutoff AS max_calls_per_client,
       f.cum_calls AS calls_made, f.total_calls - f.cum_calls AS calls_saved,
       ROUND(100.0 * (f.total_calls - f.cum_calls) / f.total_calls, 2) AS calls_saved_pct,
       f.total_deposits - f.cum_deposits AS deposits_lost,
       ROUND(100.0 * (f.total_deposits - f.cum_deposits) / f.total_deposits, 2) AS deposits_lost_pct,
       ROUND(100.0 * f.cum_deposits / f.cum_calls, 2) AS new_yield_per_call_pct
FROM c JOIN attempt_funnel f ON f.k = c.cutoff
ORDER BY c.thr;
-- OUTPUT Q3.5 (6 rows):
-- break_even_pct | max_calls_per_client | calls_made | calls_saved | calls_saved_pct | deposits_lost | deposits_lost_pct | new_yield_per_call_pct
-- ---------------+----------------------+------------+-------------+-----------------+---------------+-------------------+-----------------------
-- 1              | 7                    | 96120      | 9634        | 9.11            | 73            | 1.57              | 4.75                  
-- 2              | 6                    | 93714      | 12040       | 11.38           | 111           | 2.39              | 4.83                  
-- 3              | 4                    | 85345      | 20409       | 19.3            | 306           | 6.59              | 5.08                  
-- 4              | 3                    | 77710      | 28044       | 26.52           | 555           | 11.96             | 5.26                  
-- 4.39           | 3                    | 77710      | 28044       | 26.52           | 555           | 11.96             | 5.26                  
-- 5              | 2                    | 64734      | 41020       | 38.79           | 1129          | 24.33             | 5.42                  

-- Q3.6: Is the drop between consecutive calls real or noise? Overlap of 95% intervals call k vs call k+1
WITH v AS (
  SELECT k, reached, marginal_p,
         ((marginal_p + 1.9208 / reached) / (1 + 3.8416 / reached)
          - 1.96 * SQRT(marginal_p * (1 - marginal_p) / reached + 0.9604 / (reached * reached)) / (1 + 3.8416 / reached)) AS lo,
         ((marginal_p + 1.9208 / reached) / (1 + 3.8416 / reached)
          + 1.96 * SQRT(marginal_p * (1 - marginal_p) / reached + 0.9604 / (reached * reached)) / (1 + 3.8416 / reached)) AS hi
  FROM attempt_funnel
)
SELECT k AS call_k, ROUND(100.0 * marginal_p, 2) AS conv_k_pct,
       ROUND(100.0 * LEAD(marginal_p) OVER (ORDER BY k), 2) AS conv_next_pct,
       CASE WHEN LEAD(hi) OVER (ORDER BY k) < lo THEN 'next call significantly lower'
            ELSE 'intervals overlap' END AS next_vs_this
FROM v
WHERE k <= 12
ORDER BY k;
-- OUTPUT Q3.6 (12 rows):
-- call_k | conv_k_pct | conv_next_pct | next_vs_this                 
-- -------+------------+---------------+------------------------------
-- 1      | 5.58       | 5.14          | intervals overlap            
-- 2      | 5.14       | 4.42          | next call significantly lower
-- 3      | 4.42       | 3.26          | next call significantly lower
-- 4      | 3.26       | 2.41          | next call significantly lower
-- 5      | 2.41       | 2.22          | intervals overlap            
-- 6      | 2.22       | 1.58          | intervals overlap            
-- 7      | 1.58       | 0.96          | intervals overlap            
-- 8      | 0.96       | 1.23          | intervals overlap            
-- 9      | 1.23       | 1.1           | intervals overlap            
-- 10     | 1.1        | 1.38          | intervals overlap            
-- 11     | 1.38       | 0.43          | intervals overlap            
-- 12     | 0.43       |               | intervals overlap            
