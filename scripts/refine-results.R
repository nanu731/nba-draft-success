# Rebuild display diagnostics and examples without rerunning unchanged models
# or bootstrap draws: Rscript scripts/refine-results.R
suppressPackageStartupMessages({library(tidyverse); library(jsonlite)})
contract_pool_file <- "data/private/.source-current-contract-pool.csv"
contract_pool_hash <- function() {
  strsplit(system2("shasum", c("-a", "256", contract_pool_file), stdout = TRUE), " ")[[1]][1]
}

read_contract_pool <- function(trade) {
  if (!is.null(trade$annual_source_pool_sha256) &&
      !identical(contract_pool_hash(), trade$annual_source_pool_sha256)) {
    stop("Contract pool differs from the recorded source. Rebuild scripts/trade-benchmarks.R first.")
  }
  pool <- read_csv(contract_pool_file, show_col_types = FALSE,
                   col_types = cols(retrieved = col_character()))
  stopifnot(nrow(pool) == trade$matched_contracts, !anyDuplicated(pool$nba_id),
            all(pool$cap_hit > 0), all(is.finite(pool$war)))
  pool
}

add_annual_alternatives <- function(trade,pool) {
  if (is.data.frame(trade$annual_matches)) trade$annual_matches <- transpose(trade$annual_matches)
  trade$annual_matches <- map(trade$annual_matches,function(row) {
    target <- row$expected_war/4
    row$absolute_distance <- abs(row$annual_difference)
    row$nearest_matches <- pool |> filter(cap_hit <= row$budget) |>
      mutate(annual_difference = war-target,absolute_distance = abs(annual_difference)) |>
      arrange(absolute_distance,cap_hit,nba_id) |> slice_head(n = 3) |>
      mutate(rank = row_number(),counted_term_seasons = seasons) |>
      select(rank,player,nba_id,war,cap_hit,annual_difference,absolute_distance,age,team,seasons,counted_term_seasons,counted_cap_total,source,retrieved)
    row
  })
  trade$annual_alternatives_count <- 3L
  trade$annual_alternatives_method <- "Three nearest observed single-season WAR values under the same cap-hit ceiling, ranked by absolute annual WAR distance; ties use lower cap hit then NBA ID. Seasons and counted cap total come from the verified signed pool's counted commitment (up to four seasons), and are contract context only. Unequal-duration cap totals are not ranking inputs or multipliers for annual WAR. Alternatives illustrate nearby production matches, not precise trade prices."
  trade
}

refine_results <- function(examples_only = FALSE) {
  results <- read_json("data/results/draft-results.json", simplifyVector = FALSE)
  tiers <- read_json("data/results/tier-diagnostics.json", simplifyVector = FALSE)
  windows <- read_csv("data/private/.source-player-windows.csv", show_col_types = FALSE) |>
    filter(horizon == 4, eligible)
  ledger <- read_csv("data/private/.source-draft-season-ledger.csv", show_col_types = FALSE) |>
    filter(since_draft <= 4, draft_year <= 2022)
  debut <- ledger |> group_by(bref_id) |>
    summarise(first_played_year = if (any(observed_games > 0, na.rm = TRUE)) {
      min(since_draft[!is.na(observed_games) & observed_games > 0])
    } else NA_integer_,
    has_1000_minute_season = any(observed_minutes >= 1000, na.rm = TRUE), .groups = "drop")
  players <- windows |> left_join(debut, by = "bref_id") |>
    transmute(player, draft_year, pick, complete_war = complete, war, lebron, minutes, games,
              nba_seasons, first_played_year,
              delayed_debut = !is.na(first_played_year) & first_played_year > 1,
              no_nba_in_window = is.na(first_played_year),
              debut_status = case_when(is.na(first_played_year) ~ "no_nba_in_window",
                                       first_played_year == 1 ~ "played_in_year_one",
                                       TRUE ~ "delayed_debut_within_window"),
              at_least_1000_minutes = minutes >= 1000, has_1000_minute_season) |>
    arrange(pick, draft_year)
  stopifnot(nrow(players) == results$meta$n_drafted, all(is.finite(players$minutes)))
  for (i in seq_along(results$picks)) {
    record <- results$picks[[i]]
    local <- players |> filter(pick == record$pick, complete_war)
    record$same_slot_examples <- map(c(.25, .5, .9), function(probability) {
      target <- as.numeric(quantile(local$war, probability))
      # Midpoint quantiles produce mathematically equal distances with tiny
      # floating-point differences. Resolve the declared tie before sorting.
      distances <- abs(local$war-target)
      matched <- local |> filter(abs(war-target) <= min(distances)+1e-12) |>
        arrange(draft_year) |> slice(1)
      c(list(percentile = probability, target_war = target,
             war_mismatch = matched$war - target, same_slot = TRUE,
             tie_tolerance_war = 1e-12,
             match_basis = "Nearest absolute WAR distance within the selected slot; WAR weight 1, minutes/rate weight 0; distances within 1e-12 WAR of the minimum tie and choose the earlier draft class"),
        as.list(matched |> select(player, draft_year, draft_pick = pick, war, lebron, minutes,
                                  complete_war, first_played_year, delayed_debut, no_nba_in_window)))
    })
    slot_iqr <- as.numeric(IQR(local$war))
    record$historical_comps <- map(record$historical_comps, function(comp) {
      comp$match_basis <- "Global joint WAR/minutes/rate profile; three equally weighted squared standardized distances"
      comp$war_mismatch <- comp$war - comp$target_war
      comp$minutes_mismatch <- comp$minutes - comp$target_minutes
      comp$lebron_mismatch <- if (is.null(comp$lebron) || is.null(comp$target_lebron)) NA_real_ else comp$lebron - comp$target_lebron
      comp$slot_war_iqr <- slot_iqr
      comp$war_mismatch_exceeds_slot_iqr <- abs(comp$war_mismatch) > max(slot_iqr, 1e-6)
      support <- function(minutes,rate) {
        if (minutes == 0) "undefined_no_minutes" else if (is.null(rate) || is.na(rate)) "unresolved_rate" else if (minutes < 100) "low_exposure" else "observed"
      }
      comp$target_rate_support <- support(comp$target_minutes,comp$target_lebron)
      comp$reference_rate_support <- support(comp$minutes,comp$lebron)
      comp$rate_comparison_supported <- comp$target_rate_support == "observed" && comp$reference_rate_support == "observed"
      comp$rate_exposure_cutoff_minutes <- 100L
      comp
    })
    results$picks[[i]] <- record
  }
  results$historical_example_default <- "same_slot_examples"
  results$definitions$same_slot_example <- "Actual draftee from the selected slot with four-season WAR nearest the slot's 25th/50th/90th percentile. Matching uses only absolute WAR distance (weight 1); minutes and rate have weight 0 and are shown as actual facts. Distances within 1e-12 WAR of the minimum are treated as tied before choosing the earlier draft class. A nearest example can still differ from its quantile target; the signed difference is explicit. A named nonparticipant has zero accumulated WAR/minutes and an undefined rate."
  results$definitions$global_profile_rate_support <- "Both target and reference must have at least 100 four-season minutes and a defined rate for an unflagged global profile rate illustration. This is a transparent descriptive low-exposure flag, not a validated precision threshold or eligibility rule for actual player twins. Zero-minute rates remain undefined; positive-minute missing rates remain unresolved."
  if (file.exists("data/results/anomaly-model-sensitivity.json")) {
    sensitivity <- read_json("data/results/anomaly-model-sensitivity.json",simplifyVector = TRUE)$by_pick
    results$anomalies <- map(results$anomalies,function(anomaly) {
      row <- sensitivity[sensitivity$pick == anomaly$pick, ]
      if (is.null(anomaly$conditional_selected_model_candidate)) anomaly$conditional_selected_model_candidate <- anomaly$durable_candidate
      anomaly$functional_form_choice_dependent <- row$model_choice_dependent
      anomaly$eligible_models_supporting <- row$n_supporting_models
      anomaly$functional_form_sign_stable <- row$residual_sign_stable
      anomaly$durable_candidate <- anomaly$conditional_selected_model_candidate && row$supported_in_every_model && row$residual_sign_stable
      anomaly
    })
    results$summary$n_conditional_selected_model_candidates <- sum(map_lgl(results$anomalies,~ .x$conditional_selected_model_candidate))
    results$summary$n_durable_anomaly_candidates <- sum(map_lgl(results$anomalies,~ .x$durable_candidate))
    results$summary$anomaly_interpretation <- "Pick 56's selected-log residual support is conditional on that curve; its sign reverses under an eligible linear trend and support changes across eligible models. It is a model-choice-dependent sample exception, not a durable slot disadvantage."
  }
  # Avoid repeating appended wording on a second deterministic refinement.
  results$definitions$historical_comp <- sub(" Optional global joint-profile illustrations;.*$", "", results$definitions$historical_comp)
  results$definitions$historical_comp <- paste(results$definitions$historical_comp,
    "Optional global joint-profile illustrations; signed WAR/minutes/rate mismatches are explicit. The warning flag means absolute WAR mismatch exceeds the selected slot's observed WAR interquartile range; it is a display heuristic, not a validated quality test. Prefer same-slot examples for direct draft history.")
  timing <- "Class holdout is retrospective: the 2019 class's four-season outcome matures after 2022-23, so a fit trained through draft 2019 is not a forecast available before the 2020 draft. Calendar seasons overlap across class windows."
  tiers$meta$timing_caution <- timing
  results$summary$timing_caution <- timing
  results$rate_analysis$timing_caution <- timing
  opportunity <- function(data) {
    data |> mutate(tier = cut(pick, c(0,5,14,30,60), labels = c("1–5", "6–14", "15–30", "31–60"))) |>
      group_by(tier) |> summarise(
        n_drafted = n(), n_classes = n_distinct(draft_year),
        n_nba_minutes = sum(minutes > 0), probability_nba_minutes = mean(minutes > 0),
        n_complete_war = sum(complete_war), n_measured_rate = sum(is.finite(lebron)),
        n_unresolved_war = sum(!complete_war),
        mean_minutes_all = mean(minutes), median_minutes_all = median(minutes),
        mean_minutes_participants = mean(minutes[minutes > 0]),
        n_1000_minutes = sum(at_least_1000_minutes), probability_1000_minutes = mean(at_least_1000_minutes),
        n_1000_minutes_complete_war = sum(at_least_1000_minutes & complete_war),
        n_1000_minutes_measured_rate = sum(at_least_1000_minutes & is.finite(lebron)),
        n_1000_minute_season = sum(has_1000_minute_season), probability_1000_minute_season = mean(has_1000_minute_season),
        n_1000_minute_season_complete_war = sum(has_1000_minute_season & complete_war),
        n_1000_minute_season_measured_rate = sum(has_1000_minute_season & is.finite(lebron)),
        n_delayed_debut = sum(delayed_debut), probability_delayed_debut = mean(delayed_debut),
        probability_delayed_among_debutants = sum(delayed_debut) / sum(!no_nba_in_window),
        n_no_debut_in_window = sum(no_nba_in_window), .groups = "drop")
  }
  tiers$opportunity <- list(all_eligible = opportunity(players), test = opportunity(players |> filter(draft_year >= 2020)),
    definitions = list(denominator = "All actual eligible selections in the indicated band, including unresolved impact and no NBA appearance",
                       n_1000_minutes = "At least 1000 total NBA regular-season minutes across all four post-draft seasons; an exposure threshold, not proof of rotation quality",
                       n_1000_minute_season = "At least one of the four post-draft regular seasons with 1000 NBA minutes; a labeled substantial-playing-time proxy, not proof of role or quality",
                       subgroup_counts = "Fields ending _complete_war or _measured_rate restrict the threshold numerator to that measured subset; divide only by the corresponding n_complete_war or n_measured_rate. Unqualified counts and probabilities use n_drafted.",
                       n_delayed_debut = "No NBA games in post-draft year one, but at least one NBA game in years two through four; no-debut players are a separate category",
                       n_no_debut_in_window = "No NBA regular-season appearance in all four elapsed seasons; debut after the window is not counted as an in-window delayed debut"))
  write_json(results, "data/results/draft-results.json", pretty = TRUE, auto_unbox = TRUE, na = "null", null = "null", digits = 6)
  if (examples_only) {
    message("Corrected numerical exemplar ties and both-side global rate support flags only.")
    return(invisible(NULL))
  }
  write_json(tiers, "data/results/tier-diagnostics.json", pretty = TRUE, auto_unbox = TRUE, na = "null", null = "null", digits = 6)
  write_json(list(schema_version = "nba-draft-actual-outcomes-v1",
                  meta = list(as_of = "2026-11-04", horizon = 4, n_drafted = nrow(players),
                              n_complete_war = sum(players$complete_war),
                              first_draft = min(players$draft_year), last_draft = max(players$draft_year)),
                  definitions = tiers$opportunity$definitions, players = players),
             "data/results/actual-outcomes.json", pretty = TRUE, auto_unbox = TRUE, na = "null", null = "null", digits = 6)

  if (file.exists("data/results/trade-benchmarks.json") && file.exists("data/private/.source-current-contract-pool.csv")) {
    trade <- read_json("data/results/trade-benchmarks.json", simplifyVector = FALSE)
    pool <- read_contract_pool(trade)
    fits <- map_dfr(results$picks, ~ tibble(pick = .x$pick, expected_war = .x$expected_war))
    ceilings <- quantile(pool$cap_hit, c(.25,.5,.75), names = FALSE)
    annual <- crossing(fits, tibble(budget_percentile = c(25,50,75), budget = ceilings)) |>
      group_by(pick, budget_percentile) |> group_modify(function(x, key) {
        available <- pool |> filter(cap_hit <= x$budget)
        target <- x$expected_war / 4
        matched <- available |> arrange(abs(war - target), cap_hit, nba_id) |> slice(1)
        bind_cols(x |> select(budget, expected_war),
                  tibble(target_annual_war = target, comparison_seasons = 1L, candidates = nrow(available)),
                  matched |> mutate(scenario_war = war, annual_difference = war - target))
      }) |> ungroup()
    stopifnot(nrow(annual) == 180, all(annual$cap_hit <= annual$budget))
    trade$default_comparison <- "annual"
    trade$annual_method <- "Divide fitted four-season pick WAR by four, then match one observed 2025-26 WAR season among the verified signed pool under each 2026-27 cap-hit ceiling. Both sides have one-season units. Annualization is a historical average per season, not a rookie-year forecast; no future production is invented."
    trade$annual_matches <- annual
    trade$annual_cap_ceilings <- tibble(budget_percentile = c(25,50,75), budget = ceilings)
    trade$multi_year_optional <- TRUE
    trade$annual_source_pool_sha256 <- contract_pool_hash()
    trade <- add_annual_alternatives(trade,pool)
    write_json(trade, "data/results/trade-benchmarks.json", pretty = TRUE, auto_unbox = TRUE, na = "null", null = "null", digits = 6)
  }
  source("scripts/career-diagnostics.R")
  build_career_diagnostics()
  message("Refined same-slot examples, actual outcomes, playing-time/debut denominators and annual signed-pool comparisons; bootstrap unchanged.")
}

if (sys.nframe() == 0L) {
  args <- commandArgs(trailingOnly = TRUE)
  if ("--examples-only" %in% args) {
    refine_results(examples_only = TRUE)
  } else if (any(c("--disclosures-only","--alternatives-only") %in% args)) {
    trade <- read_json("data/results/trade-benchmarks.json",simplifyVector = FALSE)
    pool <- read_contract_pool(trade)
    write_json(add_annual_alternatives(trade,pool),"data/results/trade-benchmarks.json",pretty = TRUE,auto_unbox = TRUE,na = "null",null = "null",digits = 6)
    if (!"--alternatives-only" %in% args) {
      source("scripts/career-diagnostics.R")
      update_career_disclosures()
    }
    message(if ("--alternatives-only" %in% args) {
      "Updated annual references and sourced counted term only; other diagnostics unchanged."
    } else "Added annual alternatives, sparse class observations and paired rank/timing disclosures; no model refits.")
  } else refine_results()
}
