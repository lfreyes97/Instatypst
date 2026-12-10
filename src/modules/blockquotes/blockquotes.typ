// ─────────────────────────────────────────────────────────────
//  modules/blockquotes — citas como bloques que se insertan en cualquier página
//  (antes `blockquotes.typ` de v1).
//
//  No son láminas: no dibujan un lienzo. Cada una es un `block` de ancho completo
//  para meter dentro de un `frame`, de un preset o de un documento normal. Para una
//  cita que ES la lámina, ver los presets `quotation` (que convierte nueve de estos
//  bloques en láminas: variants/blocks.typ), `bordered-quote` y `social-quote`.
//
//    #import "/src/modules/blockquotes/blockquotes.typ" as bq
//    #bq.editorial(author: [Calvino], work: [Institución])[…]
//
//  Estilos:  editorial · bar · card · hero · pull · lateral · avatar · hand · poetry
//            callout · timeline · parallel   (más `grid` para varias tarjetas)
//  Piezas:   mark · rule · attribution · panel   (con las que se arman los estilos; `panel`
//            era `frame`, que se llama como la puerta de entrada de Instatypst)
//
//  Convención (la misma en todos):
//    body       primero y posicional
//    author, work   opcionales y con nombre. `work` es v1 `obra` y `fuente`: uno solo
//    accent     el color de acento de esta cita (v1 `color:`); por defecto el del tema
//    size       el cuerpo: auto o una longitud. El resto de los tamaños (comilla, atribución,
//               icono) se re-escalan en la misma proporción (k = size / base del estilo)
//    theme      auto (el tema «sheet»), un nombre o un diccionario de roles
//               (paper, ink, quiet, accent, guide), como en `frame`
//    fonts      auto (pareja «versatile-sans»), una pareja o un diccionario (display, body)
//
//  Tema: `paper` es el fondo de la página, así que las tarjetas usan una tinta
//  más clara (`surface`: el papel mezclado con blanco); `quiet` sustituye al
//  gris de v1 y `guide` a sus filetes claros.
//  Escala: pt absolutos, pensados para un lienzo de ~1080 px (como en v1).
//
//  Fuera de este módulo: `blockquote-definition` es `showcase/definicion.typ`;
//  `bq-mark` y `bq-rule` esperan a los recursos `quote-mark` y `rubric` (DEUDA.md),
//  y el avatar al recurso `initials`.
// ─────────────────────────────────────────────────────────────

#import "/src/modules/color/color.typ": resolve-theme
#import "/src/modules/typography/fonts.typ": resolve-fonts
#import "/src/modules/languages/languages.typ": gr, he

#let _radius = 24pt

// El contexto de una cita: tema y fuentes resueltos. `fn` da el nombre en los errores.
#let _ctx(theme, fonts, fn) = {
  let t = resolve-theme(theme, "sheet", fn: fn)
  let f = resolve-fonts(fonts, "versatile-sans", fn: fn)
  (t: t, f: f, surface: color.mix((t.paper, 50%), (white, 50%)))
}

// `work` es el nombre único; `source` no existe.
#let _byline(author, work) = (author, work)

#let _scale(size, base) = {
  let s = if size == auto { base } else { size }
  (s, s / base)
}

// ── piezas ───────────────────────────────────────────────────

/// La comilla (o cualquier marca) grande. `behind: true` la deja detrás del texto.
#let mark(text-, size: 60pt, fill: auto, behind: false, theme: auto, fonts: auto) = {
  let c = _ctx(theme, fonts, "blockquotes.mark")
  let fill = if fill == auto { c.t.accent.transparentize(75%) } else { fill }
  if behind {
    place(dx: -10pt, dy: -30pt, text(font: c.f.display, size: 180pt, fill: fill.transparentize(30%), weight: 900, text-))
  } else {
    text(font: c.f.display, size: size, fill: fill, weight: 900, text-)
  }
}

/// Filete corto de acento; `full: true` lo extiende al ancho.
#let rule(accent: auto, width: 48pt, full: false, theme: auto) = {
  let c = _ctx(theme, auto, "blockquotes.rule")
  let accent = if accent == auto { c.t.accent } else { accent }
  if full { line(length: 100%, stroke: 0.75pt + accent.transparentize(70%)) } else {
    box(fill: accent, height: 3pt, width: width, radius: 1.5pt)
  }
}

/// La atribución. mode: "pro" (— autor · obra) · "caps" (versalitas) · "mono" (caja de acento).
#let attribution(author: none, work: none, mode: "pro", accent: auto, size: auto, theme: auto, fonts: auto) = {
  let c = _ctx(theme, fonts, "blockquotes.attribution")
  assert(mode in ("pro", "caps", "mono"), message: "blockquotes.attribution: `mode` is pro, caps or mono, not " + repr(mode))
  if mode == "mono" {
    let s = if size == auto { 16pt } else { size }
    if author != none or work != none {
      let label = if author != none and work != none { upper(author) + " · " + upper(work) } else if author != none { upper(author) } else { upper(work) }
      box(fill: c.t.accent, inset: (x: 10pt, y: 5pt), text(font: c.f.mono, size: s, weight: 700, fill: c.t.paper, label))
    }
  } else if mode == "caps" {
    let s = if size == auto { 16pt } else { size }
    text(font: c.f.body, size: s, weight: 700, tracking: 0.12em, fill: c.t.quiet)[
      #if author != none { upper(author) }#if author != none and work != none { "  ·  " }#if work != none { upper(work) }
    ]
  } else {
    let (s, k) = _scale(size, 20pt)
    let color = if accent == auto { c.t.ink } else { accent }
    [#if author != none [#text(font: c.f.body, size: s, weight: 700, fill: color)[— #author]]#if work != none [#text(font: c.f.body, size: 18pt * k, style: "italic", fill: c.t.quiet)[ · #work]]]
  }
}

/// Un contenedor: "soft" (por defecto), "hard" (brutalista) o "glass".
#let panel(body, kind: "soft", accent: auto, radius: auto, inset: auto, theme: auto, fonts: auto) = {
  let c = _ctx(theme, fonts, "blockquotes.panel")
  assert(kind in ("soft", "hard", "glass"), message: "blockquotes.panel: `kind` is soft, hard or glass, not " + repr(kind))
  let t = c.t
  let accent = if accent == auto { t.accent } else { accent }
  if kind == "hard" {
    let r = if radius == auto { 0pt } else { radius }
    let p = if inset == auto { 22pt } else { inset }
    // la sombra dura son los bordes derecho e inferior, más gruesos (v1 la dibujaba con un
    // bloque negro debajo y `height: 100%`, que se colapsaba sin alto fijo)
    let edge = 3.5pt + t.ink
    block(width: 100%, above: 12pt, below: 12pt, fill: c.surface, radius: r, inset: p,
      stroke: (top: edge, left: edge, right: 9.5pt + t.ink, bottom: 9.5pt + t.ink), body)
  } else if kind == "glass" {
    let r = if radius == auto { 16pt } else { radius }
    let p = if inset == auto { 16pt } else { inset }
    block(width: 100%, above: 12pt, below: 12pt, fill: gradient.linear(angle: 135deg, accent.transparentize(82%), c.surface.transparentize(30%)),
      stroke: 0.7pt + c.surface.transparentize(20%), radius: r + 2pt, inset: 1pt,
      block(fill: c.surface.transparentize(35%), stroke: 0.6pt + accent.transparentize(70%), radius: r, inset: p, width: 100%, body))
  } else {
    let r = if radius == auto { _radius } else { radius }
    let p = if inset == auto { 32pt } else { inset }
    block(width: 100%, above: 12pt, below: 12pt, fill: c.surface, stroke: 1pt + t.guide, radius: r, inset: p, body)
  }
}

// ── estilos ──────────────────────────────────────────────────

/// Doble borde, comilla grande, cursiva.
#let editorial(body, author: none, work: none, accent: auto, size: auto, theme: auto, fonts: auto) = {
  let c = _ctx(theme, fonts, "blockquotes.editorial")
  let (t, f) = (c.t, c.f)
  let accent = if accent == auto { t.accent } else { accent }
  let (s, k) = _scale(size, 32pt)
  block(width: 100%, above: 24pt, below: 24pt,
    block(stroke: 1pt + accent.transparentize(70%), inset: 5pt, radius: _radius,
      block(fill: c.surface, stroke: 1.5pt + accent.transparentize(70%), inset: 40pt, radius: _radius, width: 100%)[
        #text(size: 60pt * k, fill: accent.transparentize(75%), font: f.display, weight: 900)[\u{201C}]
        #v(6pt)
        #text(font: f.body, style: "italic", size: s, fill: t.ink, body)
        #if author != none or work != none [
          #v(20pt)
          #line(length: 100%, stroke: 0.75pt + accent.transparentize(70%))
          #v(14pt)
          #text(font: f.body, size: 18pt * k, weight: 700, tracking: 0.12em, fill: t.quiet)[
            #if author != none { upper(author) }#if author != none and work != none { "  ·  " }#if work != none { upper(work) }
          ]
        ]
      ]))
}

/// Barra de acento a la izquierda. variant: "default" | "large" | "tinted".
#let bar(body, author: none, work: none, accent: auto, variant: "default", size: auto, theme: auto, fonts: auto) = {
  assert(variant in ("default", "large", "tinted"), message: "blockquotes.bar: `variant` is default, large or tinted, not " + repr(variant))
  let c = _ctx(theme, fonts, "blockquotes.bar")
  let (t, f) = (c.t, c.f)
  let accent = if accent == auto { t.accent } else { accent }
  let (s, k) = _scale(size, if variant == "large" { 44pt } else { 32pt })
  let k = s / 32pt
  let tinted = variant == "tinted"
  block(width: 100%, above: 24pt, below: 24pt,
    block(fill: if tinted { accent.transparentize(93%) } else { none }, stroke: (left: 5pt + accent),
      inset: (left: 32pt, y: if tinted { 24pt } else { 0pt }), width: 100%)[
      #text(font: f.body, style: "italic", size: s, fill: t.ink, body)
      #if author != none or work != none [
        #v(16pt)
        #if author != none [#text(font: f.body, size: 22pt * k, weight: 700, fill: t.ink)[— #author]]
        #if work != none [#text(font: f.body, size: 20pt * k, style: "italic", fill: t.quiet)[ · #work]]
      ]
    ])
}

/// Tarjeta con barra superior de acento y pie de atribución.
#let card(body, author: none, work: none, accent: auto, size: auto, theme: auto, fonts: auto) = {
  let c = _ctx(theme, fonts, "blockquotes.card")
  let (t, f) = (c.t, c.f)
  let accent = if accent == auto { t.accent } else { accent }
  let (s, k) = _scale(size, 32pt)
  block(width: 100%, above: 24pt, below: 24pt,
    block(fill: c.surface, radius: _radius, width: 100%, clip: true, stroke: 1pt + t.guide)[
      #block(fill: accent, height: 6pt, width: 100%)[]
      #block(inset: 36pt, text(font: f.body, style: "italic", size: s, fill: t.ink, body))
      #if author != none or work != none {
        // un #h() con longitud explícita separa autor y obra; un espacio entre dos
        // #text() de tamaño distinto colapsa a ~0 en fuentes variables.
        block(fill: t.paper, stroke: (top: 0.75pt + t.guide), inset: (x: 36pt, y: 20pt), width: 100%)[
          #if author != none [#text(font: f.body, size: 22pt * k, weight: 700, fill: t.ink)[— #author]]#if author != none and work != none [#h(0.4em)]#if work != none [#text(font: f.body, size: 20pt * k, style: "italic", fill: t.quiet)[#work]]
        ]
      }
    ])
}

/// Dramática, centrada y a todo el ancho: para abrir un slide o una sección.
#let hero(body, author: none, work: none, accent: auto, size: auto, theme: auto, fonts: auto) = {
  let c = _ctx(theme, fonts, "blockquotes.hero")
  let (t, f) = (c.t, c.f)
  let accent = if accent == auto { t.accent } else { accent }
  let (s, k) = _scale(size, 48pt)
  block(width: 100%, above: 36pt, below: 36pt, align(center)[
    #text(size: 86pt * k, fill: accent.transparentize(70%), font: f.display, weight: 900)[\u{201C}]
    #v(-16pt)
    #text(font: f.display, weight: 700, size: s, fill: t.ink, body)
    #if author != none or work != none [
      #v(24pt)
      #if author != none [#text(font: f.body, size: 24pt * k, weight: 700, tracking: 0.1em, fill: t.quiet)[— #upper(author)]]
      #if work != none [#linebreak() #text(font: f.body, style: "italic", size: 22pt * k, fill: t.quiet, work)]
    ]
  ])
}

/// Pull-quote: comilla gigante detrás del texto y filete corto. `mark: none` lo deja mínimo.
#let pull(body, author: none, work: none, mark: "“", accent: auto, size: auto, theme: auto, fonts: auto) = {
  let c = _ctx(theme, fonts, "blockquotes.pull")
  let (t, f) = (c.t, c.f)
  let accent = if accent == auto { t.accent } else { accent }
  let (s, k) = _scale(size, 46pt)
  block(width: 100%, above: 28pt, below: 28pt)[
    #if mark != none {
      place(dx: -10pt, dy: -30pt, text(font: f.display, size: 180pt * k, fill: accent.transparentize(88%), weight: 900, mark))
    }
    #pad(x: 28pt, y: 12pt)[
      #text(font: f.display, weight: 800, size: s, fill: t.ink, body)
      #if author != none or work != none [
        #v(18pt)
        #box(fill: accent, height: 3pt, width: 48pt)
        #v(10pt)
        #text(font: f.body, size: 20pt * k, weight: 700, fill: t.ink)[
          #if author != none [#author]#if work != none [#text(style: "italic", fill: t.quiet)[ — #work]]
        ]
      ]
    ]
  ]
}

/// Atribución lateral rotada, junto al cuerpo; `n` numera la cita.
#let lateral(body, author: none, work: none, n: none, accent: auto, size: auto, theme: auto, fonts: auto) = {
  let c = _ctx(theme, fonts, "blockquotes.lateral")
  let (t, f) = (c.t, c.f)
  let accent = if accent == auto { t.accent } else { accent }
  let (s, k) = _scale(size, 32pt)
  block(width: 100%, above: 24pt, below: 24pt, grid(
    columns: (auto, 1fr), column-gutter: 18pt, align: (bottom, top),
    if author != none or work != none {
      align(bottom, rotate(270deg, reflow: true,
        text(font: f.body, weight: 700, size: 20pt * k, fill: accent)[
          #if author != none [#author]#if author != none and work != none [ — ]#if work != none [#text(style: "italic", fill: t.ink)[#work]]
        ]))
    } else { [] },
    [
      #set par(justify: true)
      #set text(font: f.body, size: s, fill: t.ink)
      #if n != none [#text(weight: 700)[#n.] ]
      #body
    ],
  ))
}

/// Tarjeta con avatar de iniciales (`initials` es explícito, no se deriva de `author`).
#let avatar(body, author: none, work: none, initials: none, accent: auto, size: auto, theme: auto, fonts: auto) = {
  let c = _ctx(theme, fonts, "blockquotes.avatar")
  let (t, f) = (c.t, c.f)
  let accent = if accent == auto { t.accent } else { accent }
  let (s, k) = _scale(size, 28pt)
  block(fill: c.surface, stroke: 1pt + t.guide, radius: _radius, inset: 32pt, width: 100%)[
    #text(font: f.body, style: "italic", size: s, fill: t.ink, body)
    #if author != none or initials != none [
      #v(20pt)
      #line(length: 100%, stroke: 0.75pt + t.guide)
      #v(16pt)
      #if initials != none {
        grid(columns: (auto, 1fr), align: left + horizon,
          box(box(width: 90pt, height: 90pt, radius: 100%, fill: accent,
            align(center + horizon, text(font: f.display, size: 34pt, weight: 800, fill: c.surface, initials))),
            outset: (right: 24pt)),
          [
            #text(font: f.body, size: 30pt, weight: 700, if author != none { author } else { "" }) #linebreak()
            #text(font: f.body, size: 24pt, fill: t.quiet, if work != none { work } else { "" })
          ])
      } else if author != none {
        text(font: f.body, size: 24pt * k, weight: 700, fill: t.ink, author)
      }
    ]
  ]
}

/// Varias tarjetas en 2 o 3 columnas: `bq.grid((bq.avatar(…), bq.avatar(…)), columns: 3)`.
#let grid(cards, columns: 2) = block(width: 100%, above: 24pt, below: 24pt,
  std.grid(columns: (1fr,) * columns, gutter: 24pt, ..cards))

/// Manuscrita, centrada (Caveat).
#let hand(body, author: none, accent: auto, size: auto, theme: auto, fonts: auto) = {
  let c = _ctx(theme, fonts, "blockquotes.hand")
  let (t, f) = (c.t, c.f)
  let accent = if accent == auto { t.accent } else { accent }
  let (s, k) = _scale(size, 40pt)
  let script = if "hand" in f { f.hand } else { "Caveat" }
  block(width: 100%, above: 28pt, below: 28pt, align(center)[
    #text(font: script, size: s, fill: t.ink, body)
    #if author != none [#v(10pt) #text(font: script, size: 28pt * k, fill: accent)[— #author]]
  ])
}

/// Verso: respeta los saltos, sin justificar, con sangría colgante.
#let poetry(body, author: none, accent: auto, size: auto, theme: auto, fonts: auto) = {
  let c = _ctx(theme, fonts, "blockquotes.poetry")
  let (t, f) = (c.t, c.f)
  let accent = if accent == auto { t.accent } else { accent }
  let (s, k) = _scale(size, 26pt)
  block(width: 100%, above: 24pt, below: 24pt, fill: c.surface, stroke: (left: 3pt + accent.transparentize(50%)), inset: (x: 28pt, y: 20pt), radius: 8pt)[
    #set text(font: f.body, size: s, fill: t.ink)
    #set par(leading: 0.95em, justify: false, first-line-indent: 0pt, hanging-indent: 1em)
    #body
    #if author != none [#v(10pt) #align(right, text(font: f.body, size: 18pt * k, fill: t.quiet, style: "italic")[— #author])]
  ]
}

/// Aviso: icono y barra lateral. variant: "tip" | "info" | "warn" | "hand".
#let callout(body, title: none, icon: "✦", variant: "tip", accent: auto, size: auto, theme: auto, fonts: auto) = {
  assert(variant in ("tip", "info", "warn", "hand"), message: "blockquotes.callout: `variant` is tip, info, warn or hand, not " + repr(variant))
  let c = _ctx(theme, fonts, "blockquotes.callout")
  let (t, f) = (c.t, c.f)
  // `warn` es amarillo de advertencia, igual en cualquier tema; el resto sale del tema
  let defaults = (tip: t.accent, info: t.ink, warn: rgb("#EAB308"), hand: t.accent)
  let accent = if accent == auto { defaults.at(variant) } else { accent }
  let (s, k) = _scale(size, if variant == "hand" { 28pt } else { 26pt })
  let script = if "hand" in f { f.hand } else { "Caveat" }
  block(width: 100%, above: 20pt, below: 20pt, fill: accent.transparentize(92%), stroke: (left: 5pt + accent), inset: (x: 28pt, y: 22pt), radius: 12pt,
    std.grid(columns: (auto, 1fr), gutter: 14pt, align: (top, top),
      text(size: 28pt * k, icon),
      [
        #if title != none [#text(font: f.body, size: 20pt * k, weight: 800, fill: accent, upper(title)) #v(6pt)]
        #text(font: if variant == "hand" { script } else { f.body }, size: s, fill: t.ink, body)
      ]))
}

/// Fecha a la izquierda, regla vertical y cuerpo.
#let timeline(date, body, accent: auto, size: auto, theme: auto, fonts: auto) = {
  let c = _ctx(theme, fonts, "blockquotes.timeline")
  let (t, f) = (c.t, c.f)
  let accent = if accent == auto { t.accent } else { accent }
  let (s, k) = _scale(size, 22pt)
  block(width: 100%, above: 18pt, below: 18pt,
    std.grid(columns: (auto, auto, 1fr), gutter: 14pt, align: (top, top, top),
      text(font: f.body, size: 18pt * k, weight: 800, fill: accent, date),
      box(width: 3pt, height: 44pt, fill: accent.transparentize(65%), radius: 2pt),
      [#set text(font: f.body, size: s, fill: t.ink); #set par(leading: 0.85em); #body]))
}

/// Texto bíblico en paralelo: el original junto a su traducción, en dos columnas.
/// `language`: "greek" | "hebrew". Para hebreo el original va en RTL.
#let parallel(original, translation, language: "greek", authentic: true, reference: none, accent: auto, size: auto, theme: auto, fonts: auto) = {
  assert(language in ("greek", "hebrew"), message: "blockquotes.parallel: `language` is greek or hebrew, not " + repr(language))
  let c = _ctx(theme, fonts, "blockquotes.parallel")
  let (t, f) = (c.t, c.f)
  let accent = if accent == auto { t.accent } else { accent }
  let rtl-original = language == "hebrew"
  let (s, k) = _scale(size, 24pt)
  block(width: 100%, above: 24pt, below: 24pt, fill: c.surface, stroke: 1pt + t.guide, radius: _radius, inset: 28pt)[
    #if reference != none [
      #text(font: f.body, size: 18pt * k, weight: 700, fill: accent, reference)
      #v(14pt)
    ]
    #let cell-original = [
      #set align(if rtl-original { right } else { left })
      #if rtl-original { he(text(size: s, original)) } else { gr(text(size: s, original), authentic: authentic) }
    ]
    #let cell-translation = [
      #set text(font: f.body, size: 20pt * k, style: "italic", fill: t.ink)
      #translation
    ]
    #std.grid(columns: (1fr, 1fr), column-gutter: 28pt, align: (horizon, horizon),
      ..if rtl-original { (cell-translation, cell-original) } else { (cell-original, cell-translation) })
  ]
}
