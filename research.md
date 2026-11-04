# NBA draft success: source and measurement research

Research checked on **2026-11-04**. This is a methods/source note, not an analysis of which picks or teams succeeded. Question type: factual research and a recommendation for a reproducible descriptive study.

## Recommended measurement

**Recommendation:** use **cumulative BBall Index LEBRON Wins Above Replacement (WAR) in the first four NBA seasons after the draft** as the primary outcome. Keep every selected player in the draft cohort, including those who never appear in NBA regular-season records. Report participation and minutes alongside WAR so readers can see the difference between receiving an opportunity and producing impact.

For draft year `d`, count season starts `d`, `d + 1`, `d + 2`, and `d + 3`. The window follows the draft, not the player's debut: a player who waits two years before entering the NBA has two remaining seasons in this outcome window. This is a study design choice, not a BBall Index definition.

With outcomes through **2025-26**, draft classes **2009–2022** have four complete post-draft seasons. Draft classes **2023–2025** belong in the acquired cohort table but should be marked as having incomplete four-season follow-up. Do not count their future seasons as zero. This cutoff follows from calendar arithmetic, not an empirical finding about the players.

## Sourced facts: LEBRON and WAR

- LEBRON estimates a player's impact per 100 on-court possessions. Its components are overall LEBRON, offensive O-LEBRON, and defensive D-LEBRON. The method combines a stabilized, role-adjusted box-score prior with luck-adjusted regularized on/off calculations. BBall Index describes impact as dependent on player ability and deployment/context; it is not an isolated talent measure. [BBall Index methodology](https://www.bball-index.com/lebron-introduction/)
- The introduction calls its season-level aggregate **Wins Added** and explains that it incorporates playing time. It places average LEBRON at zero and replacement level at **−2.7**. The introduction describes the database at launch as covering 2009–20; that statement is not a current coverage guarantee. [BBall Index methodology](https://www.bball-index.com/lebron-introduction/)
- The current publisher homepage explicitly calls **LEBRON WAR** an aggregate measure affected by minutes, while LEBRON is a per-100-possession impact measure. [BBall Index homepage](https://www.bball-index.com/)
- The publisher's database page points to its current dashboard. On 2026-11-04, direct inspection of that dashboard's public HTML found an iframe with source `https://fanspo.com/bbi-role-explorer/lebron`. This establishes publisher-to-dashboard lineage for the Fanspo-hosted application, rather than relying on an unaffiliated copy. [Publisher database page](https://www.bball-index.com/lebron-database/), [publisher dashboard](https://www.bball-index.com/lebron-application/), [embedded application](https://fanspo.com/bbi-role-explorer/lebron)

**Implications and recommendations:** sum season WAR when measuring aggregate contribution; do not sum LEBRON rates. Label the result specifically as *LEBRON WAR*, because it is a provider's estimate and is not interchangeable with Basketball-Reference Win Shares or VORP. Use the supplied WAR field instead of reconstructing it from a guessed conversion formula. Do not truncate negative observed WAR to zero. If a multi-season rate is shown as a supplementary measure, explicitly state its weighting rule and denominator; a possession-weighted summary better matches the rate's units than an unweighted season average.

## Existing metric snapshot: local evidence, not a fresh download

The user-provided cache was inspected read-only at:

`/Users/narayanlekhi/Documents/ChatGPT/Basketball Economics/cache/metrics/`

The historical response and its matching `.manifest.json` share the filename suffix:

`090be5120f63630d0888bb165045009e51b4a3ee976c6ef843398d3759f43068`

Verified local facts:

- The raw response SHA-256 equals that suffix.
- The manifest records retrieval at **2026-10-23T05:48:39Z** from `https://fanspo.com/bbi-role-explorer/api/lebron_dashboard_data`.
- The manifest requests regular-season data, season-separated output, season ending years 2010–2026, empty categorical filters, and `minMinutes = 0`, `minMpg = 0`.
- The response has **8,733 player-season records**, with season labels from **2009-10 through 2025-26**; all 17 requested seasons occur.
- Fields include `Season`, `year`, `nba_id`, `bref_id`, `full_nm`, `team_name`, `LEBRON`, `O-LEBRON`, `D-LEBRON`, `WAR`, `totMin`, `net_pts_games`, and `tTmPoss`.
- There are no nulls in `nba_id`, `bref_id`, `LEBRON`, `WAR`, `totMin`, or `net_pts_games`. Both `(nba_id, Season)` and `(bref_id, Season)` are unique in this response.
- The manifest supplies no provider release/version identifier and labels the snapshot as unreviewed. The checks above verify integrity and basic structure, not completeness or correctness against independent NBA records.

These counts describe the supplied source file, not draft-success results. Retain the exact raw bytes and manifest when bringing the snapshot into this project. Check its minutes and participation against independent season totals before treating absence from this response as non-participation.

## Historical revisions and information timing

**Unresolved as of 2026-11-04:** the reviewed publisher pages do not provide a historical release ledger, a full current WAR conversion formula, or an explicit guarantee that the values now supplied for old seasons equal the values available at the end of those seasons. They also do not establish a training-data cutoff for every historical component.

**Inference:** a current retrospective metric snapshot cannot establish what a decision-maker knew on an earlier draft date. A file hash identifies the response, not the model version or the information set used to produce it. Absence of a published guarantee is not evidence that future-season information was used.

**Recommendation:** describe this project as a retrospective study of realized post-draft contribution, evaluated with the documented snapshot. If the scope later becomes a historical prediction backtest, acquire contemporaneous versions or obtain a provider statement about historical estimation before claiming that outcomes or predictors are free of future-information effects. Preserve one frozen metric snapshot across all cohorts to avoid mixing versions.

## Draft selections and NBA participation sources

### NBA first-party alternative

The NBA's draft table reports player, team, affiliation, year, round and overall selection; year filtering is available. [NBA Draft History](https://www.nba.com/stats/draft/history)

The NBA reports box scores since 1946–47 and minutes since 1951–52; it does not offer CSV downloads. [NBA Stats FAQ](https://www.nba.com/stats/help/faq)

**Observed access limitations, 2026-11-04:** the official filtered HTML page was retrievable, but its `__NEXT_DATA__` contained configuration rather than a usable draft-results table. A direct public `stats.nba.com/stats/drafthistory?LeagueID=00&Season=2009` request timed out. A speculative NBA CDN player-index path returned HTTP 403; that probe does not establish that a usable historical endpoint exists. Therefore no successful complete 2009–2025 acquisition from an official NBA API or CDN is asserted here. A single failed request is also not proof that the source is permanently unavailable.

### Basketball-Reference tables used for acquisition

The project acquisition work independently retrieved complete Basketball-Reference HTML; this research pass inspected the 2009 draft page and 2025-26 totals page. These are primary sources for the records Basketball-Reference itself publishes, while NBA first-party records remain preferable for independent checks.

- Draft URL pattern: `https://www.basketball-reference.com/draft/NBA_<draft_year>.html`. The inspected page has table `id="stats"`, selection number (`pick_overall`), player name/link, and displayed round sections. It credits Matthew Maurer of TheDraftReview for historical draft research. [2009 draft table](https://www.basketball-reference.com/draft/NBA_2009.html)
- Season URL pattern: `https://www.basketball-reference.com/leagues/NBA_<season_end_year>_totals.html`. The inspected 2026 page separates regular-season table `totals_stats` from playoff table `totals_stats_post`; the regular-season header identifies games and minutes. Its player-name field is `name_display`, team field `team_name_abbr`, games field `games`, and minutes field `mp`. Multi-team aggregate rows include labels `2TM` and `3TM`. [2025-26 totals table](https://www.basketball-reference.com/leagues/NBA_2026_totals.html)

**Recommendations for joining and checking:**

1. Build the draft table first, with one row per actual selection in 2009–2025. Do not impose a 60-row expectation on every draft or silently manufacture missing selections.
2. Extract Basketball-Reference player IDs from player links. Join to the metric's `bref_id`, retaining NBA IDs as an additional identity check. Flag absent or ambiguous identifiers; do not silently match solely on names.
3. Acquire regular-season totals for season-ending years 2010–2026. Retain one player-season total: use a provider aggregate row when present, and never add it to its component team rows. Support the observed current labels and validate older-page schemas rather than assuming every season has the same HTML.
4. Left-join both sources to the complete draft-by-eligible-season grid. Independently observed participation with missing WAR is a missing metric requiring review. A validated absence from the complete regular-season totals table can be represented as zero games, zero minutes, and zero realized WAR for that elapsed season; leave the undefined LEBRON rate missing. Preserve distinct status labels for these cases.
5. Compare minutes, games, identifiers, row uniqueness, and eligible-season counts. Save exceptions explicitly before publishing results. A complete response without null WAR values does not prove that every participating player has a metric row.
6. Keep the draft-team field's interpretation explicit. A name attached to a selection does not by itself resolve draft-night trades, final rights ownership, or later trades. Any team-level analysis needs an agreed attribution rule and separately sourced transaction data.

## Remaining choices and limitations

- Four seasons measure early contribution, not total career success. Delayed debuts, injuries, development time, team opportunity, and context affect the outcome.
- Cumulative WAR includes availability and playing time. Show minutes and participation rather than presenting WAR as pure skill.
- Fixed season counts equalize follow-up length but do not equalize available games across interrupted or shortened schedules. A supplementary per-team-game or exposure-adjusted view requires an explicit denominator and separate sourcing.
- No outcome threshold, claim about an optimal pick range, or conclusion about draft performance is established by this note. Those require verified data and analysis.
- This is a one-time research/acquisition workflow. Revisit the source checks when intentionally refreshing the frozen snapshot; a recurring monitor is unnecessary for the initial study.
