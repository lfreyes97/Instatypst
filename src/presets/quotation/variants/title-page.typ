// ─────────────────────────────────────────────────────────────
//  presets/quotation/variants/title-page.typ — variant: "title-page"
//
//    portada    portada de libro del XVII: orla de filete doble, cabecera
//               de florones, primera palabra en versalitas rojas, pie de
//               imprenta con autor y obra
//
//  Lo común de la familia (ajuste, guías) está en
//  _classic.typ. Procedencia: v1, carteles/_epigrafes-a.typ.
// ─────────────────────────────────────────────────────────────

#import "_classic.typ": *

// ═════════════════════════════════════════════════════════════
//  portada — portada tipográfica de libro del XVII
// ═════════════════════════════════════════════════════════════
#let title-page(quotation, author: none, work: none, artboard: (1080, 1350), theme: none, font: f => f, brand: none, guides: false) = {
  let caller = "title-page"
  let c = theme
  let (W, H) = dimensions(artboard)
  let k = scale-factor(artboard)
  let brand-height = if brand != none { 50pt * k } else { 0pt }

  let m = 52pt * k // la orla
  let x0 = m + 78pt * k
  let width = W - 2 * x0
  let y-head = m + 56pt * k
  // el pie de imprenta, contado desde abajo: filetes + autor + obra
  let foot-height = 8pt * k + (if author != none { 96pt * k } else { 0pt }) + (if work != none { 66pt * k } else { 0pt })
  let y-foot = H - m - 62pt * k - brand-height // borde de abajo del pie
  let y0 = y-head + 110pt * k
  let y1 = y-foot - foot-height - 60pt * k

  // primera palabra (en versalitas rojas, más grande) y el resto
  let (first-part, rest, _) = _split(quotation, 1)

  {
    set text(font: font("body"), fill: c.ink, lang: "es", hyphenate: false)
    set par(spacing: 0pt)

    // ── Orla: filete doble, grueso fuera y fino dentro ──
    place(top + left, dx: m, dy: m, rect(width: W - 2 * m, height: H - 2 * m, stroke: 6pt * k + c.deep))
    place(top + left, dx: m + 13pt * k, dy: m + 13pt * k,
      rect(width: W - 2 * m - 26pt * k, height: H - 2 * m - 26pt * k, stroke: 1.6pt * k + c.deep))

    // ── Cabecera de florones entre filetes ──
    place(top + left, dx: x0, dy: y-head, fl.headpiece(width, c.accent, band: "palmettes", rule: c.ink, height: 34pt * k))

    // ── La cita: primera palabra en mayúsculas rojas; el resto, centrado;
    // debajo, filete — cruz — filete ──
    let compose(s) = block(width: width, align(center, {
      block(text(font: font("display"), size: s * 1.9, fill: c.accent, tracking: 0.08em, upper(first-part)))
      if rest != none {
        block(above: 0.5 * s, text(size: s, par(leading: 0.5em, rest)))
      }
      block(above: 0.9 * s, fl.separator(5.5 * s, c.ink, ornament: "cross", height: 0.5 * s, thickness: 1pt * k))
    }))
    place(top + left, dx: x0, dy: y0, box(width: width, height: y1 - y0, align(horizon, context {
      _fitted(caller, compose, 66pt * k, y1 - y0, 36pt * k)
    })))
    _guide-box(guides, x0, y0, width, y1 - y0)

    // ── Pie de imprenta: filetes, AUTOR, obra ──
    place(bottom + left, dx: x0, dy: -(H - y-foot), block(width: width, align(center, {
      line(length: width, stroke: 2.4pt * k + c.ink)
      v(5pt * k)
      line(length: width, stroke: 0.8pt * k + c.ink)
      if author != none {
        block(above: 42pt * k, text(font: font("annotation"), size: 46pt * k, tracking: 0.12em, author))
      }
      if work != none {
        block(above: 24pt * k, text(font: font("credit"), size: 40pt * k, fill: c.accent, _work(work)))
      }
    })))
    _guide-box(guides, x0, y-foot - foot-height, width, foot-height)
    if brand != none { place(bottom + center, dy: -m - 34pt * k, brand) }
  }
}

// La variante: su tema y sus fuentes por defecto, y las reglas (quotation.typ arma `ctx.page`).
#let variant = (
  theme: (paper: rgb("#f2ede2"), ink: rgb("#15120e"), quiet: rgb("#4a433a"), accent: rgb("#b0231a"), deep: rgb("#15120e")),
  fonts: (body: "IM FELL Double Pica", display: "IM FELL French Canon SC", annotation: "IM FELL English SC", credit: "IM FELL English"),
  rules: ctx => title-page(..ctx.page),
)
