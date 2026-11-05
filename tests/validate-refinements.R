# Check only the new display/annualization fields; no bootstrap is refitted.
suppressPackageStartupMessages({library(tidyverse); library(jsonlite)})
validate_refinements <- function() {
  results <- read_json("data/results/draft-results.json", simplifyVector = FALSE)
  actual <- fromJSON("data/results/actual-outcomes.json")$players
  expected <- read_csv("data/private/.source-player-windows.csv", show_col_types = FALSE) |>
    filter(horizon == 4, eligible) |> arrange(pick, draft_year)
  ledger <- read_csv("data/private/.source-draft-season-ledger.csv", show_col_types = FALSE) |>
    filter(since_draft <= 4, draft_year <= 2022)
  close <- function(a, b, tolerance = 2e-6) {
    stopifnot(identical(is.na(a), is.na(b)), all(abs(a - b) < tolerance, na.rm = TRUE))
  }
  stopifnot(nrow(actual) == 838, identical(actual$player, expected$player),
            sum(actual$complete_war) == 828, sum(actual$no_nba_in_window) == 93)
  close(actual$war, expected$war)
  close(actual$minutes, expected$minutes)
  close(actual$lebron, expected$lebron)
  for (i in seq_along(results$picks)) {
    pick <- results$picks[[i]]
    source <- expected |> filter(pick == .env$i, complete)
    stopifnot(length(pick$same_slot_examples) == 3)
    for (example in pick$same_slot_examples) {
      stopifnot(example$draft_pick == i, example$same_slot)
      target <- as.numeric(quantile(source$war, example$percentile))
      close(example$target_war, target)
      chosen <- source |> filter(player == example$player, draft_year == example$draft_year)
      stopifnot(nrow(chosen) == 1)
      close(example$war, chosen$war)
      close(example$minutes, chosen$minutes)
      close(example$war_mismatch, chosen$war - target)
      close(abs(example$war_mismatch), min(abs(source$war - target)))
      if (chosen$minutes == 0) stopifnot(is.null(example$lebron), example$no_nba_in_window)
    }
    for (comp in pick$historical_comps) {
      close(comp$war_mismatch, comp$war - comp$target_war)
      close(comp$minutes_mismatch, comp$minutes - comp$target_minutes)
      stopifnot(comp$war_mismatch_exceeds_slot_iqr == (abs(comp$war - comp$target_war) > max(IQR(source$war),1e-6)))
    }
  }
  # Independent per-player reconstruction of debut and seasonal exposure facts.
  for (i in seq_len(nrow(expected))) {
    seasons <- ledger |> filter(bref_id == expected$bref_id[i])
    played_years <- seasons$since_draft[!is.na(seasons$observed_games) & seasons$observed_games > 0]
    stopifnot(actual$no_nba_in_window[i] == (length(played_years) == 0),
              actual$delayed_debut[i] == (length(played_years) > 0 && min(played_years) > 1),
              actual$at_least_1000_minutes[i] == (expected$minutes[i] >= 1000),
              actual$has_1000_minute_season[i] == any(seasons$observed_minutes >= 1000, na.rm = TRUE))
  }
  tiers <- fromJSON("data/results/tier-diagnostics.json")
  for (scope in c("all_eligible", "test")) {
    data <- if (scope == "test") actual |> filter(draft_year >= 2020) else actual
    data <- data |> mutate(tier = cut(pick,c(0,5,14,30,60),labels = c("1–5","6–14","15–30","31–60")))
    for (row in seq_len(4)) {
      group <- data |> filter(tier == levels(data$tier)[row])
      output <- tiers$opportunity[[scope]][row, ]
      stopifnot(output$n_drafted == nrow(group),
                output$n_1000_minutes == sum(group$minutes >= 1000),
                output$n_1000_minute_season == sum(group$has_1000_minute_season),
                output$n_1000_minutes_complete_war == sum(group$minutes >= 1000 & group$complete_war),
                output$n_1000_minute_season_measured_rate == sum(group$has_1000_minute_season & is.finite(group$lebron)),
                output$n_delayed_debut == sum(group$delayed_debut),
                output$n_no_debut_in_window == sum(group$no_nba_in_window))
    }
  }
  trade <- fromJSON("data/results/trade-benchmarks.json")
  pool <- read_csv("data/private/.source-current-contract-pool.csv", show_col_types = FALSE)
  stopifnot(trade$default_comparison == "annual", nrow(trade$annual_matches) == 180)
  for (i in seq_len(nrow(trade$annual_matches))) {
    row <- trade$annual_matches[i, ]
    available <- pool |> filter(cap_hit <= row$budget)
    source <- available |> filter(nba_id == row$nba_id)
    stopifnot(nrow(source) == 1, row$comparison_seasons == 1)
    close(row$target_annual_war, results$picks[[row$pick]]$expected_war / 4)
    close(row$war, source$war)
    close(row$scenario_war, source$war)
    close(row$annual_difference, source$war - row$target_annual_war)
    close(abs(row$annual_difference), min(abs(available$war - row$target_annual_war)))
  }
  message("Validated 180 annual signed-pool matches, 180 same-slot examples, all 838 actual outcomes and playing-time/debut denominators; no bootstrap refit.")
  source("tests/validate-career-diagnostics.R")
  validate_career_diagnostics()
}
if (sys.nframe() == 0L) validate_refinements()
