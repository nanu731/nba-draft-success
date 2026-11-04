# NBA draft portfolio blind reviews

## Round 1 • November 4, 2026

Five fresh AI reviewers received the same local page address, independent basketball backgrounds and a common scorecard. Each could award 50 points for basketball/statistical credibility and 50 for reader experience. Reviewers had no access to each other's assessments, setup guidance, source code, prior QA, or the acceptance threshold. This is a qualitative AI panel, not a human usability study.

Graded address: `http://localhost:4321/projects/nba-draft-success/`. The first returned HTML had SHA-256 `8cfd06949e935f2f6f852576407093dd45c55883f76d1c1fea49fee1f8c88c6a`. The portfolio working tree was on `6c94ac3` with uncommitted project changes. A separately served built preview at port 4337 arrived during the round. Its main article text matched apart from the development-only draft metadata notice. All scores below are for the original address, including deductions for what the reviewers actually saw there.

| Reviewer | Basketball / 50 | Reader experience / 50 | Total / 100 |
| --- | ---: | ---: | ---: |
| Front-office analyst | 39 | 40 | 79 |
| Quantitative researcher | 42 | 38 | 80 |
| Scout and development specialist | 40 | 37 | 77 |
| Beat writer and historian | 41 | 32 | 73 |
| Podcaster and former coach | 40 | 34 | 74 |
| **Round mean** | **40.4** | **36.2** | **76.6** |

### Front-office analyst

**39/50 basketball + 40/50 reader experience = 79/100.** Isolated Chromium at 1440 × 900 and 390 × 844. Switched between LEBRON and WAR, picks 1/14/30/31/60, all three budgets, and opened model, contract, deviation and sensitivity disclosures.

> At #30 and 75th-percentile budget, 2.94 fitted four-year pick WAR matches 34-year-old Gary Payton Ii’s 2.95 WAR in one counted season; #31 matches 33-year-old Javonte Green for a single season. Current-season cap filter and varying guarantees produce identical totals with different timing/cost/control; show year-by-year WAR, spend and counted years for both sides, label result ‘same modeled WAR’ adjacent to name; avoid implying market value.

> At #1, fitted rate −0.90 vs observed +0.93 (observed mean CI +0.10 to +1.68); global flat model is defensible, but selected via aggregate error, and local calibration warning/bucket error is needed.

> At 1440×900 first viewport reaches explorer intro but no controls or chart; lead on plain-language top-line & default to all-selection WAR. At 390 no global overflow, mobile chart readable and selected pick has a blue dotted vertical marker absent from legend, which makes 30 vs 31 hard to tell; label selected marker directly.

Also flagged the pick 60 Withey comparison. The reviewer reproduced WAR test RMSE 4.60 against 5.55 for the training mean and the −0.51 strict-cohort rank correlation against −0.52 overall.

### Quantitative researcher

**42/50 basketball + 38/50 reader experience = 80/100.** 1265 × 720 in-app browser. Tested LEBRON definition and Escape, picks 1/41/59, both measures and model tables, anomaly and sensitivity disclosures, contract budget 50th→25th and contract assumptions.

> At pick 41 WAR the observed mean was 3.81, median 0.47, fitted mean 1.86, n=14. At pick 59 only 5 rated players supported the rate, although there were 13 complete WAR outcomes; the comparison appropriately returned 'No NBA minutes' at the 25th/50th percentile. Contract result changed from Kris Murray (134 eligible) to Brice Sensabaugh (67).

> Main statistical gaps: rate's one-SE training mean (CV RMSE 1.23 versus 1.19 log pick) predicts −0.90 even for pick 1 (observed +0.93). Report per-tier held-out bias/error, fold SE or threshold, and participation/minutes by tier to explain what global errors and associations obscure. The contract tool can match a single season's flat production to a four-year pick; e.g. pick 41 matches only one counted year for Ryan Kalkbrenner. Show annual timeline and unmatched seasons/costs or explicitly label as matched production and omit trade framing.

> CIs and dispersion coexist in a text-only legend with a faint band; use a keyed legend, units on axis, and exposed selected marker. A point click around pick 41 left pick 1 selected. Anomaly disclosure lists 60 rows; surface its only zero-excluding slot (#56, −0.68 WAR, simultaneous interval −1.26 to −0.09) and its robustness with the table as backup.

### Scout and player-development specialist

**40/50 basketball + 37/50 reader experience = 77/100.** 1280 × 720 in-app browser. Tested both rate and WAR, picks 1 and 60, both model comparisons, contract assumptions, the $11m and $5.31m cap budgets, and the first-four-years table.

> Among second-round selections, mean rated impact rose from −1.20 in year one to −0.70 in year four, while the rated group shrank from 271 of 418 picks to 169. Showing both numbers keeps a reader from mistaking survivor averages for player improvement. I’d move this section above the contract comparison and show median minutes alongside those counts.

> Pick 60’s 90th-percentile WAR is 1.69, yet the 90th-percentile profile names Jeff Withey at 3.64 WAR. The glossary explains that the match also uses minutes and rate. Showing those three target and player values together would make the result intelligible where readers encounter it.

> Lowering the cap-hit ceiling from $11 million to $5.31 million changed the pick 1 headline from Brandin Podziemski to Jamal Shead. “Closest four-year WAR total within budget” would better convey what the control changed.

Also requested a plain-language pooled-benchmark label for the flat −0.90 fitted rate and an earlier view of the chart. The first viewport ended before the controls.

### NBA beat writer and historian

**41/50 basketball + 32/50 reader experience = 73/100.** 1280 × 720 live in-app browser. Tested the default view, WAR at pick 41, both metrics at pick 60, the $5.31m budget, comp explanation, contract assumptions, model comparison and 60-slot deviation table.

> At #41, 14 outcomes give mean 3.81 WAR, median 0.47, fitted 1.86; simultaneous deviation band −4.10 to +8.00. This is a compelling actual story the interface leaves readers to discover and interpret.

> At #60 switching from WAR (13) to rate (7) leaves identical comp cards, including 'no NBA minutes' as the 25th-percentile target in the rate view. Label these explicitly as joint all-outcome profiles unaffected by the measure. At #60, 90th-percentile WAR cutpoint 1.69 vs Jeff Withey comp 3.64: put target and comp values side by side.

> At #1 a heading 'Pick 1: Brandin Podziemski' gives an easily stripped-of-context trade implication, even though scenario caveats are accurate. Put the horizon and value measure in the result heading; for #60 distinguish Clarkson’s one year from the pick's four.

Found the attrition table and delayed-debut/shortened-season explanations helpful. Requested an opening in ordinary basketball language, an example showing mean versus median, and local interpretation of pick 1's flat fitted rate. Saw the development banner and toolbar.

### Basketball podcaster and former college assistant coach

**40/50 basketball + 34/50 reader experience = 74/100.** Phone viewport 390 × 844. Used the default pick 1 LEBRON view, then WAR at pick 31. Changed the budget from $11m to $5,307,502, opened historical and contract definitions, the WAR model table and the full 60-pick table, then followed the first-four-years link.

> No.31 had 14 observations and 0.12 median vs 1.28 observed mean vs 2.83 fitted; lead with a plain-language example of those differences. Ricky Ledo, Chandler Hutchison, Obi Toppin are useful early-career references; '50th-percentile target' Hutchison has 0.58 WAR vs the slot median of 0.12, making the multimetric definition vital.

> Javonte Green's one contracted season of 2.83 WAR is numerically matched with four-year No.31 value; present the two time horizons side by side and label it production-only, keeping control/upside distinct.

> The WAR selector clips its label, the 60-slot chart crowds individual marks, and the first horizontal view of the full table ends at Rated, hiding both value metrics with no visible swipe cue.

The budget change reduced the eligible pool from 134 to 67 but left Green as the nearest match. The reviewer valued the attrition counts and the distinction between a changing group of rated players and individual development.

### Handoff

Brain and Implementations received the five raw scores and a consolidated revision request. Priorities are an earlier basketball finding and interactive chart, local calibration beside the pooled rate, target-versus-actual values for the historical comps, visible time horizons for the contract comparison, a clearer chart legend and selection, and mobile access to the outcome columns. Future rounds will use fresh reviewers on the same built revision in each round. The historical scores above stand.

## Round 2 • November 4, 2026

Five new basketball reviewers evaluated the built site at `http://127.0.0.1:4337/projects/nba-draft-success/` with the same two-part scorecard. Portfolio revision `7754925`; returned HTML SHA-256 `f961be983770507215d683f685a09f2c545781312c686cf16467b680f3966b13`. Each reviewer used a fresh context and had no prior panel feedback or acceptance target.

| Reviewer | Basketball / 50 | Reader experience / 50 | Total / 100 |
| --- | ---: | ---: | ---: |
| Strategy director | 42 | 41 | 83 |
| Statistician | 43 | 39 | 82 |
| Scouting director | 42 | 40 | 82 |
| NBA reporter | 45 | 39 | 84 |
| Coach and analyst | 43 | 40 | 83 |
| **Round mean** | **43.0** | **39.8** | **82.8** |

### Director of basketball strategy

**42/50 basketball + 41/50 reader experience = 83/100.** 1265 × 720. Inspected pick 41, switched measures, used End and ArrowRight, changed the salary menu and opened model, coverage and contract disclosures. Jokić showed 26.09 WAR over three playing seasons in four elapsed years. Pick–WAR rank correlation weakened from −0.52 to −0.31 when restricted to players logging 1,000+ minutes. Asked for that sensitivity in the main story.

> At No. 1/$11m the comparison picks Podziemski, $5.68m this year but $18.97m/$20.48m/$22m thereafter, $67.13m total. Pick 60 matches one year of Clarkson to four years of draft WAR.

> Tightening cap budget to $5.31m changed No. 1 to Shead (67 candidates) but collapsed the open cap table precisely when comparing.

Requested a clear distinction between a production match and an asset valuation. Put the counted term and salary beside the name and a selected-slot value beside the chart mark. No chart was visible initially.

### Basketball statistician

**43/50 basketball + 39/50 reader experience = 82/100.** 1265 × 720. Opened the Jokić example and selected pick 41, switched WAR to LEBRON, opened both model and held-out tables, the sensitivity and deviations tables, used End to select 60, and changed the cap budget from $11m to $5.31m. Candidate pool changed from 134 to 67.

> WAR holdout RMSE 4.60 vs 5.55 for the mean; rate’s flat 1.17 vs 1.14 log-pick and 1.13 four-df spline, top-five bias −0.78 among 15.

> Biggest methodological qualification: development labels for 2019 run through 2022–23, so a 2020 draft-day analyst could not have used them. The site already says retrospective and distinguishes final refit; label the four-season timing overlap explicitly, and use maturity-gated rolling origins only if claiming draft-day prediction.

> At pick 60 the 90th-percentile match Jeff Withey has 3.64 WAR vs target 1.69. Label conspicuous mismatches beside the name or anchor matches on observed joint profiles.

The first screen ended mid-example before the controls, and the definition of the contract match only became clear in its details. Noted that public summaries alone cannot regenerate the private player-level fits.

### NBA scouting director

**42/50 basketball + 40/50 reader experience = 82/100.** 1280 × 720. Tested both measures, picks 41 and 60, Home/End in the chart, held-out diagnostics and candidate models, salary budgets, annual contract rows, and opportunity and sensitivity tables.

> Biggest basketball gap: one appearance is weak evidence of rotation success; second-round 327/418 appeared but median 446 total minutes (mean 1,505). Promote median and show by-band fraction meeting a clearly labeled rotation proxy, keeping all draftees in denominator.

> At pick 1, a $5.31 million budget returned Jamal Shead, whose next three displayed cap hits were $8 million each. The salary rows explain both results, but the headline can travel without them.

The initial viewport contained no controls or chart. Suggested prominent selected dot/value, visual legend samples, navigation from the selector to profiles/contracts, and actual draft selections at each slot with minutes, coverage and entry timing. Recommended distinguishing delayed debuts and rights retention from measured NBA production in the four-year window.

### NBA reporter

**45/50 basketball + 39/50 reader experience = 84/100.** 1280 × 720. Expanded the Jokić disclosure, inspected pick 41 (3.81 mean WAR, 0.47 median, 1.86 fitted, n=14), switched to LEBRON, selected 60 with End and tried the budget and annual contract rows. Observed the strict 2012–2022 sensitivity and the changing second-round rated counts.

> Returning to pick 1 yielded Brandin Podziemski, 15.45 scenario WAR vs 14.70 fitted, with $5.68m first-year cap hit but $67.13m over four counted seasons, including $18.97m, $20.48m and $22m. Those future hits all exceed the default $11m budget, and are tucked in a disclosure. Put total and horizon alongside the name, and identify the section as a production match.

The pick 41 comparison used one counted Ryan Kalkbrenner season against four pick seasons. Recommended a Jokić-led opener, everyday language for rate, top links to historical players and contract matches, and a real selected-slot roster so nearby profiles drafted elsewhere are distinguishable.

The reporter also noted that switching pick 60 between measures changes “Players measured” from 13 to seven. Requested “Complete selections” for WAR and “Rated players” for LEBRON, including both counts together.

### Former college assistant coach and NBA analyst

**43/50 basketball + 40/50 reader experience = 83/100.** 390 × 844. Opened the Jokić drilldown, inspected pick 41, switched measures, pressed End to select 60, opened the opportunity table and glossary, followed the four-year anchor and set the budget to $5,307,502.

> At pick 60, Jeff Withey’s 3.64 WAR is more than twice the 90th-percentile target of 1.69. The low-budget contract scenario pairs one Jordan Clarkson season with four seasons of pick value. I’d flag distant player matches and give equal-duration contract comparisons priority.

> At **390 × 844**, the four-year table fit without horizontal scrolling. The pick-41 shortcut, measure switch, chart keyboard navigation, glossary and salary selector all worked. The chart gave each pick about **4.7 pixels** of horizontal space.

Requested previous/next thumb controls, the selected mean and median immediately below the selector, a compact keyed legend, and a paired comparison to examine development among players rated in both seasons. Praised the changing denominators and explicit attrition caveat.

### Handoff

The revised built draft averaged 82.8, compared with 76.6 in the first independent panel. All five reviewers used the rendered page. Brain and Implementations received the individual scores and the recurring concerns: move the explorer into the first viewport, label the selected slot and its denominators, default to comparable time horizons, show contractual term and total cap cost by the name, and flag distant historical matches. Additional requests covered actual selected-slot players, participation thresholds, the retrospective timing of the class test and preservation of the open contract details on budget changes. The next build will receive a fresh panel.
