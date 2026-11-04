# Run from the repository root: Rscript collect-data.R [--offline]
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
fetch_html <- function(url, path, kind) {
  if (!file.exists(path)) {
    if (offline) stop("Offline source missing: ", path)
    message("Downloading ", url)
    response <- GET(url, user_agent("NBA draft academic portfolio research"), timeout(45))
    stop_for_status(response)
    writeBin(content(response, "raw"), path)
    # Sports Reference's documented ceiling is 20 requests/minute.
    Sys.sleep(3.2)
  }
  page <- read_html(path)
  if (!length(html_elements(page, "table"))) stop("No source table: ", path)
  register_source(path, url, kind)
  page
}
cell <- function(row, field) html_text2(html_element(row, paste0("td[data-stat='", field, "']")))
number <- function(x) suppressWarnings(as.numeric(gsub(",", "", x)))
player_key <- function(row, field) {
  href <- html_attr(html_element(row, paste0("td[data-stat='", field, "'] a")), "href")
  sub("[.]html$", "", basename(href))
}

# Retain the exact previously collected response; verify before normalizing.
metric_dir <- Sys.getenv("NBA_LEBRON_CACHE", "/Users/narayanlekhi/Documents/ChatGPT/Basketball Economics/cache/metrics")
if (file.exists(".source-lebron.json") && file.exists(".source-lebron.manifest.json")) {
  manifest <- fromJSON(".source-lebron.manifest.json")
  metric_raw <- ".source-lebron.json"
} else {
  metric_manifest <- list.files(metric_dir, "^lebron-2009.*manifest[.]json$", full.names = TRUE)
  if (length(metric_manifest) != 1L) stop("Set NBA_LEBRON_CACHE to the verified historical metric cache")
  manifest <- fromJSON(metric_manifest)
  metric_raw <- file.path(metric_dir, manifest$response_file)
  stopifnot(identical(sha256(metric_raw), manifest$response_sha256))
  stopifnot(file.copy(metric_raw, ".source-lebron.json"),
            file.copy(metric_manifest, ".source-lebron.manifest.json"))
  metric_raw <- ".source-lebron.json"
}
stopifnot(identical(sha256(metric_raw), manifest$response_sha256))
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
write_csv(crosswalk, "identity-crosswalk.csv")
metric <- metric |> rename(source_bref_id = bref_id) |>
  left_join(crosswalk |> select(nba_id, source_bref_id, bref_id), by = c("nba_id", "source_bref_id")) |>
  mutate(bref_id = coalesce(bref_id, source_bref_id))
stopifnot(!anyDuplicated(paste(metric$season_end, metric$bref_id)))
write_csv(metric, ".source-lebron-seasons.csv")
register_source(metric_raw, manifest$source_url, "lebron_provider_snapshot", manifest$retrieved_utc)

draft <- map_dfr(2009:2025, function(year) {
  path <- paste0(".source-draft-", year, ".html")
  page <- fetch_html(paste0("https://www.basketball-reference.com/draft/NBA_", year, ".html"), path, "draft")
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
})
stopifnot(!anyDuplicated(draft$bref_id))
write_csv(draft, ".source-draft-selections.csv")

participation <- map_dfr(2010:2026, function(year) {
  path <- paste0(".source-totals-", year, ".html")
  page <- fetch_html(paste0("https://www.basketball-reference.com/leagues/NBA_", year, "_totals.html"), path, "season_participation")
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
})
write_csv(participation, ".source-participation.csv")
provenance <- list(
  schema_version = "nba-draft-sources-v1", analysis_as_of = "2026-11-04",
  lebron_response_sha256 = manifest$response_sha256,
  lebron_retrieved_utc = manifest$retrieved_utc,
  note = "Provider records are retained locally. Source page modification times record retrieval; frozen raw files reproduce normalization.",
  sources = bind_rows(source_log)
)
write_json(provenance, "provenance.json", pretty = TRUE, auto_unbox = TRUE, na = "null")
message("Validated ", nrow(draft), " draft selections; ", nrow(participation),
        " participation player-seasons; ", nrow(metric), " metric player-seasons.")
