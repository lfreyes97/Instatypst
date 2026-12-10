// ─────────────────────────────────────────────────────────────
//  presets/quotation/variants/museum-label.typ — variant: "museum-label" (en v1 de inscription, "cartouche")
//
//    cartela    cartela de museo: pared blanca, bloque pequeño de sans
//               fina abajo a la izquierda, mucho aire
//
//  Lo común de la familia (ajuste, guías) está en
//  _classic.typ. Procedencia: v1, carteles/_epigrafes-a.typ.
// ─────────────────────────────────────────────────────────────

#import "_classic.typ": *

// ═════════════════════════════════════════════════════════════
//  cartela — cartela de museo
// ═════════════════════════════════════════════════════════════
#let museum-label(quotation, author: none, work: none, artboard: (1080, 1350), theme: none, font: f => f, brand: none, guides: false) = {
  let caller = "museum-label"
  let c = theme
  let (W, H) = dimensions(artboard)
  let k = scale-factor(artboard)
  let fx = artboard.at(0) / 1080

  let x0 = 100pt * fx
  let width = calc.min(600pt * fx, W - 2 * x0)
  let y-low = H - 112pt * k
  let max-height = H * 0.58

  {
    set text(font: font("body"), fill: c.ink, lang: "es", hyphenate: false)
    set par(spacing: 0pt)

    let text-block(s) = block(width: width, {
      if author != none { block(text(size: 36pt * k, weight: 600, author)) }
      if work != none { block(above: 14pt * k, text(size: 34pt * k, weight: 300, fill: c.quiet, _work(work))) }
      if author != none or work != none {
        block(above: 36pt * k, below: 36pt * k, line(length: 64pt * k, stroke: 1.5pt * k + c.accent))
      }
      if quotation != none { block(text(size: s, weight: 300, par(leading: 0.6em, [«#quotation»]))) }
    })
    place(bottom + left, dx: x0, dy: -(H - y-low), context {
      _fitted(caller, text-block, 40pt * k, max-height, 34pt * k)
    })
    _guide-box(guides, x0, y-low - max-height, width, max-height)
    if brand != none { place(bottom + right, dx: -x0, dy: -(H - y-low), brand) }
  }
}

// La variante: su tema y sus fuentes por defecto, y las reglas (quotation.typ arma `ctx.page`).
#let variant = (
  theme: (paper: rgb("#efede8"), ink: rgb("#1d1d1b"), quiet: rgb("#55534e"), accent: rgb("#8f8b83"), deep: rgb("#1d1d1b")),
  fonts: (body: "Hanken Grotesk"),
  rules: ctx => museum-label(..ctx.page),
)
