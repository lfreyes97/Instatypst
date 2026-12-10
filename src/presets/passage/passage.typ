// ─────────────────────────────────────────────────────────────
//  passage.typ — el preset `passage` (en v1, `scripture.typ`: `pasaje` y `scripture`)
//
//  passage = plain (scaffold) + estas reglas.
//  Elementos que reconoce (elements.typ): headline, tag, verse, brand; cada uno
//  también como argumento (`headline: [Salmo 1]`). La referencia es `headline`
//  (v1 `referencia`), la versión es `tag` (v1 `version`) y el texto es `verse`,
//  o el contenido suelto. Opciones del preset: margin, size, drop.
//
//  Un pasaje bíblico sobre el papel del tema: filete de acento a la izquierda, la
//  referencia en la fuente de títulos, el texto justificado con letra capital en
//  el versículo 1. Los versículos 2+ llevan su número con `#vs[2]`; un número de
//  capítulo grande, con `#ch[3]`. Los dos heredan del `set text` del pasaje (color
//  y fuente), así que no necesitan tema propio.
//
//    margin  el margen del lienzo
//    size    el cuerpo del texto (auto = el mayor que cabe, hasta 44 pt)
//    drop    líneas de la capitular (v1 `capitular-alto`, 2); none la quita. auto = 2, y ninguna con `dir: rtl`
//    dir     ltr (por defecto) | rtl: un pasaje en hebreo va de derecha a izquierda (filete a la derecha, número del
//            versículo por la derecha); no lo infiere del texto
//    lang    auto | un código ("he", "el"…): el idioma del texto, para guionado y formas; es del usuario
//
//  Escala: pt absolutos, como en v1 (no usa `k`).
//  Fuentes: Public Sans (referencia y texto), EB Garamond para el versículo, por
//  token; `fonts: (display: …, body: …)` las sobreescribe.
//  Tema: los cinco roles; el papel es `paper`, la tinta `ink`, el filete y la
//  referencia `accent`. Sustituye a `make-theme` y `fondo-editorial` de v1.
// ─────────────────────────────────────────────────────────────

#import "/src/plain/scaffold.typ": scaffold
#import "/src/frame.typ": frame
#import "/src/resources/dropcaps/dropcaps.typ": dropcap
#import "/src/core/parts.typ": _flatten, _is-part

// Número de versículo en superíndice; hereda color y fuente del pasaje.
#let vs(body) = super(typographic: true, baseline: -0.4em, size: 0.7em)[*#body*]

// Número de capítulo grande; hereda color y fuente del pasaje.
#let ch(body) = box(inset: (x: 3pt, y: -50%), text(size: 2.4em, weight: "bold", body))

// El texto de corrido sin los elementos del preset, CONSERVANDO los espacios:
// `ctx.loose` los descarta (core/parts.typ) y un pasaje es texto corrido, donde
// `malos, #vs[2] sino` no puede quedar «malos,²sino». Un elemento que el preset
// no reconoce entra como su cuerpo, igual que en `loose`.
#let _flow(body, known) = {
  let out = ()
  for c in _flatten(body) {
    if c.func() == metadata and _is-part(c.value) {
      // `pager` y `next` son del paginador (scaffold), no del texto del pasaje
      if c.value.kind not in known + ("pager", "next") and c.value.body != none { out.push(c.value.body) }
    } else { out.push(c) }
  }
  while out.len() > 0 and repr(out.first().func()) in ("space", "parbreak") { out = out.slice(1) }
  while out.len() > 0 and repr(out.last().func()) in ("space", "parbreak") { out = out.slice(0, -1) }
  if out.len() == 0 { none } else { out.join() }
}

#let _default-theme = (
  paper: rgb("#f8f8f8"),
  ink: rgb("#1f1f1f"),
  quiet: rgb("#6a6a6a"),
  accent: rgb("#7a2230"),
)

#let _known = ("headline", "tag", "verse", "brand")

#let _rules(ctx, margin, size, drop, dir, lang) = {
  let rtl = dir == rtl
  let part(k) = ctx.parts.at(k, default: none)
  let body-of(k) = { let p = part(k); if p == none { none } else { p.body } }
  let (width, height, tm) = (ctx.width, ctx.height, ctx.tm)
  let margin = (ctx.len)(margin)
  let reference = body-of("headline")
  let version = body-of("tag")
  let flow = _flow(ctx.body, _known)
  let verse = {
    let v = body-of("verse")
    if v == none { flow } else if flow != none { v + parbreak() + flow } else { v }
  }
  let display = if "display" in ctx.fonts { ctx.fonts.display } else { (ctx.font)("public-sans") }
  let body-font = if "body" in ctx.fonts { ctx.fonts.body } else { (ctx.font)("public-sans") }
  let numbers = if "verse" in ctx.fonts { ctx.fonts.verse } else { (ctx.font)("eb-garamond") }
  let useful = width - 2 * margin
  let inner = useful - 48pt - 3pt
  let brand = ctx.brand

  context {
    let h-brand = if brand != none { measure(brand).height } else { 0pt }
    let head = {
      if reference != none {
        text(font: display, weight: 700, size: 52pt, fill: tm.accent, reference)
      }
      if version != none {
        text(font: body-font, size: 34pt, fill: tm.quiet)[ (#version)]
      }
      v(36pt)
    }
    let h-head = measure(block(width: inner, head)).height
    let room = height - 2 * margin - 2 * 56pt - h-head - h-brand
    let make(s) = block(width: inner, {
      set text(font: body-font, fill: tm.ink, size: s)
      set par(justify: true, leading: 0.85em, hanging-indent: 1em)
      show strong: set text(font: numbers)
      if drop == none { verse } else { dropcap(verse, font: display, fill: tm.accent, height: drop) }
    })
    let s = if size == auto { (ctx.fit-down)(make, 44pt, room, min: 20pt, step: 2pt) } else { (ctx.len)(size) }
    place(dx: margin, dy: margin, block(
      width: useful,
      fill: tm.paper,
      stroke: if rtl { (right: 3pt + tm.accent) } else { (left: 3pt + tm.accent) },
      inset: (x: 24pt, y: 56pt),
      radius: 4pt,
      {
        // hebreo (u otra escritura de derecha a izquierda): el pasaje entero va en esa dirección, así que
        // `start` es la derecha, el filete va a la derecha y el número del versículo abre cada línea por ahí
        set text(dir: dir)
        if lang != auto { set text(lang: lang) }
        head
        make(s)
      },
    ))
    if brand != none { place(dx: margin, dy: height - margin - h-brand, brand) }
  }
}

#let make(
  body,
  artboard: (1080, 1350),
  theme: auto,
  accent: auto,
  brand: none,
  fonts: auto,
  margin: 88pt,
  size: auto,
  drop: auto,
  dir: ltr,
  lang: auto,
  ..elements,
) = scaffold(
  body,
  artboard: artboard,
  theme: theme,
  accent: accent,
  brand: brand,
  fonts: fonts,
  default-theme: _default-theme,
  default-fonts: none,
  known: _known,
  fn: "passage",
  elements: elements,
  rules: ctx => _rules(ctx, margin, size, if drop == auto { if dir == rtl { none } else { 2 } } else { drop }, dir, lang),
)

#let preset = (name: "passage", make: make, variants: ())
#let passage = frame.with(preset: preset)
