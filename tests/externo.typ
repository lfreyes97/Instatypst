// Un preset escrito FUERA del paquete, solo con la API pública (`frame`, `build`, elementos): lo que haría un usuario.
#import "../src/lib.typ": frame, build, presets, main, tag

#let mio(body, artboard: (1080, 1350), theme: auto, accent: auto, brand: none, fonts: auto, ..elements) = build.scaffold(
  body, artboard: artboard, theme: theme, accent: accent, brand: brand, fonts: fonts,
  default-theme: (paper: rgb("#f4ecd8"), ink: rgb("#222222"), quiet: gray, accent: rgb("#aa3333")),
  default-fonts: none, known: ("main", "tag"), fn: "mio", elements: elements,
  rules: ctx => {
    let p(k) = ctx.parts.at(k, default: none)
    place(dx: 80pt, dy: 120pt, block(width: ctx.width - 160pt, {
      if p("tag") != none { text(fill: ctx.tm.accent, size: 40pt, p("tag").body) }
      par(text(size: 70pt, p("main").body))
    }))
  },
)
#let preset = (name: "mio", make: mio, variants: ())

// la superficie pública de `build`
#for n in ("scaffold", "fit-down", "fit-width", "canvas", "resolve-brand", "part", "read-parts", "show-parts", "flatten", "is-part",
  "formats", "resolve-artboard", "dimensions", "unit", "len", "pager-layer", "pager-styles", "resolve-theme", "resolve-fonts",
  "resolve-font", "pliego", "en-caja", "blocks", "dropcap") {
  assert(n in dictionary(build), message: "build." + n + " no está exportado")
}

#frame(preset: preset, pager: true)[#tag[Externo]#main[Hola desde fuera]]
#frame(preset: preset, theme: "night", accent: rgb("#4488ff"))[#main[Segunda]]
#frame(preset: mio)[#main[Como función]]

// Variantes: el descriptor las declara, `frame` las valida y `make` recibe `variant:`; cada variante son sus reglas y sus elementos.
#let _vars = (
  claro: (known: ("main",), rules: ctx => place(dx: 80pt, dy: 120pt, text(size: 70pt, ctx.parts.main.body))),
  doble: (known: ("main", "tag"), rules: ctx => {
    place(dx: 80pt, dy: 80pt, text(size: 40pt, ctx.parts.at("tag", default: (body: [])).body))
    place(dx: 80pt, dy: 200pt, text(size: 70pt, ctx.parts.main.body))
  }),
)
#let con-variantes(body, artboard: (1080, 1350), theme: auto, variant: auto, ..elements) = {
  let v = _vars.at(if variant == auto { "claro" } else { variant })
  build.scaffold(body, artboard: artboard, theme: theme, default-theme: (paper: white, ink: black, accent: red),
    default-fonts: none, known: v.known, fn: "mio", elements: elements, rules: v.rules)
}
#let preset-v = (name: "con-variantes", make: con-variantes, variants: _vars.keys())
#frame(preset: preset-v)[#main[Por defecto]]
#frame(preset: preset-v, variant: "doble")[#tag[arriba]#main[Doble]]

// Variantes externas: `build.extend` añade variantes a un preset del paquete sin tocarlo
#let plain-x = frame.with(preset: build.extend(presets.plain, name: "plain-x", variants: (
  marco: (
    known: ("main",), options: (grosor: 4pt),
    default-theme: (paper: white, ink: black, accent: rgb("#cc3333")),
    rules: ctx => place(dx: 60pt, dy: 60pt, rect(width: ctx.width - 120pt, inset: 30pt, stroke: ctx.options.grosor + ctx.tm.accent,
      text(size: 60pt, ctx.parts.main.body))),
  ),
)))
#assert(presets.plain.variants == ("post",))
#assert(build.extend(presets.plain, variants: (a: (rules: ctx => none),)).variants == ("post", "a"))
#plain-x(variant: "marco", grosor: 10pt)[#main[Variante externa]]
#plain-x(variant: "post")[#main[Variante del paquete]]
#plain-x[sin variante]
