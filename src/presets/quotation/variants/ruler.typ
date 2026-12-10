// ─────────────────────────────────────────────────────────────
//  presets/quotation/variants/ruler.typ — variant: "ruler" (WallTypst `escala-versiculos`)
//
//  Una escala graduada (`#ruler(total:, current:)`) con el versículo marcado y el verso
//  encima; la referencia (`work`) debajo del verso.
// ─────────────────────────────────────────────────────────────

#import "../_wall.typ": wall-k, wall-brand, aspect, pick
#import "/src/modules/grid/grid.typ": layout-grid
#import "/src/core/blocks.typ": verse-block, in-cell

// la escala graduada de WallTypst (capa `regla`): marcas, rótulos cada 5 y una marca destacada. `w`, `h` en pt; `k` la unidad
#let _ruler(ctx, props, w, h, k) = {
  let (ink, accent) = (ctx.tm.ink, ctx.tm.accent)
  let total = props.at("total", default: 30)
  let current = props.at("current", default: none)
  let step = w / calc.max(1, total - 1)
  let fs = 17 * k
  let base = h * 0.3
  let thick = 2 * k
  let label-font = (ctx.font)("annotation")
  let marks = range(1, total + 1).map(n => {
    let x = (n - 1) * step
    let major = n == 1 or calc.rem(n, 5) == 0
    let len = if major { h * 0.32 } else { h * 0.16 }
    let tick = place(top + left, line(start: (x, base - len), end: (x, base), stroke: (paint: ink, thickness: if major { thick } else { thick * 0.6 })))
    let label = if major and (current == none or calc.abs(n - current) > 2) {
      place(top + left, dx: x - fs * 2, dy: base + fs * 0.5, box(width: fs * 4, align(center,
        text(font: label-font, size: fs, fill: ink, number-width: "tabular", str(n)))))
    }
    tick + label
  }).join()
  let highlight = if current != none and current >= 1 and current <= total {
    let x = (current - 1) * step
    let fa = fs * 3.4
    place(top + left, line(start: (x, base - h * 0.62), end: (x, base + fs * 0.2), stroke: (paint: accent, thickness: thick * 2)))
    place(top + left, dx: x - fa * 2, dy: base + fs * 0.6, box(width: fa * 4, align(center,
      text(font: (ctx.font)("body"), size: fa, fill: accent, number-width: "tabular", str(current)))))
  }
  let axis = place(top + left, line(start: (0pt, base), end: (w, base), stroke: (paint: ink, thickness: thick)))
  box(width: w, height: h, axis + marks + highlight)
}

#let rules(ctx) = {
  let (width, height) = (ctx.width, ctx.height)
  let k = wall-k(ctx)
  let ku = k / 1pt
  let asp = aspect(width, height)
  let tm = ctx.tm
  let body = ctx.source.body
  let ref = if "work" in ctx.parts { ctx.parts.work.body } else { none }
  let cell = layout-grid(width / 1pt, height / 1pt, ku, (
    columns: pick((landscape: 12, ultrawide: 16, vertical: 6), asp), rows: pick((landscape: 10, vertical: 14), asp),
    gutter: 24, margin: pick((landscape: 90, vertical: 60), asp), safe: "desktop"))
  let rc = cell(pick((landscape: (row: 7, rows: 2), vertical: (row: 10, rows: 2)), asp))
  let rp = if "ruler" in ctx.parts { ctx.parts.ruler.props } else { (:) }
  place(top + left, dx: rc.x * 1pt, dy: rc.y * 1pt, _ruler(ctx, rp, rc.w * 1pt, rc.h * 1pt, k))
  if body != none {
    let c = cell(pick((landscape: (col: 3, span: 8, row: 1, rows: 6), ultrawide: (col: 4, span: 10, row: 1, rows: 6), vertical: (col: 1, span: 6, row: 2, rows: 8)), asp))
    in-cell(c, "bottom", verse-block(ctx, body, ref, k, width: c.w / ku, height: c.h / ku - 40, margin-x: 0, margin-y: 0, size: 60, min-size: 30,
      leading: 0.3, font: "body", ref-font: "annotation", ref-case: "upper", ref-tracking: 0.14, ref-step: 3.2, ref-min: 18, ref-color: tm.accent,
      gap: 34, align-to: center), inset: (bottom: 40), k: k)
  }
  wall-brand(ctx, k)
}

#let variant = (
  theme: (paper: rgb("#f1ece2"), ink: rgb("#1f1b17"), accent: rgb("#c4452b")),
  fonts: (body: "Fraunces", annotation: "DM Mono"),
  artboard: "desktop",
  known: ("ruler",),
  rules: rules,
)
