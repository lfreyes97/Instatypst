// ─────────────────────────────────────────────────────────────
//  presets/quotation/variants/arches.typ — variant: "arches" (en v1 de inscription, "arches")
//
//    arcos    los arcos paralelos de mosaico (_arcs.typ) como un sol naciente
//             en una banda del 40 % de arriba; la cita, centrada en serif
//             (Fraunces), en el resto.
//
//  Lo común de la familia (ajuste, guías) está en
//  _geometric.typ. Procedencia: v1, carteles/_epigrafes-b.typ.
// ─────────────────────────────────────────────────────────────

#import "_geometric.typ": *

// ════════════════════════════════════════════════════════════
//  3 · arcos
// ════════════════════════════════════════════════════════════
// Una banda del 40 % de arriba con diez arcos paralelos (los de mosaico) en
// medio círculo, sobre una línea de horizonte, y un disco naranja en su
// centro: un sol que asoma. La banda recorta lo que sale por los lados. En
// el resto, la cita centrada en Fraunces y, debajo, el autor en versalitas
// espaciadas (naranja) y la obra en cursiva.
#let arches(quotation, author: none, work: none, artboard: (1080, 1350), theme: none, font: f => f, brand: none, guides: false) = {
  let caller = "arches"
  let (width, height, k, km, min-size) = _metrics(artboard)
  let c = theme
  let m = 84pt * k
  let H = height * 0.40
  let n = 10
  let cap = calc.min(H - 0.8 * m, width * 0.62) // borde de fuera del arco mayor
  let r0 = cap * 0.30
  let step = (cap - r0) / (n - 1 + 0.37)
  let thickness = 0.37 * step
  let style = (font: font("body"), weight: 400, tracking: -0.005em, fill: c.ink)

  context {
    // ── la banda ──
    place(top + left, box(width: width, height: H + thickness / 2, clip: true, {
      arcs((width / 2, H), r0 + thickness / 2, lines: n, step: step, thickness: thickness,
        from: 180deg, to: 360deg, color: c.quiet)
      let rd = r0 - 0.55 * step
      place(top + left, dx: width / 2 - rd, dy: H - rd, circle(radius: rd, fill: c.accent))
    }))
    place(top + left, dy: H - thickness / 2, rect(width: width, height: thickness, fill: c.quiet))

    // ── la firma ──
    let signature = if author == none and work == none { none } else {
      block(width: width - 2 * m, align(center, {
        set text(lang: "es", hyphenate: false)
        set par(leading: 0.5em, justify: false)
        if author != none { text(font: font("annotation"), size: 30pt * km, weight: 600, tracking: 0.22em, fill: c.accent, upper(author)) }
        if author != none and work != none { linebreak() }
        if work != none { text(font: font("body"), size: 36pt * km, fill: c.quiet, work) }
      }))
    }
    let fh = if signature == none { 0pt } else { measure(signature).height }
    let sep = if signature == none { 0pt } else { 64pt * k }
    let foot = if brand != none { measure(brand).height + 32pt * k } else { 0pt }

    // ── la cita ──
    let (y0, y1) = (H + 80pt * k, height - m - foot)
    let w = width - 2 * m
    let h = y1 - y0 - fh - sep
    let s = _fit-size(quotation, style, 0.36, w, h, 84pt * km, min-size, al: center)
    if s == none { s = _fit-size(quotation, style, 0.36, w, h, 84pt * km, min-size, al: center, floor: true); overflow(caller, min-size) }
    let b = _text-block(quotation, style, 0.36, w, s, al: center)
    let bh = measure(b).height
    let y = y0 + (y1 - y0 - bh - sep - fh) / 2
    place(top + left, dx: m, dy: y, b)
    if signature != none { place(top + left, dx: m, dy: y + bh + sep, signature) }
    if brand != none { place(bottom + center, dy: -m, brand) }
    if guides { _guide-box(m, y0, w, y1 - y0); _guide-box(0pt, 0pt, width, H, color: blue) }
  }
}

// La variante: su tema y sus fuentes por defecto, y las reglas (quotation.typ arma `ctx.page`).
#let variant = (
  theme: (paper: rgb("#002b38"), ink: rgb("#f1ede4"), quiet: rgb("#b3dcd4"), accent: rgb("#ff832a")),
  fonts: (body: "Fraunces 72pt", annotation: "Jost"),
  rules: ctx => arches(..ctx.page),
)
