// ─────────────────────────────────────────────────────────────
//  presets/social-quote/variants/classic.typ — variant: "classic" (en v1, estilo "clasico")
//
//  Tarjeta blanca sobre fondo oscuro: la cita y su autor (foto o iniciales)
//  como en las tarjetas de LinkedIn. Es la variante por defecto. Muestra todos
//  los campos de contenido y es la única con `note-left` y `note-right`.
//
//  Una variante es una función `d => contenido`: `d` lo arma social-quote.typ.
//  `theme` es su tema por defecto; el filete (`guide`) es un valor fijo, como en
//  v1, y no se deriva de nada.
// ─────────────────────────────────────────────────────────────
#import "../_common.typ": *

#let theme = (
  paper: rgb("#262b36"),
  card: rgb("#ffffff"),
  ink: rgb("#1f2430"),
  quiet: rgb("#586174"),
  accent: rgb("#4f46e5"),
  guide: rgb("#e2e5ec"),
)

#let variant(d) = {
  let c = d.c
  let F = font-of(d, ("Inter", "DM Sans", "Public Sans", "Liberation Sans"))
  let (width, height) = (d.artboard.at(0) * 1pt, d.artboard.at(1) * 1pt)
  let is-open = d.layout == "open"
  let text-c = if is-open { readable-on(c.paper, c.card, c.ink) } else { c.ink }
  let quiet-c = if is-open { text-c.transparentize(30%) } else { c.quiet }
  let line-c = if is-open { text-c.transparentize(75%) } else { c.guide }

  // medidas pensadas sobre 1080 × 1350; el lado menor del formato manda
  let k = calc.min(d.artboard.at(0) / 1080, d.artboard.at(1) / 1350)
  let L(u) = u * k * 1pt
  let (ax, ay, aw, ah) = work-area(d.artboard, area: d.area, anchor: d.anchor, caller: "social-quote")
  let margin = L(72)
  let foot = if d.brand != none { L(120) } else { 0pt }
  let bleed = d.layout == "bleed"
  let inset = if is-open { 0pt } else if bleed { L(80) } else { L(48) }
  // la tarjeta (o el texto) ocupa el área menos el margen; la de sangre, toda
  let box-w = if bleed { aw } else { aw - 2 * margin }
  let box-h = if bleed { ah } else { ah - 2 * margin - foot }
  let inner-w = box-w - 2 * inset
  let inner-h = box-h - 2 * inset

  // la atribución crece con la cita (una cita grande pide una cara grande)
  let av-de(s) = calc.max(L(64), calc.min(1.25 * s, L(120)))
  let name-of(s) = calc.max(L(26), 0.5 * s)
  // el contenido opcional (handle, date, verified, tag, metrics,
  // reply): sin él, cada rama sale exactamente como antes
  let meta = meta-of(d)
  let with-meta = meta != none or d.verified
  let resp = reply-of(d.reply)
  let name-meta(s) = {
    let tn = name-of(s)
    rows(0.25 * tn, {
      text(size: tn, weight: 700, fill: text-c, d.name)
      if d.verified { h(0.25 * tn); badge(0.86 * tn, c.accent, mark: readable-on(c.accent, white, black)) }
    }, if meta != none { text(size: 0.8 * tn, fill: quiet-c, meta) })
  }
  let attribution-block(s) = {
    let av = av-de(s)
    let name-t = if with-meta { name-meta(s) } else { text(size: name-of(s), weight: 700, fill: text-c, d.name) }
    let face = if d.photo != none {
      box(clip: true, radius: 100%, width: av, height: av, image(d.photo, width: av, height: av, fit: "cover"))
    } else {
      box(width: av, height: av, radius: 100%, fill: c.accent, align(center + horizon,
        text(size: av * 0.38, weight: 800, fill: readable-on(c.accent, white, black), d.initials)))
    }
    grid(columns: (av, 1fr), gutter: L(20), align: (left, left + horizon), face, name-t)
  }
  let divisor = {
    v(L(32))
    line(length: 100%, stroke: 0.75pt + line-c)
    v(L(24))
  }
  let quote-block(s) = {
    set par(leading: 0.5em, spacing: 0.9em)
    if d.quote-mark {
      text(size: s * 1.8, fill: c.accent, font: F, "\u{201C}")
      v(-s * 1.1)
    }
    if d.tag != none {
      block(below: L(18), text(size: calc.max(L(20), 0.42 * s), fill: quiet-c, d.tag))
    }
    text(size: s, fill: text-c, d.quote)
    if resp != none {
      let tn = name-of(s)
      block(above: L(28), width: 100%, stroke: 0.75pt + line-c, radius: L(16), inset: L(24), {
        if resp.name != none or resp.handle != none {
          block(below: L(10), {
            if resp.name != none { text(size: 0.8 * tn, weight: 700, fill: text-c, resp.name) }
            if resp.handle != none { h(0.35 * tn); text(size: 0.75 * tn, fill: quiet-c, resp.handle) }
          })
        }
        text(size: calc.max(L(20), 0.66 * s), fill: text-c, resp.text)
      })
    }
  }
  let block-metrics(s) = if d.metrics != none {
    let tn = name-of(s)
    v(L(28))
    metrics-row(d.metrics, 0.95 * tn, quiet-c, size: 0.8 * tn)
  }
  // el contenido entero, a tamaño de cita `s`
  let contents(s) = {
    set text(font: F, lang: "es")
    if d.position == "top" {
      attribution-block(s); divisor; quote-block(s)
    } else if d.position == "bottom" {
      quote-block(s); divisor; attribution-block(s)
    } else {
      // «side»: la cara arriba a la izquierda y la cita al lado, con el nombre debajo
      let av = av-de(s)
      grid(columns: (av + L(28), 1fr), gutter: 0pt,
        if d.photo != none {
          box(clip: true, radius: 100%, width: av, height: av, image(d.photo, width: av, height: av, fit: "cover"))
        } else {
          box(width: av, height: av, radius: 100%, fill: c.accent, align(center + horizon,
            text(size: av * 0.38, weight: 800, fill: readable-on(c.accent, white, black), d.initials)))
        },
        {
          quote-block(s)
          v(L(26))
          if with-meta { name-meta(s) } else { text(size: name-of(s), weight: 700, fill: text-c, d.name) }
        },
      )
    }
    block-metrics(s)
  }
  let text-block(s) = block(width: inner-w, contents(s))

  context {
    let (from, to) = sizes-of(d, (k: k), 92, 22)
    let s = fit-down(text-block, from, inner-h, min: to, step: 1pt)
    let b = text-block(s)
    let h = measure(b).height
    if h > inner-h + 0.5pt {
      panic("social-quote: the quote does not fit in its area even at the minimum size (" + repr(if d.min-size == none { 22 } else { d.min-size }) + " per 1080 of width): shorten it, use a taller artboard, `style: \"open\"` or lower `main.min-size`")
    }
    // dónde va el recuadro: de bleed, el área entera; si no, centrado en lo que queda sobre el pie
    let (bx, by, bw, bh) = if bleed {
      (ax, ay, aw, ah)
    } else {
      (ax + margin, ay + margin + (ah - 2 * margin - foot - (h + 2 * inset)) / 2, box-w, h + 2 * inset)
    }
    if d.layout == "card" or bleed {
      place(top + left, dx: bx, dy: by,
        block(width: bw, height: bh, fill: c.card, radius: if bleed { 0pt } else { L(24) }, inset: inset,
          align(horizon, b)))
    } else {
      place(top + left, dx: bx, dy: by, block(width: bw, b))
    }
    // notas decorativas, bajo las esquinas de la tarjeta (sobre el fondo)
    if d.layout == "card" {
      let on-paper = readable-on(c.paper, c.card, c.ink)
      let note(n, dx) = place(top + left, dx: dx, dy: by + bh + L(14),
        box(width: L(120), align(center, {
          text(size: L(40), n.icon); linebreak()
          text(font: F, size: L(22), fill: on-paper, weight: 600, n.text)
        })))
      if d.note-left != none { note(d.note-left, bx) }
      if d.note-right != none { note(d.note-right, bx + bw - L(120)) }
    }
    if d.brand != none {
      place(top + left, dx: ax, dy: ay + ah - margin - L(40), box(width: aw, align(center,
        text(font: F, fill: readable-on(c.paper, c.card, c.ink), d.brand))))
    }
  }
}
