// ─────────────────────────────────────────────────────────────
//  presets/social-quote/variants/clipping.typ — variant: "clipping" (en v1, estilo "recorte")
//
//  Recorte de periódico de bordes rasgados.
//
//  Una variante es una función `d => contenido`: `d` lo arma social-quote.typ
//  (la cita, el nombre, el tema `d.c` ya resuelto…). `theme` es su tema por defecto.
// ─────────────────────────────────────────────────────────────
#import "../_common.typ": *
#import "/src/modules/color/palettes/contrast.typ": readable-on
#import "/src/modules/superbg/prng.typ": _sequence

#let theme = (
    paper: rgb("#2b2826"),
    card: rgb("#ece5d4"),
    ink: rgb("#1b1a18"),
    quiet: rgb("#5a554c"),
    accent: rgb("#a3191f"),
    guide: rgb("#3a3733"),
  )

// El papel rasgado: lados rectos (tijera) y bordes de arriba y abajo en
// dientes irregulares de amplitud `a`.
#let _torn(w, h, a, step, fill, seed) = {
  let n = calc.max(2, int(calc.ceil(w / step)))
  let r = _sequence(2 * n + 2, seed)
  let above = range(n + 1).map(i => (w * i / n, a * r.at(i)))
  let below = range(n + 1).map(i => (w * (n - i) / n, h - a * r.at(n + 1 + i)))
  curve(fill: fill, stroke: none,
    curve.move(above.at(0)), ..above.slice(1).map(p => curve.line(p)),
    ..below.map(p => curve.line(p)), curve.close())
}

#let variant(d) = {
  let c0 = d.c
  let c = if d.layout == "open" { open-colors(c0) } else { c0 }
  let g = geo(d)
  let L = g.L
  let F = font-of(d, ("Libre Baskerville", "Libertinus Serif"))
  let S = ("Inter", "Liberation Sans")
  let (from, to) = sizes-of(d, g, 76, 22)
  let contents(s) = {
    set text(font: F, lang: "es", fill: c.ink, hyphenate: true)
    set par(leading: 0.5em, spacing: 0.75em, justify: true)
    show highlight: it => text(weight: 700, it.body)
    let tn = calc.max(L(18), 0.36 * s)
    let date-text = if d.date != none {
      block(below: L(30), {
        line(length: 100%, stroke: L(1.5) + c.guide)
        v(L(10), weak: false)
        align(center, text(font: S, size: tn, weight: 600, tracking: 0.14em, upper(d.date)))
        v(L(10), weak: false)
        line(length: 100%, stroke: L(1.5) + c.guide)
      })
    }
    let ante = if d.tag != none {
      block(below: L(18), text(font: "Bebas Neue", size: calc.max(L(30), 0.62 * s), tracking: 0.03em, fill: if d.layout == "open" { readable-on(c.paper, c0.accent, c0.accent.lighten(45%)) } else { c0.accent }, d.tag))
    }
    let photo = if d.photo != none {
      let side = calc.max(L(80), calc.min(1.6 * s, L(150)))
      box(width: side, height: side, stroke: L(3) + c.ink, clip: true,
        image(d.photo, width: side, height: side, fit: "cover"))
    }
    let signature-t = rows(0.35 * tn, {
      set par(justify: false, leading: 0.5em)
      text(font: S, size: tn, fill: c.quiet, [Por ])
      text(font: S, size: tn, weight: 800, tracking: 0.06em, upper(d.name))
    }, if d.handle != none { text(font: S, size: 0.92 * tn, fill: c.quiet, d.handle) })
    let signature = if photo == none { signature-t } else {
      grid(columns: (auto, 1fr), column-gutter: L(22), align: left + horizon, photo, signature-t)
    }
    date-text
    ante
    // justificada solo si la cita da para muchas líneas (unas seis): corta,
    // los blancos se abren y parte palabras
    let body-t = layout(t => {
      let extent = measure(text(size: s, d.quote)).width > 6 * t.width
      set par(justify: extent)
      set text(hyphenate: extent)
      text(size: s, d.quote)
    })
    arrange(d.position, body-t, signature, photo,
      if photo != none { measure(photo).width + L(30) } else { 0pt }, L(30),
      rule: { v(L(28)); line(length: L(120), stroke: L(2) + c.guide); v(L(22)) },
      signature-side: signature-t)
  }
  let paper-r(w, h, bleed) = if bleed { block(width: w, height: h, fill: c.card) } else {
    box(width: w, height: h, {
      place(dx: L(8), dy: L(14), _torn(w, h, L(14), L(18), black.transparentize(70%), 5))
      place(_torn(w, h, L(14), L(18), c.card, 5))
      place(rect(width: w, height: h, stroke: none, fill: grain-tile(L(80), c.ink, n: 40, radius: L(0.9), seed: 13)))
    })
  }
  sheet(d, c, "clipping", contents, from, to, insets: (64, 96), font: S, card: paper-r)
}
