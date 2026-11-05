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
reviewed data bytes. Moving this handoff file did not modify its contents.

The portfolio repository is public and connected to hosting. The authorized
handoff is a private GitHub backup; publication is a separate action.
See the [fan review](../docs/reviews/fan-review.md) and
[technical review](../docs/reviews/technical-panel.md).
