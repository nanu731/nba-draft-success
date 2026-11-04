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

## Round 3 • November 4, 2026

Five fresh basketball reviewers received the built page URL and two-part scorecard. They used the page independently without previous scores, implementation details or the acceptance target. Portfolio revision `1293b75`; HTML SHA-256 `77a19b28a00eb7e792dbc1962e507b24470eb6b170b3070e43d4c59164511ebe`.

| Reviewer | Basketball / 50 | Reader experience / 50 | Total / 100 |
| --- | ---: | ---: | ---: |
| Draft and contracts strategist | 44 | 42 | 86 |
| Quantitative analyst | 43 | 39 | 82 |
| Scouting director | 43 | 42 | 85 |
| NBA reporter and historian | 43 | 39 | 82 |
| Coach and rotation analyst | 46 | 40 | 86 |
| **Round mean** | **43.8** | **40.4** | **84.2** |

### Draft and contracts strategist

**44/50 basketball + 42/50 reader experience = 86/100.** Fresh 1280 × 720 tab. Opened pick 41, its selected-slot player history, the rate validation, the pick 41 Contract view at $11m and $5,307,502, stepped between 30 and 31, and used End to select 60. Confirmed the lower budget reduced 134 candidates to 67 while retaining the same comparison.

> At pick 41, the contract view matched Ryan Kalkbrenner’s 1.81 WAR over one counted season to 1.86 fitted WAR over four pick seasons. The three blank years are disclosed, but the headline difference of 0.05 WAR still rewards unequal terms.

> Moving from pick 30 to 31 changed observed mean WAR from 5.09 to 1.28, while the fitted means went from 2.94 to 2.83.

Requested a paired, same-class adjacent-pick difference with uncertainty, a pick-41 action in the lead, a synchronized pick control in the contract section and a clearer separation of selected slot from incumbent team and age. Strongest evidence cited was the distinction between 121/418 second-rounders with one 1,000-minute season and 169/418 with that many total minutes.

### Quantitative analyst

**43/50 basketball + 39/50 reader experience = 82/100.** 1280 × 720. Tested the pick-41 shortcut and Jokić disclosure, both validation tables, rate versus WAR, joint profiles at 56, the $5,307,502 Contract view and End/Home. Pick 41’s measured rate of −0.80 was compared with the −0.90 pool.

> The expanded table gave a −0.68 residual and simultaneous band of −1.26 to −0.09. The limitations mention period and star checks, but the table does not show how those checks affect this slot.

> At pick 56 under the $5,307,502 ceiling, the model matched Caldwell-Pope’s 0.76 WAR over one counted season to the pick’s 0.78 over four.

Praised the honest denominator, class holdout and refit. Requested errors by each held-out draft class, an inline pick-41 action showing Jokić's influence (approximately 49% of the slot's WAR from rounded figures), a zero-WAR reference and a ribbon labeled as the interval for the fitted mean. The joint profile heading continued to imply all examples were drafted at the selected slot.

### Scouting director

**43/50 basketball + 42/50 reader experience = 85/100.** 1280 × 720. Selected pick 41 and expanded Jokić and the 14 actual draftees, switched to LEBRON, selected pick 60 via End, changed comparison periods and ceiling, and inspected the 13 actual pick-60 selections.

> Second-round mean LEBRON rises from −1.20 in year one to −0.70 in year four, while the rated group shrinks from 271 to 169. The page flags attrition correctly, but a scout still cannot see how returning players developed.

> The study distinguishes 1,000 minutes in one season from 1,000 across four. Individual histories show only the total. Sam Merrill’s 1,419 minutes at pick 60 leave the single-season question open.

> “Joint profiles from other slots” returned pick 60’s own Kostas Antetokounmpo. The heading still asks who was actually drafted at the slot.

Suggested a paired year-1/year-4 comparison with sample size, annual minutes or seasons above 1,000 in player rows, an any-slot heading for joint profiles, and a visible action at the Jokić lead. Also flagged singular grammar in “1 counted contract seasons” and the one-versus-four-season Clarkson comparison.

### NBA reporter and historian

**43/50 basketball + 39/50 reader experience = 82/100.** 1280 × 720. Clicked Inspect pick 41, opened Jokić's explanation, expanded all 14 actual draftees, switched the rate chart, followed the current-player link and switched Annual to Contract.

> The lead names Jokić and pick 41, but the first chart shows pick 1 and a mean of 17.60. Move “Inspect pick 41” beside the lead so readers can follow the story in one click.

> Switching from Annual to Contract replaced Royce O’Neale with Ryan Kalkbrenner. The 0.05-WAR gap compares one counted incumbent season with four pick seasons. Put those durations and annual paths ahead of the player name.

Suggested presenting Varnado (0.43), Tre Jones (8.39) and Jokić (26.09) together, labeling the selector “Chart measure,” and identifying WAR-only sections. Requested a separate incumbent-team label and removal of near-duplicate interval descriptions.

### Coach and rotation analyst

**46/50 basketball + 40/50 reader experience = 86/100.** 390 × 844. Pressed Inspect pick 41, opened Jokić and same-slot outcomes, switched to LEBRON, read opportunity and career-year tables, used Annual at $11m then Contract at $5,307,502.

> Of 418 second-rounders, 327 appeared, 169 accumulated 1,000 minutes, and only 121 reached 1,000 in one season. Those are three different levels of opportunity. Put **29% (121/418)** beside the selected pick’s result as a labeled second-round benchmark.

> At the selected-slot anchor, the picker clipped “Actual selected-slot WAR examp…”. A paragraph occupied roughly a third of the screen. The first visible columns showed percentile, name and **target** WAR, with **actual** WAR, minutes and rate offscreen.

Annual at pick 41 showed Royce O’Neale 0.48 against 0.47 annualized pick WAR. Contract showed one season of Kalkbrenner against four pick seasons under prose still describing the annual comparison. Asked to clarify scope, add paired development/retention counts, shorten mobile labels and place the actual player values first.

### Handoff

This round averaged 84.2. The annual default and same-slot examples addressed the first two rounds’ concerns, but every reviewer still encountered an unequal-horizon match in Contract mode. Brain and Implementations received the five scores and the requests for equal-horizon ranking in every mode, an actionable pick-41 lead, clear mode-specific headings and mobile player values, and focused development/validation diagnostics. Changes and future rounds do not alter earlier panel scores.

## Round 4 • November 4, 2026

Five new basketball reviewers evaluated portfolio revision `34654eb` at the frozen built site on port 4337. Returned HTML SHA-256 `5c2f75d26f972d13da940e26617d34cf869b38387a74ab5eead08881380fb91e`. Reviewers received the URL and common scorecard without prior findings or the target.

| Reviewer | Basketball / 50 | Reader experience / 50 | Total / 100 |
| --- | ---: | ---: | ---: |
| Basketball operations director | 45 | 43 | 88 |
| Quantitative analyst | 46 | 42 | 88 |
| NBA scout | 47 | 44 | 91 |
| NBA reporter and historian | 44 | 38 | 82 |
| Coach and development analyst | 46 | 41 | 87 |
| **Round mean** | **45.6** | **41.6** | **87.2** |

### Basketball operations director

**45/50 basketball + 43/50 reader experience = 88/100.** 1280 × 720. Switched 41→1 and WAR→LEBRON, used a section jump, changed the incumbent cap ceiling from $11m to $5,307,502, opened both contract disclosures, changed the reference to 31 then 60, tried joint examples and opened the equations.

> At pick 1 with the $5,307,502 incumbent ceiling, Nikola Vucevic’s $2,449,421 cap hit qualifies, but **even the displayed rookie minimum of $9,832,000 exceeds the ceiling**. The disclosure says the ceiling “may not cover the rookie at the top of that range.” Compute the relationship for each selection and show it beside the result.

> At pick 1, the observed mean was +0.93 versus a pooled −0.90. Also label the opening pick-41 story as a fixed case study. Both pick controls synchronized correctly when I selected picks 1, 31 and 60, while the opening story continued to describe 41.

Praised the pick-41 median/mean/tail/maximum distinctions. Requested the observed mean in the selected-slot card with median, fit and n; a short coverage definition and navigation above the chart; and selected-slot playing-time counts with band context. Noted limits of reproducing the analysis from public summaries.

### NBA quantitative analyst

**46/50 basketball + 42/50 reader experience = 88/100.** 1280 × 720. Switched WAR/LEBRON, used Home/End and the slot dropdown, expanded validation, equations, definitions, anomalies and player tables, changed the example mode and cap ceiling.

> At pick 60, the mean was 1.77 WAR, the median was 0.07, six of 13 players never debuted, and Isaiah Thomas produced 18.69 WAR. Showing those 13 outcomes would explain the distribution and make the limits of an exact-slot 90th percentile immediately visible.

> For the pick-56 anomaly, put the sensitivity result in the main paragraph: removing the highest-WAR player at each slot shrank the residual from −0.68 to −0.14 WAR.

Asked for a plot of all selected-slot outcomes, top-five held-out miss beside pooled rate, grouped mean/median/fit readout, concise headline finding above chart and a static case-study label. Suggested shareable model/validation summaries, within source permissions.

### NBA scout

**47/50 basketball + 44/50 reader experience = 91/100.** 1280 × 720. Switched WAR to LEBRON, opened slots 3 and 41, visited both endpoints with End/Home, used both example modes, actual-player tables, paired attrition, sensitivity, budget and contract detail.

> I clicked it beside the explanation of the 3.81 WAR mean and 0.47 median while viewing LEBRON. It selected pick 41 but left the chart on LEBRON, displaying −0.80. The button should select both the pick and WAR.

> Joel Embiid’s row showed zero minutes in years one and two, then 786 and 1,912. The opening Jokić example could teach the same distinction immediately. He produced 26.1 WAR in three NBA seasons within his four-year draft window.

Requested the WAR correlation among the same 735 rated participants used for LEBRON and a clear fixed-case label. Praised the paired 143/271 second-round comparison and correct zero/undefined treatment of non-playing seasons.

### NBA reporter and historian

**44/50 basketball + 38/50 reader experience = 82/100.** 1280 × 720. Switched measures and slots, used End, opened held-out errors, followed both player links, tried both example modes and changed budget and reference pick. Inspected the full pick-41 roster, Jokić case, definitions, contract calculations, adjacent contrasts and coverage sensitivities.

> The main WAR correlation of −0.52 covers 828 complete selections. The LEBRON correlation of −0.13 covers 735 rated participants. The page explains the difference, but a reader cannot see how much of that contrast survives when restricted to exactly those 735.

> At No. 1, the observed mean LEBRON was +0.93, while even the upper end of the fitted-mean interval was −0.84. The page properly reports that its flat benchmark underpredicted the top-five test band by 0.78, based on 15 players.

Recommended opening with the Jokić/Varnado contrast, showing the flat pooled benchmark and early-pick qualification on the chart, and moving selected actual players ahead of long tables. The $5.31m veteran ceiling excludes the entire No. 1 rookie range. The history section correctly warned about Jeff Withey's 1.95-WAR mismatch in the optional joint examples.

### Player-development coach

**46/50 basketball + 41/50 reader experience = 87/100.** 390 × 844. Switched WAR→LEBRON, selected 60 (−0.81 from seven rated), pressed Home (+0.93 at No. 1), tried both example modes, visited the four-year table, expanded paired attrition and model detail, changed the incumbent ceiling and synchronized reference pick.

> The development section also distinguishes the 143 returning second-rounders who improved by an average of 0.52 LEBRON from the 128 year-one-rated players who recorded no NBA minutes in year four.

> Section links began about 2,279 pixels down and omitted the four-year section. Moving those links and a short measure key above the chart would help more than shrinking the readable tables. The expanded annual-opportunity table also needs a swipe cue for its 502 pixels of content in a 342-pixel column.

Requested a title/subtitle specifying the first four seasons and an individual minutes/WAR trajectory for a player such as Varnado or Tre Jones. The Vucevic match communicated annual quantity but gave little information about basketball role.

### Handoff

This panel averaged 87.2/100. Brain and Implementations received the raw scores and specific changes: repair the WAR case shortcut from a LEBRON state; distinguish the fixed case from the live pick; compute rookie scale versus the selected budget; and elevate actual player outcomes, the metric key and navigation. Review also independently confirmed the requested same-population comparison: among 735 rated draftees, the Spearman correlations were −0.4544 for pick versus WAR and −0.1298 for pick versus LEBRON. This is a coordinator check, not a reviewer score. The acceptance condition remains open.

## Round 5 • November 4, 2026

Five new AI reviewers independently used the frozen built page on port 4337. Portfolio revision `9904576`; HTML SHA-256 `0fd742b5a17a32410420276d712e5f9c3a8dc5fb6b51e497fc0a25acb79261ca`. The common scorecard and blind protocol were unchanged.

| Reviewer | Basketball / 50 | Reader experience / 50 | Total / 100 |
| --- | ---: | ---: | ---: |
| Basketball operations strategist | 45 | 40 | 85 |
| Basketball statistician | 42 | 38 | 80 |
| Scouting director | 42 | 37 | 79 |
| NBA reporter and historian | 44 | 35 | 79 |
| Player-development coach | 43 | 36 | 79 |
| **Round mean** | **43.2** | **37.2** | **80.4** |

### Basketball operations strategist

**45/50 basketball + 40/50 reader experience = 85/100.** Fresh 1280 × 720 tab. Switched WAR to LEBRON, changed pick 41→1→60, used the reference selector, cap ceiling, contract and holdout disclosures, section links and joint examples.

> At pick 60, the page showed why a front office should care about the distribution. The median was 0.07 WAR, the mean was 1.77, and Isaiah Thomas produced 18.69. Six of 13 complete selections never appeared. Switching to LEBRON correctly reduced the sample to seven rated players.

> At pick 1, reducing the ceiling from $11 million to $5.31 million changed the match from Sam Hauser to Nikola Vucevic and explicitly showed that even the bottom of the rookie scale exceeded that ceiling.

Requested an explicit statement that WAR follows the player across teams, several comparably close annual matches, and four-year prediction error beside fitted four-year WAR (2.49 WAR RMSE versus 1.43 mean for second-round picks). The fixed 41 story stayed over the chart at other selections; chart legend remained below the opening desktop viewport.

### Basketball statistician

**42/50 basketball + 38/50 reader experience = 80/100.** 1280 × 720. Used the measure selector, Home from 41→1, model diagnostics and uncertainty disclosures, joint profiles, pick 60 and the $5,307,502 ceiling.

> Pick 1 exposes the main presentation issue. Its observed LEBRON mean is **+0.93**, while the chart’s pooled line is **−0.90**. The page discloses that the model underpredicted held-out top-five players by **0.78**.

> Adjacent rate comparisons 50→51 and 59→60 each use just 3 classes for a numeric 95% interval; suppress such intervals or show the three differences.

Suggested class-resampled uncertainty for the difference between same-player correlations, and an optional alternative rate trend for seeing how pooling affects the top of the draft. Requested less precision around the single nearest incumbent, a less prominent fixed Jokić hook, and clearer site-wide pick selector labeling. The methods/validation and never-played versus unresolved denominators earned credit. Public summaries were insufficient for full reader-side reproduction.

### Scouting director

**42/50 basketball + 37/50 reader experience = 79/100.** 1280 × 720. Tested WAR and LEBRON, picks 1, 41 and 60, both example modes, career disclosures and incumbent budgets.

> Pick 60 showed seven LEBRON-rated players, while the expanded table listed 13 selections. Put “7 of 13 selections had a measured rate” directly in the readout.

> Switching to LEBRON left the same-slot examples matched by WAR. Changing the separate “Reference pick” menu also changed the main chart. Label those relationships where the choices happen.

Praised the 41 case (Varnado 0.43, Tre Jones 8.39, Jokić 26.09), the distinction between 121 single-season and 169 cumulative 1,000-minute second-rounders, and explicit warning on Withey's 1.95-WAR mismatch in the optional joint comparison. Suggested early opportunity context, a delayed-versus-immediate-debut sensitivity with counts and no claims about causes, and less repeated methodology before player outcomes.

### NBA reporter and historian

**44/50 basketball + 35/50 reader experience = 79/100.** 1280 × 720. Used WAR/LEBRON, pick 1, End to 60, Players, joint examples, Annual selection and ceiling, model-method and contract-source disclosures.

> Jokić produced 26.1 WAR in three NBA seasons within the four-year window. At the same pick, Jarvis Varnado’s 0.43 WAR was close to the 0.47 median, and Tre Jones’s 8.39 WAR was near the 90th percentile. Putting those three players beside the opening chart would give fans an immediate feel for a typical outcome, a strong outcome and an exceptional one.

> At pick 1 and a $5.31 million ceiling, it returned 36-year-old Nikola Vucevic at 3.48 WAR against 3.67 annualized pick WAR. The page correctly disclosed that even the rookie-scale minimum was $9.83 million.

The reviewer found the salary calculation defensible but disproportionately prominent. Requested a plain-English definition at the opener, selectable player names on individual outcomes, an explicit WAR-only label on examples reached from LEBRON, optional comp details, and a versioned calculation extract if permitted.

### Player-development coach

**43/50 basketball + 36/50 reader experience = 79/100.** 390 × 844. Switched to LEBRON, moved 41→42, followed Players, changed example mode to joint, expanded returning-player data, and changed the salary ceiling to $5,307,502. At pick 42 the joint example flagged a 1.07-WAR mismatch, and the annual display compared 0.44 fitted annualized WAR to Ben Sheppard's 0.40.

> Only 143 of the 271 second-rounders rated in year one were rated again in year four. I’d bring those denominators forward, alongside the 56 delayed debuts and 91 players who never appeared during the window.

> After I switched to pick 42 and LEBRON, the first example still described Jokić at pick 41 in WAR. The initial screen ended mid-chart, before its legend and result.

Requested a selected-pick readout and legend first, the fixed case later, and horizontal-scroll affordance for expanded tables. The minutes threshold and elapsed clock are informative without identifying injury, coaching decisions or planned overseas development.

### Handoff

This round averaged 80.4, below round 4’s 87.2. The reviewers changed between rounds, so the difference does not isolate the effect of the edits. Brain and Implementations received all five scores. The most consistent requests were an immediately legible finding, named player outcomes at the point of use, participation alongside conditional rates, and a simpler path from selected slot to historical players. The annual production comparison is arithmetically transparent but should communicate ambiguity and remain secondary to the draft analysis. The low-count adjacent intervals and same-player correlation contrast were flagged for statistical follow-up. Earlier scores are preserved. The 98/100 acceptance condition remains unmet.

## Round 6 • November 4, 2026

Five fresh basketball reviewers independently used the built page on port 4337. Verified portfolio HEAD `2b03d558196b8928f3cce813d5415c641451a109`; returned HTML SHA-256 `fad46047c518a1f6b4441b2cb1a8e7c693286b920f92e662f56f48cb3f84822f`. No previous scores, target or implementation guidance were supplied.

| Reviewer | Basketball / 50 | Reader experience / 50 | Total / 100 |
| --- | ---: | ---: | ---: |
| Basketball operations strategist | 44 | 38 | 82 |
| Basketball statistician | 44 | 39 | 83 |
| NBA scout | 42 | 39 | 81 |
| NBA reporter and historian | 45 | 34 | 79 |
| Player-development coach | 45 | 40 | 85 |
| **Round mean** | **44.0** | **38.0** | **82.0** |

### Basketball operations strategist

**44/50 basketball + 38/50 reader experience = 82/100.** 1280 × 720. Tested pick 41 outcomes and evidence, held-out bands, example modes and sections, pick 1 LEBRON, pick 59 actual players, Case 41, and the $11m/$5,307,502 salary ceilings.

> At pick 41, the fit is **1.86 WAR**, the historical median is **0.47**, and Nikola Jokić produced **26.09**. The held-out second-round prediction error was **2.49 WAR**, larger than the band’s predicted mean of **1.60**. That context takes two disclosures to reach.

> At pick 59, Chinemelu Elonu appears in two separate cards because both percentile targets are zero. One card explaining the tie would communicate the frequency of zero production more clearly.

The lower ceiling reduced eligibility 134→67 and changed the pick-41 comparison from Royce O’Neale to Svi Mykhailiuk. At pick 1, Vucevic and Ware both displayed 3.48 WAR but differences rounded to −0.19 and −0.20. Suggested explaining the rounding, emphasizing the incumbent-only budget, and giving the chart greater visual weight relative to controls.

### Basketball statistician

**44/50 basketball + 39/50 reader experience = 83/100.** 1280 × 720. Opened pick-41 model comparisons, class and band errors, methodology, career data and annual matches. Changed to pick 60 LEBRON, inspected seven rated outcomes and used Home to select pick 1.

> The pooled LEBRON model underestimated held-out top-five picks by 0.78 points per 100 possessions across 15 players. For top-five WAR, the average error was just −0.12 wins, while individual prediction RMSE was 7.58 wins.

> Changing metrics closed the evidence and validation panels I had opened, making comparison harder.

Praised the same-player association comparison with class-resampled interval, the three-class test and the refit distinction. Requested cohort years, “among rated players” in the first finding, and an early readout of group calibration versus individual uncertainty. Public summaries alone cannot reconstruct all player-season inputs.

### NBA scout

**42/50 basketball + 39/50 reader experience = 81/100.** 1280 × 720. Opened player outcomes, selected Jokić (26.09 WAR, 6,214 minutes, delayed debut), changed both pick and measure, tested Case 41, joint examples, annual comparisons, paired returners, debut sensitivities and equations.

> The 735-player paired comparison and 143/271 second-round returner denominator earn real credit.

> Annual '0.47 WAR per season' at #41 is fitted 1.86/4, not year-one role, and headlined 3.81/0.47 mean/median make salary-filtered near matches particularly easy to oversell; show actual year-one minutes/participation or annual WAR band next to the named players, label the figure an annualized average.

The scout requested a debut-aligned sensitivity with full follow-up or an early statement that the four-year clock does not answer that question. The 83 delayed entrants cannot be classified by reason from these data. Suggested an explicit Jokić/WAR label for Case 41, scope and opportunity in the opening, less tightly packed links and more legible near-zero outcomes.

### NBA reporter and historian

**45/50 basketball + 34/50 reader experience = 79/100.** Fresh 1280 × 720 desktop browser. Opened evidence, career, methods, annual references and player inspection; changed pick and metric and tested pointer versus keyboard activation on the actual-player plot.

> At Pick 1 → LEBRON, clicking the point labeled “Inspect Ben Simmons, draft 2016, 1.91 LEBRON rate” selected Zion Williamson, 2.22, twice. Pressing Enter on the same point correctly selected Simmons.

> At No. 41, 0.47 is both the observed **four-year median** and the **annualized fitted mean** used for current-player matches.

Praised the named player story and separation of the 735-player rate population. Requested “estimated wins above replacement,” all-team production and 2009–2022 scope in the opening, more room for the actual player inspector, larger navigation targets and a descriptive Case 41 label.

### Player-development coach

**45/50 basketball + 40/50 reader experience = 85/100.** 390 × 844. Tested pick 41 WAR, Career, Annual matches and Players, changed the project pick to 60, switched to LEBRON and opened the delayed-debut sensitivity.

> At 60 the page separated 7/13 rated from six no appearances; actual player cards showed Robert Dozier at zero minutes and unavailable LEBRON.

> At pick 60 LEBRON a training-only top-five test-error sentence precedes selected-pick result and chart extends below first screen; move diagnostic under Validation and lead with '7 of 13 played and were rated.'

Valued the 121/418 single-season versus 169/418 four-season minutes outcomes, 143/271 paired returners and explicit statement that the causes of 83 delayed debuts are unknown. Requested incumbent minutes/rate beside the WAR match, larger touch targets and descriptive navigation such as “Minutes & development.” The opportunity table fit the phone width.

### Handoff

Round 6 averaged 82.0/100. All five scores went to Brain and Implementations. The priority defect is pointer activation of the wrong player when markers overlap. Other actionable findings concern context-sensitive held-out errors, preserving disclosures through measure changes, duplicate percentile cards, opening cohort/metric scope, section-link size and distinguishing four-year totals from annualized figures. The acceptance threshold remains open; the individual scores above are unchanged.

## Round 7 • November 4, 2026

Five new blind basketball reviewers used the built site independently. Portfolio HEAD `7665181f5e22e1dc6f6ea7cc834444e11932553a`; returned HTML SHA-256 `f05eaf987883232e368c10cb3d4e9eec2429ab2e81ddccf9bb1f30947425fc35`. The scorecard remained 50 points per dimension. Reviewers received no previous scores, target or instructions on how to operate the site.

| Reviewer | Basketball / 50 | Reader experience / 50 | Total / 100 |
| --- | ---: | ---: | ---: |
| Basketball operations strategist | 46 | 43 | 89 |
| Basketball statistician | 45 | 41 | 86 |
| Scouting director | 45 | 41 | 86 |
| NBA reporter and historian | 46 | 39 | 85 |
| Player-development coach | 46 | 40 | 86 |
| **Round mean** | **45.6** | **40.8** | **86.4** |

### Basketball operations strategist

**46/50 basketball + 43/50 reader experience = 89/100.** Fresh 1280 × 720 desktop tab. Used all five sections, selected 41→14→58, switched to LEBRON, tried both example modes and selected Jokić’s plotted point. Verified 26.09 WAR, 6,214 minutes and year-two debut. Pick 14's annual benchmark was 5.57/4 = 1.39 WAR.

> On Careers, selecting pick 58 after pick 14 left the entire result unchanged. Highlighting the relevant pick band would give that control a visible purpose.

> On Overview, clicking Jokić after expanding prediction error scrolled the chart out of view and placed his details in a narrow right column beside mostly empty space.

Suggested keeping the chosen player and chart together, moving longer disclosures below. The first 720 pixels ended before the chart axis and legend. The incumbent ceiling screens existing contract cap hits; it does not establish that another team could acquire those players for that price. Counted this as a limitation of decision use, not a data defect.

### Basketball statistician

**45/50 basketball + 41/50 reader experience = 86/100.** 1280 × 720. Used the five sections, switched WAR→LEBRON, selected 41→1→60 with End, opened models, coverage and glossary, compared annual matches and tested Careers at two picks.

> The selected LEBRON model predicts the same rate at every slot, yet it underpredicted held-out top-five picks by **0.78 points per 100 possessions** across 15 players.

> Switching the shared selector from pick 60 to pick 1 left the opening second-round statistic and every table unchanged.

Praised the 735-player correlation comparison, player versus mean uncertainty, honest unresolved/no-appearance treatment, and retrospective validation. Requested the early-pick calibration beside the flat rate plot, more of the plot visible initially, and explicit units for the two 0.47 figures at pick 41. The public materials provide limited means for independently reproducing all calculations.

### Scouting director

**45/50 basketball + 41/50 reader experience = 86/100.** 1280 × 720. Visited all five sections, opened the actual pick-41 outcomes and selected Jokić. At 52, Micić showed zero in-window NBA minutes and no rate. Tested changed slots on Careers and a refresh on Players.

> Switching from pick 52 to pick 2 on Careers left the section unchanged, still leading with second-round outcomes.

> On Players, refreshing the pick-2 view restored pick 41. Including the pick in the URL would let a scout share the case they actually reviewed.

Suggested showing when production arrives across actual post-draft years alongside the annualized average. Praised distinguishing Jokić's maximum from Tre Jones's 90th-percentile example, participation from performance, and returning players from a changing rated population.

### NBA reporter and historian

**46/50 basketball + 39/50 reader experience = 85/100.** 1280 × 720. Visited player examples, picked 3, opened its player history and reloaded. Inspected the annual comparator and pick-41 case, including Varnado, Tre Jones and Jokić.

> I chose pick 3, opened Players, and found Luka Dončić’s 2018 row at 33.55 WAR. Reloading kept me on Players but silently returned me to pick 41. A reporter sharing that link would send readers to the wrong example.

The same-735-player comparison supported the headline. Praised the all-team and shortened-season caveats. Asked for a more compact header and chart controls, and optional sourced draft-rights context for featured players when interpreting team decisions.

### Player-development coach

**46/50 basketball + 40/50 reader experience = 86/100.** 390 × 844. Visited all five sections, changed WAR to LEBRON and 41→57, expanded outcomes, errors and cohort checks, viewed the paired and delayed-debut evidence, and switched example modes.

> At pick 57, nine of 14 selections recorded no NBA minutes in the four-year window. They count toward the WAR results, while the median LEBRON of −1.33 applies to the five rated players.

> The table has 799 pixels of content in a 342-pixel window. I had to scroll sideways to reach debut status and annual minutes, which moved the player’s name offscreen.

Suggested sticky player names or a stacked four-season record and swipe cue. Also requested year-one production context for the annual benchmark and a smaller opening header or a prominent selected-pick median/rated count on phones. No numerical contradiction found in the examples tested.

### Handoff

The panel averaged 86.4/100. Brain and Implementations received each score and the findings. Three reviewers changed picks on Careers without a visible response. Two independently reproduced loss of the selected pick on refresh in Players. Additional actionable issues were the mobile roster losing the player identity during horizontal scrolling, and the selected player scrolling away from the chart on desktop. The first viewport, early-pick model calibration and annualized versus rookie-year production also remained recurring concerns. The 98/100 target has not been reached.

## Round 8 • November 4, 2026

Five fresh blind reviewers received the isolated port 4338 URL and the same two-part scorecard. The preview initially refused connections. The build owner restarted it; no reviewer graded the unavailable page. The served report matched the snapshot manifest for portfolio revision `00a77ce7470dc0546eb345d9784d423e57c2bc91`. HTML SHA-256 `5850083fefb0d2639b3b4d05c904053313e9bf3f51f5c8ea2969d0cc45dca222`; manifest SHA-256 `c2467630cb0f3c4548c450df479deee2566832b8069600add78eab2081edf913`. No prior findings, scores, target or hints about site operation were shared.

| Reviewer | Basketball / 50 | Reader experience / 50 | Total / 100 |
| --- | ---: | ---: | ---: |
| Basketball operations strategist | 45 | 42 | 87 |
| Basketball statistician | 46 | 44 | 90 |
| NBA scout | 45 | 43 | 88 |
| NBA reporter and historian | 46 | 41 | 87 |
| Player-development coach | 46 | 41 | 87 |
| **Round mean** | **45.6** | **42.2** | **87.8** |

### Basketball operations strategist

**45/50 basketball + 42/50 reader experience = 87/100.** 1280 × 720. Inspected pick 41 on Overview, expanded uncertainty and the paired correlation evidence, checked the salary ceiling at pick 30 and advanced to 31, and read the Careers opportunity and returner tables.

> Moving from pick 30 to 31 preserved my $5.31 million ceiling and correctly changed the rookie-scale explanation. At pick 31, however, the first match showed a gap of **−0.00 WAR**.

The 0.71 annualized target at pick 31 returned Sidy Cissoko. Requested a near-tie group or “within 0.01 WAR,” plus historical outcome spread beside ranked matches. Cited second-round individual RMSE 2.49 versus pick 41's fitted-mean interval of 1.59–2.15 as a useful visible contrast. Requested less whitespace between Overview controls, legend and readout.

### Basketball statistician

**46/50 basketball + 44/50 reader experience = 90/100.** 1280 × 720. Used every section, opened the WAR validation and uncertainty, selected pick 1 LEBRON, activated Bennett's chart point, switched pick-41 historical modes, tested the low incumbent ceiling at pick 1 and compared paired cohorts.

> Clicking Anthony Bennett’s point opened his actual −1.73 rate, 0.67 WAR and 1,905 minutes. At pick 41, Players reported Tre Jones for the 90th percentile in same-slot mode, versus Wendell Carter Jr. in joint mode with +1.41 WAR mismatch.

Praised the paired 735-player comparison and the visible top-five calibration miss. At 1280 × 720 the legend reached the bottom edge and uncertainty detail was below it. Activating a player scrolled the tab to the focused dropdown and moved most of the chart out of view. Requested a selected-player/value readout beside the plot, “four-year average annual WAR” in the annual heading, and reproducible public summaries or pseudocode within source permissions. The three-class retrospective test does not establish draft-night forecasting performance.

### NBA scout

**45/50 basketball + 43/50 reader experience = 88/100.** 1280 × 720. Inspected all 14 pick-3 draftees, read Careers and paired returners, switched to LEBRON and used End to reach pick 60, checked joint profiles and annual matches.

> Joel Embiid recorded 0, 0, 786, and 1,912 minutes, finishing with 9.63 WAR and a +3.08 LEBRON rate. Luka Dončić debuted in year one and accumulated 33.55 WAR in 8,928 minutes.

> The headline gave median example Kostas Antetokounmpo’s −0.70 rate, but I had to open the player detail to learn it came from just 87 minutes.

Requested minutes on named rate examples, “First four years” in place of “Careers,” a pre-rounding note for joint-profile gaps and a debut-aligned sensitivity if pursuing performance after arrival. Observed C.J. Wilcox at 0.12 against a displayed 0.12 with a −0.01 gap. The source-precision result can be valid even though the rounded presentation appears inconsistent.

### NBA reporter and historian

**46/50 basketball + 41/50 reader experience = 87/100.** 1280 × 720. Visited all the sections, inspected all 14 actual selections at pick 13, clicked Isaiah Thomas at pick 60 LEBRON and changed the incumbent ceiling at pick 13. The ceiling reduced eligibility from 134 to 67 and correctly changed the rookie-scale comparison from full coverage to partial coverage.

> At pick 13, I could see why Ed Davis’s 5,723 minutes counted while his WAR remained unavailable.

> A fan encountering Devin Booker’s positive WAR and negative LEBRON should immediately understand how both can be true.

Suggested defining the league-average and replacement baselines near first use, qualifying “deliver more wins,” labeling Jokić's dot and noting his roughly one-half share of the No. 41 total. The legend reached the bottom of the initial viewport. Requested a selected-player result beside the point. The data support all-team production, not draft-night rights or franchise-specific attribution.

### Player-development coach

**46/50 basketball + 41/50 reader experience = 87/100.** 390 × 844. Went to Players at pick 27 and opened 14 actual selections, switched to pick 60 LEBRON and used chart Home, inspected Careers and paired returners, then tried the annual matches.

> Pick 27 → Players → All 14 displayed Bogdan Bogdanović’s debut in year 4, 2,175 minutes, 1.21 WAR versus Rudy Gobert’s 7,268 minutes and 25.62 WAR; DeMarre Carroll’s 2,304 minutes remained explicitly unresolved.

> The mobile controls and tables worked. The chart packed 60 slots into 294 pixels, leaving under five pixels between adjacent picks.

Requested a more prominent accessible player chooser, compact paired-correlation text with detail expandable, and a delayed-debut example alongside the opportunity counts. The returned top-five warning was appropriate at pick 1. The coach asked for the annual target's averaging horizon in the section heading and noted limits on attributing a debut delay to a particular cause.

### Handoff

The round mean was 87.8/100. All five reviewers tested the restored, hash-verified snapshot. Brain and Implementations received the individual scores and priority findings: remove negative-zero gaps, explain pre-rounding in joint profiles, show minutes beside rate examples, and keep a chart selection and its named details visible together. Repeated editorial requests included the difference between league-average and replacement baselines, and clearer units for the annualized pick versus one-season incumbent comparison. The 98/100 acceptance condition remains unmet.

## Round 9 • November 4, 2026

Five fresh blind reviewers independently operated the frozen port 4339 build. Portfolio revision `8b6cd7673c7e0689374d1321bc6c12b78ced0b5f`. Served HTML matched the snapshot manifest entry exactly: SHA-256 `97ff385c6d5a6c40c813d224f821773254c1390df2a2e740a3bfd96c77fcf6b3`; manifest SHA-256 `47d2ac249dae456457ccf008fa73aada2774bfa13e0dff2c1258e68f1658c91f`. The panel received no prior scores, acceptance target or implementation coaching.

| Reviewer | Basketball / 50 | Reader experience / 50 | Total / 100 |
| --- | ---: | ---: | ---: |
| Basketball operations strategist | 43 | 41 | 84 |
| Basketball statistician | 46 | 43 | 89 |
| NBA scout | 43 | 40 | 83 |
| NBA reporter and historian | 44 | 38 | 82 |
| Player-development coach | 45 | 41 | 86 |
| **Round mean** | **44.2** | **40.6** | **84.8** |

### Basketball operations strategist

**43/50 basketball + 41/50 reader experience = 84/100.** Fresh 1280 × 720 desktop tab. Used all five sections, picked 30, advanced to 31, changed the salary ceiling, tried both example modes and pick 60 LEBRON, and expanded evidence, error and cost disclosures.

> Pick 30’s cap change narrowed eligible pool 134→67 and changed Coulibaly to Sensabaugh, keeping Caldwell-Pope/Cissoko. Crossing to 31 removed the fixed rookie scale.

Praised the observed/fitted/median/maximum distinctions at 41 and the rated denominator at 60. Requested more context for the incumbent references: annualized four-year WAR and one previous veteran season answer a narrower question than next-year production or four years of control. Suggested observed year-one contribution or a reference band, player minutes/role, and less prominent thousandth-of-a-win rankings. Put the chart key and units earlier and show selected-band minutes/debut percentages near the opening. No hard interaction failure observed.

### Basketball statistician

**46/50 basketball + 43/50 reader experience = 89/100.** 1280 × 720. Used all five sections, changed WAR/41 to LEBRON/1, opened uncertainty, models, equations and debut checks, and tried both example modes.

> The clearest interface fix is the **“Compare models and all held-out errors”** button. It opened the pick-band error table while leaving the model comparison collapsed.

Cited the same-player paired difference of −0.325 [−0.36, −0.29], held-out WAR RMSE 4.60 versus 5.55, and the flat rate model’s top-five underprediction of 0.78. Asked for a clearer plot key on initial desktop view and an explanation of the overlapping dimensions in joint matching near the examples. The retrospective, three-class test was properly disclosed; a maturity-gated rolling test would be a separate requirement for draft-night forecasting.

### NBA scout

**43/50 basketball + 40/50 reader experience = 83/100.** 1280 × 720. Used every section, both measures, the slot dropdown and chart End key, and opened prediction error, validation, evidence and delayed-debut details. At 60 the rate view showed seven of 13 rated and six nonparticipants; Careers distinguished a 1,000-minute season from cumulative minutes.

> On the Players page at 60, the entire first 720px ended at the long explanation, before even one named player. Put the 3 names/targets before the matching-method paragraph and reduce vertical space.

Requested clearer adjacent labels for observed +0.93 versus pooled −0.90 at pick 1, exposure beside Hauser/Black/Podziemski in the annual comparisons, and a more immediate chart axis/key. The controls worked and the transparent four-season scope was a strength.

### NBA reporter and historian

**44/50 basketball + 38/50 reader experience = 82/100.** 1280 × 720. Opened all five sections, selected Jokić, inspected all 14 pick-41 selections, changed incumbent budget, visited other sections and reloaded Overview, then compared pick 1 rates and players.

> Selected Jokić survived switching sections but reloading the same URL silently switched back to Varnado. Include a player id in shared URLs.

> Williamson rated higher per possession (+2.22 versus +0.57), while Banchero played many more minutes (9,313 versus 3,650) and accumulated more WAR (17.70 versus 10.81).

Suggested moving that comparison into the story and explicitly naming the single −0.90 LEBRON benchmark shared by all rated slots. Requested an earlier legend, fewer unnecessary decimals, and exposure/role information for annual references. The $11m→$5,307,502 switch reduced the pool from 134 to 67.

### Player-development coach

**45/50 basketball + 41/50 reader experience = 86/100.** 390 × 844. Selected Jokić at 41, switched from WAR to LEBRON, tapped pick 20 to select Josh Okogie, then expanded Players → All 14 → Jokić → Four actual years. Visited Careers, paired returners and Methods.

> His season detail showed 0, 1,733, 2,038 and 2,443 minutes. That makes the draft-year clock clear for a delayed debut.

> Switching to Players showed three different percentile examples. Finding him took two more disclosures.

Requested a direct selected-player timeline link, games/MPG beside minutes, and seasonal WAR/rate where supported. At phone width, 60 slots occupied about 290 pixels, chart interaction selected pick 20 correctly, and a closed player option truncated the unit after “6214.” Suggested a clearer selected marker and fully readable readout.

### Handoff

The panel averaged 84.8/100. Brain and Implementations received all five scores and concrete findings, including the model comparison disclosure mismatch, player identity lost on reload, and the missing direct path from the selected player to their actual four seasons. Readers also requested earlier named results, an unambiguous pooled rate label, and exposure beside annual WAR references. Round scores remain unadjusted. The 98/100 target is still open.

## Round 10 • November 4, 2026

Five fresh blind basketball reviewers operated the rendered report on port 4340. Frozen portfolio revision `f82cdcb61df86918b555287ea111447c72e3815d`. The served page matched its manifest entry: HTML SHA-256 `2900ff5b8466ac236b5361852b72a4c737674789e93f0a2ac52561709d6ea8bc`; manifest SHA-256 `42fe29b53120fbfd5e1e9e7e8f042d5e3acc52449b7d68874b45ca0d68550b23`. No target, past scores, or operating instructions were disclosed.

| Reviewer | Basketball / 50 | Reader experience / 50 | Total / 100 |
| --- | ---: | ---: | ---: |
| Basketball operations strategist | 43 | 41 | 84 |
| Basketball statistician | 45 | 42 | 87 |
| NBA scout | 44 | 40 | 84 |
| NBA reporter and historian | 45 | 41 | 86 |
| Player-development coach | 45 | 42 | 87 |
| **Round mean** | **44.4** | **41.2** | **85.6** |

### Basketball operations strategist

**43/50 basketball + 41/50 reader experience = 84/100.** 1280 × 720. Used all five views. Selected Jokić at pick 41, opened his four-year record, inspected pick 1 LEBRON and its evidence, selected the low ceiling at pick 1, and compared the two 1,000-minute thresholds on Careers.

> At pick 1 and a $5.31 million ceiling, Nikola Vučević and Kel’el Ware both displayed 3.48 WAR, yet appeared first and second based on a 0.003 WAR difference in their gaps.

> At desktop size, the Annual WAR opening screen ended with “Change project pick,” directly below an existing pick selector. The salary ceiling and all results fell below the fold.

Praised the 735-player correlation test and class-held-out error. Requested the headline evidence on arrival, visually equal treatment for near matches, clearer scope around acquisition price/role/control, observed by-year production timing, and results before long explanatory copy.

### Basketball statistician

**45/50 basketball + 42/50 reader experience = 87/100.** 1280 × 720. Opened all five sections, both held-out tables and candidate-model comparison, switched to pick 60 LEBRON, inspected its selected player's detailed record and changed incumbent ceiling.

> Pick 60 → LEBRON → *Open this player’s four-year record* showed Kostas Antetokounmpo at 0.09 WAR and −0.70 LEBRON over 87 minutes. His four season rows showed 11, 20, 56 and 0 minutes.

Requested annual WAR, rate and possession weights to make a worked example auditable, within publication rights. The top-five held-out rate miss was −0.78 across 15 players; expose it beside the flat benchmark for early picks. The 735-player correlation contrast and WAR holdout RMSE 4.60 against 5.55 were strengths. Requested coarser annual matching or unordered examples and a chart key/evidence visible in the opening viewport. A prospective draft-night evaluation would be a different study.

### NBA scout

**44/50 basketball + 40/50 reader experience = 84/100.** 1280 × 720. Opened the Jokić timeline, selected Micić at pick 52, moved to Overview LEBRON, checked playing-time outcomes, debut sensitivity and the annual reference at pick 52. Independently read zero appearances and an undefined rate as applying to the four-season window.

> The clearest defect appeared after selecting Micić at pick 52 and switching Overview to LEBRON. His name disappeared, the selector reverted to “Choose a player and value,” and the link still offered to open “this player’s” record.

Suggested keeping the name and explaining the missing rate, adding low-minute context beside individual ratings (Vince Edwards had 16 minutes), and noting shortened schedules near the 1,000-minute threshold. Requested optional cross-slot player search and annual measurements alongside annual minutes where feasible.

### NBA reporter and historian

**45/50 basketball + 41/50 reader experience = 86/100.** 1280 × 720. Tested all five views, expanded Jokić’s record and all-14 roster, compared both model tables, changed the reference cap and checked pick 60’s nonparticipants.

> Pick 41’s observed four-season median and fitted annual WAR round to the same number. Put “1.86 fitted WAR over four seasons ÷ 4” directly in the Annual WAR heading.

> Say “up to 14 selections per slot.” The pick-60 view itself shows 13 selections, of whom seven had a measured rate.

Also requested measured annual WAR and rate in the player record, and the top-five held-out miss/sample size beside the rate benchmark. At pick 60 Dozier was shown with zero WAR and an undefined rate. The cap ceiling correctly changed 134 eligible incumbents to 67.

### Player-development coach

**45/50 basketball + 42/50 reader experience = 87/100.** 390 × 844. Tested all five sections, reset, measure/pick/player selectors, two chart marks, both example modes and the lower incumbent ceiling. Selecting Jokić and opening his four-year record worked; pick 60 showed 7/13 rated. The paired second-round change used 143/271 returning players.

> At pick 60, the joint 90th-percentile example names Jeff Withey despite his 3.640 WAR against a 1.691 target. The warning describes the gap clearly. “No close joint match” would better reflect the result.

> Tapping Jokić’s isolated mark selected him. Tapping Jamaal Franklin’s mark returned a message directing me to the player selector because several outcomes overlapped. Offering the nearby names at the point of contact would save a second search.

Requested annual rate/WAR alongside the minutes timeline, minutes/rate for the veteran comparators, and a more conspicuous selected-player marker. Careers tables fit the phone width; the 67-player low-budget pool produced Raynaud, Collier and Sheppard for the pick-60 annual target.

### Handoff

Round 10 averaged 85.6/100. Brain and Implementations received the five individual scores and test cases, including the selected player losing their name when the rate is missing, the 14-class wording, ambiguous stacked-point interaction, indistinguishable annual-reference ranks, lack of annual contribution detail in the four-season player record, and model/coverage facts hidden by multiple disclosures. Earlier grades remain unchanged. The 98/100 acceptance condition remains unmet.

## Round 11 • November 4, 2026

Five scoring basketball reviewers received the port 4341 URL and common scorecard without prior scores, target or coaching. Before commissioning the panel, Review checked all 2,573 snapshot files against the manifest and confirmed the served report matched its entry. Portfolio revision `acec1b63158d5227d0458af34b56508c263952f0`; HTML SHA-256 `d6f5eca729fd30dba150476d2ce0c6bb0f5a1ec492cbfd544484420f5fd1eae6`; manifest SHA-256 `ae573695fa947ed507f22c0a50db821707280362e6d5982fa243c64917a7a5fc`.

One additional fresh statistician could not open a rendered browser tab and explicitly assigned no grade. A fresh replacement statistician used the same frozen page and rubric. The unavailable-browser attempt is excluded; all five submitted scores are preserved below.

| Reviewer | Basketball / 50 | Reader experience / 50 | Total / 100 |
| --- | ---: | ---: | ---: |
| Basketball operations director | 47 | 44 | 91 |
| Basketball statistician | 46 | 45 | 91 |
| NBA scout | 46 | 43 | 89 |
| NBA reporter and historian | 43 | 40 | 83 |
| Player-development coach | 44 | 41 | 85 |
| **Round mean** | **45.2** | **42.6** | **87.8** |

### Basketball operations director

**47/50 basketball + 44/50 reader experience = 91/100.** 1280 × 720. Used all five sections, both measures, picks 41, 1 and 13, low/median cap ceilings, contract disclosures and the actual-player record. Ed Davis at pick 13 retained 5,723 minutes while his 1,631-minute unresolved season correctly prevented a four-year impact estimate.

> At pick 1, a $5.31 million ceiling returned three veterans near the 3.67 annual WAR target. I had to expand the assumptions to discover that the displayed rookie range starts at $9.83 million.

Requested rookie-scale context and contract term beside the incumbent examples, role/workload information, and season WAR/rate/weighting alongside the player's actual season rows if publishable. The opening x-axis, legend and common-sample evidence fell below the fold despite unused space to the right. The page measures all-team historical contributions and cannot establish a trade price.

### Basketball statistician

**46/50 basketball + 45/50 reader experience = 91/100.** Fresh 1280 × 720 in-app tab. Used all five views; switched WAR to LEBRON; selected pick 60 and Dozier (zero minutes, undefined rate); used Home to select pick 1; opened John Wall’s record (19.83 WAR, 0.76 rate and 9,574 minutes). Visited the error, methods, career, annual and contract disclosures. Inspected pick 41’s fitted-mean interval (1.59–2.15) and individual second-round held-out RMSE (2.49, n=88).

> Pick 1’s prediction-error detail calls −0.95 to −0.84 the 'selected pick’s final fitted-mean 95% interval' although it is the pooled interval shared by every rated pick.

The claim is ambiguous for an intercept-only fit. Name the pooled population beside both the benchmark and its interval and contrast with the observed slot mean: at pick 1, +0.93 observed versus −0.90 pooled. The reviewer also requested annual measured WAR/rate in player records, an earlier chart key and population comparison, and more direct access to the candidate-model table. Praised the retrospective scope, class-level resampling, zero-versus-undefined distinction and paired-returner analysis.

### NBA scout

**46/50 basketball + 43/50 reader experience = 89/100.** 1280 × 720. Used all five views, both measures, pick/player selectors, named-player link and delayed-debut disclosure. Checked Jokić's one waiting season, Embiid's two, the single-season versus cumulative minutes thresholds, and annual references for pick 41.

> The current table gives minutes, games and rating status, so a scout can see when a player earned playing time but cannot tell whether his estimated impact per possession improved.

Requested annual WAR/rate, weights and a player selector nearer the name. The flat rate benchmark at pick 3 was −0.90 against +0.63 observed; keep the top-five test warning and avoid implying a distinct lottery-pick forecast. Annual comparators O'Neale, Christie and Mykhailiuk had similar totals but no immediate workload or role explanation.

### NBA reporter and historian

**43/50 basketball + 40/50 reader experience = 83/100.** 1280 × 720. Selected a player on Overview, opened his four-year record, switched picks and measures, tried Annual WAR, salary assumptions, Careers and Methods. Verified Jokić's zero-minute year followed by 80/73/75 games and Embiid's two zero-minute seasons followed by 31/63 games.

> 'deliver more wins' can read like actual team wins, though metric estimates WAR for any team; qualify the headline.

Suggested a compact Jokić/Varnado story and link near the chart title, early-pick calibration near the opening, sourced exposure and team/role by incumbent, and player-name lookup. The historical record shows season games/minutes/status but does not expose the impact estimates from which the four-year result is assembled.

### Player-development coach

**44/50 basketball + 41/50 reader experience = 85/100.** 390 × 844. Chose Jokić at pick 41 and Embiid at pick 3, opened named records, used ArrowRight on the chart and inspected Careers, Methods and annual matches. ArrowRight moved 3→4 and changed observed mean rate +0.63→−0.65. Jokić's record had 0/1,733/2,038/2,443 minutes; Embiid had two zero-minute seasons, followed by 786 and 1,912 minutes. The 652 immediate versus 83 delayed debuts disclosure avoided attributing causes to the delay.

> In Careers, changing from pick 41 to pick 3 updated the selected-band summary, but the next paragraph still illustrated second-round outcomes. Matching that example to the selected band would make the comparison easier to follow.

Reported roughly 5 CSS pixels per slot, an approximately 8 × 13 pixel marked point, and breaking season labels in the mobile record table. Requested a nearer precise player selector, nowrap season labels, and annual measured impact or at least minutes per game alongside yearly minutes.

### Consolidated handoff for Brain

Round 11 averaged 87.8/100. All five scoring reviewers asked for a way to trace four-year impact into individual seasons. If the project can publish those provider fields, put annual WAR, rate and the relevant weighting denominator beside minutes/games; keep nonappearance distinct from missing ratings. Otherwise show a permitted worked example or say which components cannot be displayed. Minutes per game from observed minutes and games is an available exposure measure, but it does not explain the impact estimate itself.

Clarify “estimated wins above replacement” in the opening and make the shared benchmark/interval unmistakable in the LEBRON view. Place first-round rookie salary range and its relation to the ceiling beside veteran results. Give the selected player, chart legend and numerical finding priority over introductions and nested disclosures. On Careers make both the lead and example follow the selected band, or label the fixed second-round example. These are suggestions from readers; the panel did not independently revalidate provider data or market prices. The 98/100 acceptance condition remains unmet.

## Round 12 • November 4, 2026

Five fresh blind reviewers tested the rendered site on port 4342. The served HTML matched the manifest for portfolio revision `2a5957d7d1f730dbe58842ddfa765af6ca56128d`: page SHA-256 `4004b4e6ad2c4f0f2315eda39e7a2e65d90f474a18c3cbfcc5c5147f5b932ca6`, manifest SHA-256 `f36dc27d4d153ff73eb096d82c1a9c1b36cf641d3fc9d3127bbb0f5669a079a8`. No prior scores, target or implementation coaching were shared.

| Reviewer | Basketball / 50 | Reader experience / 50 | Total / 100 | Interaction and finding |
| --- | ---: | ---: | ---: | --- |
| Basketball operations strategist | 45 | 42 | 87 | 1280 × 800. Opened Jarvis Varnado's record and verified his first two seasons had no minutes. At pick 41, both the observed four-year median and fitted annual target display 0.47. Keep their time units attached wherever either figure appears. |
| Basketball statistician | 46 | 41 | 87 | 1280 × 720. Opened Validation → Model comparison; held-out RMSE was 4.60 versus 5.55 four-year WAR. Three retrospective test classes limit a draft-night interpretation. Model evidence required two disclosure clicks; chart axis and legend were below the fold. |
| NBA scout | 44 | 40 | 84 | 1280 × 720. Opened Jokić's record and switched to E.J. Liddell. Jokić's three playing seasons accounted for all 26.09 WAR; Liddell's rows gave minutes, games and rating status only. The two Jokić tables pushed the player switcher below the viewport. |
| NBA reporter and historian | 45 | 39 | 84 | 1280 × 720. Inspected Jokić's waiting year and three measured seasons. His share of pick 41's WAR (49%) made the outlier story concrete. Jokić alone had the worked season arithmetic; the default selected Varnado and left the legend and player control below the first screen. |
| Player-development coach | 45 | 43 | 88 | 390 × 844. Traced Jokić's 4.06 possession-weighted rate, then switched to Jarred Vanderbilt. Vanderbilt's 46-minute and 1,880-minute seasons both said “Rated,” obscuring performance versus opportunity. Touch controls worked, but season labels wrapped and little of the chart was visible initially. |
| **Round mean** | **45.0** | **41.0** | **86.0** | Five hands-on scores. |

**Handoff.** The Jokić worked example answers the prior auditability request for one player. Label that coverage explicitly in other players' records or extend the annual impact detail where permitted. Move the selected-player control and chart key before the long tables/disclosures and keep the year labels intact on phones. Label the two pick-41 figures by period, with the annual target's arithmetic: 1.86 fitted four-year WAR divided by four. The 98/100 target remains open.

## Round 13 • November 4, 2026

Five fresh blind reviewers operated the rendered page on port 4343. The page hash matched the frozen manifest for portfolio revision `8e51881306a7a91f8dda44f3121434adcd462574`. HTML SHA-256 `638ca6ab318f1af1881024d8583b0bdb87dfeb34d03d5c98ede012bef01e3598`; manifest SHA-256 `cd90364f1964c2a9d241e839bb2dfcf8a73c2ef1f331063d4d77937a59c33e4e`. No prior scores, target or implementation guidance were supplied.

| Reviewer | Basketball / 50 | UI / 50 | Total / 100 | Hands-on evidence |
| --- | ---: | ---: | ---: | --- |
| Basketball operations strategist | 44 | 42 | 86 | 1280 × 720. Changed pick 41→30, opened Annual WAR and confirmed 2.94 fitted four-season WAR becomes 0.74 annually. The rookie upper salary was $2.93m, below the lowest offered incumbent ceiling of $5.31m. Suggested a “match rookie salary” ceiling and visible team-option terms. |
| Basketball statistician | 46 | 43 | 89 | 1280 × 720. Opened the model comparison; held-out WAR error was 4.60 versus 5.55 for the mean-only fit. Requested that comparison beside the curve and observed year-by-year context for the annualized pick-41 number. |
| NBA scout | 46 | 43 | 89 | 1280 × 720. Inspected Jokić’s waiting year and three playing seasons. Careers picks 41 and 60 correctly showed the same second-round denominator (121/418 with a 1,000-minute season). Requested finer bands with counts and uncertainty if comparisons within the second round are needed. |
| Reporter and historian | 47 | 44 | 91 | 1280 × 720. Selected Jokić at 41 and traced 26.09 WAR across the elapsed window. Requested “estimated wins above replacement” in the lead and season WAR beside minutes in the same record table. |
| Player-development coach | 46 | 46 | 92 | 390 × 844. Selected Jokić, opened his record and switched to Tre Jones. The record fit the phone, but understanding Jones's workload per appearance required dividing minutes by games in four rows. Requested MPG beside totals. |
| **Round mean** | **45.8** | **43.6** | **89.4** | Five independently submitted scores. |

**Disposition.** No reviewer reported a broken interaction or contradictory calculation. Prioritize explicit WAR language and visible held-out error, readable per-season workloads with available impact values, and a same-first-year-budget option in the incumbent comparison if matching cost is intended. Four elapsed seasons capture timing and opportunity; they cannot identify the cause of a delayed debut, a causal effect of playing time, or an acquisition price. The 98/100 target remains open.

## Round 14 • November 4, 2026

Five fresh reviewers tested the page at port 4344. Served HTML matched the named manifest for revision `57efdda9170c57251d5f792cfad871c0fdd2eef3`: page SHA-256 `b922bab6fa73da1299044200c67390d35c1fac6626e492a6579671aa76b7c13f`; manifest SHA-256 `1a6a748b2918dc65ed7099a67b9dd936060547bcdd203ae555da3f47f0676dbe`. One additional operations reviewer could not render the site and returned no score. A fresh operations reviewer completed the hands-on assessment. Nobody received prior grades or the target.

| Reviewer | Basketball / 50 | UI / 50 | Total / 100 | Interaction and material observation |
| --- | ---: | ---: | ---: | --- |
| Basketball operations strategist | 47 | 44 | 91 | 1280 × 720. At pick 10, expanded Bagley’s contract and the 120% rookie-scale comparison. Annualized 6.74 WAR is 1.68; Bagley had 1.68 observed WAR but only one counted contract year. “Set the incumbent ceiling” displayed a separate $6,417,360 scenario while the main selector stayed at $11m. Rename the action to reflect that behavior. |
| Basketball statistician | 46 | 43 | 89 | 1280 × 720. Switched WAR→LEBRON, expanded validation and viewed Methods. The paired 735-player analysis supports the overall result. For 15 held-out top-five picks, pooled predicted rate was −0.89 versus −0.11 observed. Put this qualification beside the flat line; currently two disclosures deep. |
| NBA scout | 46 | 42 | 88 | 1280 × 720. Traced Jokić’s 26.09 WAR across three NBA seasons and Rubio’s two waiting years. Changing from Jokić at 41 to pick 5 selected 2011’s Valančiūnas although 2014’s Exum was available. Offer a keep-draft-class selection behavior when crossing slots if supporting within-class scouting. |
| Reporter and historian | 46 | 44 | 90 | 1280 × 720. Opened Jokić’s record, then switched to Tre Jones without losing the slot. Jones’s annual minutes were visible, but 8.39 WAR was only a total. Requested the annual sources where available so readers can see which seasons drove a comparison. |
| Player-development coach | 46 | 44 | 90 | 390 × 844. Chose Jokić, opened his record and read all season columns without horizontal scrolling; minutes per game rose from 21.7 to 32.6 across his NBA seasons. Methods appropriately left reasons for delayed debut unknown. Other players lack the comparable annual impact arithmetic. |
| **Round mean** | **46.2** | **43.4** | **89.6** | Five supported scores. |

**Handoff.** Correct the misleading ceiling-action label, expose the small-sample top-five rate residual near the selected benchmark, and distinguish the one published worked record from the broader season ledgers (or extend annual metrics where permissible). Keeping draft class when changing slots is a workflow preference, not an incorrect selection record. No reviewer found a numerical contradiction. A matched one-year WAR and first-year cap ceiling do not establish future production, equal contract control, or player availability. The 98/100 target remains unmet.
