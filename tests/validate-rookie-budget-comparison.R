# Independent validation of only the optional equal-spending scenario.
suppressPackageStartupMessages({library(tidyverse); library(jsonlite)})
source("scripts/rookie-budget-comparison.R")
validate_rookie_budget_comparison <- function() {
  output <- read_json("data/results/rookie-budget-comparison.json",simplifyVector = FALSE)
  scale <- fromJSON("data/inputs/rookie-scale.json")$picks
  fits <- fromJSON("data/results/draft-results.json")$picks
  trade <- fromJSON("data/results/trade-benchmarks.json")
  pool <- read_csv("data/private/.source-current-contract-pool.csv",show_col_types = FALSE)
  close <- function(a,b) stopifnot(all(abs(a-b) < 3e-6))
  stopifnot(output$schema_version == "nba-draft-rookie-budget-v1",length(output$picks) == 30,
            output$meta$scale_basis == "120% of base",output$meta$scale_multiplier == 1.2,
            output$meta$comparison_seasons == 1,output$meta$pool_size == nrow(pool),
            !output$second_round$applicable,output$second_round$pick_min == 31,output$second_round$pick_max == 60)
  for (slot in 1:30) {
    row <- output$picks[[slot]]
    ceiling <- scale$base_y1[scale$pick == slot]*120/100
    target <- fits$expected_war[fits$pick == slot]/4
    close(row$base_y1,scale$base_y1[scale$pick == slot])
    close(row$rookie_y1_salary_120,ceiling)
    close(row$cap_ceiling,ceiling)
    close(row$target_annual_war,target)
    # Reuse of the same signed eligibility and annualized target is deliberate.
    close(target,trade$annual_matches$target_annual_war[trade$annual_matches$pick == slot][1])
    eligible <- pool[pool$cap_hit <= ceiling, ]
    ranking <- order(abs(eligible$war-target),eligible$cap_hit,eligible$nba_id)
    expected <- eligible[head(ranking,3), ]
    stopifnot(row$pick == slot,row$n_eligible == nrow(eligible),length(row$nearest_matches) == nrow(expected))
    if (!nrow(eligible)) {
      stopifnot(row$status == "no_eligible_players")
    } else stopifnot(row$status == "matched")
    for (rank in seq_len(nrow(expected))) {
      candidate <- row$nearest_matches[[rank]]
      stopifnot(candidate$rank == rank,candidate$nba_id == expected$nba_id[rank],candidate$cap_hit <= ceiling,
                candidate$seasons == expected$seasons[rank],candidate$counted_cap_total == expected$counted_cap_total[rank])
      close(candidate$war,expected$war[rank])
      close(candidate$annual_difference,expected$war[rank]-target)
      close(candidate$absolute_distance,abs(expected$war[rank]-target))
      close(candidate$budget_remaining,ceiling-expected$cap_hit[rank])
    }
  }
  # Meaningful boundary checks: empty eligibility and fewer than three candidates.
  no_candidates <- rookie_budget_matches(1,scale$base_y1[1],fits$expected_war[1],pool[0, ])
  stopifnot(no_candidates$status == "no_eligible_players",no_candidates$n_eligible == 0,
            length(no_candidates$nearest_matches) == 0)
  stopifnot(grepl('"nearest_matches":[]',toJSON(no_candidates,auto_unbox = TRUE,null = "null"),fixed = TRUE))
  one <- pool |> arrange(cap_hit) |> slice(1)
  single <- rookie_budget_matches(1,scale$base_y1[1],fits$expected_war[1],one)
  stopifnot(single$n_eligible == 1,nrow(single$nearest_matches) == 1)
  message("Validated 30 exact 120%-base ceilings, unchanged annual targets/eligibility, nearest affordable references and empty/small-pool handling.")
}
if (sys.nframe() == 0L) validate_rookie_budget_comparison()
