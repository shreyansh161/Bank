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

-- Q3.3: Cutoff under criterion (A): last call whose marginal conversion is still >= the campaign average yield
SELECT MIN(k) - 1 AS cutoff_attempt_benchmark,
       (SELECT ROUND(100.0 * MAX(total_deposits) / MAX(total_calls), 3) FROM attempt_funnel) AS benchmark_yield_pct
FROM attempt_funnel
WHERE marginal_p < (SELECT 1.0 * MAX(total_deposits) / MAX(total_calls) FROM attempt_funnel);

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
