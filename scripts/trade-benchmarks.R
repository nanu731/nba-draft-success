# Run after analyze-draft.R. Compare annualized production at an explicit salary budget.
suppressPackageStartupMessages(library(tidyverse))
salary_dir <- Sys.getenv("NBA_EARNINGS_CACHE", file.path(path.expand("~"),
  "Documents/ChatGPT/Basketball Economics/cache/earnings"))
ratings <- read_csv("data/private/.source-lebron-seasons.csv", show_col_types = FALSE) |>
  filter(season_end == 2026, minutes >= 1000, is.finite(war))
stopifnot(!anyDuplicated(ratings$nba_id))
manifests <- tibble(path = list.files(salary_dir, pattern = "manifest[.]json$", full.names = TRUE)) |>
  mutate(nba_id = as.integer(str_match(basename(path), "^earnings-([0-9]+)-")[, 2])) |>
  semi_join(ratings, by = "nba_id")

# Use the latest dated source for each player before the valuation date.
read_manifest <- function(path) {
  x <- jsonlite::read_json(path)
  tibble(nba_id = as.integer(x$nba_id), file = x$response_file, hash = x$response_sha256,
         source = x$source_url, retrieved = x$retrieved_utc)
}
sources <- map_dfr(manifests$path, read_manifest) |>
  filter(as.Date(retrieved) <= as.Date("2026-11-04")) |>
  arrange(nba_id, desc(retrieved), hash) |> distinct(nba_id, .keep_all = TRUE)
read_contract <- function(nba_id, file, hash, source, retrieved) {
  path <- file.path(salary_dir, file)
  stopifnot(identical(hash, strsplit(system2("shasum", c("-a", "256", shQuote(path)),
    stdout = TRUE), " ")[[1]][1]))
  payload <- rvest::read_html(path) |> rvest::html_element("script#__NEXT_DATA__") |> rvest::html_text()
  state <- jsonlite::fromJSON(payload, simplifyVector = FALSE)$props$pageProps$apolloState
  player <- state[[paste0("nba_Player:", nba_id)]]
  if (!isTRUE(player$isActive)) return(NULL)
  contracts <- map(player$contracts, function(link) state[[link[["__ref"]]]])
  years <- keep(contracts, function(x) x$contractType %in% c("current", "upcoming")) |>
    map(function(contract) {
      map(contract$years, function(y) {
        label <- sprintf("%d-%02d:", y$fromYear, y$toYear %% 100)
        notes <- unlist(contract$notes, use.names = FALSE)
        notes <- notes[startsWith(as.character(notes), label)]
        # Require a recorded decision date for this exact season.
        dates <- str_match(notes, ", exercised ([0-9]{1,2}/[0-9]{1,2}/[0-9]{2})[),]")[, 2]
        dates <- as.Date(dates, "%m/%d/%y")
        y$exercised <- any(dates >= as.Date(paste0(contract$startYear, "-01-01")) &
                             dates <= as.Date(retrieved), na.rm = TRUE)
        y
      })
    }) |> list_flatten()
  rows <- keep(years, function(y) identical(y$fromYear, 2026L) && identical(y$toYear, 2027L) &&
    isFALSE(y$deadYear) && isFALSE(y$qualifyingOffer) && is.numeric(y$capHit) && y$capHit > 0)
  if (length(rows) != 1L) return(NULL)
  y <- rows[[1]]
  # Count continuous signed seasons. A future player option or unguaranteed
  # season ends this conservative commitment scenario.
  caps <- c(y$capHit, rep(NA_real_, 3))
  seasons <- 1L
  for (start in 2027:2029) {
    future <- keep(years, function(z) identical(z$fromYear, start))
    if (length(future) != 1L) break
    z <- future[[1]]
    pending_option <- (!isFALSE(z$playerOption) || !isFALSE(z$teamOption)) && !z$exercised
    if (!isFALSE(z$deadYear) || pending_option ||
        !isFALSE(z$qualifyingOffer) || !isFALSE(z$partiallyGuaranteed) ||
        !isFALSE(z$nonGuaranteed) || !is.numeric(z$capHit) || z$capHit <= 0) break
    seasons <- seasons + 1L
    caps[seasons] <- z$capHit
  }
  tibble(nba_id, seasons, cap_hit = y$capHit, cap_hit_y2 = caps[2], cap_hit_y3 = caps[3],
         cap_hit_y4 = caps[4], counted_cap_total = sum(caps, na.rm = TRUE), age = as.integer(y$age), team = y$teamName, source, retrieved)
}
pool <- pmap_dfr(sources, read_contract) |> inner_join(ratings |> select(nba_id, player, war), by = "nba_id")
stopifnot(nrow(pool) > 100, !anyDuplicated(pool$nba_id))
write_csv(pool, "data/private/.source-current-contract-pool.csv")
fits <- jsonlite::read_json("data/results/draft-results.json", simplifyVector = TRUE)$picks |> as_tibble()
stopifnot(setequal(fits$pick, 1:60), all(is.finite(fits$expected_war)))
cuts <- quantile(pool$cap_hit, c(.25, .50, .75), names = FALSE)
matches <- crossing(fits |> select(pick, expected_war), tibble(budget_percentile = c(25,50,75), budget = cuts)) |>
  group_by(pick, budget_percentile) |>
  group_modify(function(x, key) {
    available <- pool |> filter(cap_hit <= x$budget)
    best <- available |> mutate(scenario_war = war * seasons) |>
      arrange(abs(scenario_war - x$expected_war), cap_hit, nba_id) |> slice_head(n = 1)
    bind_cols(x |> select(budget, expected_war), tibble(candidates = nrow(available)), best)
  }) |> ungroup()
stopifnot(nrow(matches) == 180, all(matches$cap_hit <= matches$budget))
# The fitted pick model estimates one four-year total. The observed yearly
# averages show how contributions actually arrived for the same complete picks.
complete <- read_csv("data/private/.source-player-windows.csv", show_col_types = FALSE) |>
  filter(horizon == 4, complete) |> select(bref_id)
yearly <- read_csv("data/private/.source-draft-season-ledger.csv", show_col_types = FALSE) |>
  filter(since_draft <= 4) |> semi_join(complete, by = "bref_id") |>
  group_by(pick, since_draft) |> summarise(n = n(), mean_war = mean(observed_war), .groups = "drop")
check <- yearly |> group_by(pick) |> summarise(total = sum(mean_war)) |>
  left_join(fits |> select(pick, mean_war), by = "pick")
stopifnot(nrow(yearly) == 240L, max(abs(check$total - check$mean_war)) < 1e-5)
jsonlite::write_json(list(pick_years = yearly, as_of = "2026-11-04", source_dates = range(as.Date(pool$retrieved)),
  performance_season = "2025–26", contract_season = "2026–27", performance_pool = nrow(ratings),
  matched_contracts = nrow(pool), default_budget_percentile = 50,
  method = "Match fitted four-season pick WAR to last-season WAR repeated over continuous contract seasons, capped at four. Count the current season and subsequent fully guaranteed years (including explicitly exercised options) listed in current or upcoming deals. Apply the salary budget only to the 2026–27 cap hit. No growth, re-signing, change in role, discounting or salary-matching assumption.", matches = matches),
  "data/results/trade-benchmarks.json", auto_unbox = TRUE, digits = 5, na = "null", pretty = TRUE)
source("scripts/refine-results.R")
refine_results()
