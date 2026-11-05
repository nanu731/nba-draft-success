# Four-season player production comparisons: technical candidate v1

**Pending the same five technical reviewers; not approved for release.** Reproduce with `scripts/experimental/player-production-twins.R` and independently check with `tests/validate-player-production-twins.R`. The compact fidelity results are in [data/experimental/player-production-twin-fidelity.json](../../data/experimental/player-production-twin-fidelity.json); the versioned interface candidate is [data/experimental/player-production-twins.json](../../data/experimental/player-production-twins.json). Raw seasons and individual unused validation traits remain in ignored local caches.

## What this compares

The query is an actual player's four elapsed regular seasons since selection. The reference is a different actual player over the same elapsed horizon. The fixed version uses possession-weighted offensive and defensive LEBRON plus log(1 + independent minutes), each scaled by the candidate-only sample SD with equal squared weights. Overall LEBRON and WAR remain visible context, not additional weighted features. Age, position and role are not included: their convention/coverage limitations are documented in [the frozen-input inventory proposal](../methods/twin-methods-research.md).

Both sides require complete impact, at least 1,000 minutes and no material provider/independent exposure disagreement under the existing audit rule. The fixed reference library is draft classes 2009–2019, with self excluded by stable BRef and NBA identity **before** fitting scales or support calibration. Historical queries are retrospective as of 2026, not claims about information known on their draft dates. The three nearest candidates include native offense/defense/minutes/WAR/rate gaps and squared distance contributions. All gap signs are candidate minus query. A mathematical support label is not technical approval, a probability, style equivalence or a prediction.

The reference support radius is the candidate library's 95th percentile leave-self-out nearest-neighbor distance; pools smaller than 30 abstain. A nearest point outside that radius yields no supported match, with a null selected ID. Close but weight-sensitive or relatively near-tied references are weak. These deliberately transparent calibration/ambiguity rules are descriptive heuristics, not independently validated equivalence or precision thresholds. No alternate is silently promoted.

## Coverage and actual boundary cases

| Minimum independent four-season minutes, both sides | Supported | Weak | No supported match | Unavailable |
|---|---:|---:|---:|---:|
| 1,000 | 303 | 204 | 22 | 309 |
| 2,000 | 266 | 169 | 19 | 384 |

At 1,000 minutes, unavailable means 93 confirmed nonparticipants, 10 unresolved impact windows, 201 positive-exposure windows below the cutoff and five source-exposure disagreements. Zero-minute rates stay undefined. The 175 more recent actual selections with unfinished four-season follow-up are separately deferred with `incomplete_follow_up`; they are not padded with future zeroes or assigned twins.

Scottie Lewis is unavailable for low exposure, Robert Dozier for no NBA exposure, and Ed Davis for unresolved impact. These are different reasons. Dončić, Anthony Davis and Jokić are genuine measured queries whose nearest references remain outside the calibrated support radius; their selected IDs are null. Adebayo's shortlist begins with Mason Plumlee/Andre Drummond/Cody Zeller and is weak; Morant's begins with Kyrie Irving/Ty Lawson/James Harden and is weak. Those named orderings are computed results, not prescribed winners. Their instability and distances remain visible; similar production never establishes common play style. In particular, the O/D representation does not present the Adebayo/Morant pairing as a supported primary comparison.

## Fidelity test and its limits

The [protocol](../methods/player-production-twins-protocol.md) was committed in `586d00b` before the first retrieval diagnostic. Development targets are 2014–2019, with strictly earlier-class candidates for each target class. Final diagnostic targets are 2020–2022 with the fixed <=2019 candidate library. Each player contributes one window, and final targets enter neither candidate scaling nor the reference library. Both methods use the identical eligible target/reference pool: new O/D/workload retrieval versus nearest absolute WAR. The top-one endpoint never selects an alternative using validation traits.

The endpoint is mean absolute mismatch on six **unused retrieval traits**—points, assists, rebounds and turnovers per 36 independent minutes, 3PA/FGA and FTA/FGA—scaled separately by the same candidate-only SD and averaged equally. It is not the retrieval method's own distance. BRef is independently collected, but these box-score traits overlap information in the metric's box-score prior. Results address narrower observed box-trait fidelity, not independent construct validity, film similarity or broad playing style.

| Split | Queries/classes | O/D/workload error | WAR-only error | New minus baseline |
|---|---:|---:|---:|---:|
| Development | 231 / 6 | 0.893909 | 1.072511 | −0.178602 |
| Final diagnostic | 121 / 3 | 0.894466 | 1.062569 | −0.168102 |

These are standardized observed errors, not probabilities. All six aggregate final-trait MAEs are lower under the fixed new method, but performance is not uniformly better: 2020 rebound MAE worsens by 0.137667 rebounds per 36. Every class/trait difference is exported. The final class differences are −0.103388, −0.171133 and −0.228282. Only three final classes exist, so no precise population interval, p-value or universal superiority claim is supplied. The 121 queries use 101 distinct primary references, with maximum reuse three; this adds dependence.

The final selection flow is explicit: 178 draftees, 126 complete windows above 1,000 minutes, five source-exposure exclusions, 121 evaluated targets. Errors on the 120 targets inside the primary geometric radius compare **the same targets** for both methods (0.895081 versus 1.064480); `accepted_*` fields mean inside that radius, including weak cases, not technical approval. The all-target endpoint remains primary, so abstention cannot manufacture the improvement.

Fixed alternate specifications are reported, not used to retune on the test: final error is 0.968514 for total-rate/workload, 0.990257 for the old correlated WAR/rate/minutes vector, 0.938805 without offense, 0.942798 without defense, and 0.897145 without workload. The very small difference after omitting workload limits claims about its incremental fidelity benefit. Every query also exposes six one-coordinate half/double weight perturbations and the separation of its nearest distances. The 2,000-minute coverage sensitivity uses the same perturbation rule.

## Corrections and reproducibility evidence

- All 180 same-slot exemplar **identities** now use the documented 1e−12 WAR distance tolerance before the earlier-class tiebreak. Pick 1's median is Anthony Edwards rather than Paolo Banchero. Independent identity checks cover all 180; the old aggregate distances alone could not detect this bug.
- All 170 named global profile illustrations and ten unnamed no-participation targets now disclose support on both sides under a descriptive 100-minute flag. Scottie Lewis's seven minutes and its 1.75-minute synthetic target are both flagged even when the WAR-IQR mismatch warning is false. This cutoff is separate from the stricter real-player rule.
- [Anomaly sensitivity](../../data/results/anomaly-model-sensitivity.json) replays every curve in the original one-SE set. Pick 56 is negative and flagged under log and quadratic, reverses sign under linear, and loses interval support under cubic/natural splines. `durable_candidate` is false; the existing selected-log flag is explicitly conditional/model-choice-dependent. No pick model was reselected.
- The independent validator rebuilds all source O/D/trait aggregates, 529 default and 454 higher-exposure rankings, self exclusion, scales/support states, native gaps, every benchmark neighbor and all trait/class deltas. It checks actual low/no/unresolved/distant cases, empty pools, numeric ties, 175 deferred selections and null IDs. [Executable validation record](../../data/experimental/player-production-twin-validation.json)

Execution history is retained honestly. Initial diagnostic dumps had tibble variable-masking bugs affecting detailed/accepted-subset summaries, inconsistent perturbation handling at the alternate threshold, and a null-ID serialization bug. These were corrected without changing primary retrieval inputs, weights, neighbors or the locked endpoint. Subsequent diagnostics reuse the **same** final classes; they are not described as newly untouched tests. Source/protocol/cache hashes are embedded in the candidate. Executable checks do not grant the five approvals: the actual votes must come from reassessment in [docs/reviews/technical-panel.md](../reviews/technical-panel.md).
