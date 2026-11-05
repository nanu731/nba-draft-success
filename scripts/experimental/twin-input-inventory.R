# Run from the repository root: Rscript scripts/experimental/twin-input-inventory.R
# Offline aggregate audit only. No twin model, new downloads or package installs.
suppressPackageStartupMessages({
  library(tidyverse)
  library(rvest)
  library(jsonlite)
})
sha256 <- function(path) {
  strsplit(system2("shasum", c("-a", "256", shQuote(path)), stdout = TRUE), " ")[[1]][1]
}
manifest <- fromJSON("data/private/.source-lebron.manifest.json")
stopifnot(identical(sha256("data/private/.source-lebron.json"), manifest$response_sha256))
provenance <- fromJSON("data/processed/provenance.json")
raw <- as_tibble(fromJSON("data/private/.source-lebron.json")$players)
fields <- c("LEBRON", "O-LEBRON", "D-LEBRON", "WAR", "totMin", "net_pts_games",
            "tTmPoss", "Age", "position", "offensive_archetype", "defensive_role", "player_role")
stopifnot(all(c(fields, "nba_id", "bref_id", "year", "Season") %in% names(raw)))
present <- function(x) if (is.numeric(x)) is.finite(x) else !is.na(x) & nzchar(trimws(x))
crosswalk <- read_csv("data/processed/identity-crosswalk.csv", show_col_types = FALSE)
stopifnot(!anyDuplicated(crosswalk[c("nba_id", "source_bref_id")]))
provider <- raw |>
  rename(source_bref_id = bref_id) |>
  mutate(nba_id = as.integer(nba_id), season_end = as.integer(year)) |>
  left_join(crosswalk |> select(nba_id, source_bref_id, corrected_bref_id = bref_id),
            by = c("nba_id", "source_bref_id")) |>
  mutate(bref_id = coalesce(corrected_bref_id, source_bref_id),
         crosswalk_applied = !is.na(corrected_bref_id),
         component_rounding_gap = abs(LEBRON - `O-LEBRON` - `D-LEBRON`))
stopifnot(!anyDuplicated(provider[c("nba_id", "season_end")]),
          !anyDuplicated(provider[c("bref_id", "season_end")]),
          setequal(unique(provider$Season), manifest$requested_seasons))

# Read the already retained independent totals. Keep one aggregate per traded player.
cell <- function(rows, field) html_text2(html_element(rows, paste0("td[data-stat='", field, "']")))
number <- function(x) suppressWarnings(as.numeric(gsub(",", "", x)))
box_fields <- c("pts", "ast", "orb", "drb", "trb", "fg", "fga", "fg3", "fg3a", "ft", "fta", "tov", "mp")
source_hashes <- list()
box <- map_dfr(sort(unique(provider$season_end)), function(season) {
  path <- paste0("data/private/.source-totals-", season, ".html")
  stopifnot(file.exists(path))
  expected <- provenance$sources |> filter(file == basename(path), kind == "season_participation")
  stopifnot(nrow(expected) == 1, identical(sha256(path), expected$sha256[[1]]))
  source_hashes[[as.character(season)]] <<- expected$sha256[[1]]
  page <- read_html(path)
  rows <- html_elements(page, "#totals_stats tbody tr")
  modern <- length(html_elements(page, "#totals_stats td[data-stat='name_display']")) > 0
  player_field <- if (modern) "name_display" else "player"
  href <- html_attr(html_element(rows, paste0("td[data-stat='", player_field, "'] a")), "href")
  values <- map(box_fields, ~number(cell(rows, .x))) |> set_names(box_fields) |> as_tibble()
  values <- values |>
    mutate(season_end = season, bref_id = sub("[.]html$", "", basename(href)),
           team = cell(rows, if (modern) "team_name_abbr" else "team_id"),
           games = number(cell(rows, if (modern) "games" else "g"))) |>
    filter(!is.na(bref_id), !is.na(games)) |>
    mutate(aggregate = team == "TOT" | grepl("^[2-9]TM$", team)) |>
    arrange(bref_id, desc(aggregate), desc(games)) |>
    distinct(bref_id, .keep_all = TRUE) |>
    select(-aggregate)
  stopifnot(nrow(values) >= 400, all(values$games >= 0), !anyDuplicated(values$bref_id))
  values
}) |>
  mutate(per36_supported = is.finite(mp) & mp > 0 & is.finite(pts) & is.finite(ast) & is.finite(trb),
         shooting_mix_supported = is.finite(fga) & fga > 0 & is.finite(fg3a) & is.finite(fta))
participation <- read_csv("data/private/.source-participation.csv", show_col_types = FALSE)
stopifnot(!anyDuplicated(participation[c("bref_id", "season_end")]))
box_checks <- full_join(box |> select(season_end, bref_id, box_games = games, box_minutes = mp),
                       participation |> select(season_end, bref_id, participation_games = games,
                                               participation_minutes = minutes),
                       by = c("season_end", "bref_id")) |>
  mutate(missing_box = is.na(box_games), missing_participation = is.na(participation_games),
         game_disagreement = !missing_box & !missing_participation & box_games != participation_games,
         minute_disagreement = !missing_box & !missing_participation & box_minutes != participation_minutes)
joined <- provider |>
  left_join(box |> rename(box_minutes = mp, box_games = games), by = c("season_end", "bref_id")) |>
  mutate(independent_match = !is.na(box_games),
         game_disagreement = independent_match & net_pts_games != box_games,
         minute_difference = totMin - box_minutes,
         material_exposure_disagreement = independent_match &
           (game_disagreement | abs(minute_difference) > pmax(2, .01 * box_minutes)))
prior <- provider |> select(nba_id, season_end, prior_minutes = totMin,
                            prior_lebron = LEBRON, prior_o_lebron = `O-LEBRON`,
                            prior_d_lebron = `D-LEBRON`, prior_war = WAR,
                            prior_offensive_role = offensive_archetype,
                            prior_defensive_role = defensive_role) |>
  mutate(season_end = season_end + 1L, prior_observed = TRUE)
joined <- joined |> left_join(prior, by = c("nba_id", "season_end"))

provider_counts <- function(x, scope_name) {
  x |> group_by(season_end) |>
    summarise(rows = n(), unique_nba_ids = n_distinct(nba_id),
              across(all_of(fields), ~sum(present(.x)), .names = "available_{.col}"),
              crosswalk_rows = sum(crosswalk_applied),
              independent_matches = sum(independent_match),
              independent_per36_supported = sum(independent_match & coalesce(per36_supported, FALSE)),
              independent_shooting_mix_supported = sum(independent_match & coalesce(shooting_mix_supported, FALSE)),
              unequal_games = sum(game_disagreement),
              material_exposure_disagreements = sum(material_exposure_disagreement),
              prior_year_nba_id_matches = sum(coalesce(prior_observed, FALSE)),
              prior_and_current_1000_minutes = sum(coalesce(prior_minutes >= 1000 & totMin >= 1000, FALSE)),
              prior_year_defensive_role_available = sum(present(prior_defensive_role)),
              max_component_rounding_gap = max(component_rounding_gap), .groups = "drop") |>
    mutate(scope = scope_name, .before = season_end)
}
# Private canonical input cache for the separately reviewed implementation.
# .source-* is ignored; this file must never be included in a public export.
private_inputs <- joined |>
  select(nba_id, bref_id, source_bref_id, season_end, season = Season,
         lebron = LEBRON, o_lebron = `O-LEBRON`, d_lebron = `D-LEBRON`, war = WAR,
         provider_minutes = totMin, provider_games = net_pts_games, provider_possessions = tTmPoss,
         independent_minutes = box_minutes, independent_games = box_games,
         pts, ast, trb, orb, drb, fg, fga, fg3, fg3a, ft, fta, tov,
         age = Age, position, offensive_archetype, defensive_role, player_role,
         independent_match, material_exposure_disagreement) |>
  arrange(season_end, nba_id)
write_csv(private_inputs, "data/private/.source-twin-player-seasons.csv")
provider_by_year <- bind_rows(provider_counts(joined, "all_provider_rows"),
                             provider_counts(joined |> filter(totMin >= 1000), "provider_minutes_ge_1000"))
box_by_year <- box |> group_by(season_end) |>
  summarise(rows = n(), across(all_of(c(box_fields, "games")), ~sum(is.finite(.x)), .names = "available_{.col}"),
            zero_minutes = sum(mp == 0, na.rm = TRUE), missing_minutes = sum(!is.finite(mp)),
            zero_fga = sum(fga == 0, na.rm = TRUE), missing_fga = sum(!is.finite(fga)),
            per36_supported = sum(per36_supported), shooting_mix_supported = sum(shooting_mix_supported),
            minutes_ge_1000 = sum(mp >= 1000, na.rm = TRUE), .groups = "drop")
coverage <- full_join(provider |> count(season_end, name = "provider_rows"),
                      participation |> count(season_end, name = "participation_rows"), by = "season_end") |>
  left_join(anti_join(participation, provider, by = c("season_end", "bref_id")) |>
              count(season_end, name = "participation_without_provider"), by = "season_end") |>
  left_join(anti_join(provider, participation, by = c("season_end", "bref_id")) |>
              count(season_end, name = "provider_without_participation"), by = "season_end") |>
  mutate(across(c(participation_without_provider, provider_without_participation), ~replace_na(.x, 0L)))
category_counts <- provider |>
  select(season_end, position, offensive_archetype, defensive_role, player_role) |>
  pivot_longer(-season_end, names_to = "field", values_to = "category") |>
  mutate(category = replace_na(category, "MISSING")) |>
  count(season_end, field, category) |> arrange(season_end, field, category)
identity <- list(
  unique_nba_ids = n_distinct(provider$nba_id),
  nba_id_season_duplicates = sum(duplicated(provider[c("nba_id", "season_end")])),
  corrected_bref_id_season_duplicates = sum(duplicated(provider[c("bref_id", "season_end")])),
  missing_nba_ids = sum(!present(provider$nba_id)),
  missing_bref_ids = sum(!present(provider$bref_id)),
  crosswalk_rows_applied = sum(provider$crosswalk_applied),
  nba_ids_with_multiple_corrected_bref_ids = provider |> distinct(nba_id, bref_id) |> count(nba_id) |> filter(n > 1) |> nrow(),
  bref_ids_with_multiple_nba_ids = provider |> distinct(nba_id, bref_id) |> count(bref_id) |> filter(n > 1) |> nrow())
summary <- list(
  schema = "provisional-twin-input-inventory-v1", status = "PROPOSAL awaiting five-person review of revised work",
  source_response_sha256 = manifest$response_sha256, source_retrieved_utc = manifest$retrieved_utc,
  provider_version = manifest$provider_version, source_totals_sha256_by_season = source_hashes,
  participation_sha256 = sha256("data/private/.source-participation.csv"), crosswalk_sha256 = sha256("data/processed/identity-crosswalk.csv"),
  provider_rows = nrow(provider), independent_box_rows = nrow(box), identity = identity,
  component_check = list(max_abs_overall_minus_offense_minus_defense = max(provider$component_rounding_gap),
                         rows_exceeding_0_010001 = sum(provider$component_rounding_gap > .010001)),
  independent_parser_check = list(missing_box_rows = sum(box_checks$missing_box),
    missing_participation_rows = sum(box_checks$missing_participation),
    unequal_games = sum(box_checks$game_disagreement), unequal_minutes = sum(box_checks$minute_disagreement)),
  provider_by_year = provider_by_year, independent_box_by_year = box_by_year,
  independent_participation_coverage = coverage, category_counts = category_counts,
  interpretation = c("1000 provider minutes is an audit subset, not an approved eligibility threshold.",
    "Prior-year matches use exactly year minus one and stable NBA ID, not previous observed season; earliest cached year lacks a predecessor.",
    "No player-level records are written to the public inventory; a local ignored data/private/.source-twin-player-seasons.csv retains canonical inputs. Counts are availability checks, not twin-quality results.",
    "Per36 potential uses positive independent minutes and finite points/assists/total rebounds; shooting mix uses positive FGA and finite 3PA/FTA.",
    "Cached BRef traits are unused prospective retrieval dimensions, not statistically independent of the BBI box prior.",
    "Age reference date and historical category/metric information timing remain unresolved."))
write_csv(provider_by_year, "data/experimental/twin-input-inventory.csv")
write_json(summary, "data/experimental/twin-input-inventory.json", pretty = TRUE, auto_unbox = TRUE, na = "null", digits = 12)
message("Offline aggregate inventory: ", nrow(provider), " provider rows; ", nrow(box),
        " independent player-seasons; ", identity$unique_nba_ids, " NBA IDs. No model selected.")
