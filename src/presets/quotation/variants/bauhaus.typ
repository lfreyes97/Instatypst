// ─────────────────────────────────────────────────────────────
//  presets/quotation/variants/bauhaus.typ — variant: "bauhaus" (en v1 de inscription, "bauhaus")
//
//    bauhaus  cuadrado, círculo, cuña y barra apoyados en una línea de tierra
//             (la construcción de carteles.bauhaus); bajo la tierra, la cita
//             en columna (Jost) y el autor en la columna estrecha de al lado.
//
//  Lo común de la familia (ajuste, guías) está en
//  _geometric.typ. Procedencia: v1, carteles/_epigrafes-b.typ.
// ─────────────────────────────────────────────────────────────

#import "_geometric.typ": *

// ════════════════════════════════════════════════════════════
//  2 · bauhaus
// ════════════════════════════════════════════════════════════
// La construcción de carteles.bauhaus, en pequeño: un cuadrado rojo apoyado
// en la tierra, el círculo amarillo con centro en su esquina de arriba a la
// derecha (tangente a la misma tierra), una barra negra que nace en el
// margen y pasa por ese centro, y la cuña azul entre la tierra y la barra.
// La tierra es un filete a todo el ancho útil. Debajo, dos columnas: la
// cita (Jost 500) en la ancha y el autor en la estrecha, tras un cuadradito
// rojo. La tierra baja lo que la cita deje (entre el 50 y el 28 % del alto).
#let _bauhaus-shapes(c, width, gt, m, u, k) = {
  let min-slant = 22deg
  let L = calc.min(0.34 * u, (gt - 0.7 * m) / 2)
  let sx-slant = m + L / calc.tan(min-slant) - L
  let sx-bleed = width - 1.8 * L
  let sx = if sx-slant >= sx-bleed { sx-bleed } else { calc.min(sx-slant, width - m - 2 * L) }
  let sx = calc.max(width * 0.30, sx)
  let (cx, cy) = (sx + L, gt - L)
  let g = 0.042 * u
  let gv = g / calc.cos(calc.atan2((cx - m) / 1pt, L / 1pt))
  let tg = (L - gv / 2) / (cx - m)
  let y-en(x) = gt - (x - m) * tg
  let xf = width + 2 * g
  place(top + left, dx: cx - L, dy: cy - L, circle(radius: L, fill: c.yellow))
  place(top + left, dx: sx, dy: cy, rect(width: L, height: L, fill: c.accent))
  let x1 = sx - 0.14 * L
  place(top + left, polygon(fill: c.blue, (m, gt), (x1, gt), (x1, y-en(x1))))
  place(top + left, polygon(fill: c.ink, (m, gt), (xf, y-en(xf)), (xf, y-en(xf) - gv), (m, gt - gv)))
  // la tierra
  place(top + left, dx: m, dy: gt, rect(width: width - 2 * m, height: 5pt * k, fill: c.ink))
}

#let bauhaus(quotation, author: none, work: none, artboard: (1080, 1350), theme: none, font: f => f, brand: none, guides: false) = {
  let caller = "bauhaus"
  let (width, height, k, km, min-size) = _metrics(artboard)
  let c = theme
  let m = 72pt * k
  let u = calc.min(width, height)
  let gut = 44pt * k
  let lateral = author != none or work != none
  let colw = if lateral { (width - 2 * m - gut) * 0.68 } else { width - 2 * m }
  let latw = width - 2 * m - gut - colw
  let gap = 64pt * k // de la tierra al texto
  let style = (font: font("body"), weight: 500, tracking: -0.01em, fill: c.ink)
  let comfortable = 52pt * km

  context {
    let foot = if brand != none { measure(brand).height + 32pt * k } else { 0pt }
    let fracs = (0.50, 0.46, 0.42, 0.38, 0.34, 0.31, 0.28)
    let option(f) = {
      let gt = height * f
      let (y, h) = (gt + gap, height - m - foot - gt - gap)
      (gt: gt, y: y, h: h, s: _fit-size(quotation, style, 0.30, colw, h, 76pt * km, min-size))
    }
    let ops = fracs.map(option)
    let o = ops.find(o => o.s != none and o.s >= comfortable)
    if o == none { o = ops.find(o => o.s != none) }
    if o == none {
      let last = ops.last()
      o = last + (s: _fit-size(quotation, style, 0.30, colw, last.h, 76pt * km, min-size, floor: true))
      overflow(caller, min-size)
    }

    _bauhaus-shapes(c, width, o.gt, m, u, k)
    place(top + left, dx: m, dy: o.y, _text-block(quotation, style, 0.30, colw, o.s))

    if lateral {
      let x = m + colw + gut
      let lat = block(width: latw, {
        set text(font: font("body"), fill: c.ink, lang: "es", hyphenate: false)
        set par(leading: 0.4em, justify: false)
        rect(width: 22pt * k, height: 22pt * k, fill: c.accent)
        v(18pt * k)
        if author != none { text(size: 30pt * km, weight: 700, tracking: 0.06em, upper(author)) }
        if author != none and work != none { v(10pt * k) }
        if work != none { text(size: 30pt * km, weight: 400, fill: c.quiet, work) }
      })
      // el rótulo arranca a la altura de la primera línea de la cita
      place(top + left, dx: x, dy: o.y + 0.12 * o.s, lat)
      if measure(lat).height > o.h { overflow(caller, min-size) }
      if guides { _guide-box(x, o.y, latw, o.h, color: blue) }
    }
    if brand != none { place(bottom + left, dx: m, dy: -m, brand) }
    if guides { _guide-box(m, o.y, colw, o.h) }
  }
}

// La variante: su tema y sus fuentes por defecto, y las reglas (quotation.typ arma `ctx.page`).
#let variant = (
  theme: (paper: rgb("#ece3cf"), ink: rgb("#141414"), quiet: rgb("#5b564c"), accent: rgb("#d3261b"), yellow: rgb("#f2b705"), blue: rgb("#1d4e9c")),
  fonts: (body: "Jost"),
  rules: ctx => bauhaus(..ctx.page),
)
