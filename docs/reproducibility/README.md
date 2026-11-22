# Reproducing the analysis

Run commands from the **repository root**, including when working in RStudio.
Paths in scripts are relative to that root. No path resolver or extra package is required.

## Environment and inputs

Use the existing R packages recorded in [r-session-info.txt](r-session-info.txt):
tidyverse, jsonlite, rvest and httr. The scripts also use the `shasum` command.
No dependencies were added by the folder reorganization.

The committed [results](../../data/results/) can be inspected without the source
caches. Rebuilding and validating require the frozen private files described in
[the source research](../methods/research.md). They belong in
[`data/private/`](../../data/private/README.md) and are excluded from Git.
The source manifest records basenames within that directory.

`NBA_LEBRON_CACHE` can point the collector to the external historical metric
snapshot and its manifest. `NBA_EARNINGS_CACHE` points the contract script to the
external earnings snapshots. Both default to the original local Basketball
Economics cache directories. A fresh clone does not contain those source data.
The collector's `--offline` flag requires all draft and participation responses
to have already been retained locally; it does not download missing pages.

## Main analysis: run in order

```sh
Rscript scripts/collect-data.R --offline
Rscript scripts/analyze-draft.R
Rscript scripts/career-paths.R
Rscript scripts/trade-benchmarks.R
Rscript scripts/rookie-budget-comparison.R
Rscript scripts/anomaly-model-sensitivity.R
Rscript scripts/expected-pick-references.R
```

The draft and contract scripts call `scripts/refine-results.R`; that script also
updates the career diagnostics. A focused display rebuild can run
`Rscript scripts/refine-results.R` without refitting the pick models.
The original analysis defaults to 2,000 whole-class bootstrap draws. Keep that
setting when comparing with the recorded results.

## Independent checks

```sh
Rscript tests/validate-results.R
Rscript tests/validate-historical-examples.R
Rscript tests/validate-anomaly-model-sensitivity.R
Rscript tests/validate-rookie-budget-comparison.R
Rscript tests/validate-expected-pick-references.R
```

The first command includes the refinement and career-diagnostic checks.
Validation can rewrite its derived validation record. It does not grant reviewer
approval or refresh the historical approval records.

## Optional player-to-player experiment

This is a separate research question, not the website's expected-pick reference.

```sh
Rscript scripts/experimental/twin-input-inventory.R
Rscript scripts/experimental/player-production-twins.R
Rscript tests/validate-player-production-twins.R
```

Read the [protocol](../methods/player-production-twins-protocol.md) and
[report](../reports/player-production-twin-report.md) before interpreting the
outputs in `data/experimental/`.

## Historical approvals and the layout change

The [approval](../reviews/expected-pick-approval.json) and
[freeze](../reviews/expected-pick-freeze.json) records describe the original
reviewed revision. Their bytes, filenames inside the records, and original hashes
are preserved as historical evidence. They are not current-path manifests.

The [layout migration record](../reviews/layout-migration.json) maps every original
tracked file to its new location, recording both hashes and the baseline Git
commit. Only path references and executable provenance were updated in current
scripts/exports. The current export hashes therefore differ from historical
approval hashes; the numerical results and matching logic are unchanged.
Use the baseline commit to recover the exact reviewed bytes. This is a mechanical
migration, not a new review or a new statistical approval.

The [website handoff](../../delivery/README.md) contains the website source patch, including its frozen analytical data and
draft status. Interface-only additions are recorded in the handoff notes.
