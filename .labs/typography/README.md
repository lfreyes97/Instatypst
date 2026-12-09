# .labs/typography

Typography lab: experiments with text effects, and the gallery that tracks the `typography.effects` module
(`src/modules/typography/effects.typ`). Everything is compiled from the repo root:
`typst compile --root . --font-path Fonts <file> "salida/typography/<name>-{p}.png" --ppi 72`
(each file has its exact command in its header).

| Path | What it is | Status |
|---|---|---|
| `gallery/effects.typ` | One cell per module function, grouped by the eight families of `TAXONOMY.md` | **live**: keep in sync with the module |
| `gallery/families.typ` | The same families plus the lab-only candidates not yet ported (badge `LAB`) | **live**: shrink the candidates as they are ported |
| `TAXONOMY.md` | Family taxonomy, full classification, missing-effects report, API conventions | reference (written before the module rewrite: parts are outdated) |
| `fonts/catalog.typ` | Font catalog built from `font-tokens.typ` and `font-pairings.typ` | live |
| `rounds/round-1.typ` … `round-7.typ` | The original experiment rounds (1–6 standalone; 7 uses the module API) | **frozen** history; round 7 must keep compiling |
| `inventory/index.html` + `img/` | Review tool for the 152 effects (keep / iterate / multiply / discard); state lives in the browser | archived: its module names predate the rewrite |

`.labs/` is git-ignored: nothing here is tracked.
