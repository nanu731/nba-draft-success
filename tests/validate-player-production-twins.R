# Independent frozen-source reconstruction of the technical candidate.
suppressPackageStartupMessages({library(tidyverse); library(jsonlite)})
source("scripts/experimental/player-production-twins.R")
output <- read_json("data/experimental/player-production-twins.json",simplifyVector = FALSE)
profiles <- read_csv("data/private/.source-player-twin-profiles.csv",show_col_types = FALSE)
raw <- read_csv("data/private/.source-twin-player-seasons.csv",show_col_types = FALSE)
close <- function(a,b,tolerance = 4e-6) stopifnot(length(a) == length(b),all(abs(a-b) < tolerance))
lookup <- split(profiles,profiles$profile_id)
stopifnot(output$technical_approval$status == "pending",!output$technical_approval$public_release,
          length(output$players) == 838,!anyDuplicated(profiles$profile_id),length(output$deferred_players) == 175)
for (record in output$deferred_players) stopifnot(record$status == "unavailable",
  identical(unlist(record$reason_codes),"incomplete_follow_up"),is.null(record$selected_candidate_id),length(record$alternatives) == 0)
sha256 <- function(path) strsplit(system2("shasum",c("-a","256",shQuote(path)),stdout = TRUE)," ")[[1]][1]
stopifnot(output$meta$input_hashes$implementation == sha256("scripts/experimental/player-production-twins.R"),
          output$meta$input_hashes$locked_protocol == sha256("docs/methods/player-production-twins-protocol.md"))

# Reconstruct profile rates and unused traits from the frozen season inputs.
for (i in seq_len(nrow(profiles))) {
  anchor <- profiles[i, ]
  source <- raw[raw$bref_id == anchor$bref_id & raw$season_end > anchor$draft_year & raw$season_end <= anchor$draft_year+4, ]
  if (anchor$complete && anchor$minutes > 0) {
    close(anchor$o_lebron,weighted.mean(source$o_lebron,source$provider_possessions))
    close(anchor$d_lebron,weighted.mean(source$d_lebron,source$provider_possessions))
    close(anchor$lebron,weighted.mean(source$lebron,source$provider_possessions))
    close(anchor$war,sum(source$war))
    close(anchor$minutes,sum(source$independent_minutes),tolerance = .01)
    close(unlist(anchor[c("pts_per36","ast_per36","trb_per36","tov_per36")]),
          colSums(source[c("pts","ast","trb","tov")])/anchor$minutes*36)
    if (sum(source$fga)>0) close(unlist(anchor[c("three_attempt_share","free_throw_ratio")]),c(sum(source$fg3a),sum(source$fta))/sum(source$fga))
  } else stopifnot(is.na(anchor$o_lebron),is.na(anchor$d_lebron))
}

# Independent ranking implementation: remove tied blocks using native base R.
rank_independently <- function(distance,pool,k = 3) {
  answer <- integer()
  remaining <- seq_along(distance)
  while (length(answer)<k && length(remaining)) {
    minimum <- min(distance[remaining])
    tied <- remaining[abs(distance[remaining]-minimum) <= 1e-12]
    selected <- tied[order(pool$draft_year[tied],pool$profile_id[tied])]
    answer <- c(answer,selected)
    remaining <- remaining[!remaining %in% selected]
  }
  head(answer,k)
}
make_pool <- function(anchor,threshold,cutoff = 2019) {
  pool <- profiles[profiles$draft_year <= cutoff & profiles$complete & profiles$minutes >= threshold &
                     !profiles$exposure_disagreement & is.finite(profiles$o_lebron) & is.finite(profiles$d_lebron) &
                     profiles$bref_id != anchor$bref_id, ]
  if (is.finite(anchor$nba_id)) pool <- pool[is.na(pool$nba_id) | pool$nba_id != anchor$nba_id, ]
  pool
}
reason_independently <- function(anchor,threshold) {
  if (!anchor$complete) "unresolved_impact" else if (anchor$minutes == 0) "no_nba_exposure" else if (anchor$minutes<threshold) {
    "low_exposure"
  } else if (any(!is.finite(unlist(anchor[c("o_lebron","d_lebron","log_minutes")])))) "unresolved_components" else if (anchor$exposure_disagreement) {
    "source_exposure_disagreement"
  } else NA_character_
}
checked_rankings <- 0L
for (record in output$players) {
  anchor <- lookup[[record$anchor$profile_id]]
  stopifnot(nrow(anchor) == 1,"selected_candidate_id" %in% names(record),
            record$anchor$first_season == anchor$first_season,record$anchor$last_season == anchor$last_season)
  for (threshold in c(1000,2000)) {
    result <- if (threshold == 1000) record else record$higher_exposure_sensitivity
    reason <- reason_independently(anchor,threshold)
    if (!is.na(reason)) {
      stopifnot(result$status == "unavailable",reason %in% unlist(result$reason_codes),is.null(result$selected_candidate_id))
      next
    }
    pool <- make_pool(anchor,threshold)
    stopifnot(nrow(pool) == result$eligible_candidate_count,nrow(pool) >= 30)
    features <- c("o_lebron","d_lebron","log_minutes")
    scales <- sapply(pool[features],sd)
    gaps <- sweep(as.matrix(pool[features]),2,unlist(anchor[features]),"-")
    z <- sweep(gaps,2,scales,"/")
    distance <- sqrt(rowMeans(z^2))
    ranking <- rank_independently(distance,pool)
    reference <- sweep(as.matrix(pool[features]),2,scales,"/")
    d <- as.matrix(dist(reference))/sqrt(3); diag(d) <- Inf
    support <- as.numeric(quantile(apply(d,1,min),.95))
    alternatives <- unlist(lapply(1:3,function(j) lapply(c(.5,2),function(factor) {
      weights <- rep(1,3); weights[j] <- factor
      weighted_distance <- sqrt(as.numeric(z^2 %*% weights)/sum(weights))
      rank_independently(weighted_distance,pool,1)
    })))
    stable <- all(pool$profile_id[alternatives] == pool$profile_id[ranking[1]])
    separation <- (distance[ranking[2]]-distance[ranking[1]])/max(distance[ranking[1]],1e-12)
    status <- if (distance[ranking[1]] > support) "no_supported_match" else if (!stable || separation<=.1) "weak" else "supported"
    stopifnot(result$status == status)
    if (status == "no_supported_match") stopifnot(is.null(result$selected_candidate_id)) else {
      stopifnot(result$selected_candidate_id == pool$profile_id[ranking[1]])
    }
    if (threshold == 1000) {
      checked_rankings <- checked_rankings+1L
      close(record$support_threshold,support)
      stopifnot(length(record$alternatives) == 3,record$weight_stable == stable)
      for (j in 1:3) {
        candidate <- record$alternatives[[j]]
        actual <- pool[ranking[j], ]
        stopifnot(candidate$rank == j,candidate$profile$profile_id == actual$profile_id,
                  candidate$profile$bref_id != anchor$bref_id,candidate$profile$minutes >= 1000,
                  candidate$profile$draft_year <= 2019,candidate$profile$complete)
        close(candidate$distance,distance[ranking[j]])
        for (field in c("o_lebron","d_lebron","minutes","war","lebron")) close(candidate$gaps[[field]],actual[[field]]-anchor[[field]])
        close(sum(unlist(candidate$squared_distance_components)),candidate$distance^2,tolerance = 5e-6)
      }
      stopifnot(identical(unlist(map(record$weight_sensitivity,"nearest_id")),pool$profile_id[alternatives]))
    }
  }
}
stopifnot(checked_rankings == 529)
for (name in c("Scottie Lewis","Robert Dozier","Ed Davis")) {
  record <- keep(output$players,~ .x$anchor$player == name)[[1]]
  stopifnot(record$status == "unavailable",length(record$alternatives) == 0,is.null(record$selected_candidate_id))
}
stopifnot(any(map_lgl(output$players,~ .x$status == "supported")),
          any(map_lgl(output$players,~ .x$status == "weak")),
          any(map_lgl(output$players,~ .x$status == "no_supported_match" && .x$anchor$minutes>=1000)))
bam <- keep(output$players,~ .x$anchor$player == "Bam Adebayo")[[1]]
stopifnot(all(map_chr(bam$alternatives,~ .x$profile$player) != "Ja Morant"))
empty <- retrieve_production_twins(profiles |> filter(player == "Bam Adebayo"),profiles,cutoff = 2008)
stopifnot(empty$status == "unavailable","insufficient_reference_pool" %in% unlist(empty$reason_codes),is.null(empty$selected_candidate_id))
tie_pool <- tibble(draft_year = c(2022,2020),profile_id = c("later","earlier"))
stopifnot(twin_order(c(1,1+1e-14),tie_pool,1) == 2)

# Independently reconstruct every benchmark query, fixed-pool neighbor and trait.
cases <- read_csv("data/private/.source-player-twin-benchmark.csv",show_col_types = FALSE)
trait_rows <- list()
for (i in seq_len(nrow(cases))) {
  case <- cases[i, ]
  anchor <- lookup[[case$profile_id]]
  cutoff <- if (case$draft_year<=2019) case$draft_year-1 else 2019
  pool <- make_pool(anchor,1000,cutoff)
  stopifnot(case$pool_n == nrow(pool),all(pool$draft_year <= cutoff))
  x <- as.matrix(pool[c("o_lebron","d_lebron","log_minutes")])
  scales <- apply(x,2,sd)
  distance <- sqrt(rowMeans(sweep(sweep(x,2,unlist(anchor[c("o_lebron","d_lebron","log_minutes")] ),"-"),2,scales,"/")^2))
  primary <- pool[rank_independently(distance,pool,1), ]
  baseline <- pool[rank_independently(abs(pool$war-anchor$war),pool,1), ]
  stopifnot(case$primary_candidate == primary$profile_id,case$baseline_candidate == baseline$profile_id)
  traits <- c("pts_per36","ast_per36","trb_per36","tov_per36","three_attempt_share","free_throw_ratio")
  trait_scales <- sapply(pool[traits],sd)
  primary_error <- abs(unlist(primary[traits])-unlist(anchor[traits]))
  baseline_error <- abs(unlist(baseline[traits])-unlist(anchor[traits]))
  close(case$primary_error,mean(primary_error/trait_scales))
  close(case$baseline_error,mean(baseline_error/trait_scales))
  raw_columns <- c("pts_raw_difference","ast_raw_difference","trb_raw_difference","tov_raw_difference","three_share_raw_difference","ft_ratio_raw_difference")
  close(unlist(case[raw_columns]),primary_error-baseline_error)
  trait_rows[[i]] <- tibble(split = case$split,draft_year = case$draft_year,trait = traits,
                            primary_error = primary_error,baseline_error = baseline_error,scale = trait_scales)
}
traits <- bind_rows(trait_rows)
fidelity <- fromJSON("data/experimental/player-production-twin-fidelity.json")
for (i in seq_len(nrow(fidelity$by_trait))) {
  row <- fidelity$by_trait[i, ]
  subset <- traits[traits$split == row$split & traits$trait == row$trait, ]
  close(row$primary_mae,mean(subset$primary_error))
  close(row$baseline_mae,mean(subset$baseline_error))
  close(row$raw_paired_difference,mean(subset$primary_error-subset$baseline_error))
  close(row$standardized_paired_difference,mean((subset$primary_error-subset$baseline_error)/subset$scale))
}
for (i in seq_len(nrow(fidelity$by_class))) {
  row <- fidelity$by_class[i, ]
  subset <- cases[cases$draft_year == row$draft_year, ]
  close(row$primary_error,mean(subset$primary_error))
  close(row$baseline_error,mean(subset$baseline_error))
  close(row$paired_difference,mean(subset$error_difference))
  for (field in c("pts_raw_difference","ast_raw_difference","trb_raw_difference","tov_raw_difference","three_share_raw_difference","ft_ratio_raw_difference")) close(row[[field]],mean(subset[[field]]))
}
stopifnot(sum(cases$split == "final_diagnostic") == 121,all(is.finite(unlist(fidelity$by_trait[c("primary_mae","baseline_mae")]))))
write_json(list(status = "passed",method_version = output$method_version,profiles = 838,
  independently_ranked_default_queries = checked_rankings,independent_higher_exposure_queries = 454,
  benchmark_queries = nrow(cases),held_out_queries = 121,checks = c("Frozen-source O/D/trait aggregation","Both-side exposure and material-disagreement policy",
  "Stable-ID self-exclusion before scale and calibration","All ranked alternatives and native-unit signs","Threshold and weight/near-tie states",
  "Observed nonparticipant/low/unresolved/empty cases","Same-pool WAR baseline and every per-trait/class fidelity delta"),
  technical_approval = "Not granted by executable tests; pending the same five reviewers"),
  "data/experimental/player-production-twin-validation.json",pretty = TRUE,auto_unbox = TRUE)
message("Validated all 838 profiles, 529 default and 454 stricter rankings, boundaries, and all 352 benchmark/per-trait/class results independently.")
