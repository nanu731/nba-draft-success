# Real historical references for a pick's expected outcome

**Approved by all five retained AI technical reviewers for private draft integration.** The actual decisions and validator reconciliation are recorded in [docs/reviews/technical-panel.md](../reviews/technical-panel.md) and the hash-bound [approval record](../reviews/expected-pick-approval.json). The owner clarification makes the anchor a slot's validated **fitted expected four-season WAR**, not a slot median or a selected person's profile. Individual-player retrieval is preserved separately as optional research and is not a product requirement. No publication or push is performed here.

## Fixed target, population and library

[data/results/expected-pick-references.json](../../data/results/expected-pick-references.json) covers all 60 known slots. Its full library contains all **828 complete four-season outcomes**, including **93 confirmed nonparticipants** at zero WAR/minutes; ten unresolved WAR windows remain excluded. There is no 1,000-minute filter. A candidate's actual rate is contextual, undefined at no minutes and flagged under the existing descriptive low-exposure rule. No slot rate, O/D, role, age or style target is manufactured.

The existing selected log-pick WAR fit is unchanged. The narrow baseline is the real complete record nearest fitted WAR, with 1e−12 numeric ties resolved by earlier class then stable identity. Full-library baseline checkpoints reproduce Jae Crowder for pick 1's 14.695272 WAR, Frank Ntilikina for pick 56's 0.784020, and Chris McCullough for pick 60's 0.545587. References are cross-slot unless explicitly marked otherwise. They illustrate an expectation approximately, never the predicted identity or playing style of a future selection.

## The locked exposure alternative

All five reviewers cleared the pre-run protocol checks in [docs/methods/expected-pick-protocol.md](../methods/expected-pick-protocol.md), hash `d1efce9ead3e8f6409ba5bf45c23fa58b38b6b67593a53116336758b4bd47928`, before the new exposure diagnostic was run. These were protocol checks, not final approvals.

Fit unconditional minutes on log pick using the **same complete-WAR rows and design**, including confirmed nonparticipants. The expected WAR/minutes pair must lie in the observed complete-profile convex hull; independently assembled marginal quantiles or rate zeroes are not used. The selected reference minimizes minutes mismatch only inside a locked WAR allowance: its absolute WAR gap may be no more than the nearest-WAR gap **plus 0.10 four-season WAR**.

Hull membership alone is insufficient. Leave every training-library player out and use their actual WAR/minutes as a pseudo-target for the same rule. The 95th percentile of native minutes gaps is the descriptive workload-support ceiling. The full-library ceiling is **1,798 minutes**. A joint proposal beyond it is unsupported and emits the WAR-only fallback. These calibration cutoffs are support heuristics, not equivalence probabilities or uncertainty intervals.

One `expected_war_support` predicate now governs the proposal, evaluation and reference labels: target within the library's observed WAR range, nearest gap within the native WAR ceiling, and any particular reference within that same ceiling. Just-outside-range or interior-isolated targets emit no reference ID even when a nearest name exists. Valid WAR with failed workload support emits a valid WAR-only fallback. The boundary repair changes no production names, targets, rankings or held-out results.

## Same-population class-held-out results

Both fit and reference library use **650 complete 2009–2019 outcomes**; all **178** complete 2020–2022 selections are evaluated. These are the **same reused test classes** examined earlier, not newly untouched confirmatory evidence. All 178 emitted joint proposals pass training-only support in this dataset; none are dropped. Future unsupported cases preserve the full denominator and cannot manufacture a gain by being silently filled or excluded.

| Emitted or fitted quantity | Four-season WAR RMSE | Four-season minutes RMSE |
|---|---:|---:|
| Nearest real player to fitted WAR | 4.606672 | 2,874.036 |
| Locked caliper/exposure emitted policy | 4.602375 | 2,145.209 |
| Raw fixed log-pick predictions | 4.604583 | 2,098.818 |
| Training mean | 5.545303 | 2,847.614 |

The predeclared pragmatic gates pass: WAR RMSE is within the **+0.05 WAR** margin, pooled minutes error improves, minutes squared error improves in **all three** test classes, the raw minutes model beats the training mean, and all 60 full-display target pairs are hull-feasible. This permits the richer rule as a **candidate** primary reference, subject to actual technical approval. It is not a formal population noninferiority or superiority claim from three classes.

| Test class | n | WAR-only minutes RMSE | Emitted-policy minutes RMSE |
|---|---:|---:|---:|
| 2020 | 60 | 2,749.359 | 2,326.909 |
| 2021 | 60 | 2,946.011 | 2,199.026 |
| 2022 | 58 | 2,924.383 | 1,876.022 |

Squared error targets a mean; it does not say the future draftee will resemble the reference. Supported-subset and three-class slot-mean summaries are separately labeled in [the diagnostics](../../data/results/expected-pick-reference-diagnostics.json). The primary comparison keeps all 178 selections and equal coverage.

## Concrete interpretation and uncertainty

At pick 1, fitted expectation is **14.695272 WAR and 9,920.351 minutes**. The bounded exposure rule gives Brandon Jennings's actual first four elapsed seasons (**14.54 WAR, 10,068 minutes**) rather than calling the WAR-only Jae Crowder record a workload twin. Alternatives keep native gaps and separate support labels: a close WAR value can still fail workload support.

Pick 56 is especially important. Its fitted WAR **0.784020** exceeds the observed slot maximum **0.450396**, and fitted minutes **1,291.379** exceed the historical mean **114.714**. The primary reference Ivan Rabb is explicitly cross-slot (**0.857632 WAR, 1,237 minutes**); baseline Ntilikina has **0.781776 WAR and 4,119 minutes**. Neither is called a typical observed pick-56 career. The global selected-log expectation is model dependent; the previously validated alternate-curve screen prevents an unconditional durable pick-56 disadvantage claim.

The original 2,000 whole-class WAR intervals are independently reproduced. Joint WAR/minutes response draws preserve covariance. Every slot shows uncertainty of the fitted mean, nearest-WAR interval projections, and two actual paired draws near the marginal WAR limits with their policy references. Those examples are neither a joint 95% region nor an exhaustive distribution over names. Conditional rates never fill the missing corners. A numerical reference is not uniquely identified or a player-level forecast, and provider/model-selection uncertainty remains omitted.

## Executable evidence and freeze

[scripts/expected-pick-references.R](../../scripts/expected-pick-references.R) is deterministic and uses only retained inputs. [tests/validate-expected-pick-references.R](../../tests/validate-expected-pick-references.R) independently reconstructs all 60 anchors and reference rankings, the all-828 zero-inclusive library, native gaps, convex membership using a second algorithm, leave-one-out support, all 178 emitted policies/scores/gates and the 2,000 paired target draws using QR instead of the production cross-product solver. It tests outside min/max, inclusive bounds, an actual sparse interior target whose WAR/minutes pair is hull-feasible, empty pools, zero-rate missingness and valid workload-failed fallback.

The narrow T4 repair preserves all 60 actual production identities/rankings/targets and all existing 178-row metrics, class results and gates. Frozen hashes identify the approved analytical bytes. Executable tests did not grant approval: the same five reviewers explicitly approved (scores 96, 96, 93, 99 and 98; mean 96.4). Review then reconciled the final validator's stronger hull-feasible interior-gap fixture without rescoring, append-only record `4be0816`.

The immutable analytical export and validation result retain their **generation-time pending labels**, because they were created before the five votes. [docs/reviews/expected-pick-approval.json](../reviews/expected-pick-approval.json), bound to those exact files, and the actual decisions in `docs/reviews/technical-panel.md` supersede those historical pending labels for private integration. Approval does not change any target, candidate, ranking, inference or test result. Brain owns final commits/private push when available. Cold-reader testing is a separate next gate; no public release is authorized by this report.
