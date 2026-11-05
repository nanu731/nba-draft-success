# Rebuild: Rscript scripts/collect-data.R --offline; Rscript scripts/analyze-draft.R
# No fitting uses the incomplete 2023-2025 four-season cohorts.
suppressPackageStartupMessages({
  library(tidyverse)
  library(jsonlite)
})
set.seed(20261104)
bootstrap_repetitions <- as.integer(Sys.getenv("NBA_BOOTSTRAPS", "2000"))
draft <- read_csv("data/private/.source-draft-selections.csv", show_col_types = FALSE)
participation <- read_csv("data/private/.source-participation.csv", show_col_types = FALSE)
metric <- read_csv("data/private/.source-lebron-seasons.csv", show_col_types = FALSE)
stopifnot(!anyDuplicated(draft$bref_id),
          !anyDuplicated(paste(participation$bref_id, participation$season_end)),
          !anyDuplicated(paste(metric$bref_id, metric$season_end)))

ledger <- crossing(draft, since_draft = 1:8) |>
  mutate(season_end = draft_year + since_draft, elapsed = season_end <= 2026) |>
  left_join(participation |> select(bref_id, season_end, participation_games = games,
                                    participation_minutes = minutes), by = c("bref_id", "season_end")) |>
  left_join(metric |> select(-player, -team), by = c("bref_id", "season_end")) |>
  mutate(status = case_when(
    !elapsed ~ "incomplete_follow_up",
    !is.na(participation_games) & is.na(war) ~ "played_missing_metric",
    is.na(participation_games) & !is.na(war) ~ "metric_without_participation",
    !is.na(participation_games) & !is.na(war) ~ "played_measured",
    TRUE ~ "no_nba_appearance"
  ),
  observed_games = if_else(status == "no_nba_appearance", 0, participation_games),
  observed_minutes = if_else(status == "no_nba_appearance", 0, participation_minutes),
  observed_war = if_else(status == "no_nba_appearance", 0, war))
write_csv(ledger, "data/private/.source-draft-season-ledger.csv")
exceptions <- ledger |> filter(elapsed, status %in% c("played_missing_metric", "metric_without_participation"))
write_csv(exceptions, "data/private/.source-coverage-exceptions.csv")
minute_checks <- ledger |> filter(status == "played_measured") |>
  mutate(game_difference = games - participation_games, minute_difference = minutes - participation_minutes)
write_csv(minute_checks |> filter(abs(game_difference) > 0 | abs(minute_difference) > 2),
          "data/private/.source-exposure-exceptions.csv")

make_window <- function(horizon) {
  ledger |> filter(since_draft <= horizon) |>
    group_by(draft_year, pick, bref_id, player) |>
    summarise(
      horizon = horizon, eligible = all(elapsed),
      unresolved_seasons = sum(status %in% c("played_missing_metric", "metric_without_participation")),
      complete = all(elapsed) & unresolved_seasons == 0,
      nba_seasons = sum(status == "played_measured" | status == "played_missing_metric"),
      games = if (all(elapsed)) sum(observed_games) else NA_real_,
      minutes = if (all(elapsed)) sum(observed_minutes) else NA_real_,
      war = if (all(elapsed) & unresolved_seasons == 0) sum(observed_war) else NA_real_,
      lebron = if (all(elapsed) & unresolved_seasons == 0 & sum(possessions, na.rm = TRUE) > 0) {
        sum(lebron * possessions, na.rm = TRUE) / sum(possessions, na.rm = TRUE)
      } else NA_real_,
      .groups = "drop"
    ) |> mutate(played = games > 0, no_nba_appearance = complete & !played)
}
windows <- map_dfr(c(1L, 4L, 5L, 8L), make_window)
write_csv(windows, "data/private/.source-player-windows.csv")
main_all <- windows |> filter(horizon == 4, eligible)
main <- main_all |> filter(complete)
if (nrow(main) < 700) stop("Insufficient complete primary observations; inspect missing metric ledger")

# The outcome is continuous: logistic regression is used only for participation.
specifications <- tribble(
  ~model, ~label, ~complexity,
  "mean", "Training mean", 1L,
  "linear", "Straight line", 2L,
  "log", "Line on log pick", 2L,
  "quadratic", "Quadratic", 3L,
  "spline3", "Natural spline (3 df)", 4L,
  "cubic", "Cubic", 4L,
  "spline4", "Natural spline (4 df)", 5L
)
formulas <- list(mean = war ~ 1, linear = war ~ pick, log = war ~ log(pick),
                 quadratic = war ~ poly(pick, 2, raw = TRUE),
                 spline3 = war ~ splines::ns(pick, df = 3),
                 cubic = war ~ poly(pick, 3, raw = TRUE),
                 spline4 = war ~ splines::ns(pick, df = 4))
fit_model <- function(data, model) lm(formulas[[model]], data = data)
predict_model <- function(fit, picks) as.numeric(predict(fit, newdata = tibble(pick = picks)))
evaluate_models <- function(data) {
development <- data |> filter(draft_year <= 2019)
held_out <- data |> filter(draft_year >= 2020)
cv <- map_dfr(specifications$model, function(model) {
  map_dfr(sort(unique(development$draft_year)), function(year) {
    train <- development |> filter(draft_year != year)
    test <- development |> filter(draft_year == year)
    prediction <- predict_model(fit_model(train, model), test$pick)
    tibble(model, draft_year = year, n = nrow(test),
           rmse = sqrt(mean((test$war - prediction)^2)), mae = mean(abs(test$war - prediction)))
  })
})
models <- cv |> group_by(model) |>
  summarise(cv_rmse = mean(rmse), cv_se = sd(rmse) / sqrt(n()), cv_mae = mean(mae), .groups = "drop") |>
  left_join(specifications, by = "model")
best <- models |> slice_min(cv_rmse, n = 1, with_ties = FALSE)
selected <- models |> filter(cv_rmse <= best$cv_rmse + best$cv_se) |>
  arrange(complexity, cv_rmse) |> slice(1) |> pull(model)
models <- models |> mutate(selected = model == selected) |>
  left_join(map_dfr(specifications$model, function(model) {
    fitted <- fit_model(development, model)
    prediction <- predict_model(fitted, held_out$pick)
    tibble(model, test_rmse = sqrt(mean((held_out$war - prediction)^2)),
           test_mae = mean(abs(held_out$war - prediction)),
           test_r2 = 1 - sum((held_out$war - prediction)^2) / sum((held_out$war - mean(development$war))^2))
  }), by = "model") |> arrange(complexity, cv_rmse)
list(models = models, selected = selected, cv = cv, development = development, held_out = held_out,
     selection = list(best_cv_model = best$model, best_cv_label = best$label,
                      best_cv_rmse = best$cv_rmse, best_cv_se = best$cv_se,
                      one_se_cutoff = best$cv_rmse + best$cv_se,
                      selected_model = selected,
                      selected_cv_rmse = models$cv_rmse[models$selected],
                      eligible_models = models$model[models$cv_rmse <= best$cv_rmse + best$cv_se],
                      rule = "Smallest coefficient count within best mean fold RMSE plus that candidate's fold-RMSE SE; ties use lower CV RMSE"))
}
war_evaluation <- evaluate_models(main)
models <- war_evaluation$models
selected <- war_evaluation$selected
cv <- war_evaluation$cv
development <- war_evaluation$development
held_out <- war_evaluation$held_out
# Reuse exactly the same comparison and class splits for the rate outcome.
rate_main <- main |> filter(is.finite(lebron)) |> mutate(war = lebron)
rate_evaluation <- evaluate_models(rate_main)
rate_fit <- fit_model(rate_main, rate_evaluation$selected)
fit <- fit_model(main, selected)

# Tier calibration uses the training-only selected fit, never the displayed refit.
add_tier <- function(data) data |>
  mutate(tier = cut(pick, c(0, 5, 14, 30, 60),
                    labels = c("1–5", "6–14", "15–30", "31–60")))
tier_errors <- function(evaluation) {
  training_fit <- fit_model(evaluation$development, evaluation$selected)
  evaluation$held_out |> mutate(prediction = predict_model(training_fit, pick)) |>
    add_tier() |> group_by(tier) |>
    summarise(n_measured = n(), n_classes = n_distinct(draft_year),
              observed_mean = mean(war), predicted_mean = mean(prediction),
              mean_signed_error = mean(prediction - war),
              rmse = sqrt(mean((prediction - war)^2)), .groups = "drop")
}
tier_opportunity <- function(data) {
  data |> add_tier() |> group_by(tier) |>
    summarise(n_drafted = n(), n_classes = n_distinct(draft_year),
              n_nba_minutes = sum(minutes > 0), probability_nba_minutes = mean(minutes > 0),
              n_complete_war = sum(complete), n_measured_rate = sum(is.finite(lebron)),
              n_unresolved_war = sum(!complete),
              mean_minutes_all = mean(minutes), median_minutes_all = median(minutes),
              mean_minutes_participants = mean(minutes[minutes > 0]), .groups = "drop")
}
tier_diagnostics <- list(
  schema_version = "nba-draft-tier-diagnostics-v1",
  meta = list(as_of = "2026-11-04", horizon = 4,
              development_years = sort(unique(war_evaluation$development$draft_year)),
              test_years = sort(unique(war_evaluation$held_out$draft_year)),
              error_convention = "Prediction minus observed outcome; positive means overprediction, negative means underprediction",
              evaluation = "Selected model fitted only on 2009-2019; evaluate all 2020-2022 draft classes together by pick band. These test classes were excluded from model selection and fitting.",
              units = list(war = "Four-season LEBRON wins above replacement", lebron = "Possession-weighted LEBRON points per 100 on-court possessions", minutes = "Four-season NBA regular-season minutes from independent totals"),
              bands = tibble(tier = c("1–5", "6–14", "15–30", "31–60"), pick_min = c(1,6,15,31), pick_max = c(5,14,30,60))),
  model_selection = list(war = war_evaluation$selection, lebron = rate_evaluation$selection),
  held_out = list(war = tier_errors(war_evaluation), lebron = tier_errors(rate_evaluation)),
  opportunity = list(all_eligible = tier_opportunity(main_all),
                     test = tier_opportunity(main_all |> filter(draft_year >= 2020))),
  historical_examples = list(pick_41 = c(
    as.list(main |> filter(pick == 41) |> slice_max(war, n = 1, with_ties = FALSE) |>
              select(player, draft_year, pick, war, lebron, minutes, nba_seasons)),
    list(first_season = "2014-15", last_season = "2017-18",
         interpretation = "Highest observed four-season WAR among the 14 pick-41 outcomes; an upside example, not a typical outcome or contract surplus. Includes a draft-to-debut waiting season."))),
  limitations = c("Only three held-out classes; subgroup diagnostics have small samples and no claim of precisely estimated tier bias.",
                  "Rate calibration includes only measured participants; opportunity denominators include every eligible actual selection.",
                  "Tier means average players equally; within-player LEBRON averages weight provider possessions.",
                  "These are retrospective frozen-source outcomes, not verified contemporaneous forecasts; class windows overlap calendar seasons.",
                  "The displayed portfolio curve is refitted on all complete classes and is distinct from the training-only fit evaluated here.")
)
write_json(tier_diagnostics, "data/results/tier-diagnostics.json", pretty = TRUE, auto_unbox = TRUE, na = "null", null = "null", digits = 6)
all_picks <- 1:60
prediction <- predict_model(fit, all_picks)
boot_fit <- matrix(NA_real_, bootstrap_repetitions, 60)
boot_rate_fit <- boot_rate_mean <- boot_fit
boot_mean <- boot_residual <- boot_fit
boot_correlation <- matrix(NA_real_, bootstrap_repetitions, 4)
class_ids <- sort(unique(main$draft_year))
by_class <- split(main, main$draft_year)
correlations_for <- function(data) {
  rates <- data |> filter(is.finite(lebron))
  c(cor(data$pick, data$war, method = "pearson"), cor(data$pick, data$war, method = "spearman"),
    cor(rates$pick, rates$lebron, method = "pearson"), cor(rates$pick, rates$lebron, method = "spearman"))
}
message("Bootstrapping ", bootstrap_repetitions, " whole-class samples; selected ", selected)
for (b in seq_len(bootstrap_repetitions)) {
  sample <- bind_rows(by_class[as.character(sample(class_ids, length(class_ids), replace = TRUE))])
  boot_fit[b, ] <- predict_model(fit_model(sample, selected), all_picks)
  means <- sample |> group_by(pick) |> summarise(value = mean(war), .groups = "drop")
  boot_mean[b, means$pick] <- means$value
  boot_residual[b, ] <- boot_mean[b, ] - boot_fit[b, ]
  boot_correlation[b, ] <- correlations_for(sample)
  rate_sample <- sample |> filter(is.finite(lebron)) |> mutate(war = lebron)
  boot_rate_fit[b, ] <- predict_model(fit_model(rate_sample, rate_evaluation$selected), all_picks)
  rate_means <- rate_sample |> group_by(pick) |> summarise(value = mean(war), .groups = "drop")
  boot_rate_mean[b, rate_means$pick] <- rate_means$value
}
ci <- function(x) as.numeric(quantile(x, c(.025, .975), na.rm = TRUE, names = FALSE))
pick_summary <- main |> group_by(pick) |>
  summarise(n = n(), mean_war = mean(war), median_war = median(war),
            p10_war = quantile(war, .1), p25_war = quantile(war, .25),
            p75_war = quantile(war, .75), p90_war = quantile(war, .9),
            n_rate = sum(!is.na(lebron)),
            mean_lebron = if (n_rate > 0) mean(lebron, na.rm = TRUE) else NA_real_,
            median_lebron = if (n_rate > 0) median(lebron, na.rm = TRUE) else NA_real_,
            n_no_nba = sum(no_nba_appearance), .groups = "drop") |>
  left_join(main_all |> group_by(pick) |>
              summarise(n_drafted = n(), n_unresolved = sum(!complete), n_nba = sum(played),
                        mean_minutes = mean(minutes), probability_nba = mean(played), .groups = "drop"), by = "pick") |>
  mutate(expected_war = prediction[pick],
         mean_war_low = apply(boot_mean, 2, ci)[1, pick], mean_war_high = apply(boot_mean, 2, ci)[2, pick],
         expected_war_low = apply(boot_fit, 2, ci)[1, pick], expected_war_high = apply(boot_fit, 2, ci)[2, pick],
         residual = mean_war - expected_war)
rate_picks <- rate_main |> group_by(pick) |>
  summarise(n = n(), mean_lebron = mean(lebron), median_lebron = median(lebron),
            p10_lebron = quantile(lebron, .1), p25_lebron = quantile(lebron, .25),
            p75_lebron = quantile(lebron, .75), p90_lebron = quantile(lebron, .9), .groups = "drop") |>
  mutate(expected_lebron = predict_model(rate_fit, pick),
         mean_lebron_low = apply(boot_rate_mean, 2, ci)[1, pick],
         mean_lebron_high = apply(boot_rate_mean, 2, ci)[2, pick],
         expected_lebron_low = apply(boot_rate_fit, 2, ci)[1, pick],
         expected_lebron_high = apply(boot_rate_fit, 2, ci)[2, pick])
correlations <- tibble(
  outcome = rep(c("four_season_war", "possession_weighted_lebron"), each = 2),
  method = rep(c("pearson", "spearman"), 2),
  n = c(rep(nrow(main), 2), rep(sum(is.finite(main$lebron)), 2)),
  estimate = correlations_for(main),
  low = apply(boot_correlation, 2, ci)[1, ], high = apply(boot_correlation, 2, ci)[2, ]
)

# Exploratory 60-pick scan: simultaneous class-bootstrap residual intervals.
# Model selection is held fixed in these intervals, as in the main curve.
residual_se <- apply(boot_residual, 2, sd, na.rm = TRUE)
centered <- sweep(boot_residual, 2, pick_summary$residual, "-")
max_z <- apply(abs(sweep(centered, 2, residual_se, "/")), 1, max, na.rm = TRUE)
critical <- quantile(max_z, .95, names = FALSE)
anomalies <- pick_summary |> mutate(
  simultaneous_low = residual - critical * residual_se[pick],
  simultaneous_high = residual + critical * residual_se[pick],
  max_stat_adjusted_p = map_dbl(abs(residual / residual_se[pick]), ~ (1 + sum(max_z >= .x)) / (1 + length(max_z))),
  scan_supported = simultaneous_low > 0 | simultaneous_high < 0
)
periods <- main |> mutate(period = if_else(draft_year <= 2015, "2009-2015", "2016-2022")) |>
  mutate(residual = war - predict_model(fit, pick)) |>
  group_by(pick, period) |> summarise(period_residual = mean(residual), .groups = "drop") |>
  pivot_wider(names_from = period, values_from = period_residual, names_prefix = "residual_")
without_star <- main |> group_by(pick) |> arrange(war, .by_group = TRUE) |>
  filter(row_number() < n()) |> ungroup()
without_star_fit <- fit_model(without_star, selected)
star_sensitivity <- without_star |> group_by(pick) |> summarise(
  without_best_residual = mean(war) - predict_model(without_star_fit, first(pick)), .groups = "drop")
anomalies <- anomalies |> left_join(periods, by = "pick") |> left_join(star_sensitivity, by = "pick") |>
  mutate(same_period_sign = sign(`residual_2009-2015`) == sign(`residual_2016-2022`),
         same_without_best_sign = sign(residual) == sign(without_best_residual),
         durable_candidate = scan_supported & same_period_sign & same_without_best_sign)

# Neighbor differences are descriptive, with uncertainty rather than a claim of order.
adjacent <- tibble(pick = 1:59, next_pick = 2:60,
                   difference = pick_summary$mean_war[2:60] - pick_summary$mean_war[1:59],
                   low = apply(boot_mean[, 2:60] - boot_mean[, 1:59], 2, ci)[1, ],
                   high = apply(boot_mean[, 2:60] - boot_mean[, 1:59], 2, ci)[2, ])

# Historical comps are empirical production profiles, not play-style/talent comps.
profile_scale <- main |> summarise(war = sd(war), minutes = sd(minutes), lebron = sd(lebron, na.rm = TRUE))
historical_comps <- function(pick) {
  local <- main |> filter(.data$pick == .env$pick)
  map(c(.25, .5, .9), function(probability) {
    target_war <- as.numeric(quantile(local$war, probability))
    # Match a real outcome from the entire eligible sample, using actual play.
    pool <- main |> filter(played, is.finite(lebron))
    target_minutes <- as.numeric(quantile(local$minutes, probability))
    target_lebron <- if (all(is.na(local$lebron))) NA_real_ else as.numeric(quantile(local$lebron, probability, na.rm = TRUE))
    if (target_minutes == 0) return(list(percentile = probability, label = "No NBA minutes in the four-season window",
                                       target_war = target_war, target_minutes = 0, target_lebron = NA_real_,
                                       player = NULL, war = 0, minutes = 0, lebron = NA_real_))
    matched <- pool |> mutate(distance = sqrt(((war - target_war) / profile_scale$war)^2 +
                                                ((minutes - target_minutes) / profile_scale$minutes)^2 +
                                                ((lebron - target_lebron) / profile_scale$lebron)^2)) |>
      arrange(distance, draft_year, pick) |> slice(1)
    list(percentile = probability, target_war = target_war, target_minutes = target_minutes,
         target_lebron = target_lebron, player = matched$player, draft_year = matched$draft_year,
         draft_pick = matched$pick, war = matched$war, minutes = matched$minutes,
         lebron = matched$lebron, distance = matched$distance)
  })
}

# An explicit user-authorized subjective production benchmark, NOT a market price.
# It compares annualized historical WAR with one recent season at a chosen multiplier.
trade_pool <- metric |> filter(season_end == 2026, minutes >= 1000) |>
  left_join(participation |> select(bref_id, season_end, source_display_name = player), by = c("bref_id", "season_end")) |>
  mutate(player = coalesce(source_display_name, player)) |>
  arrange(bref_id) |> select(player, bref_id, age, source_season_team = team, minutes, lebron, war)
trade_match <- function(target) {
  row <- trade_pool |> arrange(abs(war - target), desc(minutes)) |> slice(1)
  list(target_annual_war = target, player = row$player, age_in_source_season = row$age,
       source_season_team = row$source_season_team, source_season_war = row$war,
       source_season_lebron = row$lebron, source_season_minutes = row$minutes)
}
pick_records <- map(seq_len(nrow(pick_summary)), function(i) {
  record <- as.list(pick_summary[i, ])
  record$historical_comps <- historical_comps(record$pick)
  record$trade_equivalent <- trade_match(record$expected_war / 4)
  record$trade_sensitivity <- map(c(.75, 1.25), function(multiplier) {
    c(list(multiplier = multiplier), trade_match(record$expected_war / 4 * multiplier))
  })
  record
})

cohorts <- windows |> filter(horizon == 4) |> group_by(draft_year) |>
  summarise(n_drafted = n(), eligible = all(eligible), n_complete = sum(complete),
            n_unresolved = sum(eligible & !complete), n_nba = sum(played, na.rm = TRUE),
            n_no_nba = sum(no_nba_appearance), .groups = "drop")
sensitivity <- windows |> filter(eligible, complete) |> group_by(horizon) |>
  summarise(first_draft = min(draft_year), last_draft = max(draft_year), n = n(),
            n_classes = n_distinct(draft_year), mean_war = mean(war),
            pearson_war = cor(pick, war), spearman_war = cor(pick, war, method = "spearman"),
            spearman_rate = cor(pick, lebron, method = "spearman", use = "complete.obs"), .groups = "drop")
common_cohort_sensitivity <- windows |> filter(eligible, complete, draft_year <= 2018) |> group_by(horizon) |>
  summarise(n = n(), first_draft = min(draft_year), last_draft = max(draft_year),
            spearman_war = cor(pick, war, method = "spearman"),
            spearman_rate = cor(pick, lebron, method = "spearman", use = "complete.obs"), .groups = "drop")
quality_summary <- function(data, label) {
  rated <- data |> filter(is.finite(lebron))
  war_check <- evaluate_models(data)
  rate_check <- evaluate_models(rated |> mutate(war = lebron))
  tibble(scenario = label, n = nrow(data), n_rate = nrow(rated),
         first_draft = min(data$draft_year), last_draft = max(data$draft_year),
         pearson_war = cor(data$pick, data$war), spearman_war = cor(data$pick, data$war, method = "spearman"),
         pearson_rate = cor(rated$pick, rated$lebron), spearman_rate = cor(rated$pick, rated$lebron, method = "spearman"),
         selected_war_model = war_check$selected, selected_rate_model = rate_check$selected,
         test_war_rmse = (war_check$models |> filter(selected))$test_rmse,
         test_rate_rmse = (rate_check$models |> filter(selected))$test_rmse)
}
exposure_flags <- minute_checks |> filter(since_draft <= 4, draft_year <= 2022,
                                          abs(game_difference) > 0 |
                                            abs(minute_difference) > pmax(2, .01 * participation_minutes)) |>
  distinct(bref_id)
quality_sensitivity <- bind_rows(
  quality_summary(main, "All completely measured windows; 2009-2022"),
  quality_summary(main |> filter(draft_year >= 2012), "Fully covered draft classes; 2012-2022"),
  quality_summary(main |> anti_join(exposure_flags, by = "bref_id"),
                  "Exclude windows with >max(2min,1%) exposure discrepancy or unequal games"),
  quality_summary(main |> filter(minutes >= 1000), "At least 1000 NBA minutes in the four-season window")
)
participation_fit <- glm(played ~ log(pick), data = main_all, family = binomial())
participation_model <- tibble(pick = all_picks,
                             probability_nba = as.numeric(predict(participation_fit, tibble(pick = all_picks), type = "response")))

coverage <- ledger |> filter(elapsed) |> count(draft_year, since_draft, season_end, status)
write_csv(coverage, "data/results/cohort-coverage.csv")
write_csv(pick_summary, "data/results/pick-values.csv")
write_csv(models, "data/results/model-comparison.csv")
write_csv(rate_evaluation$models, "data/results/rate-model-comparison.csv")
write_csv(rate_picks, "data/results/rate-pick-values.csv")
write_csv(cv, "data/results/model-fold-errors.csv")
write_csv(correlations, "data/results/correlations.csv")
write_csv(anomalies, "data/results/pick-anomalies.csv")
write_csv(sensitivity, "data/results/window-sensitivity.csv")
write_csv(quality_sensitivity, "data/results/data-quality-sensitivity.csv")
write_csv(adjacent, "data/results/adjacent-pick-differences.csv")
write_csv(trade_pool, "data/private/.source-trade-pool.csv")

source_manifest <- fromJSON("data/processed/provenance.json", simplifyVector = FALSE)
selected_row <- models |> filter(.data$selected)
test_baseline <- models |> filter(model == "mean")
rate_selected_row <- rate_evaluation$models |> filter(selected)
rate_test_baseline <- rate_evaluation$models |> filter(model == "mean")
results <- list(
  schema_version = "nba-draft-results-v1",
  meta = list(as_of = "2026-11-04", outcome_cutoff = "2025-26 regular season", horizon = 4,
              draft_year_min = 2009, draft_year_max = 2022, n_classes = length(class_ids),
              n_drafted = nrow(main_all), n_complete = nrow(main), n_unresolved = sum(!main_all$complete),
              n_no_nba = sum(main$no_nba_appearance), n_rate = sum(!is.na(main$lebron)),
              n_source_metric_seasons = nrow(metric), n_source_participation_seasons = nrow(participation),
              metric_retrieved_utc = source_manifest$lebron_retrieved_utc,
              bootstrap_repetitions = bootstrap_repetitions, bootstrap_seed = 20261104,
              scope = "Retrospective early-career regular-season contribution; known draft slot, not uncertain future picks"),
  summary = list(selected_model = selected, selected_model_label = selected_row$label,
                 selection_rule = "Leave-one-draft-class-out CV on 2009-2019; simplest model within one SE of the lowest mean fold RMSE. 2020-2022 reserved for final testing. Final displayed curve refit on all eligible complete classes.",
                 development_years = 2009:2019, test_years = 2020:2022,
                 test_n = nrow(held_out), test_rmse = selected_row$test_rmse,
                 baseline_test_rmse = test_baseline$test_rmse,
                 test_rmse_improvement_fraction = 1 - selected_row$test_rmse / test_baseline$test_rmse,
                 test_r2 = selected_row$test_r2, final_fit_r2 = summary(fit)$r.squared,
                 coefficients = as.list(coef(fit)),
                 model_selection = war_evaluation$selection,
                 pick_mean_pearson = cor(pick_summary$pick, pick_summary$mean_war),
                 n_simultaneous_anomaly_candidates = sum(anomalies$scan_supported),
                 n_durable_anomaly_candidates = sum(anomalies$durable_candidate),
                 mean_war = mean(main$war), median_war = median(main$war)),
  picks = pick_records, models = models, correlations = correlations, cohorts = cohorts,
  rate_analysis = list(outcome = "Four-season possession-weighted LEBRON among measured NBA participants",
                       unit = "points per 100 on-court possessions", n = nrow(rate_main),
                       selected_model = rate_evaluation$selected, selected_model_label = rate_selected_row$label,
                       selection_rule = "Same class-held-out one-standard-error rule and 2020-2022 final test as WAR",
                       test_n = nrow(rate_evaluation$held_out), test_rmse = rate_selected_row$test_rmse,
                       baseline_test_rmse = rate_test_baseline$test_rmse,
                       test_rmse_improvement_fraction = 1 - rate_selected_row$test_rmse / rate_test_baseline$test_rmse,
                       test_r2 = rate_selected_row$test_r2, final_fit_r2 = summary(rate_fit)$r.squared,
                       coefficients = as.list(coef(rate_fit)),
                       model_selection = rate_evaluation$selection,
                       pick_mean_pearson = cor(rate_picks$pick, rate_picks$mean_lebron),
                       models = rate_evaluation$models, picks = rate_picks,
                       interpretation = "Conditional on participation and complete metric measurement; players without minutes do not have a zero rate"),
  sensitivity = sensitivity, common_cohort_sensitivity = common_cohort_sensitivity,
  data_quality_sensitivity = quality_sensitivity,
  anomalies = anomalies, adjacent_picks = adjacent, participation_model = participation_model,
  trade_scenario = list(as_of = "2026-11-04", source_season = "2025-26", multiplier = 1,
                        formula = "target annual WAR = fitted four-season WAR / 4 * multiplier; choose nearest observed 2025-26 WAR among players with at least 1000 minutes",
                        interpretation = "Custom production-only trade reference authorized by the project owner; no market-value or transaction-likelihood claim",
                        sensitivity_multipliers = c(.75, 1, 1.25),
                        assumptions = c("One recent regular season is the comparison baseline, not a forecast.",
                                        "No age, salary, contract/control, injury, fit or option-value adjustment.",
                                        "Team labels refer to the source season, not current rosters.",
                                        "Known slots only; future picks need slot probabilities and protection/timing assumptions.")),
  uncertainty = list(mean_intervals = "Pointwise percentile 95% whole-draft-class bootstrap intervals for historical means",
                     curve_intervals = "Pointwise percentile 95% whole-class bootstrap intervals; selected model held fixed; uncertainty about mean, not individual prediction intervals",
                     outcome_spread = "Observed player-level 10th/25th/50th/75th/90th percentiles; distinct from confidence intervals",
                     correlation_intervals = "Percentile 95% whole-class bootstrap intervals; player-level observations",
                     anomaly_intervals = "Simultaneous 95% max-standardized centered class-bootstrap residual bands across 60 picks; exploratory, conditional on selected model"),
  coverage_audit = list(n_elapsed_draft_seasons = sum(ledger$elapsed), n_metric_exceptions = nrow(exceptions),
                        primary_unresolved = main_all |> filter(!complete) |> select(draft_year, pick, player, unresolved_seasons),
                        n_game_mismatches = sum(abs(minute_checks$game_difference) > 0),
                        max_absolute_game_difference = max(abs(minute_checks$game_difference)),
                        n_minute_differences_over_2 = sum(abs(minute_checks$minute_difference) > 2),
                        max_absolute_minute_difference = max(abs(minute_checks$minute_difference))),
  definitions = list(
    lebron = "BBall Index estimate of on-court impact per 100 possessions, with zero at league average; not pure talent. Window rates are weighted by provider on-court possessions, then players count equally in pick summaries. No minutes means undefined rate.",
    war = "Provider-supplied LEBRON wins above replacement. Sum over the four regular seasons immediately following selection, preserving negative values. Confirmed absent seasons contribute zero accumulated value.",
    horizon = "Elapsed seasons since the draft, not seasons since the NBA debut. Delayed entry uses up the window. Off-calendar 2020 draft maps to the 2020-21 season.",
    association = "A relationship between draft position and observed outcomes; it does not establish a causal effect of selection position.",
    historical_comp = "An actual four-season player profile closest to a pick's 25th, 50th or 90th percentile profile in WAR, minutes and rate, standardized by cohort SD. The dimensions' marginal quantiles are a target, not necessarily one observed profile. No play-style or future-player prediction.",
    confidence_interval = "Uncertainty about a population mean under resampling draft classes, not a range that contains 95% of individual player outcomes.",
    held_out = "Entire draft classes excluded during fitting. Model selection uses 2009-2019 only; final test is 2020-2022. Retrospective snapshot values are not a point-in-time scouting backtest.",
    trade_reference = "A dated, subjective production match. It omits contracts and asset economics, so it is not an estimated NBA trade price."),
  limitations = c(
    "Four seasons describe early contribution, not full careers; older/younger entrants, delayed debuts, injuries and opportunity matter.",
    "LEBRON is an estimated context-sensitive impact measure, not pure talent or causal team scouting quality.",
    "Only 14 draft classes underlie each pick; individual outcomes vary substantially and overlapping mean intervals limit fine rankings.",
    "Season counts do not equalize games available across lockout/COVID-shortened seasons.",
    "No public historical provider-version ledger was established; all cohorts use one frozen retrospective snapshot, not verified contemporaneous ratings.",
    "Missing positive-minute metrics remain unresolved and are excluded from complete outcomes; coverage is reported explicitly.",
    "LEBRON rate analysis conditions on NBA participation and measurement and can have survivorship/selection bias.",
    "The selected model's held-out error is an estimate from three test classes; final displayed fit uses those classes after evaluation.",
    "Bootstrap curve intervals condition on model selection and do not incorporate provider rating uncertainty.",
    "Anomaly scans are exploratory despite simultaneous bands and period/star sensitivity checks.",
    "Trade references use 2025-26 production as of the stated date and ignore salaries, control, age projections and trade feasibility."
  ),
  sources = list(
    list(label = "BBall Index LEBRON methodology", url = "https://www.bball-index.com/lebron-introduction/"),
    list(label = "Publisher-embedded LEBRON dashboard", url = "https://www.bball-index.com/lebron-application/"),
    list(label = "LEBRON and WAR via Fanspo", url = "https://fanspo.com/bbi-role-explorer/lebron", retrieved = source_manifest$lebron_retrieved_utc, response_sha256 = source_manifest$lebron_response_sha256),
    list(label = "Basketball-Reference draft selections", url = "https://www.basketball-reference.com/draft/"),
    list(label = "Basketball-Reference regular-season totals", url = "https://www.basketball-reference.com/leagues/NBA_2026_totals.html")
  )
)
write_json(results, "data/results/draft-results.json", pretty = TRUE, auto_unbox = TRUE, na = "null", null = "null", digits = 6)
writeLines(capture.output(sessionInfo()), "docs/reproducibility/r-session-info.txt")
message("Primary: ", nrow(main), "/", nrow(main_all), " complete; ", sum(main$no_nba_appearance),
        " no NBA appearances; ", sum(!main_all$complete), " unresolved; model ", selected)
print(models)
print(correlations)
source("scripts/refine-results.R")
refine_results()
