# Independent identity and both-side exposure checks for historical examples.
suppressPackageStartupMessages({library(tidyverse); library(jsonlite)})
results <- read_json("data/results/draft-results.json",simplifyVector = FALSE)
windows <- read_csv("data/private/.source-player-windows.csv",show_col_types = FALSE) |> filter(horizon == 4,eligible,complete)
support <- function(minutes,rate) {
  if (minutes == 0) "undefined_no_minutes" else if (is.null(rate) || is.na(rate)) "unresolved_rate" else if (minutes < 100) "low_exposure" else "observed"
}
identities <- 0L
for (record in results$picks) {
  pool <- windows[windows$pick == record$pick, ]
  for (example in record$same_slot_examples) {
    target <- quantile(pool$war,example$percentile,names = FALSE)
    distance <- abs(pool$war-target)
    contenders <- pool[distance-min(distance) <= 1e-12, ]
    winner <- contenders[which.min(contenders$draft_year), ]
    stopifnot(example$player == winner$player,example$draft_year == winner$draft_year,
              example$draft_pick == record$pick,abs(example$war-winner$war) < 1e-6)
    identities <- identities+1L
  }
  for (example in record$historical_comps) {
    target <- support(example$target_minutes,example$target_lebron)
    reference <- support(example$minutes,example$lebron)
    stopifnot(example$target_rate_support == target,example$reference_rate_support == reference,
              example$rate_comparison_supported == (target == "observed" && reference == "observed"))
    if (example$minutes == 0) stopifnot(is.null(example$lebron))
    if (example$target_minutes == 0) stopifnot(is.null(example$target_lebron))
  }
}
stopifnot(identities == 180L,results$picks[[1]]$same_slot_examples[[2]]$player == "Anthony Edwards")
lewis <- keep(results$picks[[56]]$historical_comps,~ identical(.x$player,"Scottie Lewis"))
stopifnot(length(lewis) >= 1,all(map_lgl(lewis,~ .x$target_rate_support == "low_exposure" && .x$reference_rate_support == "low_exposure" && !.x$rate_comparison_supported)))
message("Verified all 180 tolerance-aware identities, both-side rate support and zero-minute NA; #1 median Edwards and Scottie Lewis low exposure reproduced.")
