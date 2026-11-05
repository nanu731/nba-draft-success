# Run from the repository root: Rscript scripts/collect-data.R [--offline]
# Uses packages already installed for the owner's tidyverse workflow.
suppressPackageStartupMessages({
  library(dplyr)
  library(purrr)
  library(readr)
  library(rvest)
  library(jsonlite)
  library(httr)
})

offline <- "--offline" %in% commandArgs(trailingOnly = TRUE)
sha256 <- function(path) {
  strsplit(system2("shasum", c("-a", "256", shQuote(path)), stdout = TRUE), " ")[[1]][1]
}
source_log <- list()
register_source <- function(path, url, kind, retrieved = NULL) {
  source_log[[length(source_log) + 1L]] <<- tibble(
    kind = kind, file = basename(path), url = url, sha256 = sha256(path),
    retrieved_utc = if (is.null(retrieved)) {
      format(file.info(path)$mtime, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
    } else retrieved
  )
}
fetch_table <- function(url, path, kind, parse_table) {
  if (file.exists(path)) {
    result <- parse_table(read_html(path))
  } else {
    if (offline) stop("Offline source missing: ", path)
    message("Downloading ", url)
    response <- GET(url, user_agent("NBA draft academic portfolio research"), timeout(45))
    stop_for_status(response)
    # Validate the actual table before a response becomes a reusable snapshot.
    bytes <- content(response, "raw")
    result <- parse_table(read_html(bytes))
    staged <- tempfile(tmpdir = dirname(path))
    on.exit(unlink(staged), add = TRUE)
    writeBin(bytes, staged)
    stopifnot(file.rename(staged, path))
    Sys.sleep(3.2)
  }
  register_source(path, url, kind)
  result
}
cell <- function(row, field) html_text2(html_element(row, paste0("td[data-stat='", field, "']")))
number <- function(x) suppressWarnings(as.numeric(gsub(",", "", x)))
player_key <- function(row, field) {
  href <- html_attr(html_element(row, paste0("td[data-stat='", field, "'] a")), "href")
  sub("[.]html$", "", basename(href))
}

# Retain the exact previously collected response; verify before normalizing.
metric_dir <- Sys.getenv("NBA_LEBRON_CACHE", file.path(path.expand("~"),
  "Documents/ChatGPT/Basketball Economics/cache/metrics"))
metric_raw <- "data/private/.source-lebron.json"
local_manifest <- "data/private/.source-lebron.manifest.json"
manifest_path <- local_manifest
if (!file.exists(local_manifest)) {
  manifest_path <- list.files(metric_dir, "^lebron-2009.*manifest[.]json$", full.names = TRUE)
  if (length(manifest_path) != 1L) stop("Set NBA_LEBRON_CACHE to the verified historical metric cache")
}
manifest <- fromJSON(manifest_path)
if (!file.exists(metric_raw)) {
  original <- file.path(metric_dir, manifest$response_file)
  stopifnot(identical(sha256(original), manifest$response_sha256), file.copy(original, metric_raw))
}
stopifnot(identical(sha256(metric_raw), manifest$response_sha256))
if (!file.exists(local_manifest)) stopifnot(file.copy(manifest_path, local_manifest))
metric <- fromJSON(metric_raw)$players
stopifnot(!anyDuplicated(paste(metric$Season, metric$nba_id)),
          setequal(unique(metric$Season), manifest$requested_seasons),
          all(metric$totMin >= 0), all(metric$net_pts_games >= 0))
metric <- as_tibble(metric) |>
  transmute(season_end = as.integer(year), season = Season, nba_id = as.integer(nba_id),
            bref_id, player = full_nm, age = Age, team = team_name,
            minutes = totMin, games = net_pts_games, possessions = tTmPoss,
            lebron = LEBRON, war = WAR)
# One provider typo is corroborated by the same stable NBA ID and two other
# seasons with the correct BRef ID. Preserve it in an explicit crosswalk.
crosswalk <- tibble(nba_id = 1641707L, source_bref_id = "hendrita01", bref_id = "hendrta01",
                   reason = "Taylor Hendricks 2023-24 provider typo; stable NBA ID and 2024-25/2025-26 BRef IDs agree")
write_csv(crosswalk, "data/processed/identity-crosswalk.csv")
metric <- metric |> rename(source_bref_id = bref_id) |>
  left_join(crosswalk |> select(nba_id, source_bref_id, bref_id), by = c("nba_id", "source_bref_id")) |>
  mutate(bref_id = coalesce(bref_id, source_bref_id))
stopifnot(!anyDuplicated(paste(metric$season_end, metric$bref_id)))
write_csv(metric, "data/private/.source-lebron-seasons.csv")
register_source(metric_raw, manifest$source_url, "lebron_provider_snapshot", manifest$retrieved_utc)

parse_draft <- function(page, year) {
  rows <- html_elements(page, "#stats tbody tr")
  result <- tibble(
    draft_year = year, pick = number(cell(rows, "pick_overall")),
    team = cell(rows, "team_id"), player = cell(rows, "player"),
    bref_id = player_key(rows, "player"), source_career_games = number(cell(rows, "g"))
  ) |> filter(!is.na(pick), !is.na(player), nzchar(trimws(player)))
  if (anyDuplicated(result$pick) || nrow(result) < 58 || anyNA(result$bref_id)) {
    stop("Incomplete draft source: ", year)
  }
  result
}
draft <- map_dfr(2009:2025, function(year) {
  fetch_table(paste0("https://www.basketball-reference.com/draft/NBA_", year, ".html"),
              paste0("data/private/.source-draft-", year, ".html"), "draft", function(page) parse_draft(page, year))
})
stopifnot(!anyDuplicated(draft$bref_id))
write_csv(draft, "data/private/.source-draft-selections.csv")

parse_participation <- function(page, year) {
  rows <- html_elements(page, "#totals_stats tbody tr")
  # Sports Reference changed its column names; accept the two observed schemas.
  modern <- length(html_elements(page, "#totals_stats td[data-stat='name_display']")) > 0
  player_field <- if (modern) "name_display" else "player"
  result <- tibble(season_end = year, bref_id = player_key(rows, player_field),
         player = cell(rows, player_field),
         team = cell(rows, if (modern) "team_name_abbr" else "team_id"),
         games = number(cell(rows, if (modern) "games" else "g")),
         minutes = number(cell(rows, "mp"))) |>
    filter(!is.na(bref_id), !is.na(games))
  # Traded players have an aggregate row plus team stints. Keep the aggregate.
  result <- result |> mutate(aggregate = team == "TOT" | grepl("^[2-9]TM$", team)) |>
    arrange(bref_id, desc(aggregate), desc(games)) |>
    distinct(bref_id, .keep_all = TRUE) |> select(-aggregate)
  if (nrow(result) < 400 || anyNA(result$minutes)) stop("Incomplete season source: ", year)
  result
}
participation <- map_dfr(2010:2026, function(year) {
  fetch_table(paste0("https://www.basketball-reference.com/leagues/NBA_", year, "_totals.html"),
              paste0("data/private/.source-totals-", year, ".html"), "season_participation",
              function(page) parse_participation(page, year))
})
write_csv(participation, "data/private/.source-participation.csv")
provenance <- list(
  schema_version = "nba-draft-sources-v1", analysis_as_of = "2026-11-04",
  lebron_response_sha256 = manifest$response_sha256,
  lebron_retrieved_utc = manifest$retrieved_utc,
  note = "Provider records are retained locally. Source page modification times record retrieval; frozen raw files reproduce normalization.",
  sources = bind_rows(source_log)
)
write_json(provenance, "data/processed/provenance.json", pretty = TRUE, auto_unbox = TRUE, na = "null")
message("Validated ", nrow(draft), " draft selections; ", nrow(participation),
        " participation player-seasons; ", nrow(metric), " metric player-seasons.")
