// ─────────────────────────────────────────────────────────────
//  presets/social-quote/_common.typ — piezas que comparten las variantes de
//  `social-quote` (en v1, `_cita-social-comun.typ`): validar el contenido extra,
//  la geometría de la lámina, el avatar, la insignia de verificado, los iconos
//  de las métricas (dibujados con primitivas, sin logos), el formato corto de
//  las cifras y el armazón de lámina con tarjeta que usan casi todas.
//
//  Son solo de este preset: lo usan social-quote.typ y variants/*.
//  Las medidas siguen la escala de v1, k = mín(ancho/1080, alto/1350).
// ─────────────────────────────────────────────────────────────
#import "/src/plain/scaffold.typ": fit-down
#import "/src/resources/motifs/_work-area.typ": work-area
#import "/src/modules/color/palettes/contrast.typ": readable-on
#import "/src/modules/superbg/prng.typ": _sequence

// Las métricas que se entienden, en el orden en que se muestran.
#let metric-keys = ("comments", "shares", "likes", "views")

// ── validación de los campos de contenido (comunes a todos los estilos) ──
#let validate(d) = {
  let q = "social-quote"
  let is-text(v) = type(v) in (str, content)
  if d.handle != none and not is-text(d.handle) {
    panic(q + ": `handle` is a text (\"@someone\"), not " + repr(type(d.handle)))
  }
  if d.date != none and not is-text(d.date) {
    panic(q + ": `date` is a text or content (\"5 nov 2026\"), not " + repr(type(d.date)))
  }
  if type(d.verified) != bool {
    panic(q + ": `verified` is true or false, not " + repr(d.verified))
  }
  if d.tag != none and not is-text(d.tag) {
    panic(q + ": `tag` is a text or content («En respuesta a…», «de _La obra_»), not " + repr(type(d.tag)))
  }
  if d.metrics != none {
    if type(d.metrics) != dictionary {
      panic(q + ": `metrics` is a dictionary (" + metric-keys.join(", ") + "), not " + repr(type(d.metrics)))
    }
    for (k, v) in d.metrics {
      if k not in metric-keys {
        panic(q + ": unknown metric " + repr(k) + "; available: " + metric-keys.join(", "))
      }
      if type(v) not in (int, float, str, content) or (type(v) in (int, float) and v < 0) {
        panic(q + ": the metric " + repr(k) + " is a number ≥ 0 or a text, not " + repr(v))
      }
    }
  }
  if d.reply != none {
    let r = d.reply
    if type(r) == dictionary {
      if "text" not in r { panic(q + ": `reply` como diccionario necesita `text` (y admite `name`, `handle`)") }
      for k in r.keys() {
        if k not in ("text", "name", "handle") {
          panic(q + ": `reply` takes `text`, `name` and `handle`, not " + repr(k))
        }
      }
    } else if not is-text(r) {
      panic(q + ": `reply` is content or a dictionary (text:, name:, handle:), not " + repr(type(r)))
    }
  }
}

// La respuesta normalizada a (text, name, handle).
#let reply-of(r) = if r == none { none } else if type(r) == dictionary {
  (text: r.text, name: r.at("name", default: none), handle: r.at("handle", default: none))
} else { (text: r, name: none, handle: none) }

// «@handle · date» (lo que haya), o none.
#let meta-of(d, sep: " · ") = {
  let parts = (d.handle, d.date).filter(x => x != none)
  if parts.len() == 0 { none } else { parts.join(sep) }
}

// ── cifras cortas: 999 · 1,2 mil · 12 mil · 1,2 M · 12 M ──
#let _decimal(x) = {
  let r = calc.floor(x * 10) / 10
  let s = if r == calc.floor(r) { str(int(r)) } else { str(r).replace(".", ",") }
  s
}
#let short(n) = {
  if type(n) in (str, content) { return n }
  if n < 1000 { str(int(n)) }
  else if n < 10000 { _decimal(n / 1000) + " mil" }
  else if n < 1000000 { str(int(calc.floor(n / 1000))) + " mil" }
  else if n < 10000000 { _decimal(n / 1000000) + " M" }
  else { str(int(calc.floor(n / 1000000))) + " M" }
}

// En la variante «open» el texto va sobre el fondo: el color que más
// contraste (como el estilo clásico), y lo secundario, rebajado.
#let open-colors(c) = {
  let t = readable-on(c.paper, c.card, c.ink)
  c + (ink: t, quiet: t.transparentize(30%), guide: t.transparentize(75%))
}

// ── geometría: medidas pensadas sobre 1080 × 1350, el lado menor manda ──
#let geo(d) = {
  let k = calc.min(d.artboard.at(0) / 1080, d.artboard.at(1) / 1350)
  let L(u) = u * k * 1pt
  let (width, height) = (d.artboard.at(0) * 1pt, d.artboard.at(1) * 1pt)
  let (ax, ay, aw, ah) = work-area(d.artboard, area: d.area, anchor: d.anchor, caller: "social-quote")
  (k: k, L: L, width: width, height: height, ax: ax, ay: ay, aw: aw, ah: ah,
   margin: L(72), foot: if d.brand != none { L(120) } else { 0pt })
}

// La fuente y los cuerpos del estilo cuando el llamador dejó los de por
// defecto (el dispatcher los pasa como none).
#let font-of(d, own) = if d.font == none { own } else { d.font }
#let sizes-of(d, g, body-size, min-size) = (
  (if d.size == none { body-size } else { d.size }) * g.k * 1pt,
  (if d.min-size == none { min-size } else { d.min-size }) * g.k * 1pt,
)

// El mayor cuerpo (de `desde` a `hasta`, en pasos de 1 pt) con el que el
// bloque cabe en `alto`; si no cabe ni al mínimo, error con mensaje.
#let fit-size(text-block, from, height, to, style) = {
  let s = fit-down(text-block, from, height, min: to, step: 1pt)
  if measure(text-block(s)).height > height + 0.5pt {
    panic("social-quote(variant: \"" + style + "\"): the quote does not fit in its area even at the minimum size: shorten it, use a taller artboard, drop fields (reply, metrics…) or lower `main.min-size`")
  }
  s
}

// ── piezas ──
// Filas apiladas con una separación fija (none se salta): para el nombre y
// su línea de metadatos, que con `linebreak` y sizes-of distintos se pisan.
#let rows(gap, ..rows) = grid(columns: 1, row-gutter: gap, ..rows.pos().filter(x => x != none))

// La comilla grande sobre la cita: se recorta a su parte de arriba (la que
// tiene el trazo) para que no empuje ni pise la primera línea.
#let big-quote(s, color, scale-factor: 2.3, height: 0.8) = block(below: 0.12 * s, height: height * s, clip: true,
  text(size: scale-factor * s, fill: color, top-edge: "cap-height", bottom-edge: "baseline", "\u{201C}"))

// Avatar redondo: la foto o las iniciales sobre el acento.
#let avatar(photo, initials, av, accent, ring: none, font: auto) = {
  let face = if photo != none {
    box(clip: true, radius: 100%, width: av, height: av, image(photo, width: av, height: av, fit: "cover"))
  } else {
    box(width: av, height: av, radius: 100%, fill: accent, align(center + horizon,
      text(size: av * 0.38, weight: 800, fill: readable-on(accent, white, black),
        ..(if font != auto { (font: font) } else { (:) }), initials)))
  }
  if ring == none { face } else {
    box(width: av, height: av, face + place(top + left, circle(radius: av / 2, stroke: ring)))
  }
}

// La insignia de verificado: un círculo con una marca de visto (genérica).
#let badge(t, paper, mark: white) = box(baseline: 0.14 * t, width: t, height: t, {
  place(circle(radius: t / 2, fill: paper, stroke: none))
  place(curve(stroke: (paint: mark, thickness: 0.13 * t, cap: "round", join: "round"),
    curve.move((0.27 * t, 0.52 * t)), curve.line((0.44 * t, 0.68 * t)), curve.line((0.74 * t, 0.36 * t))))
})

// Iconos de línea de lado `t`: comments (bocadillo), shares (flecha
// que sale de una caja), likes (corazón), views (ojo).
#let icon(name, t, color, thickness: auto) = {
  let g = if thickness == auto { 0.085 * t } else { thickness }
  let st = (paint: color, thickness: g, cap: "round", join: "round")
  let P(x, y) = (x * t, y * t)
  box(width: t, height: t, baseline: 0.16 * t, {
    if name == "likes" {
      place(curve(stroke: st,
        curve.move(P(0.5, 0.9)),
        curve.line(P(0.13, 0.53)),
        curve.cubic(P(-0.02, 0.38), P(0.06, 0.1), P(0.28, 0.1)),
        curve.cubic(P(0.39, 0.1), P(0.46, 0.17), P(0.5, 0.25)),
        curve.cubic(P(0.54, 0.17), P(0.61, 0.1), P(0.72, 0.1)),
        curve.cubic(P(0.94, 0.1), P(1.02, 0.38), P(0.87, 0.53)),
        curve.close()))
    } else if name == "comments" {
      place(curve(stroke: st,
        curve.move(P(0.3, 0.76)),
        curve.cubic(P(0.1, 0.7), P(0.04, 0.56), P(0.04, 0.44)),
        curve.cubic(P(0.04, 0.24), P(0.24, 0.1), P(0.5, 0.1)),
        curve.cubic(P(0.76, 0.1), P(0.96, 0.24), P(0.96, 0.44)),
        curve.cubic(P(0.96, 0.64), P(0.76, 0.78), P(0.5, 0.78)),
        curve.line(P(0.2, 0.94)),
        curve.close()))
    } else if name == "shares" {
      place(curve(stroke: st,
        curve.move(P(0.5, 0.14)), curve.line(P(0.12, 0.14)), curve.line(P(0.12, 0.88)),
        curve.line(P(0.86, 0.88)), curve.line(P(0.86, 0.5))))
      place(curve(stroke: st, curve.move(P(0.44, 0.56)), curve.line(P(0.9, 0.1))))
      place(curve(stroke: st, curve.move(P(0.62, 0.1)), curve.line(P(0.9, 0.1)), curve.line(P(0.9, 0.38))))
    } else if name == "views" {
      place(curve(stroke: st,
        curve.move(P(0.03, 0.5)),
        curve.cubic(P(0.26, 0.14), P(0.74, 0.14), P(0.97, 0.5)),
        curve.cubic(P(0.74, 0.86), P(0.26, 0.86), P(0.03, 0.5)),
        curve.close()))
      place(dx: 0.36 * t, dy: 0.36 * t, circle(radius: 0.14 * t, fill: color, stroke: none))
    }
  })
}

// Las métricas como pares (icono, cifra), en el orden de `metric-keys`.
#let metric-pairs(m, t, color, gap: 0.32) = {
  if m == none { return () }
  metric-keys.filter(k => k in m).map(k => box({
    icon(k, t, color)
    h(gap * t)
    short(m.at(k))
  }))
}

// Una fila de métricas repartida a lo ancho (como el pie de una publicación).
#let metrics-row(m, t, color, size: auto) = {
  let ps = metric-pairs(m, t, color)
  if ps.len() == 0 { return none }
  set text(size: if size == auto { 0.86 * t } else { size }, fill: color)
  grid(columns: ps.map(_ => 1fr), align: left + horizon, ..ps)
}

// Grano de papel: una tesela de puntos al azar (vectorial, repetida; pesa
// unos pocos kB en el PDF, nada que ver con un ruido rasterizado).
#let grain-tile(side, color, n: 70, seed: 7, radius: 0.9pt) = {
  let r = _sequence(n * 3, seed)
  tiling(size: (side, side), {
    for i in range(n) {
      let (x, y, o) = r.slice(i * 3, i * 3 + 3)
      place(dx: x * side, dy: y * side, circle(radius: radius * (0.5 + o), fill: color.transparentize(40% + 50% * o), stroke: none))
    }
  })
}

// Una trama de puntos regulares (fondo de conversación).
#let dot-tiling(step, radius, color) = tiling(size: (step, step), {
  place(dx: step / 4 - radius, dy: step / 4 - radius, circle(radius: radius, fill: color, stroke: none))
  place(dx: 3 * step / 4 - radius, dy: 3 * step / 4 - radius, circle(radius: radius, fill: color, stroke: none))
})

// La marca, centrada al pie del área.
#let place-brand(d, g, c, font) = if d.brand != none {
  place(top + left, dx: g.ax, dy: g.ay + g.ah - g.margin - (g.L)(40), box(width: g.aw, align(center,
    text(font: font, fill: readable-on(c.paper, c.card, c.ink), d.brand))))
}

// Cita, atribución y avatar dispuestos según `position`:
//   bottom  cita · filete · atribución    top  atribución · filete · cita
//   side    el avatar en una columna a la izquierda; cita y atribución al lado
// `filete` es el contenido entre ambas (none: solo un espacio `aire`).
#let arrange(attribution, quotation, signature, face, face-width, air, rule: none, signature-side: auto) = {
  let middle = if rule == none { v(air) } else { rule }
  if attribution == "top" {
    signature; middle; quotation
  } else if attribution == "bottom" {
    quotation; middle; signature
  } else {
    let fl = if signature-side == auto { signature } else { signature-side }
    if face == none { quotation; middle; fl } else {
      grid(columns: (face-width, 1fr), gutter: 0pt, face, { quotation; v(air); fl })
    }
  }
}

// ── armazón de lámina con tarjeta (como el estilo clásico) ──
// `contenido(s)` es el contenido a cuerpo `s` (ya con su ancho: el bloque lo
// envuelve); `card(w, h, bleed)` dibuja el soporte (o none); `below` y
// `above` (funciones de la geometría g) van antes y después; `insets` es
// (tarjeta, sangre). Devuelve la página.
#let sheet(d, c, style, contents, from, to,
  card: none, insets: (48, 80), margin: auto, below: none, above: none, font: "Inter",
  max-width: none) = {
  let g = geo(d)
  let L = g.L
  let is-open = d.layout == "open"
  let bleed = d.layout == "bleed"
  let margin = if margin == auto { g.margin } else { margin }
  let inset = if is-open { 0pt } else if bleed { L(insets.at(1)) } else { L(insets.at(0)) }
  let box-w = if bleed { g.aw } else { g.aw - 2 * margin }
  let box-h = if bleed { g.ah } else { g.ah - 2 * margin - g.foot }
  let inner-w = box-w - 2 * inset
  if max-width != none { inner-w = calc.min(inner-w, max-width) }
  let inner-h = box-h - 2 * inset
  let text-block(s) = block(width: inner-w, contents(s))
  context {
    if below != none { below(g) }
    let s = fit-size(text-block, from, inner-h, to, style)
    let b = text-block(s)
    let h = measure(b).height
    let (bx, by, bw, bh) = if bleed { (g.ax, g.ay, g.aw, g.ah) } else {
      (g.ax + margin, g.ay + margin + (g.ah - 2 * margin - g.foot - (h + 2 * inset)) / 2, box-w, h + 2 * inset)
    }
    if not is-open and card != none { place(top + left, dx: bx, dy: by, card(bw, bh, bleed)) }
    place(top + left, dx: bx + (bw - inner-w) / 2, dy: by + (bh - h) / 2, b)
    if above != none { above((x: bx, y: by, w: bw, h: bh, s: s, g: g)) }
    place-brand(d, g, c, font)
  }
}
