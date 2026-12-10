// ─────────────────────────────────────────────────────────────
//  presets/quotation/variants/marks.typ — las tres variantes de comilla gigante (de `anaglyph`)
//
//    variant         antes (anaglyph)   WallTypst        qué es
//    "giant-mark"    "quote"            cartel-cita      una comilla enorme sangrando por la esquina y la cita en mayúsculas
//    "paired-marks"  "quote-echo"       cartel-cita-eco  comilla de apertura (relleno) y de cierre (contorno), y la cita centrada
//    "opening-mark"  "quote-mark"       cita             viñeta y grano, una comilla sobre la cita, que va a la derecha
//
//  Roles de fuente: `display` (la comilla), `echo` (la comilla en contorno), `body` (la cita),
//  `annotation` (la firma). Roles de color: los cinco y `accent-2` (antes `tint-b`).
// ─────────────────────────────────────────────────────────────

#import "../_wall.typ": wall-k, wall-brand, aspect, pick
#import "/src/modules/superbg/lib.typ": superbg
#import "/src/core/blocks.typ": verse-block, in-cell, block-at, signature, glyph-at, wall-layout

#let _giant-mark(ctx) = {
  let (width, height) = (ctx.width, ctx.height)
  let k = wall-k(ctx)
  let ku = k / 1pt
  let asp = aspect(width, height)
  let size = (width / 1pt, height / 1pt)
  let seed = ctx.options.seed
  let tm = ctx.tm
  let body = ctx.source.body
  let with-text = body != none
  let (au, wk) = (if ctx.credit != none { (body: ctx.credit) }, ctx.parts.at("work", default: none))
  let cell = wall-layout(width, height, ku, asp, margin: (landscape: 90, vertical: 64))
  let gc = if with-text {
    cell((col: 1, span: pick((landscape: 5, ultrawide: 7, vertical: 6), asp), row: 1, rows: 4, bleed: true, safe: false))
  } else { cell((safe: false)) }
  glyph-at(ctx, "“", ((color: tm.accent),), k, (ctx.font)("display"), pick((landscape: 1500, vertical: 1300), asp),
    if with-text { 0 } else { 0.5 }, if with-text { 0 } else { 0.45 }, if with-text { "top-left" } else { "center" }, seed, "p.layers.1.pasadas",
    cell: gc, dx: if with-text { -60 } else { 0 }, dy: if with-text { -30 } else { 0 })
  place(top + left, superbg(((kind: "noise", color: black, opacity: 7%),), size: size))
  if with-text {
    let c = cell(pick((landscape: (col: 6, span: 7, row: 2, rows: 6), ultrawide: (col: 9, span: 8, row: 2, rows: 6), vertical: (col: 1, span: 6, row: 5, rows: 8)), asp))
    in-cell(c, if asp == "vertical" { "bottom-left" } else { "left" }, verse-block(ctx, body, none, k, width: c.w / ku, height: c.h / ku,
      margin-x: 0, margin-y: 0, size: 120, min-size: 56, leading: 0.2, font: "body", text-case: "upper", gap: 26, align-to: left,
      signature: signature(ctx, au, wk, k, size: 120, min-size: 20, step: 3.2, tracking: 0.14, weight: 600, source-style: "italic",
        author-color: tm.accent-2, source-color: tm.ink)))
  }
  wall-brand(ctx, k)
}

#let _paired-marks(ctx) = {
  let (width, height) = (ctx.width, ctx.height)
  let k = wall-k(ctx)
  let ku = k / 1pt
  let asp = aspect(width, height)
  let size = (width / 1pt, height / 1pt)
  let seed = ctx.options.seed
  let tm = ctx.tm
  let body = ctx.source.body
  let with-text = body != none
  let (au, wk) = (if ctx.credit != none { (body: ctx.credit) }, ctx.parts.at("work", default: none))
  let cell = wall-layout(width, height, ku, asp, margin: (landscape: 80, vertical: 56))
  let size-g = pick((landscape: 460, vertical: 400), asp)
  let c1 = cell(pick((landscape: (col: 2, span: 2, row: 1, rows: 3), ultrawide: (col: 3, span: 2, row: 1, rows: 3), vertical: (col: 1, span: 2, row: 2, rows: 3)), asp))
  let c2 = cell(pick((landscape: (col: 11, span: 2, row: 6, rows: 3), ultrawide: (col: 13, span: 2, row: 6, rows: 3), vertical: (col: 5, span: 2, row: 10, rows: 3)), asp))
  glyph-at(ctx, "“", ((color: tm.accent),), k, (ctx.font)("display"), size-g, 0, 0, "top-left", seed, "p.layers.1.pasadas",
    cell: c1, dy: -30, weight: 700)
  glyph-at(ctx, "”", ((color: tm.ink, stroke: tm.ink, width: 2.4, fill: false),), k, (ctx.font)("echo"), size-g, 1, 1, "bottom-right", seed,
    "p.layers.2.pasadas", cell: c2)
  place(top + left, superbg(((kind: "noise", color: rgb("#3a2f20"), opacity: 6%),), size: size))
  if with-text {
    let c = cell(pick((landscape: (col: 4, span: 7, row: 2, rows: 6), ultrawide: (col: 6, span: 8, row: 2, rows: 6), vertical: (col: 1, span: 6, row: 4, rows: 6)), asp))
    in-cell(c, "center", verse-block(ctx, body, none, k, width: c.w / ku, height: c.h / ku, margin-x: 0, margin-y: 0, size: 70, min-size: 34,
      leading: 0.3, font: "body", gap: 22, align-to: center,
      signature: signature(ctx, au, wk, k, size: 70, min-size: 20, step: 3.2, tracking: 0.14, weight: 600, source-style: "italic",
        align-to: center, author-color: tm.accent, source-color: tm.quiet)))
  }
  wall-brand(ctx, k)
}

#let _opening-mark(ctx) = {
  let (width, height) = (ctx.width, ctx.height)
  let k = wall-k(ctx)
  let ku = k / 1pt
  let asp = aspect(width, height)
  let size = (width / 1pt, height / 1pt)
  let seed = ctx.options.seed
  let tm = ctx.tm
  let body = ctx.source.body
  let with-text = body != none
  let (au, wk) = (if ctx.credit != none { (body: ctx.credit) }, ctx.parts.at("work", default: none))
  place(top + left, superbg(((kind: "noise", color: black, opacity: 9%), (kind: "vignette", color: black, intensity: 30%)), size: size))
  // (la comilla de fondo solo se dibuja sin texto)
  if body == none {
    glyph-at(ctx, "“", ((color: tm.ink, opacity: 10%),), k, (ctx.font)("display"), 900, pick((landscape: 0.7, vertical: 0.55), asp), 0.42, "center", seed, "p.layers.2.pasadas")
  } else {
    let mark = move(dx: -6 * k, text(font: (ctx.font)("display"), size: 360 * k, fill: tm.accent, top-edge: "bounds", bottom-edge: "bounds", "“"))
    block-at("right", 110, 110, k, verse-block(ctx, body, none, k, width: pick((landscape: 780, vertical: 860), asp),
      height: pick((landscape: 640, vertical: 1000), asp), margin-x: 110, margin-y: 110, size: 60, min-size: 28, weight: 400, leading: 0.3,
      font: "body", gap: 30, align-to: left, mark: mark,
      signature: signature(ctx, au, wk, k, size: 60, min-size: 20, step: 2, tracking: 0.04, weight: 400, font: "annotation", case: "smallcaps",
        dash: "— ", source-style: "italic", author-color: tm.accent, source-color: tm.ink)))
  }
  wall-brand(ctx, k)
}

#let variants = (
  giant-mark: (
    theme: (paper: rgb("#2343b3"), ink: rgb("#f5eee2"), accent: rgb("#1c389b"), accent-2: rgb("#ffc94a")),
    fonts: (display: "DM Serif Display", body: "Bebas Neue", annotation: "Hanken Grotesk"),
    artboard: "desktop",
    rules: _giant-mark,
  ),
  paired-marks: (
    theme: (paper: rgb("#f4eee3"), ink: rgb("#1b1714"), quiet: rgb("#6f6252"), accent: rgb("#b5442f")),
    fonts: (display: "Bodoni Moda", echo: "Cormorant Garamond", body: "Fraunces", annotation: "Hanken Grotesk"),
    artboard: "desktop",
    rules: _paired-marks,
  ),
  opening-mark: (
    theme: (paper: rgb("#6e2a1e"), ink: rgb("#f3ead9"), accent: rgb("#e9b54c")),
    fonts: (display: "DM Serif Display", body: "Fraunces", annotation: "Fraunces"),
    artboard: "desktop",
    rules: _opening-mark,
  ),
)
