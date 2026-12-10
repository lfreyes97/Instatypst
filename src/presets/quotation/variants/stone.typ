// ─────────────────────────────────────────────────────────────
//  presets/quotation/variants/stone.typ — variant: "stone" (en v1 de inscription, "headstone")
//
//    lapida     inscripción en piedra: mayúsculas romanas espaciadas,
//               letra incisa (sombra y luz), el autor como «fecit»
//
//  Lo común de la familia (ajuste, guías) está en
//  _classic.typ. Procedencia: v1, carteles/_epigrafes-a.typ.
// ─────────────────────────────────────────────────────────────

#import "_classic.typ": *

// ═════════════════════════════════════════════════════════════
//  lapida — inscripción grabada en piedra
// ═════════════════════════════════════════════════════════════
// Letra incisa, en un bloque de ancho `ancho`: la luz del bisel debajo,
// corrida abajo a la derecha, y la sombra del surco encima.
#let _incised(body, c, k, width) = block(width: width, {
  place(top + left, dx: 1.3pt * k, dy: 1.7pt * k, block(width: width, align(center, text(fill: c.accent.transparentize(30%), body))))
  align(center, text(fill: c.ink, body))
})

#let stone(quotation, author: none, work: none, artboard: (1080, 1350), theme: none, font: f => f, brand: none, guides: false) = {
  let caller = "stone"
  let c = theme
  let (W, H) = dimensions(artboard)
  let k = scale-factor(artboard)
  let brand-height = if brand != none { 50pt * k } else { 0pt }
  let m = 64pt * k // la moldura
  let x0 = m + 72pt * k
  let width = W - 2 * x0
  let signature = author != none or work != none
  let foot-height = if signature { 30pt * k + (if author != none { 76pt * k } else { 0pt }) + (if work != none { 58pt * k } else { 0pt }) } else { 0pt }
  let y-foot = H - m - 84pt * k - brand-height
  let y0 = m + 92pt * k
  let y1 = y-foot - foot-height - 56pt * k

  {
    set text(font: font("body"), fill: c.ink, lang: "es", hyphenate: false)
    set par(spacing: 0pt)

    // ── Piedra: vetas, grano y canto oscurecido ──
    superbg.bg-mesh(
      (c.paper.darken(14%), c.paper.lighten(14%), c.paper.darken(9%), c.paper.lighten(10%), c.paper.darken(12%)),
      seed: 23, size: artboard,
    )
    place(rect(width: 100%, height: 100%, fill: c.paper.transparentize(45%)))
    superbg.bg-pattern(pattern: "noise", color: c.ink, opacity: 34%, size: artboard)
    superbg.bg-vignette(color: c.ink, intensity: 26%, size: artboard)

    // ── Moldura tallada: surcos con sombra y luz ──
    let frame-line(d, thickness, shadow, glow) = {
      let (w, h) = (W - 2 * (m + d), H - 2 * (m + d))
      place(top + left, dx: m + d + thickness * 0.8, dy: m + d + thickness * 0.8, rect(width: w, height: h, stroke: thickness + glow))
      place(top + left, dx: m + d, dy: m + d, rect(width: w, height: h, stroke: thickness + shadow))
    }
    frame-line(0pt, 3.2pt * k, c.deep.darken(30%), c.accent.transparentize(30%))
    frame-line(18pt * k, 1.4pt * k, c.deep.darken(20%), c.accent.transparentize(45%))

    // ── La inscripción: mayúsculas romanas espaciadas, centradas ──
    let compose(s) = {
      set text(size: s, tracking: 0.14em)
      set par(leading: 0.8em)
      _incised(upper(quotation), c, k, width)
    }
    place(top + left, dx: x0, dy: y0, box(width: width, height: y1 - y0, align(horizon, context {
      _fitted(caller, compose, 68pt * k, y1 - y0, 36pt * k)
    })))
    _guide-box(guides, x0, y0, width, y1 - y0)

    // ── Firma: filete inciso, AUTOR · FECIT, obra ──
    if signature {
      place(bottom + left, dx: x0, dy: -(H - y-foot), block(width: width, {
        set par(leading: 0.6em)
        align(center, box(width: 120pt * k, height: 6pt * k, {
          place(dy: 3.2pt * k, line(length: 120pt * k, stroke: 2pt * k + c.accent.transparentize(30%)))
          place(dy: 1.6pt * k, line(length: 120pt * k, stroke: 2pt * k + c.deep.darken(30%)))
        }))
        if author != none {
          block(above: 30pt * k, text(size: 40pt * k, tracking: 0.24em, _incised([#upper(author) · FECIT], c, k, width)))
        }
        if work != none {
          block(above: 22pt * k, text(size: 34pt * k, tracking: 0.3em, _incised(upper(work), c, k, width)))
        }
      }))
      _guide-box(guides, x0, y-foot - foot-height, width, foot-height)
    }
    if brand != none { place(bottom + center, dy: -m - 34pt * k, brand) }
  }
}

// La variante: su tema y sus fuentes por defecto, y las reglas (quotation.typ arma `ctx.page`).
#let variant = (
  theme: (paper: rgb("#b7b2a8"), ink: rgb("#2e2b27"), quiet: rgb("#45413b"), accent: rgb("#e6e2da"), deep: rgb("#8a857b")),
  fonts: (body: "Marcellus"),
  rules: ctx => stone(..ctx.page),
)
