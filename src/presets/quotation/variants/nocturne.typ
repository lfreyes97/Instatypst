// ─────────────────────────────────────────────────────────────
//  presets/quotation/variants/nocturne.typ — variant: "nocturne" (WallTypst `verso-noche`; antes "night")
//
//  Fondo casi negro con viñeta y grano; el verso en cursiva, a la derecha, con un filete
//  entre el texto y la referencia (`work`). Sin texto, la luna (dos círculos).
//  WallTypst → V2: [colors] bg/ink/ember → paper/ink/accent. Grano blanco 8 %, viñeta negra 45 %.
// ─────────────────────────────────────────────────────────────

#import "../_wall.typ": wall-k, wall-brand, aspect, pick
#import "/src/modules/superbg/lib.typ": superbg
#import "/src/core/blocks.typ": verse-block

#let rules(ctx) = {
  let (width, height) = (ctx.width, ctx.height)
  let k = wall-k(ctx)
  let asp = aspect(width, height)
  let size = (width / 1pt, height / 1pt)
  let tm = ctx.tm
  let body = ctx.source.body
  let ref = if "work" in ctx.parts { ctx.parts.work.body } else { none }
  // la luna (dos círculos) solo si no hay verso
  if body == none {
    let (cx, cy, r) = (pick((landscape: 0.7, vertical: 0.6), asp) * width, 0.4 * height, 64 * k)
    place(top + left, dx: cx - r, dy: cy - r, circle(radius: r, fill: tm.accent.transparentize(15%)))
    place(top + left, dx: cx - 62 * k + 17 * k, dy: cy - 62 * k, circle(radius: 62 * k, fill: tm.paper))
  }
  place(top + left, superbg(((kind: "noise", color: white, opacity: 8%), (kind: "vignette", color: black, intensity: 45%)), size: size))
  if body != none {
    place(horizon + right, dx: -100 * k, verse-block(ctx, body, ref, k, width: pick((landscape: 760, vertical: 840), asp),
      height: pick((landscape: 640, vertical: 900), asp), margin-x: 100, margin-y: 100, size: 78, min-size: 38, ratio: 1.5, leading: 0.36,
      font: "body", weight: 400, style: "italic", ref-font: "annotation", ref-case: "smallcaps", ref-tracking: 0.1,
      ref-step: 2.8, ref-min: 22, ref-color: tm.accent, rule: true, rule-length: 56, rule-width: 1.4, gap: 30, align-to: left))
  }
  wall-brand(ctx, k)
}

#let variant = (
  theme: (paper: rgb("#0d1117"), ink: rgb("#ece4d4"), accent: rgb("#d6a35f")),
  fonts: (body: "Cormorant Garamond", annotation: "EB Garamond 12"),
  artboard: "desktop",
  rules: rules,
)
