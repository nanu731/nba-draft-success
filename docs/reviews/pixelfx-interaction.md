# Draft-pick discovery interaction

Implemented November 22, 2026. Private draft only.

The **Surprise me** button sits directly below the draft-pick selector, inside the
same control group. It chooses uniformly among the other 59 pick numbers, calls
the existing selection update, and retains the chosen metric and section. Its
accessible description distinguishes random exploration from NBA lottery odds.
The existing fitted values, player comparisons and scientific exports are unchanged.

## Placement and motion

The grouping follows proximity: the action changes the adjacent selector.
The 44px minimum target and spacing apply
[Fitts's law](https://lawsofux.com/fittss-law/). The single optional action lets a
reader explore without first choosing among 60 labels. These principles motivate
the design; no user study has measured whether this addition improves engagement.

A stepped basketball icon uses the existing sand/green palette. A pixelfx
`pickups/collect-burst` sprite plays inside its reserved space after activation.
The 42-frame sheet runs once over 840ms. It never delays the selection or covers
the charts. Repeated clicks cancel the earlier animation. Reduced motion skips
it, and missing artwork leaves the control functional. The output announces the
selected pick to assistive technology. Enter and Space use native button behavior.

The 49KB PNG is pre-rendered; no pixelfx runtime or dependency is installed in the
website. The MIT notice for Patch and Hugo Duprez is included in the handoff at
`docs/pixelfx-LICENSE.txt`. Render source: installed pixelfx skill's bundled
`pickups/collect-burst`, seed 3, palette `#14532D`, `#477A56`, `#79A183`, `#D0BE9E`,
`#F2E9CE`, light 0.2, with `--no-actor --sheet`. Its bundled effect checker passed.

## Verification

The [browser check](../../tests/verify-draft-discovery.mjs) passed against the
isolated draft preview with an existing Playwright/Chromium installation:

- Sprite draws visible pixels, then clears; repeated activation chooses a different valid pick.
- Selection and URL agree; reload restores the selected pick.
- Enter and Space activate; keyboard focus stays visible on the button.
- The target is at least 44px at 1440px, 375px and 320px widths, without document overflow.
- Reduced motion suppresses canvas animation while retaining selection and announcement.
- A blocked sprite request preserves selection; JavaScript-disabled rendering disables the button.
- No application exceptions occurred in those checks.

Desktop and 375px rendered views were visually inspected. The isolated production
build produced 10 pages and omitted the Draft Success route. It used the existing
locked dependency set and a readable local copy of shared assets after filesystem
reads stalled in the primary workspace. No packages were installed. The full
handoff patch passed a reverse-application check against its reconstructed tree.

No statistical refit, fresh fan panel, physical-device test or public deployment
was performed. The previous technical and fan reviews remain historical records;
this UI addition has executable and visual checks, not new panel approval.
