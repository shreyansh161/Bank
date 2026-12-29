# Evaluation table: time-ordered hold-out (test = newest 30% of the file)

Target: 80% of the test-period deposits. Cost of a client = calls the actual campaign made to that client.

| strategy | ROC_AUC | PR_AUC | calls_to_80%_deposits | 95%_CI_calls | %_of_all_actual_calls | calls_saved_vs_actual_campaign_% | 95%_CI_saved_% | calls_saved_vs_random_order_% | deposits_in_top_20%_clients_% | deposits_in_top_30%_clients_% | deposits_per_100_calls |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Scorecard (integer points) | 0.68 | 0.45 | 17135.66 | [16,406, 17,854] | 66.05 | 27.52 | [24.6, 30.4] | 17.45 | 41.92 | 52.47 | 14.16 |
| Scorecard A (data-driven features only) | 0.59 | 0.33 | 19147.80 | [18,504, 19,844] | 73.81 | 19.01 | [16.4, 21.5] | 7.76 | 29.66 | 41.43 | 12.68 |
| Logistic extended (+month, economy) | 0.73 | 0.42 | 12404.20 | [11,944, 12,911] | 47.82 | 47.53 | [45.2, 49.9] | 40.25 | 37.67 | 53.72 | 19.57 |
| Gradient boosting benchmark (+month, economy) | 0.68 | 0.39 | 15242.20 | [14,699, 15,899] | 58.75 | 35.53 | [33.0, 37.7] | 26.57 | 33.42 | 48.71 | 15.92 |
| K-means segments (ranked by train conversion) | 0.60 | 0.30 | 17441.08 | [17,036, 17,917] | 67.23 | 26.23 | [24.4, 28.0] | 15.98 | 26.24 | 38.53 | 13.92 |
| Rule-based segments (ranked by train conversion) | 0.66 | 0.43 | 17810.91 | [17,404, 18,233] | 68.66 | 24.67 | [23.3, 26.2] | 14.20 | 41.66 | 49.47 | 13.63 |
| Previous-outcome rule only | 0.60 | 0.38 | 19565.66 | [19,241, 19,889] | 75.42 | 17.24 | [16.2, 18.3] | 5.75 | 35.60 | 41.86 | 12.41 |
| ACTUAL campaign (chronological order) | nan | nan | 23642.80 | [23,250, 24,052] | 91.14 | 0.00 | reference | -13.89 | 20.00 | 30.00 | 10.27 |
| Random order (mean of 300 shuffles) | 0.50 | 0.25 | 20758.44 | [20,390, 21,141] | 80.02 | 12.20 |  | 0.00 | 20.00 | 30.00 | 11.69 |
| Oracle (perfect foresight, NOT achievable) | nan | nan | 3223.60 |  | 12.43 | 86.37 |  | 84.47 | nan | nan | 75.29 |

## Other deposit targets

| deposit_target | actual_campaign_calls | scorecard_calls | random_order_calls | scorecard_saving_vs_actual_% | scorecard_saving_vs_random_% |
|---|---|---|---|---|---|
| 60% | 21382 | 9679 | 15565 | 54.70 | 37.80 |
| 70% | 22551 | 13518 | 18159 | 40.10 | 25.60 |
| 80% | 23642 | 17135 | 20753 | 27.50 | 17.40 |
| 90% | 24772 | 21038 | 23347 | 15.10 | 9.90 |
| 95% | 25347 | 23342 | 24644 | 7.90 | 5.30 |

## Scorecard + attempt cap

| policy (scorecard order + cap) | max_share_of_deposits_reachable_% | calls_to_80%_of_all_deposits | saving_vs_actual_campaign_% |
|---|---|---|---|
| no cap | 100.00 | 17135 | 27.50 |
| cap 5 calls per client | 98.10 | 17000 | 28.10 |
| cap 3 calls per client | 91.40 | 17298 | 26.80 |
| cap 2 calls per client | 79.90 | not reachable |  |

## Robustness to the split point

| training period | test clients | test_conversion_% | n_features_chosen | test_AUC | actual_campaign_calls_to_target | scorecard_calls_to_target | scorecard_saving_% | random_order_saving_% |
|---|---|---|---|---|---|---|---|---|
| train first 60% | 16476 | 21.00 | 3 | 0.63 | 31640 | 24081 | 23.90 | 13.40 |
| train first 70% | 12357 | 24.60 | 4 | 0.68 | 23642 | 17135 | 27.50 | 12.20 |
| train first 80% | 8238 | 30.80 | 5 | 0.69 | 15813 | 11016 | 30.30 | 10.30 |