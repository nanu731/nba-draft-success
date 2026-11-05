# Run after collect-data.R. Each selected player has four calendar seasons,
# including those before a delayed debut. Keep that denominator at every age.
suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
})

draft <- read_csv("data/private/.source-draft-selections.csv", show_col_types = FALSE)
ratings <- read_csv("data/private/.source-lebron-seasons.csv", show_col_types = FALSE)

picks <- draft |>
  filter(between(draft_year, 2009, 2022)) |>
  mutate(band = cut(pick, c(0, 5, 14, 30, 60),
                    labels = c("1–5", "6–14", "15–30", "31–60")))
stopifnot(!anyNA(picks$band), !anyDuplicated(picks$bref_id),
          setequal(picks$draft_year, 2009:2022))

rated_seasons <- ratings |>
  filter(!is.na(bref_id), minutes > 0, is.finite(lebron)) |>
  select(bref_id, season_end, lebron)
stopifnot(!anyDuplicated(rated_seasons[c("bref_id", "season_end")]))

paths <- tidyr::expand_grid(picks, year_after_draft = 1:4) |>
  mutate(season_end = draft_year + year_after_draft) |>
  left_join(rated_seasons, by = c("bref_id", "season_end")) |>
  group_by(band, year_after_draft) |>
  summarise(picks = n(), rated = sum(!is.na(lebron)),
            mean_lebron = mean(lebron, na.rm = TRUE), .groups = "drop")

stopifnot(nrow(paths) == 16L, sum(paths$picks) == 4L * nrow(picks),
          all(paths$rated > 0 & paths$rated <= paths$picks),
          all(is.finite(paths$mean_lebron)))
jsonlite::write_json(paths, "data/results/career-paths.json", pretty = TRUE, digits = 4)
