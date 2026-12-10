// ─────────────────────────────────────────────────────────────
//  presets/social-quote/variants/chat.typ — variant: "chat" (en v1, estilo "mensaje")
//
//  Burbuja de chat con cola.
//
//  Una variante es una función `d => contenido`: `d` lo arma social-quote.typ
//  (la cita, el nombre, el tema `d.c` ya resuelto…). `theme` es su tema por defecto.
// ─────────────────────────────────────────────────────────────
#import "../_common.typ": *
#import "/src/modules/color/palettes/contrast.typ": readable-on
#import "/src/modules/superbg/prng.typ": _sequence

#let theme = (
    paper: rgb("#e6e3f1"),
    card: rgb("#ffffff"),
    ink: rgb("#1b1830"),
    quiet: rgb("#6b6880"),
    accent: rgb("#6a3fd8"),
    guide: rgb("#e7e4ef"),
    dots: rgb("#d6d1e8"),
  )

#let variant(d) = {
  let c = d.c
  let g = geo(d)
  let L = g.L
  let F = font-of(d, ("DM Sans", "Inter"))
  let (from, to) = sizes-of(d, g, 80, 22)
  let resp = reply-of(d.reply)
  let above = d.position == "top"
  let total-width = g.aw - 2 * g.margin
  let contents(s) = {
    set text(font: F, lang: "es", fill: c.ink)
    set par(leading: 0.5em, spacing: 0.8em)
    set highlight(fill: c.accent.transparentize(80%), extent: 0.06em, radius: 0.12em)
    // un `context` propio: las medidas de aquí dentro ven los `set` de arriba
    context {
    let av = calc.max(L(56), calc.min(1.2 * s, L(96)))
    let gap = L(28)
    let fill = calc.max(L(26), 0.62 * s)
    let tn = calc.max(L(22), 0.5 * s)
    let max-b = total-width - av - gap
    // lo que va dentro de la burbuja
    let header = {
      text(size: tn, weight: 700, fill: c.accent, d.name)
      if d.verified { h(0.25 * tn); badge(0.85 * tn, c.accent) }
      if d.handle != none { h(0.45 * tn); text(size: 0.9 * tn, fill: c.quiet, d.handle) }
    }
    let quoted = if resp != none {
      block(width: 100%, fill: c.accent.transparentize(90%), radius: L(14), inset: (left: L(26), rest: L(18)),
        stroke: (left: L(6) + c.accent), {
          if resp.name != none or resp.handle != none {
            block(below: L(8), {
              if resp.name != none { text(size: 0.85 * tn, weight: 700, fill: c.accent, resp.name) }
              if resp.handle != none { h(0.35 * tn); text(size: 0.8 * tn, fill: c.quiet, resp.handle) }
            })
          }
          text(size: calc.max(L(20), 0.62 * s), fill: c.quiet, resp.text)
        })
    }
    let body-t = text(size: s, d.quote)
    let hour = if d.date != none { text(size: 0.82 * tn, fill: c.quiet, d.date) }
    // ancho natural de la burbuja (ajusta al texto si es corto)
    let nat = calc.max(measure(header).width, measure(body-t).width,
      if hour != none { measure(hour).width } else { 0pt },
      if quoted != none { L(360) } else { 0pt })
    let bw = calc.min(nat + 2 * fill, max-b)
    let r = L(40)
    let rows = (header,)
    if quoted != none { rows.push(quoted) }
    rows.push(body-t)
    if hour != none { rows.push(grid.cell(align: right, hour)) }
    let interior = block(width: bw, inset: fill,
      grid(columns: 1fr, row-gutter: calc.max(L(22), 0.75 * tn), ..rows))
    let bh = measure(interior).height
    let tail = if above {
      curve(fill: c.card, stroke: none,
        curve.move((-L(22), 0pt)), curve.line((L(30), 0pt)), curve.line((L(30), L(40))),
        curve.cubic((L(14), L(28)), (L(2), L(8)), (-L(22), 0pt)), curve.close())
    } else {
      curve(fill: c.card, stroke: none,
        curve.move((-L(22), bh)), curve.line((L(30), bh)), curve.line((L(30), bh - L(40))),
        curve.cubic((L(14), bh - L(28)), (L(2), bh - L(8)), (-L(22), bh)), curve.close())
    }
    let bubble = box(width: bw, height: bh, {
      place(tail)
      place(block(width: bw, height: bh, fill: c.card,
        radius: if above { (top-left: L(6), rest: r) } else { (bottom-left: L(6), rest: r) }))
      place(interior)
    })
    let pill = if d.metrics != none {
      let ps = metric-pairs(d.metrics, 0.95 * tn, c.quiet)
      if ps.len() > 0 {
        box(fill: c.card, radius: 100%, stroke: L(3) + c.paper, inset: (x: L(22), y: L(12)),
          text(size: 0.86 * tn, fill: c.quiet, ps.join(h(0.8 * tn))))
      }
    }
    if d.tag != none {
      block(below: L(36), width: 100%, align(center,
        box(fill: c.card.transparentize(25%), radius: 100%, inset: (x: L(26), y: L(12)),
          text(size: 0.86 * tn, weight: 500, fill: c.quiet, d.tag))))
    }
    grid(columns: (av, gap, auto), align: if above { top } else { bottom },
      avatar(d.photo, d.initials, av, c.accent), [], bubble)
    if pill != none {
      v(-L(22))
      pad(left: av + gap + L(24), pill)
    }
    }
  }
  sheet(d + (layout: "card"), c, "chat", contents, from, to, insets: (0, 0), font: F,
    below: g => place(top + left, dx: g.ax, dy: g.ay,
      rect(width: g.aw, height: g.ah, stroke: none, fill: dot-tiling(L(40), L(2.6), c.dots))))
}
