// ─────────────────────────────────────────────────────────────
//  presets/quotation/variants/aura.typ — variant: "aura"
//
//    aura      niebla de luz oscura (halos violeta, azul y ámbar), la
//              cita en Cormorant cursiva clara, el autor discreto
//
//  Lo común de la familia (ajuste, guías) está en
//  _atmospheric.typ. Procedencia: v1, carteles/_epigrafes-c.typ.
// ─────────────────────────────────────────────────────────────

#import "_atmospheric.typ": *

// ═════════════════════════════════════════════════════════════
//  aura
// ═════════════════════════════════════════════════════════════
#let aura(quotation, author: none, work: none, artboard: (1080, 1350), theme: none, font: f => f, brand: none, guides: false) = {
  let c = theme
  let (W, H) = dimensions(artboard)
  let k = scale-factor(artboard, base: (1080, 1350))
  let face = font("body")

  {
    set text(font: face, fill: c.ink, lang: "es", hyphenate: false)
    set par(spacing: 0pt)

    // ── la niebla: tres halos y un viñeteado ──
    let L = calc.max(W, H)
    _halo(W * 0.18, H * 0.16, L * 0.62, L * 0.52, c.deep, 85%)
    _halo(W * 0.88, H * 0.86, L * 0.66, L * 0.56, c.mist, 80%)
    _halo(W * 0.62, H * 0.56, L * 0.34, L * 0.26, c.accent, 16%)
    superbg.bg-vignette(color: c.paper, intensity: 70%, size: artboard)

    // ── la cita, el filete y el pie ──
    let width = W - 2 * 150pt * k
    let max-height = H - 2 * 230pt * k - 200pt * k
    let mn = _min-size(W, H: H)
    place(center + horizon, dy: -24pt * k, context {
      let t(s) = text(size: s, style: "italic", weight: 500, par(leading: 0.48em, quotation))
      let r = _fit-in(t, width, 82pt * k, align-to: center, max-height, mn, "aura")
      let (s, render) = (r.s, _ => r.q)
      let foot-s = calc.max(30pt * k, _min-size(W, H: H, px: 28))
      block(width: width, align(center, {
        let q = render(s)
        if guides { place(_guide-box(width, measure(q).height)) }
        q
        if author != none or work != none {
          v(52pt * k)
          line(length: 64pt * k, stroke: 1.2pt * k + c.accent)
          v(34pt * k)
        }
        if author != none {
          let a(t) = text(size: t, weight: 600, tracking: 0.24em, fill: c.accent, upper(author))
          a(_fit-width(a, foot-s, width))
        }
        if work != none {
          v(14pt * k)
          let o(t) = text(size: t, fill: c.quiet, work)
          o(_fit-width(o, foot-s * 1.15, width))
        }
      }))
    })
    if brand != none { place(bottom + center, dy: -70pt * k, brand) }
  }
}

// ═════════════════════════════════════════════════════════════
//  pizarra
// ═════════════════════════════════════════════════════════════

// La variante: su tema y sus fuentes por defecto, y las reglas (quotation.typ arma `ctx.page`).
#let variant = (
  theme: (paper: rgb("#0c0d16"), ink: rgb("#f1ebe0"), quiet: rgb("#aaa3b6"), accent: rgb("#c7a46c"), deep: rgb("#3b2b78"), mist: rgb("#17505f")),
  fonts: (body: "Cormorant Garamond"),
  rules: ctx => aura(..ctx.page),
)
