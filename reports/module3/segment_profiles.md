# Segment profiles

Conversion = deposits / clients. CI = Wilson 95%. train/test = oldest 70% / newest 30% of the file.

## Rule-based segments

| segment | rule | priority_rank | suggested_treatment | clients | share_% | conversion_% | ci_low_% | ci_high_% | calls_per_deposit | avg_age | pct_prev_contact | pct_cellular | pct_with_loan | top_job_group | train_conv_% | test_conv_% | train_clients | test_clients |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 Warm: previous campaign success | poutcome = success | 1 | call first, personal follow-up, cellular | 1373 | 3.33 | 65.11 | 62.55 | 67.59 | 2.78 | 42.02 | 100.00 | 92.50 | 61.84 | admin_technical | 14.00 | 67.04 | 50 | 1323 |
| 2 Re-engage: previous campaign failure | poutcome = failure | 4 | second wave after warm leads, max 3 attempts | 4252 | 10.32 | 14.23 | 13.21 | 15.31 | 14.09 | 39.95 | 100.00 | 92.94 | 61.34 | admin_technical | 5.88 | 16.64 | 952 | 3300 |
| 3 Students & retirees (new) | job is student or retired | 2 | targeted offer, cellular, max 3 attempts | 1926 | 4.68 | 20.87 | 19.12 | 22.74 | 12.06 | 49.90 | 0.00 | 66.61 | 58.00 | student_retired | 10.10 | 34.89 | 1089 | 837 |
| 4 Young adults under 30 (new) | age < 30 (not above) | 3 | short script, cellular, max 3 attempts | 4228 | 10.27 | 11.19 | 10.27 | 12.17 | 23.39 | 26.88 | 0.00 | 61.14 | 58.56 | admin_technical | 6.96 | 21.70 | 3016 | 1212 |
| 5 Manual & service workers (new) | job is blue-collar, services or housemaid | 6 | lowest priority: only if capacity is left, max 2 attempts | 10945 | 26.57 | 6.22 | 5.78 | 6.69 | 42.71 | 41.63 | 0.00 | 50.80 | 57.18 | manual_service | 4.77 | 12.10 | 8771 | 2174 |
| 6 Mainstream: all other clients | everyone else | 5 | standard queue, max 3 attempts | 18464 | 44.83 | 8.58 | 8.19 | 9.00 | 31.39 | 40.92 | 0.00 | 62.25 | 58.63 | admin_technical | 5.38 | 22.22 | 14953 | 3511 |

## K-means clusters (fitted on the training period)

| segment | priority_rank | clients | share_% | conversion_% | ci_low_% | ci_high_% | calls_per_deposit | avg_age | pct_prev_contact | pct_cellular | pct_with_loan | top_job_group | train_conv_% | test_conv_% | train_clients | test_clients |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| C0: manual service, age ~40, no previous contact | 5 | 12648 | 30.71 | 6.44 | 6.03 | 6.88 | 41.09 | 39.59 | 0.00 | 51.53 | 57.23 | manual_service | 4.88 | 12.51 | 10058 | 2590 |
| C1: admin technical, age ~38, no previous contact | 4 | 14817 | 35.97 | 9.33 | 8.87 | 9.81 | 29.04 | 38.35 | 0.00 | 64.68 | 59.06 | admin_technical | 5.65 | 23.55 | 11773 | 3044 |
| C2: admin technical, age ~40, previous failure | 2 | 5625 | 13.66 | 26.65 | 25.51 | 27.82 | 7.34 | 40.45 | 100.00 | 92.84 | 61.46 | admin_technical | 6.29 | 31.06 | 1002 | 4623 |
| C3: management business, age ~42, no previous contact | 3 | 5021 | 12.19 | 8.68 | 7.94 | 9.49 | 30.19 | 41.54 | 0.00 | 58.30 | 57.44 | management_business | 5.81 | 20.04 | 4008 | 1013 |
| C4: student retired, age ~47, no previous contact | 1 | 3077 | 7.47 | 16.51 | 15.24 | 17.86 | 15.69 | 46.58 | 0.00 | 61.55 | 58.60 | student_retired | 7.74 | 32.57 | 1990 | 1087 |