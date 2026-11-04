# Verify consequential measurement rules and the exported browser contract.
suppressPackageStartupMessages({library(tidyverse); library(jsonlite)})
r <- fromJSON("draft-results.json", simplifyVector = FALSE)
picks <- fromJSON("draft-results.json")$picks
windows <- read_csv(".source-player-windows.csv", show_col_types = FALSE)
ledger <- read_csv(".source-draft-season-ledger.csv", show_col_types = FALSE)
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
    if (!is.null(comp$player)) {
      actual <- main |> filter(player == comp$player, draft_year == comp$draft_year)
      stopifnot(nrow(actual) == 1)
      close(comp$war, actual$war)
      close(comp$lebron, actual$lebron)
    }
  }
}
folds <- read_csv("model-fold-errors.csv", show_col_types = FALSE)
stopifnot(!any(folds$draft_year %in% r$summary$test_years),
          all(folds$draft_year %in% r$summary$development_years))
models <- fromJSON("draft-results.json")$models
rate_models <- fromJSON("draft-results.json")$rate_analysis$models
stopifnot(sum(models$selected) == 1, sum(rate_models$selected) == 1,
          models$model[models$selected] == r$summary$selected_model,
          rate_models$model[rate_models$selected] == r$rate_analysis$selected_model)
strict <- main_all |> filter(draft_year >= 2012)
stopifnot(all(strict$complete), nrow(strict) == 658)
metric <- read_csv(".source-lebron-seasons.csv", show_col_types = FALSE)
stopifnot(!anyDuplicated(paste(metric$bref_id, metric$season_end)),
          all(metric$bref_id[metric$nba_id == 1641707] == "hendrta01"))
message("Validated coverage, nonparticipants, rate/WAR separation, all 60 comps, opportunity denominators, model holdouts and source identity.")
