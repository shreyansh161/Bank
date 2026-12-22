# Statistics Memo — Module 2: Channels, Months, Economic Context and Duration Leakage

**To:** Campaign management / assessors  **From:** [your name]  **Project:** Bank Telemarketing Funnel Analytics (UCI *bank-additional-full*, 41,188 calls, 4,640 deposits = 11.27%)
**Evidence:** every figure below is produced in `statistical_analysis.ipynb` (section numbers in brackets).

## 1. Bottom line
1. **Cellular beats telephone, and the gap survives controlling for time** (odds ratio 3.1 crude, about 1.7 to 2 once the period is held fixed), but the size of the gap is not constant across years.
2. **Month differences are real but are not evidence of seasonality**: month, year, campaign size and the economy moved together.
3. **Economic indicators are associated with success but the association is not shown to be causal**; once time is accounted for the data cannot separate a euribor effect from none.
4. **Call duration must never be used for targeting.** Adding it inflates ROC-AUC by 0.15 (random CV) and 0.15 (time-ordered test), PR-AUC by 37 to 42%, and makes a targeting rule look roughly a quarter to a third better than any rule that can actually be run.

## 2. Data and method (short)
One row = one client's last contact; conversion = share of `y = yes`. The file has no year, so the calendar is rebuilt from file order (it is sorted by date, May 2008 to Nov 2010): 2008 = 27,690 rows, 2009 = 11,440, 2010 = 2,058 (reconciled with the Module 1 SQL: cellular 14.74%). Intervals are **Wilson 95%** (checked against SciPy). Group differences use **chi-square tests of independence with Cramér's V** (all expected counts ≥ 5 unless stated), **Cochran–Mantel–Haenszel** tests to control for period, and **Holm correction** for multiple comparisons. With 41k rows almost every difference is "significant", so effect sizes and intervals are what matter.

## 3. Findings

### 3.1 Contact channel and month [§1]
| | Clients | Conversion | 95% CI (Wilson) |
|---|---|---|---|
| Cellular | 26,144 | 14.74% | 14.31 – 15.17 |
| Telephone | 15,044 | 5.23% | 4.89 – 5.60 |

* Channel × outcome: χ² = 863.3 (1 df), p < 1e-180, **V = 0.145**; risk difference 9.51 points (8.94 – 10.06); crude odds ratio 3.13 (2.89 – 3.39).
* **Controlling for time:** CMH by year: χ² = 128.3, p < 1e-28, Mantel–Haenszel OR 1.66 (Woolf 1.65, 1.51 – 1.81); by 24 year-months: OR 1.98 (Woolf 1.84, 1.61 – 2.10). So most of the gap persists, but roughly half of the crude gap (in log-odds) was timing: about 91% of telephone calls were made in 2008, when conversion was only 4.8%.
* **Not homogeneous:** odds ratio 1.48 (1.33 – 1.66) in 2008, 1.45 (1.20 – 1.75) in 2009, **3.44** (2.70 – 4.38) in 2010 (heterogeneity p ≈ 1e-9).
* **Month:** χ² = 3,101 (9 df), p ≈ 0, **V = 0.27**. Highest: Mar 50.5% (46.4 – 54.7), Dec 48.9% (41.7 – 56.1), Sep 44.9%, Oct 43.9%; lowest: May 6.4% (6.0 – 6.9). After Holm correction 7 of 10 months differ from the rest (Jun, Aug, Nov do not).
* **Why this is not seasonality:** the high months have few calls (182 to 718 clients) and occur in 2009–10; conversion by year is 4.8%, 19.5%, 52.1% while volume fell from 27,690 to 2,058 clients. Across 24 year-months conversion and calling volume have a Spearman correlation of **−0.75**: big calling waves convert worst.

### 3.2 Economic indicators [§2]
| Measure | Value |
|---|---|
| Client-level correlation with success | euribor3m −0.31, nr_employed −0.36, emp_var_rate −0.30, cons_price_idx −0.14, cons_conf_idx +0.06 |
| Lowest vs higher euribor quintile | 29.7% (0.63 – 1.30) vs 3.6 – 5.5% (top three quintiles) |
| Period-level correlation (24 periods) | euribor3m **−0.86** (−0.94 to −0.70), nr_employed −0.91 |
| After removing linear time trends | −0.63 (−0.82 to −0.30); month-to-month changes −0.57 (p = 0.005) |
| Circular-shift permutation test | p ≈ 0.04 (naive test p ≈ 1e-7) |
| Odds ratio per +1 SD euribor (all clients) | euribor only 0.39 (cluster CI 0.28 – 0.51); **+ time trend 0.78 (0.37 – 1.25)**; + channel, previous outcome, attempt 0.76 (0.36 – 1.22) |

* The 41k clients share only about 24 economic situations: the **effective sample is the number of periods**. A row-level bootstrap interval (0.74 – 0.83) is far too narrow; the cluster interval by year-month includes 1.
* euribor, employment variation and number employed are near-duplicates (r = 0.91 – 0.97), so their separate effects cannot be told apart.
* Euribor fell from 3.05 – 5.04 (2008) to 0.63 – 1.81 (2009–10): **100% of later clients lie below the lowest 2008 value**, so any model using it must extrapolate.
* **Caution:** the campaign itself changed over the same months (fewer, better-selected calls), so the economy cannot be separated from the campaign. These are associations, not causal effects; correlations between two trending series are expected to be strong even when unrelated.

### 3.3 Duration leakage [§3]
Duration is known only when the call ends, which is also when the outcome is known. Successful calls average 553 s vs 221 s (medians 449 vs 164 s); only 1 of 4,286 calls of 60 s or less succeeded, against 48.6% of calls over 600 s; the four zero-length calls are all "no". Duration alone ranks yes above no with AUC 0.82.

| Evaluation (same model, same folds) | ROC-AUC without → with duration | PR-AUC without → with |
|---|---|---|
| Random 5-fold CV | 0.802 → 0.949 (+0.147, +18%) | 0.469 → 0.665 (+42%) |
| Time-ordered hold-out (train first 70%, test last 30%) | **0.636** → 0.788 (+0.152, +24%) | 0.369 → 0.504 (+37%) |
| Expanding-window folds (4), mean | 0.500 → 0.811 | 0.198 → 0.481 |

* On the time-ordered test, calling the top 30% of clients by score captures **45.0%** of deposits with a legitimate model but would *appear* to capture **57.8%** with duration (lift 1.50 vs 1.93); top 20%: 33.6% vs 44.3%; top 50%: 64.6% vs 81.4%. Permutation importance: duration costs 0.21 AUC when shuffled, about 4× the next feature.
* The honest performance of a targeting rule is the **"without duration" time-ordered figure (AUC about 0.64)**. In the expanding-window folds the legitimate model is unstable (AUC 0.41 – 0.60) because the regime changes between periods (yes rate 5.6% in training vs 24.6% in the test period).

## 4. Assumptions and limitations
* Rows are treated as independent clients; calls in the same month share conditions, so p-values are optimistic (hence cluster-based intervals where it matters).
* The year is **inferred** from file order (consistent with the documented May 2008 – Nov 2010 span).
* Stratified tests control for period only, not for who was chosen for each channel.
* The bootstrap intervals use fixed seeds (150 cluster and 60 row resamples), so values can vary slightly with library versions.
* No causal claim is made for the economic indicators or for the channel effect.

## 5. Implications for the targeting rule (next modules)
1. Exclude `duration` from every model, rule and segmentation; label it a post-call field.
2. Use channel and previous outcome as inputs; do not expect the same lift in every period.
3. Evaluate on a **time-ordered hold-out** and report calls saved vs deposits lost, not random-CV accuracy.
4. Treat economic indicators as context, with an explicit warning about extrapolation.

---
