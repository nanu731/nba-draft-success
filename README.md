# NBA Draft Success

A reproducible R study of NBA draft position, four-season production, and historical
player comparisons. Start with the findings below or the [reproduction guide](docs/reproducibility/README.md).

## Repository guide

```text
scripts/                 Data collection and analysis
  experimental/          Optional player-to-player research
tests/                   Independent R validation scripts
data/
  inputs/                Reference inputs: rookie salary scale
  processed/             Player-ID crosswalk and source provenance
  results/               Main model outputs, diagnostics, and website data
  experimental/          Optional research outputs
  private/               Ignored local source caches and player-level intermediates
docs/
  methods/               Sources, definitions, and modeling protocols
  reports/               Findings and validation explanations
  reviews/               Council, technical, and usability reviews; approval records
  reproducibility/       Run order and recorded R environment
delivery/                Portfolio website patch and handoff instructions
```

All commands run from the repository root. [Scripts and checks](#where-to-work)
connect the main tasks to their entry points. The optional player-to-player
experiment is separate from the approved expected-pick comparisons.

## First four seasons after selection

Among 735 players with a measurable four-season LEBRON rate, the rank correlation
between overall pick number and on-court impact was −0.13 (95% whole-class
bootstrap interval −0.16 to −0.10). Across 828 picks with resolved total
production, the corresponding correlation with accumulated LEBRON WAR was −0.52
(−0.56 to −0.47). Earlier picks produced more total value on average. A pick
alone tells us much less about how effective an individual will be while playing.

The primary sample contains 838 actual selections in 2009–2022. Ten players
had missing ratings for a season they played. Ninety-three others had no NBA
appearance during their four-season window. Their accumulated contribution was
zero and their on-court rate is undefined.

The one-standard-error selection rule retained a constant prediction for
individual LEBRON rate. A line on log pick performed best in development among
the rate candidates but offered only a small improvement. For total WAR the rule
retained a line on log pick. In the held-out 2020–2022 drafts its prediction
error was 4.60 wins against 5.55 for the mean-only baseline. Pick 56 averaged 0.11 WAR across 14 classes. Its difference from the
selected log curve was −0.68 wins, but the difference from an eligible straight
line was +0.41. The apparent shortfall depends on the choice of curve. See the
[independent technical review](docs/reviews/technical-panel.md) for interval estimates.

[Model results](data/results/draft-results.json) · [Sources and methodology](docs/methods/research.md) ·
[Career paths](data/results/career-paths.json) · [Contract scenarios](data/results/trade-benchmarks.json)

## Expected-pick player references and private website draft

[All 60 references](data/results/expected-pick-references.json) pair the fitted four-season
WAR and playing time for each slot with an actual historical draftee. The
candidate can come from a different draft slot. The comparison shows the
player's own pick and year, observed totals, and signed gaps from the modeled
outcome. The [method and validation](docs/reports/expected-pick-reference-report.md) and
[five technical approvals](docs/reviews/technical-panel.md) document its scope.

All five technical reviewers approved the expected-pick method (mean score
96.4/100). Five new AI reviewers representing basic NBA fans then used the
rendered page without instructions on its controls. Each chose a pick, explained
the reference, found another player, returned to the comparison and reported
satisfaction. Three initially needed to enter a complete name. The revised
search accepts unique partial names and offers a choice for ambiguous ones.
The [first-exposure and follow-up records](docs/reviews/fan-review.md) distinguish the fan
study from the model validation.

The private repository includes the portfolio source changes and data needed to
reconstruct the working website in [delivery/portfolio-draft.patch](delivery/portfolio-draft.patch).
The base is commit `63520a139dd93ca1f287a5e010cc08784cc3317c` of
`nanu731/portfolio`. In a clean checkout of that commit, apply the patch with
`git apply /path/to/nba-draft-success/delivery/portfolio-draft.patch` and use the portfolio's local development
preview at `/projects/nba-draft-success/`. The page has `draft: true`. A normal
production build omits its route, homepage entry, project listing and sitemap entry.
Raw upstream source caches stay local. See [docs/methods/research.md](docs/methods/research.md) for the
inputs needed to regenerate the analytical results.

## Where to work

Run the R scripts from the repository root so their relative data paths resolve.
See the [run order and prerequisites](docs/reproducibility/README.md).

| Task | Start here | Result or check |
| --- | --- | --- |
| Collect draft picks, participation and LEBRON | [Collector](scripts/collect-data.R) | [Source dates and hashes](data/processed/provenance.json) |
| Rebuild the pick curves and compare held-out errors | [Draft analysis](scripts/analyze-draft.R) | [Model checks](tests/validate-results.R) |
| Find the historical player for each expected pick | [Approved matching method](scripts/expected-pick-references.R) | [Independent validation](tests/validate-expected-pick-references.R) |
| Compare annual production at a salary ceiling | [Contract comparison](scripts/trade-benchmarks.R) | [Equal-budget check](tests/validate-rookie-budget-comparison.R) |
| Inspect the separate player-to-player experiment | [Research protocol](docs/methods/player-production-twins-protocol.md) | [Experiment report](docs/reports/player-production-twin-report.md) |

<details>
<summary>Original project brief, interpretation rules and working agreements</summary>

## Project purpose

Analyze how NBA draft position relates to a player's career path, estimate the
historical value of each pick, and translate that value into understandable player
comparisons and a custom present-day trade-value benchmark.

This chat is the project's central planning and decision-making space. This README
keeps a durable record of the agreed direction, open questions, and next steps.
Future work should consult it and update it when decisions change.

## Confirmed direction

- Study the relationship between overall pick number and career outcomes.
- Use BBall Index LEBRON as the primary measure of impact while playing. Track playing opportunity separately.
- Identify substantial differences between picks and ranges of picks.
- Look for picks that outperform or underperform the general pattern of declining
  value as pick number increases. Treat that pattern as a hypothesis to test.
- Produce both historical player-production equivalents and current-day
  player trade-value equivalents.
- The trade-value scale is deliberately subjective: use current players and
  metrics to inform custom baselines for what a team might give up for a pick.
  It is not an estimate of an agreed NBA market price or a claim that a trade
  would actually happen.
- Use R, tidyverse, and ggplot2 for the analysis.
- Do not invent results, player equivalents, or numerical valuations before the
  relevant data and assumptions are available.

## Questions and intended outputs

| Research question | Intended output |
| --- | --- |
| How strongly does draft position relate to career outcomes? | Plots and association measures that allow a curved relationship. |
| What does each pick tend to produce? | A pick-value table showing sample size, average, median, outcome spread, and uncertainty. |
| What kinds of careers come from each pick? | Career-path summaries and probabilities for outcome categories, once those categories are defined. |
| Where does expected production change substantially? | Comparisons between adjacent picks and broader pick ranges. |
| Which picks appear to break the overall trend? | Candidate exceptions checked across draft periods and with exceptional players removed as a sensitivity check. |
| What player represents a pick's historical production? | Player comparisons matched on the same metrics and career window, with a range of outcomes. |
| What present-day player value would we assign to a pick? | A dated, custom trade-value chart with visible metrics and editable assumptions. |

## Analysis workflow

1. **Choose the sample and definitions.** Set draft years, pick coverage, the data
   cutoff, the career observation window, and what counts as success.
2. **Validate a small data sample.** Check draft records against career or season
   statistics, including drafted players who never played an NBA game. Confirm
   usable access and coverage before choosing a collection method.
3. **Build descriptive pick values.** Start with transparent summaries and plots.
   Separate longevity, total production, and production rate instead of hiding
   everything inside one score.
4. **Test the trend and its exceptions.** Compare observed outcomes with a simple
   smooth trend that permits local increases. Check whether apparent exceptions
   survive different draft periods, metrics, and the influence of individual
   stars. Add more complex methods only if the simple approach is inadequate.
5. **Build historical player equivalents.** Match comparable production profiles,
   distinguishing a typical outcome from an upside outcome. A named comparison
   illustrates the data; it does not predict that a future pick will become that
   player.
6. **Build the custom current-day valuation layer.** Define how current player
   metrics, age, remaining career expectations, and contract context should enter
   the benchmark. Record the valuation date and every chosen weight or adjustment.

## Interpretation rules

- **Career opportunity:** the proposed primary comparison uses the same number of
  years after the draft for every eligible player. Recent classes without that
  full window need separate treatment; unfinished careers are not completed ones.
- **No NBA appearances:** retain these draft selections. Confirmed non-participation
  can mean zero NBA games and production; missing or unmatched records remain
  unresolved data, not automatic zeroes.
- **Comparable metrics:** career totals, peak performance, and rate statistics
  answer different questions. Check metric coverage and definitions across eras.
- **Talent and production:** measured production is observable. Underlying talent
  needs an explicit proxy and cannot simply be inferred from production alone.
- **Association and causation:** the project can describe relationships; it cannot
  establish that being selected at a particular pick caused a career outcome.
- **Exceptional players:** report averages alongside medians and distributions so
  a few great careers do not become the only story about a pick.
- **Apparent anomalies:** one pick finishing above its neighbor in a sample is not
  enough to establish a durable advantage. Show uncertainty and account for
  checking many picks at once.
- **Historical value and trade value:** keep the empirical career results and the
  subjective present-day valuation assumptions visible as separate quantities.
- **Future or protected picks:** a known draft slot and an uncertain future pick
  are different assets. Any later extension needs explicit slot probabilities,
  protection terms, and timing assumptions.

## Data sources

See [docs/methods/research.md](docs/methods/research.md) and [data/processed/provenance.json](data/processed/provenance.json) for the sources used and their fingerprints.

- [NBA draft history](https://www.nba.com/stats/draft/history): candidate source for
  draft selections.
- [Basketball-Reference draft index](https://www.basketball-reference.com/draft/):
  source of draft records. Its
  [draft-data guide](https://faq.sports-reference.com/portal/en/kb/articles/draft-information-on-basketball-reference)
  describes the career statistics available on individual draft pages.
- Season-level production, current player metrics, and contract data:
  BBall Index’s historical dashboard, Basketball-Reference regular-season totals, and Fanspo player contract records.

## Scope and definitions

| Decision | Status |
| --- | --- |
| Draft years and picks to include | Actual picks 1–60 in the 2009–2022 drafts for the main study |
| Historical data cutoff and equal observation window | Through 2025–26, first four regular seasons since selection |
| Primary production/impact measures and supporting measures | `Possession-weighted LEBRON rate and cumulative LEBRON WAR` |
| Meaning and measurement of talent | On-court impact is observed through LEBRON. Isolating latent talent remains outside this study. |
| Career-path categories and thresholds | Show yearly measured impact, rating coverage and empirical outcome percentiles. |
| Current-day valuation date, inputs, and subjective rules | November 4, 2026 scenario using October 23 contract snapshots, prior-season WAR, a cap-hit budget and continuous contract years. |
| Final presentation: report, dashboard, or another format | `Interactive project page in the existing portfolio` |

## Project history and working agreements

On November 4, 2026, research and portfolio development began. The NBA Analytics
Obsidian vault points to an earlier salary study with season-level LEBRON records.
Check the underlying snapshots for coverage before joining them to the draft.
Keep private vault material and upstream raw data out of the portfolio export.

The requested statistical twin starts from a **draft pick**. Use a real
historical player's first four post-draft seasons to illustrate the expected
outcome at that slot. Show the model target, the actual player's record and
their difference. The typical observed player at the slot and a present-day
salary comparison answer separate questions.

Deliver the approved working version to the private NBA draft GitHub repository,
including the portfolio changes needed to rebuild the draft. Keep the portfolio
page in draft status. The public portfolio repository is connected to hosting.

The four chats have distinct responsibilities. **Brain** records decisions and
coordinates handoffs. **Research & Data** verifies sources, collects and cleans
records, and estimates the models. **Implementations** builds and tests the
portfolio page. **Review** challenges the methods and inspects the resulting code.

Use Occam's razor when two explanations fit the evidence comparably well.
Compare regression candidates on held-out draft classes. Logistic regression
is appropriate for a separate binary outcome, such as appearing in the NBA.
Report pick-level distributions alongside the fitted trend. A smooth mean curve
can coexist with considerable uncertainty about an individual player's career.

Use Matt Pocock and ECC skills with LLM Council advice on consequential choices.
Keep handoffs short and point to artifacts. Use Ponytail for code cleanup and
review. Match the existing portfolio with UI UX Pro Max, Impeccable and Apple
Design. Include model and limitations sections, and make selected underlined
terms open a short definition with a link to the glossary.

The original mixed basketball and interface panels are recorded in
[the review log](docs/reviews/panel-review.md). The current review proceeds in two stages.

1. Five new sports analytics research reviewers independently grade the metrics,
   model logic, validation, and fidelity of statistical comparisons. Keep their
   original scores and specific objections. Test proposed changes, record the
   evidence, and return revisions to the same reviewers until each approves.
2. After technical approval, five NBA fans who have never seen the site use a
   frozen rendered copy without a walkthrough. Each chooses a player, locates
   a comparison, and explains the metrics in their own words. Record what each
   person could do, what they misunderstood, and whether they were satisfied.
   Correct observed problems and retest before declaring the page ready.

Prior work: Bewtra and Brill compare draft value curves and translate performance
metrics into salary. Our question uses a different outcome and keeps the custom
trade benchmark explicit. [Wharton Sports Analytics Journal](https://wsb.wharton.upenn.edu/exploring-various-nba-draft-value-curves/).
The metric provider describes LEBRON as an on-court impact rate per 100
possessions. [BBall Index methodology](https://www.bball-index.com/lebron-introduction/).

The initial work used a flat structure; the November 5, 2026 reorganization groups files by purpose. Ask before adding
dependencies, moving or reorganizing files, or deleting work. Commit each completed
step with a clear description of what changed.

</details>
