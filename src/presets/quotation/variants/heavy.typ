// ─────────────────────────────────────────────────────────────
//  presets/quotation/variants/heavy.typ — variant: "heavy" (en v1 de inscription, "leaves")
//
//    hojas    la flor de cuatro hojas (_leaf-pieces.typ) como firma pequeña
//             junto al autor; la cita, un bloque pesado de sans (Poppins 800)
//             que llena la caja de arriba.
//
//  Lo común de la familia (ajuste, guías) está en
//  _geometric.typ. Procedencia: v1, carteles/_epigrafes-b.typ.
// ─────────────────────────────────────────────────────────────

#import "_geometric.typ": *

// ════════════════════════════════════════════════════════════
//  1 · hojas
// ════════════════════════════════════════════════════════════
// Papel blanco; la cita en Poppins 800, apretada, llena la caja de arriba.
// Abajo a la izquierda, la flor de cuatro hojas (amarillo y azul, el hueco
// del color del papel) y, a su lado, el autor en versalitas y la obra.
#let heavy(quotation, author: none, work: none, artboard: (1080, 1350), theme: none, font: f => f, brand: none, guides: false) = {
  let caller = "heavy"
  let (width, height, k, km, min-size) = _metrics(artboard)
  let c = theme
  let m = 88pt * k
  let side = 56pt * k // la flor mide 2 lados
  let style = (font: font("body"), weight: 800, tracking: -0.025em, fill: c.ink)

  context {
    // ── la firma ──
    let signature-text = {
      set text(font: font("body"), fill: c.ink, lang: "es")
      if author != none { text(size: 36pt * km, weight: 700, tracking: 0.08em, upper(author)) }
      if author != none and work != none { linebreak() }
      if work != none { text(size: 36pt * km, weight: 400, fill: c.quiet, work) }
    }
    let tw = width - 2 * m - 2 * side - 32pt * k - (if brand != none { 200pt * k } else { 0pt })
    let ft = block(width: tw, par(leading: 0.45em, justify: false, signature-text))
    let fh = calc.max(2 * side, measure(ft).height)
    let fy = height - m - fh
    place(top + left, dx: m, dy: fy + fh - 2 * side, flower(side, c.accent, c.deep, c.paper))
    if author != none or work != none {
      place(top + left, dx: m + 2 * side + 32pt * k, dy: fy + fh - measure(ft).height, ft)
    }
    if brand != none { place(bottom + right, dx: -m, dy: -m, brand) }

    // ── la cita ──
    let (x, y, w) = (m, m, width - 2 * m)
    let h = fy - 72pt * k - y
    let s = _fit-size(quotation, style, 0.24, w, h, 170pt * km, min-size)
    if s == none { s = _fit-size(quotation, style, 0.24, w, h, 170pt * km, min-size, floor: true); overflow(caller, min-size) }
    place(top + left, dx: x, dy: y, _text-block(quotation, style, 0.24, w, s))
    if guides { _guide-box(x, y, w, h); _guide-box(m, fy, width - 2 * m, fh, color: blue) }
  }
}

// La variante: su tema y sus fuentes por defecto, y las reglas (quotation.typ arma `ctx.page`).
#let variant = (
  theme: (paper: rgb("#ffffff"), ink: rgb("#000000"), quiet: rgb("#111111"), accent: rgb("#f9c90f"), deep: rgb("#2a3ed3")),
  fonts: (body: "Poppins"),
  rules: ctx => heavy(..ctx.page),
)
