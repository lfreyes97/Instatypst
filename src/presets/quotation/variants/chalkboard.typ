// ─────────────────────────────────────────────────────────────
//  presets/quotation/variants/chalkboard.typ — variant: "chalkboard"
//
//    pizarra   pizarra verde con tiza: Caveat, marco de filetes trazado
//              a mano, polvo de tiza encima de todo
//
//  Lo común de la familia (ajuste, guías) está en
//  _atmospheric.typ. Procedencia: v1, carteles/_epigrafes-c.typ.
// ─────────────────────────────────────────────────────────────

#import "_atmospheric.typ": *

// Trazo de tiza de p0 a p1 (en pt): varias pasadas finas que tiemblan
// (una onda suave de amplitud y fase al azar) y se pasan un poco de largo.
#let _chalk(p0, p1, thickness, color, seed, passes: 3, tremor: 2.2pt) = {
  let r = _sequence(passes * 5, seed)
  let (x0, y0) = p0
  let (x1, y1) = p1
  let dx = x1 - x0
  let dy = y1 - y0
  let extent = calc.sqrt((dx / 1pt) * (dx / 1pt) + (dy / 1pt) * (dy / 1pt)) * 1pt
  let (ux, uy) = (dx / extent, dy / extent) // dirección
  let (nx, ny) = (-uy, ux) // normal
  for i in range(passes) {
    let (a, f, ph, excess, op) = r.slice(i * 5, i * 5 + 5)
    let amp = tremor * (0.4 + a)
    let cycles = 0.6 + 1.4 * f
    let ext0 = (excess - 0.5) * 10pt
    let ext1 = (r.at(calc.rem(i * 5 + 7, r.len())) - 0.5) * 10pt
    let n = 24
    let pts = range(n + 1).map(j => {
      let t = j / n
      let d = -ext0 + t * (extent + ext0 + ext1)
      let o = amp * calc.sin(2 * calc.pi * (cycles * t + ph)) + (i - (passes - 1) / 2) * thickness * 0.45
      (x0 + ux * d + nx * o, y0 + uy * d + ny * o)
    })
    place(top + left, curve(
      stroke: (paint: color.transparentize(30% + 40% * op), thickness: thickness * (0.55 + 0.5 * a), cap: "round", join: "round"),
      curve.move(pts.at(0)),
      ..pts.slice(1).map(p => curve.line(p)),
    ))
  }
}

// Rectángulo de tiza: cuatro trazos que se cruzan en las esquinas.
#let _chalk-frame(x, y, w, h, thickness, color, seed) = {
  _chalk((x, y), (x + w, y), thickness, color, seed)
  _chalk((x + w, y), (x + w, y + h), thickness, color, seed + 11)
  _chalk((x + w, y + h), (x, y + h), thickness, color, seed + 23)
  _chalk((x, y + h), (x, y), thickness, color, seed + 37)
}

#let chalkboard(quotation, author: none, work: none, artboard: (1080, 1350), theme: none, font: f => f, brand: none, guides: false) = {
  let c = theme
  let (W, H) = dimensions(artboard)
  let k = scale-factor(artboard, base: (1080, 1350))
  let face = font("body")
  let chalk = c.ink.transparentize(8%)

  {
    set text(font: face, fill: chalk, lang: "es", hyphenate: false)
    set par(spacing: 0pt)

    // ── la pizarra: borrones de tiza mal borrada y bordes en sombra ──
    let L = calc.max(W, H)
    _halo(W * 0.30, H * 0.30, L * 0.42, L * 0.16, c.ink, 7%)
    _halo(W * 0.74, H * 0.62, L * 0.46, L * 0.14, c.ink, 6%)
    _halo(W * 0.40, H * 0.86, L * 0.36, L * 0.10, c.ink, 5%)
    superbg.bg-vignette(color: c.deep, intensity: 80%, size: artboard)

    // ── marco de filetes, a tiza ──
    let m = 54pt * k
    _chalk-frame(m, m, W - 2 * m, H - 2 * m, 4pt * k, c.ink, 3)
    let m2 = m + 16pt * k
    _chalk-frame(m2, m2, W - 2 * m2, H - 2 * m2, 2.4pt * k, c.ink, 41)

    // ── la cita, a la izquierda; el autor, subrayado, a la derecha ──
    let width = W - 2 * 128pt * k
    let max-height = H - 2 * 200pt * k - 230pt * k
    let mn = _min-size(W, H: H, px: 44)
    place(center + horizon, dy: -20pt * k, context {
      let t(s) = text(size: s, weight: 500, par(leading: 0.42em, quotation))
      let r = _fit-in(t, width, 100pt * k, align-to: left, max-height, mn, "chalkboard")
      let (s, render) = (r.s, _ => r.q)
      let foot-s = calc.max(52pt * k, _min-size(W, H: H, px: 44))
      block(width: width, align(left, {
        let q = render(s)
        if guides { place(_guide-box(width, measure(q).height)) }
        q
        if author != none {
          v(56pt * k)
          let a(t) = text(size: t, weight: 600, [— ] + author)
          let t = _fit-width(a, foot-s, width)
          let w = measure(a(t)).width
          align(right, box({
            a(t)
            place(bottom + left, dy: 10pt * k, _chalk((0pt, 0pt), (w, -3pt * k), 3pt * k, c.ink, 59, passes: 2))
          }))
        }
        if work != none {
          v(if author != none { 30pt * k } else { 50pt * k })
          let o(t) = text(size: t, fill: c.accent, work)
          align(right, o(_fit-width(o, foot-s * 0.92, width)))
        }
      }))
    })
    if brand != none { place(bottom + center, dy: -96pt * k, brand) }

    // ── polvo de tiza encima de todo: rompe el trazo de las letras ──
    superbg.bg-pattern(pattern: "noise", color: c.deep, opacity: 45%, size: artboard)
  }
}

// La variante: su tema y sus fuentes por defecto, y las reglas (quotation.typ arma `ctx.page`).
#let variant = (
  theme: (paper: rgb("#24392f"), ink: rgb("#f2f0e6"), quiet: rgb("#c9d3c8"), accent: rgb("#eedb8e"), deep: rgb("#1a2a22")),
  fonts: (body: "Caveat"),
  rules: ctx => chalkboard(..ctx.page),
)
