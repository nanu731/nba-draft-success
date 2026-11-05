# Validate only the new paired, annual and per-test-class diagnostics.
suppressPackageStartupMessages({library(tidyverse); library(jsonlite)})
validate_equal_population_correlations <- function() {
  output <- fromJSON("data/results/career-diagnostics.json")$equal_population_correlations
  windows <- read_csv("data/private/.source-player-windows.csv",show_col_types = FALSE) |>
    filter(horizon == 4,eligible,complete)
  rated <- windows |> filter(is.finite(lebron))
  # Spearman is Pearson correlation of average ranks; verify independently.
  rank_correlation <- function(x,y) cor(rank(x,ties.method = "average"),rank(y,ties.method = "average"))
  stopifnot(output$method == "spearman",output$same_rated_participants$n == nrow(rated),
            output$all_complete_war$n == nrow(windows),output$all_complete_war$n_no_nba == sum(windows$no_nba_appearance),
            abs(output$same_rated_participants$pick_war-rank_correlation(rated$pick,rated$war)) < 1e-6,
            abs(output$same_rated_participants$pick_lebron-rank_correlation(rated$pick,rated$lebron)) < 1e-6,
            abs(output$all_complete_war$pick_war-rank_correlation(windows$pick,windows$war)) < 1e-6)
  message("Validated equal-population correlation ranks and all three sample definitions/counts; no fits or resampling.")
}
validate_disclosure_diagnostics <- function() {
  output <- read_json("data/results/career-diagnostics.json",simplifyVector = FALSE)
  windows <- read_csv("data/private/.source-player-windows.csv",show_col_types = FALSE) |>
    filter(horizon == 4,eligible,complete,is.finite(lebron))
  ledger <- read_csv("data/private/.source-draft-season-ledger.csv",show_col_types = FALSE) |>
    filter(draft_year <= 2022,since_draft <= 4)
  close <- function(a,b) stopifnot(all(abs(a-b) < 3e-6))
  set.seed(output$meta$bootstrap_seed)
  classes <- unlist(output$meta$eligible_draft_years)
  draws <- replicate(output$meta$class_resamples,sample(classes,length(classes),replace = TRUE),simplify = FALSE)
  rank_rho <- function(x,y) cor(rank(x,ties.method = "average"),rank(y,ties.method = "average"))
  verify_difference <- function(data,result) {
    stopifnot(result$n == nrow(data),result$n_classes == n_distinct(data$draft_year))
    rho <- c(rank_rho(data$pick,data$war),rank_rho(data$pick,data$lebron))
    close(result$estimate,rho[1]-rho[2])
    indices <- split(seq_len(nrow(data)),data$draft_year)
    boot <- vapply(draws,function(ids) {
      sample <- data[unlist(indices[as.character(ids)],use.names = FALSE), ]
      values <- c(rank_rho(sample$pick,sample$war),rank_rho(sample$pick,sample$lebron))
      c(values[1]-values[2],abs(values[1])-abs(values[2]))
    },numeric(2))
    close(c(result$low,result$high),quantile(boot[1, ],c(.025,.975),names = FALSE))
    close(c(result$absolute_difference_low,result$absolute_difference_high),quantile(boot[2, ],c(.025,.975),names = FALSE))
    stopifnot(result$valid_class_resamples == ncol(boot))
  }
  verify_difference(windows,output$equal_population_correlations$paired_difference)
  immediate <- ledger |> filter(since_draft == 1,observed_games > 0) |> pull(bref_id)
  groups <- output$debut_timing_sensitivity$groups
  stopifnot(!output$debut_timing_sensitivity$reasons_measured,groups[[1]]$n+groups[[2]]$n == nrow(windows))
  verify_difference(windows |> filter(bref_id %in% immediate),groups[[1]]$paired_difference)
  verify_difference(windows |> filter(!bref_id %in% immediate),groups[[2]]$paired_difference)
  sparse <- keep(output$adjacent_slots$lebron,~ .x$n_matched_classes <= 3)
  stopifnot(length(sparse) == 2)
  for (row in sparse) {
    stopifnot(is.null(row$low),is.null(row$high),row$interval_support == "insufficient_for_stable_interval")
    expected <- merge(windows |> filter(pick == row$pick),windows |> filter(pick == row$next_pick),by = "draft_year") |>
      arrange(draft_year)
    stopifnot(length(row$observed_class_differences) == nrow(expected))
    for (i in seq_len(nrow(expected))) {
      actual <- row$observed_class_differences[[i]]
      stopifnot(actual$draft_year == expected$draft_year[i])
      close(actual$difference,expected$lebron.y[i]-expected$lebron.x[i])
    }
  }
  validate_annual_alternatives()
  message("Validated sparse three-class observations, paired rank-difference intervals and observed-debut sensitivity; no model fits.")
}
validate_annual_alternatives <- function() {
  close <- function(a,b) stopifnot(all(abs(a-b) < 3e-6))
  trade <- read_json("data/results/trade-benchmarks.json",simplifyVector = FALSE)
  pool <- read_csv("data/private/.source-current-contract-pool.csv",show_col_types = FALSE)
  stopifnot(trade$annual_alternatives_count == 3,length(trade$annual_matches) == 180)
  for (row in trade$annual_matches) {
    target <- row$expected_war/4
    expected <- pool |> filter(cap_hit <= row$budget) |> arrange(abs(war-target),cap_hit,nba_id) |> slice_head(n = 3)
    stopifnot(length(row$nearest_matches) == 3,row$nearest_matches[[1]]$nba_id == row$nba_id)
    for (i in 1:3) {
      actual <- row$nearest_matches[[i]]
      stopifnot(actual$rank == i,actual$nba_id == expected$nba_id[i],actual$cap_hit <= row$budget,
                actual$counted_term_seasons == expected$seasons[i],actual$seasons == expected$seasons[i],
                actual$counted_cap_total == expected$counted_cap_total[i])
      close(actual$war,expected$war[i])
      close(actual$annual_difference,expected$war[i]-target)
      close(actual$absolute_distance,abs(expected$war[i]-target))
      close(actual$counted_cap_total,sum(unlist(expected[i,c("cap_hit","cap_hit_y2","cap_hit_y3","cap_hit_y4")]),na.rm = TRUE))
    }
  }
  message("Validated 540 annual alternatives and sourced counted term/cap totals; annual-only ranking unchanged.")
}
validate_career_diagnostics <- function() {
  output <- fromJSON("data/results/career-diagnostics.json")
  actual <- read_json("data/results/actual-outcomes.json",simplifyVector = FALSE)
  ledger <- read_csv("data/private/.source-draft-season-ledger.csv",show_col_types = FALSE) |>
    filter(draft_year <= 2022,since_draft <= 4)
  windows <- read_csv("data/private/.source-player-windows.csv",show_col_types = FALSE) |>
    filter(horizon == 4,eligible,complete)
  original <- fromJSON("data/results/draft-results.json")
  close <- function(a,b,tolerance = 3e-6) stopifnot(all(abs(a-b) < tolerance))
  stopifnot(nrow(output$paired_change) == 4,nrow(output$annual_opportunity) == 16,
            output$meta$class_resamples == original$meta$bootstrap_repetitions,
            output$meta$bootstrap_seed == original$meta$bootstrap_seed)
  for (i in seq_len(4)) {
    row <- output$paired_change[i, ]
    limits <- c(0,5,14,30,60)
    group <- ledger |> filter(pick > limits[i],pick <= limits[i+1])
    one <- group |> filter(since_draft == 1,is.finite(lebron))
    four <- group |> filter(since_draft == 4,is.finite(lebron))
    paired <- inner_join(one |> select(bref_id,one = lebron),four |> select(bref_id,four = lebron),by = "bref_id")
    stopifnot(row$n_drafted == nrow(group)/4,row$n_rated_year1 == nrow(one),
              row$n_rated_year4 == nrow(four),row$n_rated_both == nrow(paired),
              row$retention_numerator == nrow(paired),row$retention_denominator == nrow(one),
              row$n_rated_both+row$n_year1_rated_year4_no_nba+row$n_year1_rated_year4_played_missing_metric == row$n_rated_year1)
    close(row$mean_change,mean(paired$four-paired$one))
    close(row$mean_year1_paired,mean(paired$one))
    close(row$mean_year4_paired,mean(paired$four))
    close(row$retention_fraction,nrow(paired)/nrow(one))
    stopifnot(row$change_low <= row$change_high)
    for (year in 1:4) {
      annual <- output$annual_opportunity |> filter(band == row$band,year_after_draft == .env$year)
      source <- group |> filter(since_draft == .env$year)
      stopifnot(nrow(annual) == 1,annual$n_drafted == nrow(source),
                annual$n_1000_minutes == sum(source$observed_minutes >= 1000),
                annual$n_nba == sum(source$observed_games > 0),
                annual$n_rated+annual$n_played_missing_metric == annual$n_nba)
      close(annual$mean_minutes_all,mean(source$observed_minutes))
    }
  }
  for (outcome in c("war","lebron")) {
    table <- output$adjacent_slots[[outcome]]
    stopifnot(nrow(table) == 59)
    for (slot in 1:59) {
      left <- windows |> filter(pick == .env$slot,is.finite(.data[[outcome]]))
      right <- windows |> filter(pick == .env$slot+1,is.finite(.data[[outcome]]))
      paired <- merge(left,right,by = "draft_year",suffixes = c("_earlier","_later"))
      expected <- paired[[paste0(outcome,"_later")]]-paired[[paste0(outcome,"_earlier")]]
      stopifnot(table$n_matched_classes[slot] == nrow(paired),
                table$n_missing_pair_classes[slot]+nrow(paired) == 14)
      close(table$mean_difference[slot],mean(expected))
      if (outcome == "lebron" && table$n_matched_classes[slot] <= 3) {
        stopifnot(is.na(table$low[slot]),is.na(table$high[slot]))
      } else stopifnot(table$low[slot] <= table$high[slot],table$valid_class_resamples[slot] >= 1900)
    }
    rows <- output$held_out_classes[[outcome]]
    original_summary <- if (outcome == "war") original$summary else original$rate_analysis
    close(sqrt(weighted.mean(rows$rmse^2,rows$n)),original_summary$test_rmse)
    stopifnot(identical(rows$draft_year,2020:2022))
    data <- if (outcome == "war") windows else windows |> filter(is.finite(lebron))
    data$observed <- data[[outcome]]
    training <- data |> filter(draft_year <= 2019)
    formula <- if (outcome == "war") observed ~ log(pick) else observed ~ 1
    fit <- lm(formula,data = training)
    for (year in 2020:2022) {
      test <- data |> filter(draft_year == .env$year)
      prediction <- predict(fit,test)
      row <- rows |> filter(draft_year == .env$year)
      stopifnot(row$n == nrow(test))
      close(row$rmse,sqrt(mean((prediction-test$observed)^2)))
      close(row$mean_signed_error,mean(prediction-test$observed))
    }
  }
  for (player in actual$players) {
    source <- ledger |> filter(draft_year == .env$player$draft_year,pick == .env$player$pick) |> arrange(since_draft)
    annual <- player$annual_exposure
    stopifnot(length(annual) == 4,length(player$annual_minutes) == 4)
    close(unlist(player$annual_minutes),source$observed_minutes)
    for (year in 1:4) {
      stopifnot(annual[[year]]$year_after_draft == year,
                annual[[year]]$minutes == source$observed_minutes[year],
                annual[[year]]$games == source$observed_games[year],
                annual[[year]]$has_1000_minutes == (source$observed_minutes[year] >= 1000),
                annual[[year]]$rated == is.finite(source$lebron[year]))
    }
  }
  message("Validated paired-player changes/retention, 16 annual bands, 118 matched-slot contrasts, six held-out class errors and 3352 actual annual exposure records.")
  validate_equal_population_correlations()
  validate_disclosure_diagnostics()
}
if (sys.nframe() == 0L) {
  if ("--alternatives-only" %in% commandArgs(trailingOnly = TRUE)) validate_annual_alternatives() else if ("--disclosures-only" %in% commandArgs(trailingOnly = TRUE)) validate_disclosure_diagnostics() else if ("--correlations-only" %in% commandArgs(trailingOnly = TRUE)) validate_equal_population_correlations() else validate_career_diagnostics()
}
