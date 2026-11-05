# Local data only

This directory holds the `.source-*` files used by the R pipeline. Only this
README is tracked; the source responses and player-level intermediates stay local.

- Raw responses: draft/season HTML, LEBRON JSON and its manifest.
- Normalized inputs: draft selections, participation and LEBRON seasons.
- Analysis intermediates: player windows, season ledger, contract pool and checks.
- Experimental intermediates: player profiles and matching benchmark cases.

See the [reproduction guide](../../docs/reproducibility/README.md) and
[source research](../../docs/methods/research.md) for acquisition and run order.
Do not treat a missing metric as a zero-production record.
