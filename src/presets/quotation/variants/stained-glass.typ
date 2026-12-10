// ─────────────────────────────────────────────────────────────
//  presets/quotation/variants/stained-glass.typ — variant: "stained-glass"
//
//    vitral    fondo de celosía de fleurones, orla de damasco en oro y
//              filete rojo; la cita en el óvalo central (IM FELL)
//
//  Lo común de la familia (ajuste, guías) está en
//  _atmospheric.typ. Procedencia: v1, carteles/_epigrafes-c.typ.
// ─────────────────────────────────────────────────────────────

#import "_atmospheric.typ": *

// ═════════════════════════════════════════════════════════════
//  vitral
// ═════════════════════════════════════════════════════════════
#let stained-glass(quotation, author: none, work: none, artboard: (1080, 1350), theme: none, font: f => f, brand: none, guides: false) = {
  let c = theme
  let crimson = c.at("crimson", default: c.accent)
  let deep = c.at("deep", default: c.paper.darken(40%))
  let (W, H) = dimensions(artboard)
  let k = scale-factor(artboard, base: (1080, 1350))
  let face = font("body")

  {
    set text(font: face, fill: c.ink, lang: "es", hyphenate: false)
    set par(spacing: 0pt)

    // ── marco: orla de damasco en oro, filete rojo, filete de oro ──
    let m = 30pt * k
    let G = 34pt * k
    place(top + left, dx: m, dy: m, fl.border("damask", W - 2 * m, H - 2 * m, c.accent, thickness: G))
    let r1 = m + G + 7pt * k
    place(top + left, dx: r1, dy: r1, rect(width: W - 2 * r1, height: H - 2 * r1, stroke: 9pt * k + crimson))
    let r2 = r1 + 9pt * k
    place(top + left, dx: r2, dy: r2, rect(width: W - 2 * r2, height: H - 2 * r2, stroke: 1.6pt * k + c.accent))

    // ── el campo: celosía de fleurones, como plomo de vidriera ──
    let F = r2 + 6pt * k
    let (fw, fh) = (W - 2 * F, H - 2 * F)
    let mesh = color.mix((c.paper, 62%), (c.accent, 38%), space: oklab)
    place(top + left, dx: F, dy: F, fl.diaper(fl.f1, "C", fw, fh, 56pt * k, mesh))

    // ── rosetas en las esquinas del campo ──
    let side = 92pt * k
    let e = 26pt * k
    for (al, dx, dy) in ((top + left, F + e, F + e), (top + right, -(F + e), F + e),
      (bottom + left, F + e, -(F + e)), (bottom + right, -(F + e), -(F + e))) {
      place(al, dx: dx, dy: dy, box(fill: deep, inset: 8pt * k, fl.rosette(side, c.accent, kind: "medallion")))
    }

    // ── el óvalo ──
    let rx = fw / 2 - 58pt * k
    let ry = fh / 2 - 58pt * k
    let oval(d, ..args) = place(center + horizon, ellipse(width: 2 * (rx + d), height: 2 * (ry + d), ..args))
    oval(16pt * k, fill: deep, stroke: none)
    oval(11pt * k, stroke: 9pt * k + crimson)
    oval(4pt * k, stroke: 2.4pt * k + c.accent)
    oval(-8pt * k, stroke: 0.9pt * k + c.accent)

    // ── la cita, en el rectángulo inscrito en el óvalo ──
    let width = rx * 1.36
    let max-height = ry * 1.36
    let mn = _min-size(W, H: H)
    place(center + horizon, context {
      let foot-s = calc.max(32pt * k, _min-size(W, H: H, px: 28))
      let head = fl.ornament("cross", 40pt * k, c.accent)
      let foot = {
        if author != none or work != none {
          v(40pt * k)
          fl.separator(200pt * k, c.accent, ornament: "rose", height: 22pt * k, thickness: 1pt * k)
        }
        if author != none {
          v(28pt * k)
          let a(t) = text(font: font("annotation"), size: t, tracking: 0.08em, fill: c.accent, author)
          a(_fit-width(a, foot-s * 1.1, width))
        }
        if work != none {
          v(12pt * k)
          let o(t) = text(size: t, fill: c.quiet, work)
          o(_fit-width(o, foot-s, width))
        }
      }
      let fixed = measure(block(width: width, align(center, head + v(34pt * k) + foot))).height
      let t(s) = text(size: s, par(leading: 0.5em, quotation))
      let r = _fit-in(t, width, 68pt * k, align-to: center, max-height - fixed, mn, "stained-glass")
      let (s, render) = (r.s, _ => r.q)
      block(width: width, align(center, {
        if guides { place(center + horizon, _guide-box(width, max-height)) }
        head
        v(34pt * k)
        render(s)
        foot
      }))
    })
    if brand != none { place(bottom + center, dy: -(F + 20pt * k), brand) }
  }
}

// La variante: su tema y sus fuentes por defecto, y las reglas (quotation.typ arma `ctx.page`).
#let variant = (
  theme: (paper: rgb("#13234c"), ink: rgb("#f3ead2"), quiet: rgb("#d9c99c"), accent: rgb("#c99b3e"), deep: rgb("#0b1532"), crimson: rgb("#8c1b22")),
  fonts: (body: "IM FELL Double Pica", annotation: "IM FELL Double Pica SC"),
  rules: ctx => stained-glass(..ctx.page),
)
