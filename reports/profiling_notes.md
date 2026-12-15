# Module 1 — Profiling Notes & Findings
Bank Telemarketing Funnel Analytics · dataset: UCI `bank-additional-full.csv` · every number below comes from a query in `module1_funnel_analysis_with_outputs.sql` (query id in brackets) and was cross-checked in pandas (`python/verify_module1.py`).

## 1. What one row means (the most important modelling decision)
One row = one client's **last** contact in this campaign. `campaign` = number of calls made to that client (including the last), `y` = outcome of that last call. A "yes" ends the calling, so I assume every earlier call was a "no". Therefore:
- a client with `campaign = k` and `y = yes` was converted **on call k**;
- a client with `campaign = k` was **called at attempts 1…k**, so the number of clients who reached call k = clients with `campaign ≥ k`;
- **marginal conversion on call k = deposits won on call k ÷ clients who reached call k** (a hazard rate). This is how "success by attempt number" is built, using a window function `SUM(...) OVER (ORDER BY k DESC)` (view `attempt_funnel`).
- Check: summing the clients reaching each call gives 105,754 = `SUM(campaign)`, the total calls made [Q2.1, verify script].

## 2. Field dictionary and quality [Q1.1–Q1.6]
41,188 rows × 21 fields, 4,640 "yes" (11.27%), **0 NULLs** (missing data is coded `unknown`), **12 exact duplicate rows** (0.03%, kept and flagged: the file has no client id, so identical rows may be different clients) [Q1.2, Q1.3].

| Field | Type | Role | Distinct | Notes |
|---|---|---|---|---|
| age | num | client | 78 | 17–98, median 38 |
| job, marital, education | cat | client | 12 / 4 / 8 | `unknown` present; "divorced" includes widowed |
| default (`credit_default`) | cat | client | 3 | only **3** "yes" rows: near-constant, almost no information |
| housing, loan | cat | client | 3 / 3 | `unknown` in the same 990 rows for both |
| contact | cat | call | 2 | cellular 63.5%, telephone 36.5% |
| month, day_of_week | cat | call | 10 / 5 | no January or February in the data |
| duration | num | call | 1,544 | **known only after the call: leakage, never a targeting input** |
| campaign | num | call | 42 | median 2, p95 7, max 56 |
| pdays | num | history | 27 | 999 is a code, not a number (section 4) |
| previous | num | history | 8 | 0–7, median 0 |
| poutcome | cat | history | 3 | nonexistent 86.3%, failure 10.3%, success 3.3% |
| emp_var_rate, cons_price_idx, cons_conf_idx, euribor3m, nr_employed | num | economy | 10 / 26 / 26 / 316 / 11 | national indicators repeated across many clients (quarterly/monthly/daily), not client attributes |
| y | cat | target | 2 | 11.27% yes: imbalanced |

Numeric summary (quartiles built in SQL with `ROW_NUMBER`) [Q1.4]: age 17/32/38/47/98 (min/p25/median/p75/max), campaign 1/1/2/3/56, duration 0/102/180/319/4,918 sec (right-skewed, mean 258 > median 180), pdays (excluding 999) 0–27, median 6.

## 3. `unknown` values [Q1.7–Q1.9]
| Field | unknown rows | % | conversion if unknown | conversion if known |
|---|---|---|---|---|
| credit_default | 8,597 | 20.87 | 5.15% | 12.88% |
| education | 1,731 | 4.20 | 14.50% | 11.12% |
| housing = loan | 990 | 2.40 | 10.81% | 11.28% |
| job | 330 | 0.80 | 11.21% | 11.27% |
| marital | 80 | 0.19 | 15.00% | 11.26% |

- 74.0% of rows have no unknown field, 21.9% have one, 4.0% have two or more.
- `housing` and `loan` are unknown for exactly the same 990 clients (0 rows where only one is unknown), so they are one missingness event, probably "not asked/recorded".
- **Decision:** keep `unknown` as its own category rather than imputing. It is not random: `credit_default = unknown` converts at 5.15% vs 12.88%, so it carries signal (it is probably linked to the 2008 telephone-heavy period; this is a hypothesis to test in the segmentation module, not a conclusion).

## 4. What `pdays = 999` really means [Q1.10–Q1.12]
The data description says "999 = client was not previously contacted". The data show this is **not fully true**:

| pdays | previous | poutcome | rows | conversion |
|---|---|---|---|---|
| 999 | 0 | nonexistent | 35,563 | 8.83% |
| 999 | >0 | failure | **4,110** | 12.94% |
| <999 | >0 | success | 1,373 | 65.11% |
| <999 | >0 | failure | 142 | 51.41% |

- 39,673 rows (96.3%) have 999. Of these only 35,563 were really never contacted; **4,110 had earlier contacts (all failures) but no recorded date**. No row has `pdays < 999` with `previous = 0`, and no "success" has 999.
- **Treatment:** 999 is a missing-value sentinel for "no recorded days since last contact". Never use it as a number (it would read as "999 days ago"). Use `previous > 0` for "contacted before" and `pdays` (set to NULL when 999) only for recency among the 1,515 rows that have it.
- Recency among those 1,515 rows: 0–3 days 65.25%, 4–6 days 66.15%, 7–10 days 60.31%, 11–15 days 57.83%, 16+ days 52.63% (38 rows): a weak decay, with small samples at the long end.

## 5. Time: the file has no year [Q1.13, Q1.14, Q2.11]
The documentation says the file is sorted by date, from May 2008 to Nov 2010. I keep file order in `row_id` and infer the year: a new year starts when the month number drops versus the previous row. This finds exactly two year changes and gives 2008-05…2008-12 (27,690 rows), 2009-03…2009-12 (11,440) and 2010-03…2010-11 (2,058), matching the documented range. Year is **inferred, not given** (an assumption I will state in the viva). Months with very few rows: 2008-10 (67) and 2008-12 (10).

## 6. Call duration [Q1.15]
Average duration is 553 s for "yes" vs 221 s for "no", and the 4 rows with duration 0 are all "no". The duration only exists after the call ends, and the call outcome is known at the same moment, so using it to decide **whom to call** is impossible in practice and would inflate any model. It is profiled here and excluded from every targeting analysis. (Quantifying the inflation is a later module.)

## 7. The funnel [Q2.1–Q2.11]
- **Overall:** 41,188 clients, 105,754 calls, 4,640 deposits → 11.27% per client, **4.39% per call, 22.8 calls per deposit**. 23,546 clients (57.2%) were called more than once; these repeat calls (64,566) are 61.1% of all calls.
- **By attempt number [Q2.2, Q2.3]:** marginal conversion on call 1…8 = 5.58%, 5.14%, 4.42%, 3.26%, 2.41%, 2.22%, 1.58%, 0.96%. The first three calls produce 88.04% of all deposits using 73.5% of all calls. Calls 6–10 yield 1.58%, calls 11–20 yield 0.60% and calls 21+ yield 0.09% (1 deposit in 1,072 calls) [Q2.3].
- **By previous outcome [Q2.4]:** success 65.11% (95% CI 62.55–67.59), failure 14.23% (13.21–15.31), nonexistent 8.83% (8.54–9.13). Previous-success clients are 3.3% of clients but 19.3% of deposits; they need 2.8 calls per deposit vs 30.2 for never-contacted clients.
- **By contact type [Q2.5, Q2.6]:** cellular 14.74% (14.31–15.17) vs telephone 5.23% (4.89–5.60), non-overlapping intervals; per call 6.13% vs 1.84% (16.3 vs 54.5 calls per deposit). The gap remains inside each year (2008: 5.72 vs 3.93, 2009: 19.91 vs 14.65, 2010: 57.66 vs 28.35), so it is not only a timing effect, but customer mix is still not controlled.
- **By month [Q2.7, Q2.8, Q2.11]:** May has 33.4% of clients and converts at 6.43%; March, September, October and December have 1.3–1.7% of clients each and convert at 44–51%. **Do not read this as seasonality:** conversion by year is 4.84% (2008), 19.48% (2009), 52.14% (2010) while the number of clients fell from 27,690 to 2,058. The month effect is mixed with a change in how the campaign was run (and the economic context), so month cannot be separated from year here.
- Previous-outcome and contact attempt curves [Q2.9, Q2.10] show the same decline with the call number inside each segment (e.g. never-contacted: 4.19%, 3.82%, 3.48%, 2.68%, 2.05% for calls 1–5; previous-success clients still convert 24.8% on call 4).

## 8. After which attempt do calls stop being worth it? [Q3.1–Q3.6]
A call is worth making if P(deposit on that call) ≥ **break-even rate = cost per call ÷ value of a deposit**. Neither cost nor value is in the data, so I give (A) a data-driven answer and (B) a sensitivity table.

**(A) Benchmark rule: keep calling while the marginal conversion is at least the campaign's own average yield per call (4.39%).** Call 3 converts at 4.42% (CI 4.08–4.79), call 4 at 3.26% (CI 2.89–3.68), and the Wilson intervals show call 4 is significantly lower than call 3 [Q3.6]. **Answer: calls beyond the 3rd are not worth it.** Capping at 3 calls per client would have (historical, actual outcomes) saved **28,044 calls (26.5%)** and lost **555 deposits (11.96%)**, raising yield per call from 4.39% to 5.26% [Q3.2, Q3.5]. Those 28,044 calls produced only 1.98% yield (50.5 calls per deposit).

**(B) Sensitivity [Q3.4, Q3.5]:**
| break-even rate | a deposit is worth… | cutoff (calls per client) | calls saved | deposits lost |
|---|---|---|---|---|
| 1% | 100 calls | 7 | 9,634 (9.1%) | 73 (1.6%) |
| 2% | 50 calls | 6 | 12,040 (11.4%) | 111 (2.4%) |
| 3% | 33 calls | 4 | 20,409 (19.3%) | 306 (6.6%) |
| 4.39% (benchmark) | 22.8 calls | 3 | 28,044 (26.5%) | 555 (12.0%) |
| 5% | 20 calls | 2 | 41,020 (38.8%) | 1,129 (24.3%) |
| ≥ 7.5% | ≤ 13 calls | 0 (even call 1 is 5.58%, so no call pays) | | |

**Limits (state these before the examiner does):**
1. The marginal rates are *conditional on being called again*, not the causal effect of an extra call: clients reaching call 8 are a self-selected, hard-to-convert group, and the bank chose whom to keep calling.
2. "Deposits lost" assumes the clients converted after the cap would not have converted earlier or differently: it is the observed count, not a forecast.
3. The data records only the last call's outcome; I assume earlier calls were "no".
4. One cutoff for everyone is a simplification: segments differ (Q2.9, Q2.10), which is what a segment-specific rule in the later modules should exploit.
5. Beyond call ~11 there are too few calls to estimate rates precisely (wide intervals), so I rely on the benchmark rule and bands, not on single high attempt numbers.

## 9. Things to carry into the next modules
- Duration is excluded from targeting; `pdays = 999` becomes NULL plus `previous > 0`.
- Conversion rose from 4.8% to 52% across the three years while volume collapsed, so a **time-ordered hold-out** will be tested on a very different period from the training period; evaluate calls-saved vs deposits-lost, not accuracy alone.
- `credit_default` has 3 "yes" rows (useless); `housing`/`loan` share missingness.

