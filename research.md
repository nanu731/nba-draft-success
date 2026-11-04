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

## Completed analysis: 2026-11-04

The following are computed findings from this repository's frozen sources, not claims established by the methodology pages above. Reproduce normalization with `collect-data.R`, analysis with `analyze-draft.R`, and acceptance checks with `validate-results.R`. Exact source hashes and retrieval times are in [provenance.json](provenance.json); the browser artifact is [draft-results.json](draft-results.json).

- Acquired **1,013 actual selections from 2009–2025**, **8,783 independent participation player-seasons**, and the existing **8,733 metric player-seasons**. Blank-player forfeiture placeholders are excluded; actual draftees with no NBA appearance remain included.
- Four-season follow-up is available for **838 selections from 2009–2022**. Of these, **828** have complete accumulated-value measurements: **735** measured participants and **93** players with no NBA appearances during the window. **Ten** players from 2009–2011 have a played season without a provider metric and remain unresolved. Opportunity summaries use all 838 selections; WAR summaries use 828 and LEBRON rates use 735. [Coverage by class and elapsed season](cohort-coverage.csv), [pick summaries](pick-values.csv)
- An explicit [identity crosswalk](identity-crosswalk.csv) repairs the provider's 2023–24 Taylor Hendricks BRef ID typo using the same stable NBA ID and corroborating IDs in later seasons. It affects recent-cohort coverage, not the primary 2009–2022 analysis. Other unmatched positive-game records are not automatically matched by name or set to zero.
- **Individual-level LEBRON rate association is weak:** Pearson **−0.173**, 95% class-bootstrap interval **[−0.205, −0.139]**; Spearman **−0.130 [−0.160, −0.100]**. **Accumulated WAR association is stronger:** Pearson **−0.464 [−0.500, −0.429]**; Spearman **−0.516 [−0.560, −0.472]**. These are descriptive associations, not causal effects. [Correlation results](correlations.csv)
- Model selection uses leave-one-class-out errors within **2009–2019** and a one-standard-error preference for simplicity; **2020–2022** are reserved for final testing. For WAR, a line on log pick is selected: test RMSE **4.605 WAR**, versus **5.545** for the training-mean baseline, an approximately **17%** reduction. The final display refits this model on all complete eligible windows: `expected four-season WAR = 14.695272 − 3.455910 × log(pick)`. This fitted mean is not a player's prediction interval. [WAR model comparison](model-comparison.csv), [fold errors](model-fold-errors.csv)
- For the continuous LEBRON rate, log pick has the lowest cross-validation error (**1.192 points/100 possessions** versus **1.231** for the constant baseline), but its improvement is within one standard error (**0.047**). The predeclared rule therefore selects the **constant baseline**. On the reserved classes, baseline RMSE is **1.170**, versus **1.142** for the log candidate. Selection of a flat predictive baseline does not prove all picks have identical population means. [Rate model comparison](rate-model-comparison.csv), [observed rate distributions and fitted means](rate-pick-values.csv)
- The strict complete-coverage **2012–2022** check contains **658 selections**, including **594 rated participants**. It returns similar correlations (WAR Spearman **−0.507**, rate **−0.131**) and the same model choices. Excluding five windows with a material exposure discrepancy also leaves the interpretation similar. Provider and independent minutes need not match exactly; the discrepancy filter is `absolute difference > max(2 minutes, 1% of independent minutes)` or any unequal game count. This sensitivity does not repair or reinterpret the provider's WAR. [Data-quality sensitivities](data-quality-sensitivity.csv)
- One-, five- and eight-season windows use the longest observed complete follow-up for each horizon. A separate same-cohort calculation through draft 2018 helps distinguish horizon changes from class-composition changes. Four seasons measure early contribution, not whole careers. [Window sensitivity](window-sensitivity.csv), `common_cohort_sensitivity` in the JSON artifact
- The exploratory 60-slot residual scan flags **pick 56 below the selected WAR curve**, conditional on this model, using a simultaneous class-bootstrap band. Its residual has the same sign in both draft periods and after removing each pick's best outcome. This remains an exploratory sample finding: it is not evidence that the number 56 itself causes poor outcomes, nor that an NBA team should prefer pick 57. All other apparent bumps remain unsupported by that scan. [Complete anomaly table](pick-anomalies.csv), [adjacent-pick differences](adjacent-pick-differences.csv)

All confidence intervals use **2,000 whole-draft-class bootstrap draws**, seed **20261104**, and hold the selected model fixed. They omit provider metric-estimation and model-selection uncertainty. Player percentiles describe outcome spread; mean/curve confidence intervals describe a different quantity.

The optional global named comparisons match actual four-season player profiles to each slot's 25th, 50th and 90th percentile target profiles using cohort-standardized WAR, minutes and rate. They are production illustrations, not play-style or future-player predictions. The target's marginal quantiles need not all occur in one actual player. The JSON exports both targets and matched players' actual outcomes so the gap is visible. The default same-slot examples added below use a simpler, separately labeled matching rule.

The production-only trade reference is a separate, explicitly subjective scenario dated **2026-11-04**: divide the fitted four-season WAR by four, then match the closest observed **2025–26** player WAR among players with at least 1,000 minutes. Multipliers of **0.75** and **1.25** show sensitivity. This annualization is not a projection, does not include age/contract/control economics, and does not estimate an NBA trade market price. Source-season team labels are not current roster claims. Any companion contract-adjusted scenario must keep its additional assumptions visible.

Raw source HTML, the exact metric response and manifest, individual metric records and individual-window ledgers are retained locally under ignored `.source-*` filenames. Only the derived aggregate browser artifact, reproducible scripts, coverage/model/sensitivity tables and source provenance are committed. An offline rebuild requires these retained source files, or the original verified metric cache supplied via `NBA_LEBRON_CACHE`; the code never installs packages or silently refreshes the frozen metric version. The first acquisition used the existing owner-authorized cache described above. [R environment](r-session-info.txt)

## Held-out tier diagnostics and comparison audit

[tier-diagnostics.json](tier-diagnostics.json) exports the selected model's observed mean, predicted mean, mean signed prediction error, RMSE and measured sample size for bands **1–5, 6–14, 15–30 and 31–60**. These predictions use **only the 2009–2019 training fit**, evaluated on the **2020–2022** classes; they do not use the displayed all-class refit. Signed error is **prediction minus observed**, so positive values mean overprediction. With only three held-out classes, these are descriptive diagnostics, not precise population-bias estimates.

The numerical one-standard-error thresholds are **5.621221 WAR** (best log candidate RMSE 5.300740 + SE 0.320480, with rounding) and **1.239438 LEBRON points/100 possessions** (best log candidate 1.192048 + SE 0.047391). Thresholds are computed from unrounded values. WAR selects log pick; the rate baseline's 1.230570 CV RMSE is below the rate threshold and has the fewest coefficients. The threshold and eligible candidates are now explicit in both JSON exports.

Global error can hide tier differences. The selected constant rate baseline underpredicts the held-out **1–5** group's mean by **0.777 points/100 possessions**, with **1.817** RMSE among **15** players. The selected WAR curve has **7.577** RMSE in that tier versus **2.489** for picks **31–60**. These results support showing outcome spread and measured counts rather than treating one overall error as uniform precision across slots.

Opportunity uses every eligible selection: NBA minutes are observed for **70/70**, **126/126**, **222/224**, and **327/418** players in the four bands, respectively. Mean four-season NBA minutes across all selections are approximately **6,927**, **5,804**, **3,694**, and **1,505**. These are independent participation/minutes summaries, not claims that opportunity caused the measured impact differences. The export also reports participant-only mean minutes and measured-rate counts so denominators remain visible.

Every historical comparison now contains target and actual WAR, minutes and LEBRON. A no-NBA target explicitly has zero accumulated WAR/minutes and undefined target/actual LEBRON, with no named player. Named profiles keep their actual outcomes alongside the target's marginal percentiles. As a separately labeled pick-41 upside example, Nikola Jokić's draft-based 2014–15 through 2017–18 window contains **26.089492 WAR**, **4.058398** possession-weighted LEBRON, and **6,214** minutes across three playing seasons plus the pre-debut season. This is the highest measured WAR among the 14 slot-41 outcomes, not a typical career or evidence of contract surplus.

## Round-two display and comparison refinements

`refine-results.R` rebuilds the following exports from the retained outcomes and verified signed-player pool. It does not fit models or rerun bootstrap draws. `validate-refinements.R` checks only these additions. The existing model results, uncertainty fields and optional multi-year matches were compared with their prior versions and remained unchanged.

- **Equal-duration salary-budget comparison:** `trade-benchmarks.json` now defaults to `annual_matches`. The pick target is explicitly **fitted four-season WAR ÷ 4**. Match it to **one observed 2025–26 WAR season** among the previously verified signed-player pool under each 25th/50th/75th-percentile **2026–27 cap-hit ceiling**. Both sides are in wins per season. This annualized historical mean is not a rookie-year forecast and does not assume future growth or invent a year of player production. The signed difference is observed player WAR minus the annualized target. Existing repeated-production-over-contract-season matches remain under `matches` as an optional scenario; they are not the default. The pool SHA-256 is recorded with the annual matches.
- **Actual selected-slot careers:** `actual-outcomes.json` contains all **838** actual eligible selections, including **10** unresolved WAR outcomes represented as missing. It exports draft year/slot, actual window WAR/rate/minutes/games, completeness and debut/exposure flags. No-appearance players have zero accumulated playing value and undefined rate. These are derived four-season outcomes, not the provider's individual raw season records.
- **Default historical examples:** each pick's `same_slot_examples` selects the actual draftee from that slot nearest its observed 25th/50th/90th-percentile WAR. Absolute WAR distance has weight **1**; minutes and rate have weight **0**, and are shown as the matched player's actual facts. Ties select the earlier draft class. A named nonparticipant is a real selected draftee, not a claim of observed on-court performance. Target WAR, actual WAR and their signed difference are explicit. For pick 60's 90th-percentile target **1.691084 WAR**, the same-slot example is **Sam Merrill, 1.804585 WAR**, a difference of **+0.113501**. The optional global joint-profile example Jeff Withey differs by **+1.948647 WAR**. Global examples now expose every mismatch and flag a WAR mismatch larger than the selected slot's observed interquartile range. That warning is a display heuristic, not a statistically validated matching-quality test.
- **Playing-time denominators:** the four pick bands (1–5, 6–14, 15–30, 31–60) have **70/70, 124/126, 180/224, 169/418** players with at least **1,000 total minutes across four seasons**. A stricter, separately labeled exposure proxy—at least **one 1,000-minute season**—has counts **68/70, 116/126, 152/224, 121/418**. Neither threshold alone proves rotation role or quality. Separate numerators restricted to complete WAR and measured-rate subsets prevent mixing an all-selection numerator with a narrower denominator.
- **Observed delayed debuts:** no NBA game in post-draft year one followed by at least one game in years two through four gives counts **6/70, 3/126, 18/224, 56/418**. No debut anywhere in the window is separate: **0, 0, 2 and 91**. A debut after year four is outside this window and is not silently counted as an in-window delay. These facts establish timing, not the reason for a delay.
- **Class-holdout timing:** the 2019 class's four-season outcome matures after **2022–23**. A retrospective fit trained through draft class 2019 therefore is not a forecast available before the 2020 draft. This caution is explicit in both model summaries and the tier metadata; adjacent class windows overlap calendar seasons.
