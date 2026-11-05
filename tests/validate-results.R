# Verify consequential measurement rules and the exported browser contract.
suppressPackageStartupMessages({library(tidyverse); library(jsonlite)})
r <- fromJSON("data/results/draft-results.json", simplifyVector = FALSE)
picks <- fromJSON("data/results/draft-results.json")$picks
windows <- read_csv("data/private/.source-player-windows.csv", show_col_types = FALSE)
ledger <- read_csv("data/private/.source-draft-season-ledger.csv", show_col_types = FALSE)
main_all <- windows |> filter(horizon == 4, eligible)
main <- main_all |> filter(complete)
close <- function(a, b, tolerance = 1e-5) stopifnot(all(abs(a - b) < tolerance))
stopifnot(r$meta$bootstrap_repetitions >= 2000,
          identical(picks$pick, 1:60), nrow(main_all) == r$meta$n_drafted,
          nrow(main) == r$meta$n_complete,
          r$meta$n_complete + r$meta$n_unresolved == r$meta$n_drafted,
          r$meta$n_no_nba + r$meta$n_rate == r$meta$n_complete,
          sum(picks$n_drafted) == r$meta$n_drafted,
          sum(picks$n) == r$meta$n_complete,
          sum(picks$n_rate) == r$meta$n_rate,
          sum(picks$n_unresolved) == r$meta$n_unresolved,
          all(picks$mean_war_low <= picks$mean_war_high),
          all(picks$expected_war_low <= picks$expected_war_high))
stopifnot(all(is.na(main_all$war[!main_all$complete])),
          all(main$war[main$no_nba_appearance] == 0),
          all(is.na(main$lebron[main$no_nba_appearance])),
          all(ledger$observed_war[ledger$status == "no_nba_appearance"] == 0),
          all(is.na(ledger$observed_war[ledger$status %in% c("played_missing_metric", "metric_without_participation")])) )
independent_opportunity <- main_all |> group_by(pick) |>
  summarise(probability_nba = mean(played), n_nba = sum(played), mean_minutes = mean(minutes), .groups = "drop")
close(picks$probability_nba, independent_opportunity$probability_nba)
close(picks$n_nba, independent_opportunity$n_nba)
close(picks$mean_minutes, independent_opportunity$mean_minutes)
for (i in seq_along(r$picks)) {
  pick <- r$picks[[i]]
  data <- main |> filter(.data$pick == .env$i)
  close(pick$mean_war, mean(data$war))
  close(pick$median_war, median(data$war))
  # This catches accidentally matching comps against the entire cohort.
  close(pick$historical_comps[[2]]$target_war, median(data$war))
  close(pick$trade_equivalent$target_annual_war, pick$expected_war / 4)
  for (comp in pick$historical_comps) {
    stopifnot(all(c("target_war", "target_minutes", "target_lebron", "war", "minutes", "lebron") %in% names(comp)))
    if (!is.null(comp$player)) {
      actual <- main |> filter(player == comp$player, draft_year == comp$draft_year)
      stopifnot(nrow(actual) == 1)
      close(comp$war, actual$war)
      close(comp$lebron, actual$lebron)
      close(comp$minutes, actual$minutes)
    } else {
      stopifnot(comp$target_minutes == 0, comp$minutes == 0, comp$war == 0,
                is.null(comp$target_lebron), is.null(comp$lebron))
    }
  }
}
folds <- read_csv("data/results/model-fold-errors.csv", show_col_types = FALSE)
stopifnot(!any(folds$draft_year %in% r$summary$test_years),
          all(folds$draft_year %in% r$summary$development_years))
models <- fromJSON("data/results/draft-results.json")$models
rate_models <- fromJSON("data/results/draft-results.json")$rate_analysis$models
stopifnot(sum(models$selected) == 1, sum(rate_models$selected) == 1,
          models$model[models$selected] == r$summary$selected_model,
          rate_models$model[rate_models$selected] == r$rate_analysis$selected_model)
strict <- main_all |> filter(draft_year >= 2012)
stopifnot(all(strict$complete), nrow(strict) == 658)
metric <- read_csv("data/private/.source-lebron-seasons.csv", show_col_types = FALSE)
stopifnot(!anyDuplicated(paste(metric$bref_id, metric$season_end)),
          all(metric$bref_id[metric$nba_id == 1641707] == "hendrta01"))
t <- fromJSON("data/results/tier-diagnostics.json")
stopifnot(identical(t$meta$development_years, 2009:2019), identical(t$meta$test_years, 2020:2022),
          sum(t$held_out$war$n_measured) == 178, sum(t$held_out$lebron$n_measured) == 166,
          sum(t$opportunity$all_eligible$n_drafted) == 838,
          sum(t$opportunity$all_eligible$n_nba_minutes) == 745,
          sum(t$opportunity$test$n_drafted) == 178,
          sum(t$opportunity$test$n_nba_minutes) == 166)
for (outcome in c("war", "lebron")) {
  selection <- t$model_selection[[outcome]]
  candidate_models <- if (outcome == "war") models else rate_models
  best <- candidate_models |> slice_min(cv_rmse, n = 1, with_ties = FALSE)
  close(selection$one_se_cutoff, best$cv_rmse + best$cv_se, tolerance = 2e-6)
  stopifnot(selection$best_cv_model == best$model)
  data <- if (outcome == "war") main else main |> filter(is.finite(lebron)) |> mutate(war = lebron)
  train <- data |> filter(draft_year <= 2019)
  test <- data |> filter(draft_year >= 2020)
  # Independently verify both current selected fits with training classes only.
  stopifnot(selection$selected_model == if (outcome == "war") "log" else "mean")
  prediction <- if (outcome == "war") as.numeric(predict(lm(war ~ log(pick), data = train), test)) else rep(mean(train$war), nrow(test))
  independent <- test |> mutate(prediction = prediction,
                                tier = cut(pick, c(0,5,14,30,60), labels = c("1–5", "6–14", "15–30", "31–60"))) |>
    group_by(tier) |> summarise(observed = mean(war), predicted = mean(prediction),
                               error = mean(prediction - war), rmse = sqrt(mean((prediction - war)^2)), .groups = "drop")
  close(t$held_out[[outcome]]$observed_mean, independent$observed)
  close(t$held_out[[outcome]]$predicted_mean, independent$predicted)
  close(t$held_out[[outcome]]$mean_signed_error, independent$error)
  close(t$held_out[[outcome]]$rmse, independent$rmse)
}
message("Validated coverage, all 60 comp targets/actuals, opportunity denominators, class holdouts, numerical model-selection cutoffs and training-only tier diagnostics.")
source("tests/validate-refinements.R")
validate_refinements()
