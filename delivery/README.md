# Portfolio website handoff

[portfolio-draft.patch](portfolio-draft.patch) contains the completed portfolio
source changes and website data. It applies to `nanu731/portfolio` at commit
`63520a139dd93ca1f287a5e010cc08784cc3317c`.

In a clean local checkout of that commit, apply the patch:

```sh
git apply /path/to/nba-draft-success/delivery/portfolio-draft.patch
```

Use the portfolio's development preview at `/projects/nba-draft-success/`.
The page has `draft: true`; its production build excludes the route, project
listing, homepage entry and sitemap entry. The patch retains the originally
reviewed analytical data bytes. The November 22 interface addition is described below.

The portfolio repository is public and connected to hosting. The authorized
handoff is a private GitHub backup; publication is a separate action.
See the [fan review](../docs/reviews/fan-review.md) and
[technical review](../docs/reviews/technical-panel.md).

## Draft-pick discovery interaction · November 22, 2026

The handoff now includes a **Surprise me** button below the draft-pick selector.
It chooses a different valid pick and updates the existing comparison immediately.
A brief pixelfx sprite plays inside the basketball icon. Keyboard use and reduced
motion preserve the same selection behavior. The control explores picks; it does
not simulate lottery odds or change the statistical model.

The sprite comes from pixelfx `pickups/collect-burst`, recolored to the existing
portfolio palette. The patch includes its MIT notice at `docs/pixelfx-LICENSE.txt`.
It adds no runtime dependency. See the [interaction checks](../tests/verify-draft-discovery.mjs).
The [review record](../docs/reviews/pixelfx-interaction.md) describes placement and checks.
Portfolio source commit: `ec9b84a` (local, unpushed).
The checker uses an existing Playwright installation via `PLAYWRIGHT_PATH`, an
existing browser via `CHROMIUM_PATH` if needed, and a local `DRAFT_PREVIEW_URL`.
