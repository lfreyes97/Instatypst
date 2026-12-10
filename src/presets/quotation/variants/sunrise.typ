// ─────────────────────────────────────────────────────────────
//  presets/quotation/variants/sunrise.typ — variant: "sunrise"
//
//    amanecer  banda horizontal de luz cálida sobre azul noche; la cita
//              en el horizonte (Fraunces), contrapunto de `luto`
//
//  Lo común de la familia (ajuste, guías) está en
//  _atmospheric.typ. Procedencia: v1, carteles/_epigrafes-c.typ.
// ─────────────────────────────────────────────────────────────

#import "_atmospheric.typ": *

// ═════════════════════════════════════════════════════════════
//  amanecer
// ═════════════════════════════════════════════════════════════
#let sunrise(quotation, author: none, work: none, artboard: (1080, 1350), theme: none, font: f => f, brand: none, guides: false) = {
  let c = theme
  let deep = c.at("deep", default: c.paper)
  let light = c.at("light", default: c.accent.lighten(50%))
  let (W, H) = dimensions(artboard)
  let k = scale-factor(artboard, base: (1080, 1350))
  let face = font("body")
  // La cita va sobre la luz: con un tema de tinta clara (los oscuros del
  // registro), se compone con el color de la noche, el que más contrasta
  // con el borde de la banda.
  let ink = (c.ink, c.paper, deep).sorted(key: x => -superbg.contrast(x, c.accent)).first()

  context {
    set text(font: face, fill: ink, lang: "es", hyphenate: false)
    set par(spacing: 0pt)

    let width = W - 2 * 130pt * k
    let pad = 64pt * k // de la cita al borde de la luz plena
    let fade-min = 150pt * k // degradado mínimo de la luz a la noche
    let foot-h = 190pt * k // sitio del autor, bajo la banda
    let max-height = H - 2 * (pad + fade-min) - 2 * foot-h
    let mn = _min-size(W, H: H)
    let t(s) = text(size: s, weight: 300, par(leading: 0.55em, quotation))
    let r = _fit-in(t, width, 76pt * k, align-to: center, max-height, mn, "sunrise")
    let (s, render) = (r.s, _ => r.q)
    let q = render(s)
    let ht = measure(q).height

    // ── el cielo: noche, luz en el horizonte, noche ──
    let yc = H * 0.47 // el horizonte
    let b0 = yc - ht / 2 - pad
    let b1 = yc + ht / 2 + pad
    let fade-arr = calc.min(360pt * k, b0 - foot-h * 0.2)
    let fade-ab = calc.min(190pt * k, H - b1 - foot-h)
    let pos(y) = calc.clamp(y / H, 0, 1) * 100%
    let mauve = color.mix((c.paper, 55%), (c.accent, 45%), space: oklab)
    let plum = color.mix((deep, 60%), (c.accent, 40%), space: oklab)
    place(rect(width: W, height: H, stroke: none, fill: gradient.linear(angle: 90deg, space: oklab,
      (c.paper, 0%),
      (c.paper, pos(b0 - fade-arr)),
      (mauve, pos(b0 - fade-arr * 0.42)),
      (c.accent, pos(b0)),
      (light, pos(yc)),
      (c.accent.darken(4%), pos(b1)),
      (plum, pos(b1 + fade-ab * 0.4)),
      (deep, pos(b1 + fade-ab)),
      (deep, 100%),
    )))
    // La línea del horizonte: un hilo de luz a todo el ancho, bajo la cita.
    place(top + left, dy: b1 + 1pt, rect(width: W, height: 1.4pt * k, fill: light.transparentize(35%)))

    place(top + center, dy: yc - ht / 2, {
      if guides { place(_guide-box(width, ht)) }
      q
    })

    // ── autor y obra, en la noche de abajo ──
    let foot-s = calc.max(28pt * k, _min-size(W, H: H, px: 28))
    place(top + center, dy: b1 + fade-ab + 34pt * k, block(width: width, align(center, {
      if author != none {
        let a(t) = text(font: font("annotation"), size: t, weight: 400, tracking: 0.3em, fill: c.quiet, upper(author))
        a(_fit-width(a, foot-s, width))
      }
      if work != none {
        v(16pt * k)
        let o(t) = text(size: t, weight: 300, fill: c.quiet, work)
        o(_fit-width(o, foot-s * 1.2, width))
      }
    })))
    if brand != none { place(bottom + center, dy: -70pt * k, brand) }
  }
}

// La variante: su tema y sus fuentes por defecto, y las reglas (quotation.typ arma `ctx.page`).
#let variant = (
  theme: (paper: rgb("#0a1332"), ink: rgb("#151a36"), quiet: rgb("#eadcc1"), accent: rgb("#f0a462"), deep: rgb("#110b23"), light: rgb("#fbe7c4")),
  fonts: (body: "Fraunces 72pt", annotation: "Jost"),
  rules: ctx => sunrise(..ctx.page),
)
