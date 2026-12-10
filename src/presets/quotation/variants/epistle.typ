// ─────────────────────────────────────────────────────────────
//  presets/quotation/variants/epistle.typ — variant: "epistle"
//
//    epistola   carta en papel verjurado: margen ancho con la obra como
//               nota de archivo, cuerpo con sangría y firma con rúbrica
//
//  Lo común de la familia (ajuste, guías) está en
//  _classic.typ. Procedencia: v1, carteles/_epigrafes-a.typ.
// ─────────────────────────────────────────────────────────────

#import "_classic.typ": *

// ═════════════════════════════════════════════════════════════
//  epistola — carta con margen ancho y firma con rúbrica
// ═════════════════════════════════════════════════════════════
// Rúbrica (paraph): sale del final de la firma, baja hacia la izquierda,
// hace un gancho y vuelve en un latigazo largo por debajo. Caja `w` × `h`.
#let _rubric(w, h, color, thickness) = box(width: w, height: h, curve(
  stroke: (paint: color, thickness: thickness, cap: "round", join: "round"),
  curve.move((w * 0.97, h * 0.04)),
  curve.cubic((w * 0.92, h * 0.55), (w * 0.62, h * 0.74), (w * 0.32, h * 0.66)),
  curve.cubic((w * 0.06, h * 0.58), (w * 0.02, h * 0.28), (w * 0.17, h * 0.26)),
  curve.cubic((w * 0.36, h * 0.24), (w * 0.52, h * 1.0), (w * 1.0, h * 0.80)),
))

#let epistle(quotation, author: none, work: none, artboard: (1080, 1350), theme: none, font: f => f, brand: none, guides: false) = {
  let caller = "epistle"
  let c = theme
  let (W, H) = dimensions(artboard)
  let k = scale-factor(artboard)
  let fx = artboard.at(0) / 1080

  let x0 = 300pt * fx // margen ancho
  let x1 = W - 104pt * fx
  let width = x1 - x0
  let y0 = 140pt * k
  let y1 = H - 130pt * k - (if brand != none { 60pt * k } else { 0pt })
  let height = y1 - y0

  {
    set text(font: font("body"), fill: c.ink, lang: "es", hyphenate: false)
    set par(spacing: 0pt)

    // ── Papel verjurado: puntizones finos, corondeles, pliegues en tercios ──
    let thin = c.deep.transparentize(62%)
    place(rect(width: 100%, height: 100%, fill: tiling(size: (W, 5pt * k),
      place(dy: 2pt * k, line(length: W, stroke: 0.5pt * k + thin)))))
    for i in range(calc.ceil(W / (96pt * fx))) {
      place(dx: 48pt * fx + i * 96pt * fx, line(start: (0pt, 0pt), end: (0pt, H), stroke: 1.2pt * k + c.deep.transparentize(58%)))
    }
    for t in (1 / 3, 2 / 3) {
      place(dy: H * t - 10pt * k, rect(width: W, height: 20pt * k, fill: gradient.linear(
        (c.paper.transparentize(100%), 0%), (c.deep.transparentize(55%), 50%),
        (c.paper.lighten(40%).transparentize(30%), 56%), (c.paper.transparentize(100%), 100%),
        angle: 90deg)))
    }

    // ── La carta: cuerpo con sangría y firma con rúbrica ──
    let letter-sheet(s) = block(width: width, {
      block({
        set text(size: s)
        set par(justify: true, leading: 0.72em)
        // (la sangría, a mano: `first-line-indent` no sangra el párrafo único)
        [#h(2.4em)#quotation]
      })
      if author != none {
        let f = text(style: "italic", size: s * 1.3, author)
        block(above: 1.3 * s, align(right, context {
          let w = measure(f).width
          box(stack(dir: ttb, spacing: 0.12 * s, align(right, f),
            align(right, _rubric(calc.max(w * 1.1, 200pt * k), s * 1.4, c.ink, calc.max(2.4pt * k, s * 0.06)))))
        }))
      }
    })
    place(top + left, dx: x0, dy: y0, box(width: width, height: height, align(horizon, context {
      _fitted(caller, letter-sheet, 60pt * k, height, 36pt * k)
    })))
    _guide-box(guides, x0, y0, width, height)

    // ── En el margen, la obra: nota de archivo a la altura del comienzo ──
    if work != none {
      let wn = x0 - 50pt * fx - 56pt * fx
      place(top + left, dx: 56pt * fx, dy: y0, box(width: wn, height: height, align(horizon, context {
        // a la altura de la primera línea de la carta
        let s = _fit-size(caller, letter-sheet, 60pt * k, height, 36pt * k)
        let hc = measure(letter-sheet(s)).height
        let note = block(width: wn, align(right, {
          text(size: 34pt * k, style: "italic", fill: c.accent, par(leading: 0.4em, work))
          block(above: 12pt * k, line(length: 46pt * k, stroke: 1.2pt * k + c.accent))
        }))
        let hn = measure(note).height
        // la caja centra la nota; se sube para alinear su arriba con la carta
        move(dy: -(hc - hn) / 2 + 0.18 * s, note)
      })))
    }
    if brand != none { place(bottom + right, dx: -104pt * fx, dy: -60pt * k, brand) }
  }
}

// La variante: su tema y sus fuentes por defecto, y las reglas (quotation.typ arma `ctx.page`).
#let variant = (
  theme: (paper: rgb("#f4f0e6"), ink: rgb("#1c2538"), quiet: rgb("#5f5c55"), accent: rgb("#8b3a26"), deep: rgb("#cfc8b8")),
  fonts: (body: "EB Garamond 12"),
  rules: ctx => epistle(..ctx.page),
)
