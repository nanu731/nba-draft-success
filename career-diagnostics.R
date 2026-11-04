# Add targeted career diagnostics using the existing frozen outcomes and original
# class-resampling schedule. No candidate selection or bootstrap model refits.
suppressPackageStartupMessages({library(tidyverse); library(jsonlite)})
equal_population_correlations <- function(windows) {
  complete <- windows |> filter(horizon == 4,eligible,complete)
  rated <- complete |> filter(is.finite(lebron))
  list(method = "spearman",horizon = 4,first_draft = min(complete$draft_year),last_draft = max(complete$draft_year),
       same_rated_participants = list(n = nrow(rated),
         sample_definition = "Same players with complete four-season WAR and a finite possession-weighted four-season LEBRON rate; excludes no NBA minutes and unresolved impact records",
         pick_war = cor(rated$pick,rated$war,method = "spearman"),
         pick_lebron = cor(rated$pick,rated$lebron,method = "spearman")),
       all_complete_war = list(n = nrow(complete),n_no_nba = sum(complete$no_nba_appearance),
         sample_definition = "All complete four-season WAR outcomes, including confirmed no-NBA-appearance outcomes at zero accumulated WAR; unresolved WAR records excluded",
         pick_war = cor(complete$pick,complete$war,method = "spearman")),
       uncertainty = "Point estimates only for this population comparison; no new models, bootstrap fits or confidence intervals estimated")
}
build_career_diagnostics <- function() {
  results <- read_json("draft-results.json", simplifyVector = FALSE)
  ledger <- read_csv(".source-draft-season-ledger.csv", show_col_types = FALSE) |>
    filter(draft_year <= 2022, since_draft <= 4) |>
    mutate(band = cut(pick,c(0,5,14,30,60),labels = c("1–5","6–14","15–30","31–60")))
  windows <- read_csv(".source-player-windows.csv", show_col_types = FALSE) |>
    filter(horizon == 4, eligible)
  classes <- sort(unique(windows$draft_year))
  repetitions <- results$meta$bootstrap_repetitions
  set.seed(results$meta$bootstrap_seed)
  # Reconstruct exactly the original schedule of resampled draft-class bags.
  weights <- t(replicate(repetitions, tabulate(sample.int(length(classes), length(classes), replace = TRUE), nbins = length(classes))))
  interval <- function(sums, counts) {
    draws <- as.numeric(weights %*% sums) / as.numeric(weights %*% counts)
    draws <- draws[is.finite(draws)]
    supported <- sum(counts > 0) >= 3 && length(draws) >= .95 * repetitions
    limits <- if (supported) quantile(draws,c(.025,.975),names = FALSE) else c(NA_real_,NA_real_)
    list(low = limits[1], high = limits[2], valid_draws = length(draws))
  }
  endpoints <- ledger |> filter(since_draft %in% c(1,4)) |>
    select(bref_id,draft_year,pick,band,since_draft,lebron,observed_games,status) |>
    pivot_wider(names_from = since_draft, values_from = c(lebron,observed_games,status)) |>
    mutate(rated_year1 = is.finite(lebron_1), rated_year4 = is.finite(lebron_4),
           rated_both = rated_year1 & rated_year4)
  paired_change <- map_dfr(levels(ledger$band), function(tier) {
    all <- endpoints |> filter(band == .env$tier)
    paired <- all |> filter(rated_both)
    totals <- paired |> group_by(draft_year) |>
      summarise(change_sum = sum(lebron_4-lebron_1), n = n(), .groups = "drop") |>
      right_join(tibble(draft_year = classes), by = "draft_year") |>
      arrange(draft_year) |> mutate(across(c(change_sum,n), ~ replace_na(.x,0)))
    uncertainty <- interval(totals$change_sum,totals$n)
    tibble(band = tier, n_drafted = nrow(all), n_rated_year1 = sum(all$rated_year1),
           n_rated_year4 = sum(all$rated_year4), n_rated_both = nrow(paired),
           n_paired_classes = n_distinct(paired$draft_year),
           retention_numerator = nrow(paired), retention_denominator = sum(all$rated_year1),
           retention_fraction = nrow(paired)/sum(all$rated_year1),
           n_year1_rated_year4_no_nba = sum(all$rated_year1 & all$status_4 == "no_nba_appearance"),
           n_year1_rated_year4_played_missing_metric = sum(all$rated_year1 & all$status_4 == "played_missing_metric"),
           mean_year1_paired = mean(paired$lebron_1), mean_year4_paired = mean(paired$lebron_4),
           mean_change = mean(paired$lebron_4-paired$lebron_1),
           median_change = median(paired$lebron_4-paired$lebron_1),
           change_low = uncertainty$low, change_high = uncertainty$high,
           valid_class_resamples = uncertainty$valid_draws)
  })
  annual <- ledger |> group_by(band,since_draft) |>
    summarise(n_drafted = n(), n_nba = sum(observed_games > 0),
              n_rated = sum(is.finite(lebron)), n_played_missing_metric = sum(status == "played_missing_metric"),
              n_no_nba = sum(status == "no_nba_appearance"),
              mean_minutes_all = mean(observed_minutes), median_minutes_all = median(observed_minutes),
              mean_minutes_participants = mean(observed_minutes[observed_games > 0]),
              n_1000_minutes = sum(observed_minutes >= 1000),
              probability_1000_minutes = mean(observed_minutes >= 1000),
              n_1000_measured_rate = sum(observed_minutes >= 1000 & is.finite(lebron)),
              mean_lebron_rated = mean(lebron,na.rm = TRUE), .groups = "drop") |>
    rename(year_after_draft = since_draft)
  adjacent <- function(outcome) {
    eligible <- windows |> filter(complete)
    if (outcome == "lebron") eligible <- eligible |> filter(is.finite(lebron))
    map_dfr(1:59,function(slot) {
      left <- eligible |> filter(pick == .env$slot) |> transmute(draft_year,earlier = .data[[outcome]])
      right <- eligible |> filter(pick == .env$slot+1) |> transmute(draft_year,later = .data[[outcome]])
      paired <- inner_join(left,right,by = "draft_year") |> mutate(difference = later-earlier)
      totals <- tibble(draft_year = classes) |> left_join(paired,by = "draft_year") |>
        mutate(count = as.integer(is.finite(difference)), difference = replace_na(difference,0))
      uncertainty <- interval(totals$difference,totals$count)
      tibble(pick = slot,next_pick = slot+1,n_matched_classes = nrow(paired),
             n_missing_pair_classes = length(classes)-nrow(paired),
             earlier_mean_matched = mean(paired$earlier),later_mean_matched = mean(paired$later),
             mean_difference = mean(paired$difference),low = uncertainty$low,high = uncertainty$high,
             valid_class_resamples = uncertainty$valid_draws)
    })
  }
  # Reconstruct the two existing selected training fits directly from sufficient
  # statistics, without searching models or refitting bootstrap samples.
  train <- windows |> filter(complete,draft_year <= 2019)
  test <- windows |> filter(complete,draft_year >= 2020)
  stopifnot(results$summary$selected_model == "log",results$rate_analysis$selected_model == "mean")
  slope <- cov(log(train$pick),train$war)/var(log(train$pick))
  intercept <- mean(train$war)-slope*mean(log(train$pick))
  rate_mean <- mean(train$lebron,na.rm = TRUE)
  class_errors <- function(outcome) {
    data <- if (outcome == "lebron") test |> filter(is.finite(lebron)) else test
    data |> mutate(prediction = if (outcome == "war") intercept+slope*log(pick) else rate_mean,
                    observed = .data[[outcome]]) |> group_by(draft_year) |>
      summarise(n = n(),observed_mean = mean(observed),predicted_mean = mean(prediction),
                mean_signed_error = mean(prediction-observed),
                rmse = sqrt(mean((prediction-observed)^2)),mae = mean(abs(prediction-observed)),.groups = "drop")
  }
  diagnostics <- list(
    schema_version = "nba-draft-career-diagnostics-v1",
    meta = list(as_of = "2026-11-04",horizon = 4,eligible_draft_years = classes,n_drafted = nrow(windows),
                bootstrap_seed = results$meta$bootstrap_seed,class_resamples = repetitions,
                uncertainty = "Pointwise percentile 95% intervals using the original whole-class resampling schedule. Only the new paired summaries are evaluated; no original models or bootstrap fits are rerun. Adjacent intervals are exploratory and are not simultaneous across slots/outcomes.",
                minimum_interval_support = "At least three observed paired classes and 95% finite class-resample summaries",
                paired_change_sign = "Year-four minus year-one LEBRON for the SAME players rated in both seasons",
                adjacent_sign = "Later-numbered slot minus earlier-numbered slot, within the SAME draft classes; primary windows complete for both, and both rates observed for the rate contrast",
                error_convention = "Prediction minus observed; positive means overprediction",
                training_years = 2009:2019,test_years = 2020:2022,
                training_coefficients = list(war = list(model = "log",intercept = intercept,log_pick = slope),
                                             lebron = list(model = "mean",intercept = rate_mean)),
                timing_caution = "The 2019 class's four-season outcome matures after 2022-23. These are retrospective held-out-class diagnostics, not forecasts available before the 2020 draft."),
    paired_change = paired_change,annual_opportunity = annual,
    adjacent_slots = list(war = adjacent("war"),lebron = adjacent("lebron")),
    held_out_classes = list(war = class_errors("war"),lebron = class_errors("lebron")),
    equal_population_correlations = equal_population_correlations(windows),
    limitations = c("Paired change describes returning measured players and is subject to survival/selection bias; it is not a causal development effect for all draftees.",
                    "Retention means rated in year four among those rated in year one. No NBA appearance and played-but-missing rating are reported separately.",
                    "Annual minutes and 1000-minute counts use independent NBA regular-season participation totals, with all actual selections as denominators; the threshold does not prove role or quality.",
                    "An adjacent contrast can use fewer draft classes than a separate-slot mean; it is not the earlier unpaired difference of slot averages.",
                    "Adjacent pointwise intervals do not establish a durable slot advantage after scanning many pairs. Only 14 classes are available.",
                    "Held-out errors from three test classes can vary substantially and do not verify future forecasting accuracy.")
  )
  write_json(diagnostics,"career-diagnostics.json",pretty = TRUE,auto_unbox = TRUE,na = "null",null = "null",digits = 6)
  actual <- read_json("actual-outcomes.json",simplifyVector = FALSE)
  by_player <- split(ledger,paste(ledger$draft_year,ledger$pick))
  actual$players <- map(actual$players,function(player) {
    seasons <- by_player[[paste(player$draft_year,player$pick)]] |> arrange(since_draft)
    stopifnot(nrow(seasons) == 4)
    player$annual_minutes <- seasons$observed_minutes
    player$annual_played <- seasons$observed_games > 0
    player$annual_rated <- is.finite(seasons$lebron)
    player$annual_1000_minutes <- seasons$observed_minutes >= 1000
    player$annual_exposure <- seasons |>
      transmute(year_after_draft = since_draft,minutes = observed_minutes,games = observed_games,
                has_1000_minutes = observed_minutes >= 1000,rated = is.finite(lebron),measurement_status = status)
    player
  })
  actual$definitions$annual_arrays <- "Array positions 1-4 are elapsed regular seasons since selection, including before delayed debuts. Minutes/played/1000-minute flags come from independent participation totals. Rated is metric availability; annual raw LEBRON values are not exported."
  actual$definitions$annual_exposure <- "Four independent observed season records since the draft, with year_after_draft, minutes, games, 1000-minute threshold, rating availability and source-reconciliation status. Individual raw seasonal LEBRON values stay local; derived four-season rates and aggregate paired changes are exported separately."
  write_json(actual,"actual-outcomes.json",pretty = TRUE,auto_unbox = TRUE,na = "null",null = "null",digits = 6)
  message("Built paired career/adjacent contrasts, annual exposure and per-class held-out errors without broad model/bootstrap refits.")
}
if (sys.nframe() == 0L) {
  if ("--correlations-only" %in% commandArgs(trailingOnly = TRUE)) {
    diagnostics <- read_json("career-diagnostics.json",simplifyVector = FALSE)
    windows <- read_csv(".source-player-windows.csv",show_col_types = FALSE)
    diagnostics$equal_population_correlations <- equal_population_correlations(windows)
    write_json(diagnostics,"career-diagnostics.json",pretty = TRUE,auto_unbox = TRUE,na = "null",null = "null",digits = 6)
    message("Added equal-population correlation point estimates only; all existing diagnostics unchanged.")
  } else build_career_diagnostics()
}
