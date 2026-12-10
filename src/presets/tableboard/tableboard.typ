// ─────────────────────────────────────────────────────────────
//  tableboard.typ — el preset `tableboard` (en v1, `mesa`, del paquete DeskBook)
//
//  tableboard = plain (scaffold) + estas reglas. Una hoja de papel fotografiada
//  sobre una mesa de madera: madera a sangre, la hoja con grano, el corte
//  irregular, un poco de trapecio y de curvatura, luz de ventana y viñeteo. La
//  cámara (resources/tabletop) decide cuánto papel se ve; el artboard manda: la
//  hoja entera cabe siempre y la madera cubre el resto.
//
//  Variantes:
//    "page"   (por defecto) UNA lámina; el texto gira con la hoja, como en una
//             foto de verdad (no fluye: lo que no cabe se sale)
//    "cover"  una lámina con título, subtítulo y autor centrados
//    "fluid"  el texto FLUYE por las láminas que haga falta (cada una con su
//             madera y su hoja); `frame` no abre una página sino varias
//
//  Elementos (elements.typ): "cover" reconoce headline, subhead, author y brand;
//  el contenido suelto va debajo, atenuado. En "page" y "fluid" el cuerpo es el
//  texto de la hoja (con `= títulos`, listas, citas, notas al pie…).
//
//    #tableboard(variant: "cover", headline: [Mi libro], subhead: [una hoja sobre la mesa],
//      author: [Luis Reyes])[Portada de prueba.]
//    #tableboard(variant: "fluid")[= Capítulo 1 #lorem(120)]
//
//  Opciones de cámara y papel (resources/tabletop/scene.typ, `defaults`): orientation
//  (auto: la del artboard — vertical, landscape o square), wood, blur, paper-size,
//  table-margin, inset, angle, paper, paper-edge, text-size, leading, scale-text,
//  vignette, light, curvature, grain, edge, seed, focal-length, distance, sensor-size.
//  `wood:` acepta bytes (`read("mi-mesa.jpg", encoding: none)`); la de fábrica vive en el
//  repositorio y no en el paquete publicado.
//  Piezas sueltas para el cuerpo: `tabletop.note[…]`, `tabletop.print(image(…))`.
//
//  Tema: los cinco roles; el papel es `paper`, la tinta `ink`, `quiet` los pies y las
//  leyendas, `accent` los enlaces, `guide` los filetes. Roles propios de la hoja
//  (`edge`, `title`, `code`, `code-guide`, `link`): no se derivan; si el tema
//  cambia el papel, se cambian a mano.
//  Fuentes: IM Fell English (cuerpo y títulos) y su versalita; `fonts:` las sobreescribe.
// ─────────────────────────────────────────────────────────────

#import "/src/frame.typ": frame
#import "/src/plain/scaffold.typ": scaffold
#import "/src/core/artboard.typ": dimensions
#import "/src/resources/tabletop/scene.typ" as tabletop

// el papel crema y la tinta parda de siempre
#let _theme = (
  paper: rgb("#fff9ec"),
  ink: rgb("#2b2417"),
  quiet: rgb("#6b5a44"),
  accent: rgb("#7a4a1a"),
  guide: rgb("#d8c9a6"),
  edge: rgb("#e6dcc0"),
  title: rgb("#1e160b"),
  code: rgb("#fdf6e3"),
  code-guide: rgb("#e6d8b8"),
  link: rgb("#7a4a1a"),
)
#let _extra = ("edge", "title", "code", "code-guide", "link")

// Las fuentes de la hoja como listas de familias (con respaldo).
#let _fonts(ctx) = {
  let list(x) = if type(x) == array { x } else { (x,) }
  let fell = (ctx.font)("im-fell-english")
  let fell-sc = (ctx.font)("im-fell-english-sc")
  (
    body: list(if "body" in ctx.fonts { ctx.fonts.body } else { fell }) + ("Libertinus Serif", "Noto Serif"),
    title: list(if "display" in ctx.fonts { ctx.fonts.display } else { fell }) + ("Libertinus Serif",),
    smallcaps: (fell-sc, "Libertinus Serif"),
    mono: list(if "mono" in ctx.fonts { ctx.fonts.mono } else { "Libertinus Serif" }),
  )
}

#let _part(ctx, k) = if k in ctx.parts { ctx.parts.at(k).body } else { none }

// La portada: título, subtítulo y autor centrados.
#let _cover(ctx, c, f) = {
  let (title, subtitle, author) = (_part(ctx, "headline"), _part(ctx, "subhead"), _part(ctx, "author"))
  let rest = if ctx.has-loose { ctx.loose } else { none }
  set par(first-line-indent: 0em, justify: false)
  if title != none {
    text(size: 2.4em, font: f.title, fill: c.title, title)
    v(0.7em)
  }
  if subtitle != none {
    text(size: 1.05em, fill: c.quiet, style: "italic", font: f.title, subtitle)
    v(1.3em)
  }
  if author != none {
    line(length: 30%, stroke: (paint: c.guide, thickness: 0.6pt))
    v(0.9em)
    text(size: 0.9em, fill: c.quiet, font: f.smallcaps, smallcaps(author))
  }
  if rest != none {
    v(1.3em)
    text(size: 0.9em, fill: c.quiet, rest)
  }
}

// Una lámina: la foto de fondo y la hoja, con el texto girando con ella.
#let _page(ctx, a, orientation, variant) = {
  let c = ctx.tm
  let g = tabletop.geometry(orientation, a, (ctx.width, ctx.height))
  let f = _fonts(ctx)
  place(top + left, block(width: ctx.width, height: ctx.height, tabletop.background(orientation, a, g, c)))
  show: tabletop.book-style.with(c, f, g.size, a.leading)
  place(center + horizon, rotate(a.angle, box(
    width: g.box.at(0), height: g.box.at(1),
    if variant == "cover" { align(center + horizon, _cover(ctx, c, f)) } else { align(start + top, ctx.body) },
  )))
}

#let variants = ("page", "cover", "fluid")

#let make(
  body,
  artboard: (1080, 1350),
  theme: auto,
  accent: auto,
  brand: none,
  fonts: auto,
  variant: "page",
  orientation: auto,
  ..options,
) = {
  let variant = if variant == auto { "page" } else { variant }
  assert(variant in variants, message: "tableboard: unknown variant " + repr(variant) + " (available: " + variants.join(", ") + ")")
  // lo que es de la cámara y del papel va a `a`; lo demás, a los elementos
  let own = options.named().pairs().filter(p => p.first() in tabletop.defaults.keys()).to-dict()
  let elements = options.named().pairs().filter(p => p.first() not in tabletop.defaults.keys()).to-dict()
  let a = tabletop.params("tableboard", own)
  let (w, h) = dimensions(artboard)
  let orientation = if orientation == auto { tabletop.orientation-of(w, h) } else { orientation }
  assert(orientation in ("vertical", "landscape", "square"), message: "tableboard: orientation is auto, vertical, landscape or square, not " + repr(orientation))
  let common = (
    artboard: artboard, theme: theme, accent: accent, brand: brand, fonts: fonts,
    default-theme: _theme, extra-roles: _extra, fn: "tableboard",
  )
  if variant == "fluid" {
    // el texto fluye: los márgenes de la página son el recto de texto de la hoja
    let g = tabletop.geometry(orientation, a, (w, h))
    scaffold(
      body, ..common, known: (), elements: elements, flow: true,
      page-margin: g.margin,
      page-background: tm => tabletop.background(orientation, a, g, tm),
      rules: ctx => {
        show: tabletop.book-style.with(ctx.tm, _fonts(ctx), g.size, a.leading)
        ctx.body
      },
    )
  } else {
    scaffold(
      body, ..common, elements: elements,
      known: if variant == "cover" { ("headline", "subhead", "author", "brand") } else { () },
      rules: ctx => _page(ctx, a, orientation, variant),
    )
  }
}

// El preset y su frame: una línea, sin firma propia.
#let preset = (name: "tableboard", make: make, variants: variants)
#let tableboard = frame.with(preset: preset)
