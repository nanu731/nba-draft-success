# Technical-review candidate: observed four-post-draft-season production retrieval.
# No new dependencies, season-level public release, or changes to pick models.
suppressPackageStartupMessages({library(tidyverse); library(jsonlite)})
TWIN_VERSION <- "production-od-workload-v1"
TWIN_FEATURES <- c("o_lebron","d_lebron","log_minutes")
TWIN_TRAITS <- c("pts_per36","ast_per36","trb_per36","tov_per36","three_attempt_share","free_throw_ratio")
TWIN_MINUTES <- 1000
TWIN_TIE <- 1e-12

build_twin_profiles <- function() {
  windows <- read_csv("data/private/.source-player-windows.csv",show_col_types = FALSE) |> filter(horizon == 4,eligible)
  seasons <- read_csv("data/private/.source-twin-player-seasons.csv",show_col_types = FALSE)
  debut <- read_csv("data/private/.source-draft-season-ledger.csv",show_col_types = FALSE) |>
    filter(since_draft <= 4,draft_year <= 2022) |> group_by(bref_id) |>
    summarise(first_played_year = if (any(observed_games>0,na.rm = TRUE)) min(since_draft[!is.na(observed_games)&observed_games>0]) else NA_integer_,.groups = "drop")
  observed <- windows |> select(bref_id,draft_year) |>
    inner_join(seasons,by = "bref_id",relationship = "many-to-many") |>
    filter(season_end > draft_year,season_end <= draft_year+4)
  aggregated <- observed |> group_by(bref_id,draft_year) |>
    summarise(nba_id = first(nba_id),
              o_lebron = sum(o_lebron*provider_possessions)/sum(provider_possessions),
              d_lebron = sum(d_lebron*provider_possessions)/sum(provider_possessions),
              provider_minutes = sum(provider_minutes),provider_possessions = sum(provider_possessions),
              exposure_disagreement = any(material_exposure_disagreement),
              across(c(pts,ast,trb,tov,fga,fg3a,fta),sum),.groups = "drop")
  profiles <- windows |> left_join(aggregated,by = c("bref_id","draft_year")) |> left_join(debut,by = "bref_id") |>
    mutate(profile_id = paste0(bref_id,":",draft_year,":4"),
           first_season = sprintf("%d-%02d",draft_year,(draft_year+1)%%100),
           last_season = sprintf("%d-%02d",draft_year+3,(draft_year+4)%%100),
           o_lebron = if_else(complete,o_lebron,NA_real_),d_lebron = if_else(complete,d_lebron,NA_real_),
           exposure_disagreement = replace_na(exposure_disagreement,FALSE),
           delayed_debut = !is.na(first_played_year)&first_played_year>1,
           log_minutes = log1p(minutes),
           pts_per36 = if_else(complete & minutes > 0,pts/minutes*36,NA_real_),
           ast_per36 = if_else(complete & minutes > 0,ast/minutes*36,NA_real_),
           trb_per36 = if_else(complete & minutes > 0,trb/minutes*36,NA_real_),
           tov_per36 = if_else(complete & minutes > 0,tov/minutes*36,NA_real_),
           three_attempt_share = if_else(complete & fga > 0,fg3a/fga,NA_real_),
           free_throw_ratio = if_else(complete & fga > 0,fta/fga,NA_real_)) |>
    arrange(draft_year,pick)
  stopifnot(nrow(profiles) == 838,!anyDuplicated(profiles$profile_id),!anyDuplicated(profiles$bref_id))
  write_csv(profiles,"data/private/.source-player-twin-profiles.csv")
  profiles
}

twin_ineligible_reason <- function(row,minimum_minutes = TWIN_MINUTES) {
  if (!row$eligible) "incomplete_follow_up" else if (!row$complete) "unresolved_impact" else if (row$minutes == 0) "no_nba_exposure" else if (row$minutes < minimum_minutes) {
    "low_exposure"
  } else if (!all(is.finite(unlist(row[TWIN_FEATURES])))) "unresolved_components" else if (row$exposure_disagreement) {
    "source_exposure_disagreement"
  } else NA_character_
}

twin_candidate_pool <- function(profiles,anchor,minimum_minutes = TWIN_MINUTES,cutoff = 2019) {
  profiles |> filter(draft_year <= cutoff,complete,minutes >= minimum_minutes,!exposure_disagreement,
                     is.finite(o_lebron),is.finite(d_lebron),bref_id != anchor$bref_id) |>
    filter(is.na(nba_id) | is.na(anchor$nba_id) | nba_id != anchor$nba_id)
}

twin_order <- function(distance,pool,k = 3) {
  remaining <- seq_along(distance)
  chosen <- integer()
  while (length(remaining) && length(chosen) < k) {
    tied <- remaining[distance[remaining] <= min(distance[remaining])+TWIN_TIE]
    tied <- tied[order(pool$draft_year[tied],pool$profile_id[tied])]
    chosen <- c(chosen,tied)
    remaining <- setdiff(remaining,tied)
  }
  head(chosen,k)
}

twin_reference_geometry <- function(pool,features = TWIN_FEATURES,weights = rep(1,length(features))) {
  scales <- vapply(pool[features],sd,numeric(1))
  if (any(!is.finite(scales) | scales <= 0)) return(NULL)
  standardized <- sweep(as.matrix(pool[features]),2,scales,"/")
  standardized <- sweep(standardized,2,sqrt(weights),"*")
  distances <- as.matrix(dist(standardized))/sqrt(sum(weights))
  diag(distances) <- Inf
  nearest <- apply(distances,1,min)
  list(scales = scales,weights = weights,features = features,
       threshold = as.numeric(quantile(nearest,.95)),nearest_reference_distances = nearest)
}

twin_distances <- function(anchor,pool,geometry) {
  gaps <- sweep(as.matrix(pool[geometry$features]),2,unlist(anchor[geometry$features]),"-")
  standardized <- sweep(gaps,2,geometry$scales,"/")
  contributions <- sweep(standardized^2,2,geometry$weights,"*")/sum(geometry$weights)
  list(distance = sqrt(rowSums(contributions)),contributions = contributions)
}

twin_profile_record <- function(row) {
  as.list(row |> select(profile_id,nba_id,bref_id,player,draft_year,pick,first_season,last_season,
                        minutes,games,nba_seasons,first_played_year,delayed_debut,war,lebron,o_lebron,d_lebron,complete,exposure_disagreement))
}

retrieve_production_twins <- function(anchor,profiles,minimum_minutes = TWIN_MINUTES,cutoff = 2019,
                                      sensitivity = TRUE) {
  anchor <- as_tibble(anchor)
  result <- list(anchor = twin_profile_record(anchor),status = "unavailable",reason_codes = character(),
                 eligible_candidate_count = 0L,selected_candidate_id = NULL,alternatives = list(),
                 minimum_minutes = minimum_minutes,candidate_draft_cutoff = cutoff)
  reason <- twin_ineligible_reason(anchor,minimum_minutes)
  if (!is.na(reason)) {
    result$reason_codes <- as.list(reason)
    return(result)
  }
  pool <- twin_candidate_pool(profiles,anchor,minimum_minutes,cutoff)
  result$eligible_candidate_count <- nrow(pool)
  if (nrow(pool) < 30) {
    result$reason_codes <- list("insufficient_reference_pool")
    return(result)
  }
  geometry <- twin_reference_geometry(pool)
  if (is.null(geometry)) {
    result$reason_codes <- list("insufficient_feature_variation")
    return(result)
  }
  scored <- twin_distances(anchor,pool,geometry)
  order <- twin_order(scored$distance,pool,3)
  best <- order[1]
  best_id <- pool$profile_id[best]
  variants <- list()
  if (sensitivity) {
    for (feature in TWIN_FEATURES) for (factor in c(.5,2)) {
      weights <- rep(1,3); weights[match(feature,TWIN_FEATURES)] <- factor
      variant <- geometry; variant$weights <- weights
      distance <- twin_distances(anchor,pool,variant)$distance
      winner <- twin_order(distance,pool,1)
      variants[[length(variants)+1L]] <- list(specification = paste0(feature,"_weight_",factor),
        nearest_id = pool$profile_id[winner],same_as_primary = pool$profile_id[winner] == best_id,
        distance = distance[winner])
    }
  }
  stable <- !length(variants) || all(map_lgl(variants,~ .x$same_as_primary))
  separation <- if (length(order)>1) (scored$distance[order[2]]-scored$distance[best])/max(scored$distance[best],TWIN_TIE) else Inf
  close <- scored$distance[best] <= geometry$threshold
  result$status <- if (!close) "no_supported_match" else if (!stable || separation <= .1) "weak" else "supported"
  result$reason_codes <- as.list(if (!close) "distance_outside_reference_support" else {
    reasons <- c(if (!stable) "weight_sensitive",if (separation <= .1) "near_tied_candidates")
    if (!length(reasons)) "within_reference_support_and_stable" else reasons
  })
  result["selected_candidate_id"] <- list(if (close) best_id else NULL)
  result$support_threshold <- geometry$threshold
  result$feature_scales <- as.list(geometry$scales)
  result$nearest_distance_separation <- separation
  result$weight_sensitivity <- variants
  result$weight_stable <- stable
  result$alternatives <- map(seq_along(order),function(rank) {
    j <- order[rank]
    candidate <- pool[j, ]
    candidate_status <- if (scored$distance[j] > geometry$threshold) "unsupported" else if (result$status == "weak") "weak" else "supported"
    list(rank = rank,profile = twin_profile_record(candidate),status = candidate_status,
         reason_codes = if (candidate_status == "unsupported") list("distance_outside_reference_support") else result$reason_codes,
         distance = scored$distance[j],
         gaps = list(o_lebron = candidate$o_lebron-anchor$o_lebron,d_lebron = candidate$d_lebron-anchor$d_lebron,
                     minutes = candidate$minutes-anchor$minutes,war = candidate$war-anchor$war,lebron = candidate$lebron-anchor$lebron),
         squared_distance_components = as.list(scored$contributions[j, ]))
  })
  result
}

benchmark_production_twins <- function(profiles) {
  cases <- list()
  # No test-derived tuning. Each target contributes exactly one top-one result.
  for (year in 2014:2022) {
    cutoff <- if (year <= 2019) year-1 else 2019
    targets <- profiles |> filter(draft_year == year)
    for (i in seq_len(nrow(targets))) {
      anchor <- targets[i, ]
      if (!is.na(twin_ineligible_reason(anchor))) next
      pool <- twin_candidate_pool(profiles,anchor,cutoff = cutoff)
      if (nrow(pool)<30 || !all(is.finite(unlist(anchor[TWIN_TRAITS])))) next
      geometry <- twin_reference_geometry(pool)
      new_scores <- twin_distances(anchor,pool,geometry)$distance
      new_id <- twin_order(new_scores,pool,1)
      baseline_id <- twin_order(abs(pool$war-anchor$war),pool,1)
      trait_scales <- vapply(pool[TWIN_TRAITS],sd,numeric(1))
      primary_trait_error <- abs(unlist(pool[new_id,TWIN_TRAITS])-unlist(anchor[TWIN_TRAITS]))
      war_trait_error <- abs(unlist(pool[baseline_id,TWIN_TRAITS])-unlist(anchor[TWIN_TRAITS]))
      specs <- list(total_workload = c("lebron","log_minutes"),legacy_correlated = c("war","lebron","minutes"),
                    omit_offense = c("d_lebron","log_minutes"),omit_defense = c("o_lebron","log_minutes"),omit_workload = c("o_lebron","d_lebron"))
      ablations <- map_dbl(specs,function(features) {
        alternative_geometry <- twin_reference_geometry(pool,features)
        winner <- twin_order(twin_distances(anchor,pool,alternative_geometry)$distance,pool,1)
        mean(abs(unlist(pool[winner,TWIN_TRAITS])-unlist(anchor[TWIN_TRAITS]))/trait_scales)
      })
      cases[[length(cases)+1L]] <- tibble(profile_id = anchor$profile_id,draft_year = year,
        split = if (year<=2019) "development" else "final_diagnostic",pool_n = nrow(pool),
        primary_candidate = pool$profile_id[new_id],baseline_candidate = pool$profile_id[baseline_id],
        within_support = new_scores[new_id] <= geometry$threshold,
        primary_error = mean(primary_trait_error/trait_scales),baseline_error = mean(war_trait_error/trait_scales),
        error_difference = primary_error-baseline_error,
        pts_raw_difference = primary_trait_error[1]-war_trait_error[1],ast_raw_difference = primary_trait_error[2]-war_trait_error[2],
        trb_raw_difference = primary_trait_error[3]-war_trait_error[3],tov_raw_difference = primary_trait_error[4]-war_trait_error[4],
        three_share_raw_difference = primary_trait_error[5]-war_trait_error[5],ft_ratio_raw_difference = primary_trait_error[6]-war_trait_error[6],
        primary_trait_errors = list(primary_trait_error),baseline_trait_errors = list(war_trait_error),trait_scales = list(trait_scales),
        total_workload_error = ablations[1],legacy_correlated_error = ablations[2],omit_offense_error = ablations[3],
        omit_defense_error = ablations[4],omit_workload_error = ablations[5])
    }
  }
  cases <- bind_rows(cases)
  write_csv(cases |> select(-where(is.list)),"data/private/.source-player-twin-benchmark.csv")
  by_class <- cases |> group_by(split,draft_year) |>
    summarise(n = n(),primary_error = mean(primary_error),baseline_error = mean(baseline_error),
              paired_difference = mean(error_difference),within_support = sum(within_support),
              primary_reference_identities = n_distinct(primary_candidate),
              across(ends_with("_raw_difference"),mean),.groups = "drop")
  summary <- cases |> group_by(split) |>
    summarise(n = n(),n_classes = n_distinct(draft_year),
              accepted_primary_error = mean(primary_error[within_support]),accepted_baseline_error = mean(baseline_error[within_support]),
              primary_error = mean(primary_error),baseline_error = mean(baseline_error),
              paired_difference = mean(error_difference),within_support = sum(within_support),
              primary_reference_identities = n_distinct(primary_candidate),maximum_reference_reuse = max(table(primary_candidate)),
              across(ends_with("_error"),mean),.groups = "drop")
  traits <- map_dfr(c("development","final_diagnostic"),function(split_name) {
    subset <- cases |> filter(split == .env$split_name)
    map_dfr(seq_along(TWIN_TRAITS),function(j) {
      primary <- map_dbl(subset$primary_trait_errors,~ .x[j])
      baseline <- map_dbl(subset$baseline_trait_errors,~ .x[j])
      scale <- map_dbl(subset$trait_scales,~ .x[j])
      tibble(split = split_name,trait = TWIN_TRAITS[j],n = nrow(subset),primary_mae = mean(primary),baseline_mae = mean(baseline),
             raw_paired_difference = mean(primary-baseline),standardized_paired_difference = mean((primary-baseline)/scale))
    })
  })
  eligibility_flow <- profiles |> filter(between(draft_year,2014,2022)) |> group_by(draft_year) |>
    summarise(n_drafted = n(),n_complete_impact = sum(complete),n_rate = sum(is.finite(lebron)),
              n_1000_minutes_complete = sum(complete&minutes>=1000),
              n_source_disagreements_above_1000 = sum(complete&minutes>=1000&exposure_disagreement),.groups = "drop") |>
    left_join(cases |> count(draft_year,name = "n_entered_benchmark"),by = "draft_year")
  list(summary = summary,by_class = by_class,by_trait = traits,eligibility_flow = eligibility_flow,
       endpoint = "Top-one mean absolute candidate-minus-query error across six unused retrieval traits, each scaled by the SAME candidate-only SD; average six dimensions equally. Negative paired difference means lower observed mismatch than WAR-only.",
       uncertainty = "Only three final target classes; show their actual paired results. No stable final-test population interval or significance claim. Candidate reuse adds dependence. Validation traits overlap information in the metric's box-score prior and do not establish broad style equivalence.")
}

generate_player_production_twins <- function() {
  profiles <- build_twin_profiles()
  message("Retrieving observed-player production references")
  records <- map(seq_len(nrow(profiles)),~ retrieve_production_twins(profiles[.x, ],profiles))
  message("Checking exposure sensitivity at 2000 minutes")
  stricter <- map(seq_len(nrow(profiles)),~ retrieve_production_twins(profiles[.x, ],profiles,minimum_minutes = 2000,sensitivity = TRUE))
  for (i in seq_along(records)) records[[i]]$higher_exposure_sensitivity <- list(minimum_minutes = 2000,
    status = stricter[[i]]$status,reason_codes = stricter[[i]]$reason_codes,
    eligible_candidate_count = stricter[[i]]$eligible_candidate_count,selected_candidate_id = stricter[[i]]$selected_candidate_id)
  coverage <- bind_rows(
    tibble(minimum_minutes = 1000,status = map_chr(records,~ .x$status)),
    tibble(minimum_minutes = 2000,status = map_chr(stricter,~ .x$status))) |>
    count(minimum_minutes,status,name = "n")
  message("Evaluating locked unused-trait fidelity against same-pool WAR-only baseline")
  benchmark <- benchmark_production_twins(profiles)
  correlation <- profiles |> filter(complete,minutes>=1000) |>
    select(war,lebron,o_lebron,d_lebron,minutes,log_minutes) |> cor(use = "complete.obs")
  diagnostic_cases <- map(c("Luka Dončić","Anthony Davis","Bam Adebayo","Ja Morant","Nikola Jokić","Scottie Lewis","Robert Dozier","Ed Davis"),function(name) {
    record <- keep(records,~ .x$anchor$player == name)
    if (!length(record)) return(list(player = name,status = "not_in_source"))
    list(player = name,profile_id = record[[1]]$anchor$profile_id,status = record[[1]]$status,reason_codes = record[[1]]$reason_codes,
         selected_candidate_id = record[[1]]$selected_candidate_id)
  })
  incomplete <- read_csv("data/private/.source-player-windows.csv",show_col_types = FALSE) |> filter(horizon == 4,!eligible)
  deferred <- map(seq_len(nrow(incomplete)),function(i) {
    row <- incomplete[i, ]
    list(profile_id = paste0(row$bref_id,":",row$draft_year,":4"),bref_id = row$bref_id,player = row$player,
         draft_year = row$draft_year,pick = row$pick,status = "unavailable",reason_codes = list("incomplete_follow_up"),
         observed_seasons_since_draft = 2026-row$draft_year,required_seasons = 4,
         selected_candidate_id = NULL,alternatives = list())
  })
  output <- list(schema_version = "nba-draft-player-production-twins-v1",method_version = TWIN_VERSION,
    technical_approval = list(status = "pending",required_approvals = 5,approved = 0,baseline_review = "87c42ae",public_release = FALSE),
    meta = list(as_of = "2026-11-04",horizon = 4,candidate_draft_year_min = 2009,candidate_draft_year_max = 2019,
      units = list(o_lebron = "points per 100 on-court possessions",d_lebron = "points per 100 on-court possessions",minutes = "independent NBA minutes",war = "provider wins above replacement"),
      gap_sign = "Candidate minus selected actual player",minimum_minutes = 1000,alternative_minimum_minutes = 2000,
      minimum_pool = 30,reference_distance_percentile = .95,numeric_tie_tolerance = TWIN_TIE,near_tie_relative_gap = .1,
      features = TWIN_FEATURES,weights = c(1,1,1),scaling = "Candidate-only sample SD after stable-ID target exclusion; minutes use log(1+minutes) for distance only",
      support = "Supported means inside the descriptive reference NN radius and stable to the specified perturbations; weak means close but ambiguous/weight sensitive; no_supported_match abstains outside that radius; unavailable preserves specific missingness/exposure/pool reasons. This is not an equivalence probability or style validation.",
      window = "Four elapsed NBA regular seasons following selection, including pre-debut waiting seasons; both players use the same horizon",
      aggregation = "O/D/overall rates weight each observed season by provider on-court possessions; WAR and independent minutes sum over the elapsed window. A delayed debut uses up window seasons. Aggregates do not establish similar year-by-year paths.",
      information = "Retrospective as-of-2026 comparison, not a draft-night forecast. The fixed <=2019 library is complete by the assessment date; development uses strictly earlier classes and final targets 2020-2022 never fit scales or enter the library.",
      scope = "Observed production analogues only; pick-outcome exemplars and annual salary-budget references remain separate. No play-style, causal, future-career or market-value claim.",
      input_hashes = as.list(set_names(map_chr(c("data/private/.source-twin-player-seasons.csv","data/private/.source-player-windows.csv","docs/methods/player-production-twins-protocol.md","scripts/experimental/player-production-twins.R"),
        ~ strsplit(system2("shasum",c("-a","256",shQuote(.x)),stdout = TRUE)," ")[[1]][1]),c("private_season_cache","private_windows","locked_protocol","implementation"))),
      protocol = "docs/methods/player-production-twins-protocol.md",source_inventory = "data/experimental/twin-input-inventory.json"),
    coverage = coverage,feature_correlations = unname(correlation),feature_correlation_labels = colnames(correlation),
    execution_record = list(protocol_locked_revision = "586d00b",specification_retuned_after_final_results = FALSE,
      note = "Protocol committed before the first retrieval diagnostic. Initial candidate dumps had tibble masking/summary and null-serialization bugs, repaired without changing primary features, weights, neighbors or endpoint; subsequent results reuse the same final classes and are not newly untouched tests."),
    fidelity_diagnostics = benchmark,diagnostic_cases = diagnostic_cases,deferred_players = deferred,players = records)
  write_json(output,"data/experimental/player-production-twins.json",pretty = TRUE,auto_unbox = TRUE,na = "null",null = "null",digits = 6)
  write_json(benchmark,"data/experimental/player-production-twin-fidelity.json",pretty = TRUE,auto_unbox = TRUE,na = "null",null = "null",digits = 6)
  print(coverage)
  print(benchmark$summary)
}

if (sys.nframe() == 0L) generate_player_production_twins()
