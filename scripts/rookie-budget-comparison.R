# Optional equal first-year spending scenario. Reuses verified local inputs only.
# Run: Rscript scripts/rookie-budget-comparison.R
suppressPackageStartupMessages({library(tidyverse); library(jsonlite)})

rookie_budget_matches <- function(pick,base_y1,expected_war,pool) {
  ceiling <- base_y1*1.2
  target <- expected_war/4
  eligible <- pool |> filter(cap_hit <= .env$ceiling)
  matches <- eligible |>
    mutate(annual_difference = war-.env$target,absolute_distance = abs(annual_difference)) |>
    arrange(absolute_distance,cap_hit,nba_id) |> slice_head(n = 3) |>
    mutate(rank = row_number(),budget_remaining = .env$ceiling-cap_hit) |>
    select(rank,player,nba_id,war,cap_hit,annual_difference,absolute_distance,budget_remaining,
           seasons,counted_cap_total,source,retrieved)
  list(pick = pick,base_y1 = base_y1,rookie_y1_salary_120 = ceiling,cap_ceiling = ceiling,
       expected_war = expected_war,target_annual_war = target,n_eligible = nrow(eligible),
       status = if (nrow(eligible)) "matched" else "no_eligible_players",
       nearest_matches = if (nrow(matches)) matches else list())
}

generate_rookie_budget_comparison <- function() {
  scale <- read_json("data/inputs/rookie-scale.json",simplifyVector = TRUE)
  results <- read_json("data/results/draft-results.json",simplifyVector = TRUE)
  trade <- read_json("data/results/trade-benchmarks.json",simplifyVector = TRUE)
  pool <- read_csv("data/private/.source-current-contract-pool.csv",show_col_types = FALSE,
                   col_types = cols(retrieved = col_character()))
  sha256 <- function(path) strsplit(system2("shasum",c("-a","256",shQuote(path)),stdout = TRUE)," ")[[1]][1]
  stopifnot(setequal(scale$picks$pick,1:30),!anyDuplicated(scale$picks$pick),
            all(is.finite(scale$picks$base_y1)),all(scale$picks$base_y1 > 0),
            nrow(pool) == trade$matched_contracts,!anyDuplicated(pool$nba_id),
            all(is.finite(pool$war)),all(pool$cap_hit > 0),
            sha256("data/private/.source-current-contract-pool.csv") == trade$annual_source_pool_sha256)
  first_round <- scale$picks |> select(pick,base_y1) |>
    inner_join(as_tibble(results$picks) |> select(pick,expected_war),by = "pick") |> arrange(pick)
  stopifnot(nrow(first_round) == 30)
  comparisons <- pmap(first_round,function(pick,base_y1,expected_war) rookie_budget_matches(pick,base_y1,expected_war,pool))
  output <- list(
    schema_version = "nba-draft-rookie-budget-v1",
    meta = list(as_of = "2026-11-04",contract_season = scale$season,performance_season = trade$performance_season,
                scale_basis = "120% of base",scale_multiplier = 1.2,comparison_seasons = 1,
                pool_size = nrow(pool),optional = TRUE,
                method = "Set each first-round pick's incumbent cap-hit ceiling equal to 120% of its 2026-27 first-year base rookie-scale salary. Match the existing annualized pick WAR target (fitted four-season WAR divided by four) to one observed 2025-26 player WAR season from the unchanged verified signed pool. Rank by absolute WAR gap, then current cap hit, then NBA ID; return up to three.",
                eligibility = "The same retained signed-player pool used by the existing annual comparisons: verified positive 2026-27 cap-hit record and at least 1000 observed 2025-26 minutes. No additional age, role or team filter.",
                input_hashes = list(rookie_scale = sha256("data/inputs/rookie-scale.json"),
                                    fitted_results = sha256("data/results/draft-results.json"),
                                    signed_pool = sha256("data/private/.source-current-contract-pool.csv")),
                sources = list(list(label = "Verified 2026-27 base rookie scale",url = scale$source),
                               list(label = "Rookie-scale cross-check",url = scale$cross_check),
                               list(label = "Observed LEBRON WAR season",url = "https://fanspo.com/bbi-role-explorer/lebron")),
                limitations = c("120% of base is an explicit scenario, not the 100% published base amount or a claim about any individual rookie's signed deal.",
                                "The target is annualized historical four-season value, not a first-year rookie prediction; the incumbent comparison uses one observed season and invents no future production.",
                                "A ceiling compares a rookie-scale first-year salary with the provider's reported incumbent cap hit; it is not a salary-matching or trade-feasibility calculation.",
                                "Counted contract seasons and cap totals are source context only (up to four counted seasons), not ranking inputs or unequal-duration value comparisons.",
                                "The pool is limited to the existing measured/signed-player eligibility; empty pools are unpriced and never filled by exceeding the ceiling.",
                                "First-round rookie scale does not apply to second-round slots. No second-round ceiling or zero-cost assumption is supplied.")),
    picks = comparisons,
    second_round = list(applicable = FALSE,pick_min = 31,pick_max = 60,
                        reason = "No first-round rookie scale applies; this scenario provides no second-round ceiling or matches")
  )
  write_json(output,"data/results/rookie-budget-comparison.json",pretty = TRUE,auto_unbox = TRUE,na = "null",null = "null",digits = 6)
  message("Generated 30 first-round spending comparisons at 120% of base; no statistical refits or raw releases.")
}

if (sys.nframe() == 0L) generate_rookie_budget_comparison()
