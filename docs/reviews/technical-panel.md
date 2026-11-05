# Technical review of draft models and player comparisons

Five independent AI sports-analytics research reviewers examine the actual R code, frozen data, validation outputs and player cases. Scores are each reviewer's own 0–100 judgment. Approval requires five explicit approvals on the revised technical work. A mean score cannot substitute for an approval. The separate first-time NBA fan study starts after this technical gate. The earlier mixed website panels did not grade this requirement.

## Baseline • eb8cd6c • November 4, 2026

Each reviewer began in a fresh context and worked read-only from the same analytical revision (`eb8cd6c16128ee9b280106e2edc143a196585b9c`). They did not see other reviewers’ votes or grade the interface. Their identities will be retained for revisions.

| ID and research specialty | Score | Decision | What determines approval |
| --- | ---: | --- | --- |
| T1, draft econometrics (`tech_draft`) | 91 | Changes required | Show pick 56's dependence on the expected-value curve and fix the same-slot exemplar tiebreak. |
| T2, possession-based impact measurement (`tech_impact`) | 91 | Changes required | Flag weak exposure on either side of a global profile match. An undefined rate must stay undefined. |
| T3, player similarity and retrieval (`tech_twins`) | 69 | Changes required | Add actual-player queries, alternatives, component differences and weight sensitivity; correct the tiebreak. T3’s equally weighted subscores were 89 technical validity, 78 validation and 40 statistical twins. |
| T4, model validation and uncertainty (`tech_validation`) | 83 | Changes required | Independently reproducible player-to-player shortlists that distinguish credible, weak and unavailable matches. |
| T5, longitudinal coverage and selection (`tech_quality`) | 79 | Changes required | Use offensive and defensive contribution; enforce exposure and missingness rules; validate retrieval separately from the regressions. |
| **Mean** | **82.6** | **0 of 5 approved** | |

**What passed.** T5 checked all 35 source hashes and reconciled 838 draft selections to 3,352 player-season rows. T2 confirmed four-year minutes, summed WAR and possession-weighted LEBRON, including 93 nonparticipants and ten unresolved windows. T4 reproduced all seven candidates' class-validation and test RMSEs for both outcomes to numerical precision. Held-out WAR RMSE was 4.605 for log pick versus 5.545 for the mean. Under the prespecified simplicity rule the selected rate model was the constant, with test RMSE 1.170 versus 1.142 for log pick. Same-population Spearman correlations on 735 rated participants were −0.454 for pick versus WAR and −0.130 for pick versus LEBRON. These are retrospective checks. The panel did not require a new draft-night forecasting model.

**Why the twin requirement failed.** The original comparisons answer three other questions: who finished near a selected slot's WAR percentile, whose observed profile is near a synthetic vector of marginal slot percentiles, and which incumbent supplied similar annual production under a cap ceiling. None starts from the selected player's observed career window and finds a different player. T3 reproduced 170 named global examples and ten nonparticipation targets. Removing WAR changed 75 of 170 names, and retaining only comparable class-deletion trials preserved the name in 715 of 2,210 trials. WAR correlates about 0.75 with minutes and 0.81 with rate. T5 showed that using all three as equal-weight inputs could pair Bam Adebayo and Ja Morant even though their offensive and defensive contributions differ sharply. All 8,733 source rows have offensive and defensive LEBRON. Historical defensive-role labels are missing for the first four seasons, so those labels cannot support an equally covered comparison.

**Acceptance checks passed to Research and Brain:**

1. Provide observed-player four-season production comparisons. Exclude the player by stable ID; show at least the nearest alternatives when supported, raw values and signed component gaps, pool and scale definitions, exposure, and the reason for weak or unavailable matches. Include the offense/defense split. Distinguish a production analogue from a style, causal, future-career or market-value claim. Recompute rankings from frozen data and test well-matched, weight-sensitive and unmatched cases. Dončić/Davis and Adebayo/Morant were useful diagnostic cases, not prescribed winners.
2. Define adequate exposure for both players and an abstention rule for distant candidates. Show coverage under an alternative threshold and shortlist sensitivity under a plausible alternate specification. Test Scottie Lewis (seven minutes), a confirmed nonparticipant and a positive-minute player with unresolved impact. Flag existing global illustrations if the target or reference rate rests on very low minutes; T2 suggested a transparent 100-minute descriptive flag for those illustrations. Twelve of 170 named global references were under 100 minutes.
3. In `scripts/refine-results.R`, treat WAR distances within a stated numeric tolerance (for example 1e−12) as tied before sorting on draft year. Two reviewers found 13/180 named same-slot examples did not implement the documented tiebreak. Pick 1’s median must select Anthony Edwards (2020) ahead of equally close Paolo Banchero (2022). Independently verify the chosen identities, not only their distances.
4. Qualify the pick-56 exception using alternate eligible trends. T1's independent 2,000-draw replay found a −0.675 four-season WAR residual under log pick (simultaneous interval −1.264 to −0.086), +0.408 for the equally simple straight line (−0.167 to +0.984), and −0.442 for cubic (−1.095 to +0.210). Show that only the selected log specification among those three supports the flag; no unconditional claim of a durable advantage or disadvantage is justified.

## Owner clarification • November 4, 2026

The owner selected “A real player who represents the expected outcome of a draft pick.” The primary comparison therefore begins with a **selected draft slot’s fitted expected four-season outcome**. A named player is an illustration of that fitted outcome; the observed slot median, a selected player’s own profile and the annual salary comparison serve different purposes. The earlier request for a selected-player-to-player algorithm reflected an interpretation the owner has now resolved. The five original baseline scores above stand as a record of what was tested, but approval and fan testing will use the clarified question. The previously demonstrated tie, exposure and trend-sensitivity defects still apply wherever the affected outputs are used.

### Same reviewers reassess the clarified target at 586d00b

| Reviewer | Score | Decision | Reproducible finding |
| --- | ---: | --- | --- |
| T1 | 84 | Changes required | Earlier tiebreak and anomaly validations now pass. The closest complete historical WAR example answers the clarified question, but no primary export starts from fitted pick WAR. Pick 56's 0.784 fitted target exceeds every observed outcome actually selected at 56. |
| T2 | 83 | Changes required | Low-exposure flags pass. At pick 10 the fitted 6.738 WAR differs from median example Thon Maker's 3.276. Kelly Olynyk's 6.761 is close to the fitted target. |
| T3 | 74 | Changes required | Withdraws the actual-player-query requirement. At pick 1 the fitted target is 14.6953, versus Edwards 19.2681 (same-slot median) and Middleton 16.6445 (global median profile). Jae Crowder at 14.7899 is the nearest complete four-season WAR, ahead of Otto Porter Jr. at 14.7988. |
| T4 | 88 | Changes required | A 650-player training-only library and curve reproduce 4.6067 WAR RMSE for nearest-WAR names versus 4.6046 for the continuous expectation across 178 test picks. This assesses translation into WAR, not resemblance in other traits. |
| T5 | 82 | Changes required | At pick 56, Ntilikina is very near fitted WAR (0.782 vs 0.784) but played 4,119 minutes; the descriptive slot average was about 115. At pick 59, eight of 13 had no NBA appearance, only five had a rate. A WAR match cannot establish that the candidate represents opportunity or on-court rate. |
| **Mean** | **82.2** | **0 of 5 approved** | This table supersedes the individual-player-query acceptance criteria. |

**Implementation and review contract.** For every slot, expose the fitted four-season WAR, a historical player from a complete same-horizon window, observed WAR and signed gap, actual slot/class, deterministic tie handling, eligibility and nearby alternatives. The unconditional expectation retains confirmed nonparticipants and excludes unresolved WAR. Display opportunity and rate with explicit denominators; a player without minutes has no on-court rate. A WAR-only reference may answer this question with a narrow label and no claim that the name predicts the next draftee. A richer joint representative needs a coherent target, empirical support or abstention, a predeclared limit on WAR sacrifice, and a comparison with nearest fitted WAR on unused traits and identical training-only libraries. Evaluate by whole held-out classes, with explicit coverage. Report previously used test classes as reused. T4 suggested, as *illustrative* thresholds only, no more than 0.25 additional WAR mismatch per slot and 5% lower secondary error with improvement in two of three classes. Representatives that do not improve broader fidelity should revert to the narrowly labeled WAR reference. The owner did not request a draft-night forecast, playing-style clone or recruitment price.

### Pre-result review of the optional workload comparison

All five retained reviewers cleared the narrow protocol for execution, **without granting final approval**. The version Research reported frozen before running the workload diagnostic is `docs/methods/expected-pick-protocol.md`, SHA-256 `d1efce9ead3e8f6409ba5bf45c23fa58b38b6b67593a53116336758b4bd47928`. T1 and T2 stressed that an attainable mixture of WAR and minutes does not guarantee a close individual player. T3 and T5 required a minutes-gap ceiling calibrated with leave-one-player-out retrieval within the applicable reference library. T4 required training-only targets and support, and evaluation of the actual emitted policy, including WAR-only fallbacks, on all 178 held-out selections. Report fallback counts, common supported subsets and native-unit gaps. Independent held-out minutes can evaluate a narrow workload claim; they do not validate style or other traits.

### First expected-pick implementation review

The same five independently reviewed `scripts/expected-pick-references.R` (`d92aaf45…`), `data/results/expected-pick-references.json` (`58d73bcf…`), diagnostics (`f6d9103e…`) and the initial validator (`1cb0d568…`). The production purpose was the owner's fitted slot expectation.

| Reviewer | Score | Decision on these bytes | Evidence |
| --- | ---: | --- | --- |
| T1 | 96 | Approve | Reproduced all 60 names and maximum WAR proximity sacrificed, 0.0994 versus the 0.10 allowance. Historical tie and anomaly checks passed. |
| T2 | 96 | Approve | Reproduced the 828 complete, zero-inclusive model population and all 60 workload/production references. Ten secondary candidates carried failed minutes support. |
| T3 | 93 | Approve | Reproduced 60 baseline names, 179 joint alternatives and 178 test evaluations. Forced minutes failure returned the nearest-WAR fallback; an empty pool returned no reference. |
| T4 | 97 | Changes required | Reproduced all 178 actual held-out identities and errors, but an out-of-range WAR target just 0.01 above the library maximum still yielded a non-null proposal ID or a “supported” alternative despite top-level display abstention. |
| T5 | 98 | Approve | Reproduced all 60 names, the training/final leave-one-out minutes-gap ceilings of 1,977/1,798, and inclusion of all 178 held-out observations, including 12 with zero minutes. |
| **Mean** | **96.0** | **4/5 approved** | No fan grading at this stage. |

The archived name for pick 1 changes from Jae Crowder (nearest by WAR, gap +0.095 WAR and −3,358 minutes) to Brandon Jennings (−0.155 WAR and +148 minutes). This reflects the predeclared workload choice within the WAR caliper, not a play-style claim. On the three reused test classes the emitted method produced WAR RMSE 4.6024 versus 4.6067 for nearest WAR and minutes RMSE 2,145 versus 2,874. All three classes improved on workload; none of the 178 required fallback. These figures do not establish predictive superiority on a new population. Some matches still have substantial workload gaps (e.g. 1,459 minutes at pick 2), and names vary under target uncertainty.

**Last blocking case.** A WAR target of 36.57202 exceeds the library maximum 36.56202, yet the proximity-only alternative label could still call Towns supported. T4 requested shared range-and-gap checks across the proposal, evaluation and alternatives; tests just outside both ends and at an isolated interior target; and a check that supported WAR with poor workload still emits a valid WAR-only fallback. No current displayed or held-out selection should change.

### Technical decision on the corrected version • 5 of 5 approve

| Retained reviewer | Final score | Decision | Recheck |
| --- | ---: | --- | --- |
| T1, draft econometrics | 96 | **Approve** | Reproduced all 60 ordered shortlists from 828 complete selections and checked that rare interior gaps and out-of-range targets abstain. |
| T2, impact measurement | 96 | **Approve** | Reproduced all 60 primary identities, unsupported endpoints and an interior target of 35.057 WAR with no adequately close record. |
| T3, similarity methods | 93 | **Approve** | Reproduced all 179 displayed alternatives, including ten with insufficient workload support. Forced workload failure returned the valid WAR-only fallback. |
| T4, validation and uncertainty | 99 | **Approve** | Reran both previously failing boundary cases and the isolated interior case. No name emitted when WAR is unsupported; all nearby alternatives fail support. Verified 178/178 held-out decisions. |
| T5, longitudinal coverage | 98 | **Approve** | Verified zero-inclusive population, consistent support/abstention, intact held-out coverage, and unchanged estimates under the corrected implementation. |
| **Mean** | **96.4** | **5/5 approve** | The gate requires unanimous approval, not a numeric threshold. |

The reviewers approved these exact private analysis files: `scripts/expected-pick-references.R` SHA-256 `ffd16e3864deed8b1554295d3a84a198577050d4e2ab1924b277a0b877b6febf`; `data/results/expected-pick-references.json` `1c410d4433f3df0d2e999a4fa5bc153ebf165d377e20d3ffe3f12c53a42a47e2`; `data/results/expected-pick-reference-diagnostics.json` `e54ab5ec95f41ff50a1f181b2a00cdd2b5f1d9a14029264f0cfac707e6d37cd0`; `tests/validate-expected-pick-references.R` `989e5ec48bafbf4a6d5d74d1e33c4c5a694ca92be4af559892fed4445a2a0902`. The support-edge fix changed no selected name or held-out estimate in this sample. Public-facing language must retain the observed horizon and units, visible gaps, different denominators and the uncertainty of any particular name. The three previously used assessment classes limit external generalization. Fan comprehension is assessed separately on the integrated rendered draft.

### Packaging reconciliation • validator-only change

The final freeze keeps the **same implementation, reference export and diagnostics** that all five reviewers approved above. Its validator SHA-256 is `b221ef1635f939ce8d3bb99b22bb22e4cb4da4715bef2f7776236d6d770cb729`. Review independently reconstructed the previously reviewed `989e5ec4…` byte-for-byte by reversing only the isolated-interior test change. The original synthetic case used mean library minutes. The packaged test uses the midpoint minutes of the two observed players flanking the sparse WAR gap and explicitly asserts that the constructed point lies inside the WAR/minutes convex hull. The case must still emit no name because its WAR gap is too large. This strengthens the test without changing the estimator or the production data.

Review reran the packaged validator: all 60 slots, the 828-profile library, all 178 held-out decisions and support/fallback checks passed. All seven entries in `docs/reviews/expected-pick-freeze.json` matched their published fingerprints after execution, including the validation result `99a37d695f89e1082191f16e413a907ce583cde766bb572f129523f5e7fdf9e8`. The 5/5 analytical approvals and scores stand; the reviewers were not asked to regrade unchanged model outputs. The freeze's pre-review candidate and pending-status labels describe when it was generated; the decisions are recorded in this review history.
