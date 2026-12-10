// ─────────────────────────────────────────────────────────────
//  presets/quotation/variants/bleed-rule.typ — variant: "bleed-rule" (en v1 de inscription, "lines")
//
//    lineas   fondo liso, un solo filete grueso que sangra por la izquierda y
//             la cita en un cuerpo enorme de Bodoni, apoyada abajo.
//
//  Lo común de la familia (ajuste, guías) está en
//  _geometric.typ. Procedencia: v1, carteles/_epigrafes-b.typ.
// ─────────────────────────────────────────────────────────────

#import "_geometric.typ": *

// ════════════════════════════════════════════════════════════
//  5 · lineas
// ════════════════════════════════════════════════════════════
// Nada más que un filete grueso arriba, sangrando por la izquierda, y la
// cita en Bodoni de cuerpo enorme apoyada sobre el autor, abajo. Un color y
// el fondo.
#let bleed-rule(quotation, author: none, work: none, artboard: (1080, 1350), theme: none, font: f => f, brand: none, guides: false) = {
  let caller = "bleed-rule"
  let (width, height, k, km, min-size) = _metrics(artboard)
  let c = theme
  // el estilo es el cuerpo enorme: no baja tanto como los otros
  let min-size = calc.max(min-size, 52pt * km)
  let m = 84pt * k
  let style = (font: font("body"), weight: 400, tracking: -0.015em, fill: c.ink)

  context {
    let thick = 20pt * k
    place(top + left, dy: m, rect(width: m + 0.26 * width, height: thick, fill: c.accent))

    let signature = if author == none and work == none { none } else {
      let parts = ()
      if author != none { parts.push(author) }
      if work != none { parts.push(work) }
      block(width: width - 2 * m - (if brand != none { 220pt * k } else { 0pt }),
        text(font: font("annotation"), size: 40pt * km, fill: c.quiet, lang: "es", hyphenate: false,
          par(leading: 0.45em, justify: false, parts.join([, ]))))
    }
    let fh = if signature == none { 0pt } else { measure(signature).height }
    let sep = if signature == none { 0pt } else { 64pt * k }
    let (y0, y1) = (m + thick + 96pt * k, height - m - fh - sep)
    let w = width - 2 * m
    let s = _fit-size(quotation, style, 0.16, w, y1 - y0, 200pt * km, min-size)
    if s == none { s = _fit-size(quotation, style, 0.16, w, y1 - y0, 200pt * km, min-size, floor: true); overflow(caller, min-size) }
    let b = _text-block(quotation, style, 0.16, w, s)
    place(top + left, dx: m, dy: y1 - measure(b).height, b)
    if signature != none { place(top + left, dx: m, dy: height - m - fh, signature) }
    if brand != none { place(bottom + right, dx: -m, dy: -m, brand) }
    if guides { _guide-box(m, y0, w, y1 - y0) }
  }
}

// La variante: su tema y sus fuentes por defecto, y las reglas (quotation.typ arma `ctx.page`).
#let variant = (
  theme: (paper: rgb("#2e0f10"), ink: rgb("#f3eadf"), quiet: rgb("#cdb3a4"), accent: rgb("#f3eadf")),
  fonts: (body: "Bodoni Moda 72pt", annotation: "Bodoni Moda 28pt"),
  rules: ctx => bleed-rule(..ctx.page),
)
