// ─────────────────────────────────────────────────────────────
//  presets/quotation/variants/horizon.typ — variant: "horizon" (WallTypst `verso-alba`; antes "dawn")
//
//  Papel claro con un horizonte (una línea a sangre) y un sol pequeño en el cruce con su
//  columna; el verso arriba, apoyado en el horizonte, y la referencia (`work`) debajo.
//  WallTypst → V2: [vars] bg = elegir[3] (semilla 1: el tercero); col/fila por aspecto →
//  celdas de la retícula (modules/grid); ruido 4 %.
// ─────────────────────────────────────────────────────────────

#import "../_wall.typ": wall-k, wall-brand, aspect, pick
#import "/src/modules/superbg/lib.typ": superbg
#import "/src/modules/grid/grid.typ": layout-grid
#import "/src/core/blocks.typ": verse-block, in-cell

#let rules(ctx) = {
  let (width, height) = (ctx.width, ctx.height)
  let k = wall-k(ctx)
  let ku = k / 1pt
  let asp = aspect(width, height)
  let size = (width / 1pt, height / 1pt)
  let tm = ctx.tm
  let body = ctx.source.body
  let ref = if "work" in ctx.parts { ctx.parts.work.body } else { none }
  let cell = layout-grid(width / 1pt, height / 1pt, ku, (
    columns: pick((landscape: 12, ultrawide: 16, vertical: 6), asp), rows: pick((landscape: 10, vertical: 12), asp),
    gutter: 24, margin: pick((landscape: 80, vertical: 56), asp), safe: "desktop"))
  let col = pick((landscape: 7, ultrawide: 9, vertical: 2), asp)
  let row = pick((landscape: 8, vertical: 9), asp)
  let span = pick((landscape: 6, ultrawide: 7, vertical: 5), asp)
  place(top + left, superbg(((kind: "noise", color: black, opacity: 4%),), size: size))
  // el horizonte (una línea a sangre en x) y el sol (un disco en el cruce con su columna)
  let horizon-cell = cell((row: row, rows: 1, bleed: "x"))
  place(top + left, dx: horizon-cell.x * 1pt, dy: horizon-cell.y * 1pt, line(length: horizon-cell.w * 1pt,
    stroke: (paint: tm.ink.transparentize(55%), thickness: 1.4 * k, cap: "butt")))
  let sun-cell = cell((col: col, span: 1, row: row, rows: 1))
  place(top + left, dx: sun-cell.x * 1pt - 13 * k, dy: sun-cell.y * 1pt - 13 * k, circle(radius: 13 * k, fill: tm.accent))
  if body != none {
    let rows-text = pick((landscape: 7, vertical: 8), asp)
    let c1 = cell((col: col, span: span, row: 1, rows: rows-text))
    in-cell(c1, "bottom-left", verse-block(ctx, body, none, k, width: c1.w / ku, height: c1.h / ku - 56, margin-x: 0, margin-y: 0, size: 60,
      min-size: 34, ratio: 1.5, leading: 0.4, weight: 500, tracking: -0.012em, font: "body", parts: "text", align-to: left),
      inset: (bottom: 56), k: k)
    let c2 = cell((col: col, span: span, row: row, rows: 2))
    in-cell(c2, "top-left", verse-block(ctx, none, ref, k, width: c2.w / ku, height: c2.h / ku - 36, margin-x: 0, margin-y: 0, size: 50,
      ratio: 1.5, ref-font: "annotation", ref-case: "upper", ref-weight: 500, ref-tracking: 0.14, ref-color: tm.quiet, ref-step: 3,
      ref-min: 18, parts: "ref", align-to: left), inset: (top: 36), k: k)
  }
  wall-brand(ctx, k)
}

#let variant = (
  theme: (paper: rgb("#e6e1d8"), ink: rgb("#22211f"), accent: rgb("#c4532f"), quiet: rgb("#6b6862")),
  fonts: (body: "Instrument Sans", annotation: "Instrument Sans"),
  artboard: "desktop",
  rules: rules,
)
