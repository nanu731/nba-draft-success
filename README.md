# NBA Draft Success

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

## Proposed analysis approach — not yet finalized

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

## Candidate data sources

These are starting points for validation, not selected collection methods.

- [NBA draft history](https://www.nba.com/stats/draft/history): candidate source for
  draft selections.
- [Basketball-Reference draft index](https://www.basketball-reference.com/draft/):
  candidate source for draft records and career summaries. Its
  [draft-data guide](https://faq.sports-reference.com/portal/en/kb/articles/draft-information-on-basketball-reference)
  describes the career statistics available on individual draft pages.
- Season-level production, current player metrics, and contract data:
  `TODO_VALIDATE_ADDITIONAL_SOURCES`.

## Open decisions

| Decision | Status |
| --- | --- |
| Draft years and picks to include | `TODO_DRAFT_COVERAGE` |
| Historical data cutoff and equal observation window | `TODO_CUTOFF_AND_CAREER_WINDOW` |
| Primary production/impact measures and supporting measures | `LEBRON primary; secondary measures depend on coverage` |
| Meaning and measurement of talent | `TODO_TALENT_DEFINITION` |
| Career-path categories and thresholds | `TODO_CAREER_CATEGORIES` |
| Current-day valuation date, inputs, and subjective rules | `TODO_TRADE_VALUE_RULES` |
| Final presentation: report, dashboard, or another format | `Interactive project page in the existing portfolio` |

## Current status and next step

On November 4, 2026, research and portfolio development began. The NBA Analytics
Obsidian vault points to an earlier salary study with season-level LEBRON records.
Check the underlying snapshots for coverage before joining them to the draft.
Keep private vault material and upstream raw data out of the portfolio export.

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

After a working draft, commission five independent basketball-informed reviews
of the rendered page. Give reviewers the same scorecard covering basketball and
statistical credibility (50 points) and reader experience (50 points). Withhold
implementation details, other reviewers' comments and the acceptance target.
Record individual scores, concrete criticisms and fixes. Reassess revised
drafts until the five scores in a single round average at least 98/100.

Prior work: Bewtra and Brill compare draft value curves and translate performance
metrics into salary. Our question uses a different outcome and keeps the custom
trade benchmark explicit. [Wharton Sports Analytics Journal](https://wsb.wharton.upenn.edu/exploring-various-nba-draft-value-curves/).
The metric provider describes LEBRON as an on-court impact rate per 100
possessions. [BBall Index methodology](https://www.bball-index.com/lebron-introduction/).

Keep the initial work in the existing repository structure. Ask before adding
dependencies, moving or reorganizing files, or deleting work. Commit each completed
step with a clear description of what changed.
