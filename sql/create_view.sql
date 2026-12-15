USE bank_marketing;
DROP VIEW IF EXISTS bank_calls;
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
