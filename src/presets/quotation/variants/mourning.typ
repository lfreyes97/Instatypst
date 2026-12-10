// ─────────────────────────────────────────────────────────────
//  presets/quotation/variants/mourning.typ — variant: "mourning"
//
//    luto      negro total, una cruz fina dorada y la cita en blanco
//              (Bodoni Moda): la máxima solemnidad
//
//  Lo común de la familia (ajuste, guías) está en
//  _atmospheric.typ. Procedencia: v1, carteles/_epigrafes-c.typ.
// ─────────────────────────────────────────────────────────────

#import "_atmospheric.typ": *

// ═════════════════════════════════════════════════════════════
//  luto
// ═════════════════════════════════════════════════════════════
#let mourning(quotation, author: none, work: none, artboard: (1080, 1350), theme: none, font: f => f, brand: none, guides: false) = {
  let c = theme
  let (W, H) = dimensions(artboard)
  let k = scale-factor(artboard, base: (1080, 1350))
  let face = font("body")

  {
    set text(font: face, fill: c.ink, lang: "es", hyphenate: false)
    set par(spacing: 0pt)

    // La cruz: latina, de trazo fino, en oro.
    let (cw, ch, g) = (58pt * k, 132pt * k, 2.6pt * k)
    let cross = box(width: cw, height: ch, {
      place(top + center, rect(width: g, height: ch, fill: c.accent))
      place(top + center, dy: ch * 0.27, rect(width: cw, height: g, fill: c.accent))
    })

    let width = W - 2 * 170pt * k
    let max-height = H - 2 * 120pt * k - ch - 110pt * k - 190pt * k
    let mn = _min-size(W, H: H)
    place(center + horizon, dy: -30pt * k, context {
      let t(s) = text(size: s, tracking: 0.005em, par(leading: 0.72em, quotation))
      let r = _fit-in(t, width, 64pt * k, align-to: center, max-height, mn, "mourning")
      let (s, render) = (r.s, _ => r.q)
      let foot-s = calc.max(30pt * k, _min-size(W, H: H, px: 30))
      block(width: width, align(center, {
        cross
        v(96pt * k)
        let q = render(s)
        if guides { place(_guide-box(width, measure(q).height)) }
        q
        if author != none {
          v(84pt * k)
          let a(t) = text(size: t, tracking: 0.32em, fill: c.accent, upper(author))
          a(_fit-width(a, foot-s, width))
        }
        if work != none {
          v(18pt * k)
          let o(t) = text(size: t, fill: c.quiet, work)
          o(_fit-width(o, foot-s * 1.05, width))
        }
      }))
    })
    if brand != none { place(bottom + center, dy: -70pt * k, brand) }
  }
}

// La variante: su tema y sus fuentes por defecto, y las reglas (quotation.typ arma `ctx.page`).
#let variant = (
  theme: (paper: rgb("#000000"), ink: rgb("#f6f4ef"), quiet: rgb("#8f8a81"), accent: rgb("#bf9d5c")),
  fonts: (body: "Bodoni Moda 28pt"),
  rules: ctx => mourning(..ctx.page),
)
