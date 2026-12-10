// ─────────────────────────────────────────────────────────────
//  presets/quotation/variants/marginalia.typ — variant: "marginalia" (WallTypst `salmo-columna`; antes "psalm")
//
//  El verso justificado al centro, con el número y el capítulo a un lado (sacados de la
//  referencia, `#work[Salmos 46:10]`) y las referencias cruzadas al otro
//  (`#verse(xrefs: (…), xrefs-label: "Véase")[…]`: propiedades de la fuente de la cita).
// ─────────────────────────────────────────────────────────────

#import "../_wall.typ": wall-k, wall-brand, aspect, pick, legible
#import "/src/modules/superbg/lib.typ": superbg
#import "/src/modules/typography/typography.typ": glitcher
#import "/src/core/blocks.typ": verse-block

// «Salmos 46:10» → (libro, capítulo, versículo): WallTypst `ref-partes`
#let _ref-parts(r) = {
  let m = glitcher.plain(r).match(regex("^(.+?)\s+(\d+):(\d+)"))
  if m == none { none } else { (book: m.captures.at(0), chapter: m.captures.at(1), verse: m.captures.at(2)) }
}

#let rules(ctx) = {
  let (width, height) = (ctx.width, ctx.height)
  let k = wall-k(ctx)
  let asp = aspect(width, height)
  let size = (width / 1pt, height / 1pt)
  let tm = ctx.tm
  let body = ctx.source.body
  let ref = if "work" in ctx.parts { ctx.parts.work.body } else { none }
  place(top + left, superbg(((kind: "noise", color: rgb("#5a4a30"), opacity: 4%),), size: size))
  if body != none {
    let vp = ctx.source.props
    let note-w = pick((landscape: 160, vertical: 130), asp)
    let note-gap = pick((landscape: 40, vertical: 30), asp)
    let full = calc.min(pick((landscape: 1060, vertical: 900), asp), width / k - 2 * 80)
    let center-w = full - 2 * (note-w + note-gap)
    let rs = calc.max(20 * k, 60 * k / calc.pow(1.618, 2.6))
    let rp = if ref == none { none } else { _ref-parts(ref) }
    let font-body = (ctx.font)("body")
    let num = if rp != none { align(right, text(font: font-body, size: 64 * k, fill: tm.accent, number-width: "tabular", rp.verse)) }
    let cap = if rp != none { align(right, text(font: font-body, size: rs * 0.9, fill: tm.accent, tracking: 0.14em, upper(rp.book) + " " + rp.chapter)) }
    let xr = vp.at("xrefs", default: ())
    let notes = if xr.len() > 0 {
      stack(dir: ttb, spacing: rs * 0.7,
        text(font: font-body, size: rs * 0.8, fill: tm.accent, tracking: 0.16em, upper(vp.at("xrefs-label", default: "Véase"))),
        ..xr.map(r => text(font: font-body, size: 26 * k, fill: legible(tm.accent, tm.paper, tm.ink, rs), r)))
    }
    let center = verse-block(ctx, body, none, k, width: center-w, height: pick((landscape: 600, vertical: 1100), asp), margin-x: 0, margin-y: 80, size: 60,
      min-size: 30, leading: 0.42, font: "body", justify: true, hyphenate: true, parts: "text", align-to: left)
    glitcher.at(width, height, 0.5, 0.5, "center", grid(columns: (note-w * k, center-w * k, note-w * k), column-gutter: note-gap * k,
      stack(dir: ttb, spacing: rs * 0.6, ..(num, cap).filter(x => x != none)), center, notes))
  }
  wall-brand(ctx, k)
}

#let variant = (
  theme: (paper: rgb("#f4f0e8"), ink: rgb("#26221d"), accent: rgb("#9a3b28"), quiet: rgb("#7c7366")),
  fonts: (body: "EB Garamond 12"),
  artboard: "desktop",
  rules: rules,
)
