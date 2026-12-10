// ─────────────────────────────────────────────────────────────
//  presets/quotation/variants/parchment.typ — variant: "parchment" (WallTypst `verso-pergamino`)
//
//  Papel envejecido con doble filete del copista, capitular ornamentada y una flor antes
//  de la referencia (`work`).
// ─────────────────────────────────────────────────────────────

#import "../_wall.typ": wall-k, wall-brand, aspect, pick, legible
#import "/src/modules/superbg/lib.typ": superbg
#import "/src/modules/typography/typography.typ": glitcher
#import "/src/core/blocks.typ": verse-block
#import "/src/resources/dropcaps/dropcaps.typ": ornate-dropcap
#import "/src/modules/fleurones/fleurones.typ" as fleurones

#let rules(ctx) = {
  let (width, height) = (ctx.width, ctx.height)
  let k = wall-k(ctx)
  let asp = aspect(width, height)
  let size = (width / 1pt, height / 1pt)
  let tm = ctx.tm
  let seed = ctx.options.seed
  let body = ctx.source.body
  let ref = if "work" in ctx.parts { ctx.parts.work.body } else { none }
  place(top + left, superbg(((kind: "paper", color: tm.paper, stain: rgb("#9a7b4f"), stains: 12%, fibers: 14%, grain: 22%, rust: 0, edges: 6%,
    seed: seed * 31 + 1),), size: size))
  // el doble filete del copista
  let m = 44 * k
  let stroke = (paint: tm.ink.transparentize(15%), thickness: 3 * k)
  place(top + left, dx: m, dy: m, rect(width: width - 2 * m, height: height - 2 * m, stroke: stroke))
  let d = m + 9 * k
  place(top + left, dx: d, dy: d, rect(width: width - 2 * d, height: height - 2 * d, stroke: (paint: stroke.paint, thickness: stroke.thickness * 0.4)))
  if body != none {
    let cx = pick((landscape: 0.68, ultrawide: 0.72, vertical: 0.5), asp)
    let dc = legible(tm.accent, tm.paper, tm.ink, 0pt)
    let capital(s) = ornate-dropcap(glitcher.plain(body), height: 3, frame: false, ink: dc, fill: dc)
    let block = verse-block(ctx, capital, ref, k, width: pick((landscape: 680, vertical: 760), asp), height: pick((landscape: 640, vertical: 1000), asp),
      size: 50, min-size: 28, ratio: 1.5, leading: 0.42, font: "body", justify: true, hyphenate: true, ref-font: "body",
      ref-case: "smallcaps", ref-tracking: 0.08, ref-step: 2.2, ref-min: 22, ref-color: tm.ink, ref-align: center, gap: 26, align-to: left,
      ornament: fleurones.ornament("flower", 24 * k, tm.accent))
    glitcher.at(width, height, cx, 0.5, "center", block)
  }
  wall-brand(ctx, k)
}

#let variant = (
  theme: (paper: rgb("#efe7d6"), ink: rgb("#2b2420"), accent: rgb("#8a2f22")),
  fonts: (body: "EB Garamond 12"),
  artboard: "desktop",
  rules: rules,
)
