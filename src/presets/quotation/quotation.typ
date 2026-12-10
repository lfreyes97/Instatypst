// ─────────────────────────────────────────────────────────────
//  quotation.typ — el preset `quotation`: una cita que ES la lámina
//
//  Sustituye a `inscription` (v1 `epigrafe`), que se llamaba como una sola de sus
//  variantes. quotation = plain (scaffold) + las reglas de cada variante. La propuesta y
//  las decisiones están en spec/propuesta-quotation-anaglyph.md.
//
//  De dónde sale la cita (una sola regla, `source`): el `quote` de Typst (su
//  `attribution:` vale de autor) > `main` > `verse` > `epigraph` > el contenido suelto.
//  Gana el primero que aparezca; `verse` deja `kind: "verse"` para las variantes que
//  respetan los saltos, y sus propiedades (`#verse(xrefs: …)`) llegan en `source.props`.
//
//  Elementos: quote (std), main, verse, epigraph; author, years, occupation, work (la
//  atribución: la línea de autor, `credit`, junta autor, años y oficio: «Willem
//  Bilderdijk (1756–1831), poeta»); brand; y los propios de una variante (`ruler`).
//  Opciones: `seed` (def. 1: el azar de las texturas de WallTypst) y `guides` (dibuja las
//  cajas del texto). `theme:`, `accent:` y `fonts:` llegan a todas las variantes.
//
//  Nada es obligatorio: sin cita se dibuja el resto de la composición. Si la cita no cabe
//  ni a su cuerpo mínimo, baja hasta la mitad y deja la marca `overflow` (_fit.typ), que
//  el servidor MCP convierte en un error; el paquete no falla.
//
//  Variantes (cada una en variants/, como descriptor; ver «Convención» abajo):
//    clásicas (v1)      illuminated · title-page · stone · epistle · museum-label
//    geométricas (v1)   heavy · bauhaus · arches · swiss-grid · bleed-rule
//    atmosféricas (v1)  aura · chalkboard · stained-glass · mourning · sunrise
//    de WallTypst       nocturne · horizon · marginalia · parchment · ruler
//                       giant-mark · paired-marks · opening-mark (antes de `anaglyph`)
//    bloques            editorial (por defecto) · accent-bar · tinted-bar · card · opening ·
//                       pull-quote · side-attribution · handwritten · poem
//  Nombres anteriores (`renamed`): vellum → illuminated, headstone → stone, cartouche →
//  museum-label, leaves → heavy, mesh → swiss-grid, lines → bleed-rule, night → nocturne,
//  dawn → horizon, psalm → marginalia. El nombre viejo da un error que dice el nuevo.
//
//  Convención de variante: un descriptor
//    (theme: dict | nombre, fonts: dict de roles | pareja | none, artboard: formato o auto,
//     pager: (…), known: (…), rules: ctx => contenido)
//  Las claves del tema fuera de los cinco roles son roles extra; las de `fonts` fuera de los
//  roles de typography, roles de fuente extra (como los de color: `fonts: (credit: …)`).
//  `ctx` es el del scaffold más: source (body, kind, props), credit, work, artboard (px),
//  options (seed, guides), variant y `page` (los argumentos de las funciones de v1).
// ─────────────────────────────────────────────────────────────

#import "/src/plain/scaffold.typ": scaffold
#import "/src/frame.typ": frame
#import "/src/modules/validate/validate.typ": suggest
#import "variants/illuminated.typ" as _illuminated
#import "variants/title-page.typ" as _title-page
#import "variants/stone.typ" as _stone
#import "variants/epistle.typ" as _epistle
#import "variants/museum-label.typ" as _museum-label
#import "variants/heavy.typ" as _heavy
#import "variants/bauhaus.typ" as _bauhaus
#import "variants/arches.typ" as _arches
#import "variants/swiss-grid.typ" as _swiss-grid
#import "variants/bleed-rule.typ" as _bleed-rule
#import "variants/aura.typ" as _aura
#import "variants/chalkboard.typ" as _chalkboard
#import "variants/stained-glass.typ" as _stained-glass
#import "variants/mourning.typ" as _mourning
#import "variants/sunrise.typ" as _sunrise
#import "variants/nocturne.typ" as _nocturne
#import "variants/horizon.typ" as _horizon
#import "variants/marginalia.typ" as _marginalia
#import "variants/parchment.typ" as _parchment
#import "variants/ruler.typ" as _ruler
#import "variants/marks.typ" as _marks
#import "variants/blocks.typ" as _blocks

#let _variants = (
  illuminated: _illuminated.variant,
  title-page: _title-page.variant,
  stone: _stone.variant,
  epistle: _epistle.variant,
  museum-label: _museum-label.variant,
  heavy: _heavy.variant,
  bauhaus: _bauhaus.variant,
  arches: _arches.variant,
  swiss-grid: _swiss-grid.variant,
  bleed-rule: _bleed-rule.variant,
  aura: _aura.variant,
  chalkboard: _chalkboard.variant,
  stained-glass: _stained-glass.variant,
  mourning: _mourning.variant,
  sunrise: _sunrise.variant,
  nocturne: _nocturne.variant,
  horizon: _horizon.variant,
  marginalia: _marginalia.variant,
  parchment: _parchment.variant,
  ruler: _ruler.variant,
) + _marks.variants + _blocks.variants

#let variants = _variants.keys()
#let default-variant = "editorial"

// Los nombres de antes (inscription y anaglyph): el error dice el nuevo.
#let renamed = (
  vellum: "illuminated", headstone: "stone", cartouche: "museum-label", leaves: "heavy", mesh: "swiss-grid",
  lines: "bleed-rule", night: "nocturne", dawn: "horizon", psalm: "marginalia",
  quote: "giant-mark", quote-echo: "paired-marks", quote-mark: "opening-mark",
)

#let _roles = ("paper", "ink", "quiet", "accent", "guide")
#let _known = ("quote", "main", "verse", "epigraph", "author", "years", "occupation", "work", "brand")

#let _flat(c) = if c == none { () } else if c.has("children") { c.children } else { (c,) }

// La cita: el `quote` de Typst (en el contenido suelto) > main > verse > epigraph > suelto.
#let source(ctx) = {
  let q = if ctx.has-loose { _flat(ctx.loose).find(c => c.func() == quote) } else { none }
  if q != none {
    let a = q.at("attribution", default: none)
    return (body: q.body, kind: "quote", props: (:), attribution: if a == auto { none } else { a })
  }
  let p = ctx.parts
  for k in ("main", "verse", "epigraph") {
    if k in p { return (body: p.at(k).body, kind: k, props: p.at(k).props, attribution: none) }
  }
  if ctx.has-loose { (body: ctx.loose, kind: "loose", props: (:), attribution: none) }
  else { (body: none, kind: none, props: (:), attribution: none) }
}

// La línea de autor: author (o la `attribution` del quote), con años y oficio si los hay.
#let credit(ctx, src) = {
  let p = ctx.parts
  let a = if "author" in p { p.author.body } else { src.attribution }
  if a == none { return none }
  let y = if "years" in p { [ (#p.years.body)] } else { none }
  let o = if "occupation" in p { [, #p.occupation.body] } else { none }
  if y == none and o == none { a } else { a + y + o }
}

#let make(
  body,
  artboard: (1080, 1350),
  theme: auto,
  accent: auto,
  brand: none,
  fonts: auto,
  variant: auto,
  seed: 1,
  guides: false,
  ..elements,
) = {
  let name = if variant == auto { default-variant } else { variant }
  if name not in _variants {
    panic("quotation: unknown variant " + repr(name) + (
      if name in renamed { " (renamed to " + repr(renamed.at(name)) + ")" }
      else { " (available: " + variants.join(", ") + ")" + suggest(name, variants) }))
  }
  let v = _variants.at(name)
  let extra = if type(v.theme) == dictionary { v.theme.keys().filter(r => r not in _roles) } else { () }
  scaffold(
    body,
    artboard: artboard,
    theme: theme,
    accent: accent,
    brand: brand,
    fonts: fonts,
    default-theme: v.theme,
    default-fonts: v.at("fonts", default: none),
    extra-roles: extra,
    known: _known + v.at("known", default: ()),
    default-pager: v.at("pager", default: (:)),
    fn: "quotation",
    elements: elements,
    rules: ctx => {
      let src = source(ctx)
      let who = credit(ctx, src)
      let work = if "work" in ctx.parts { ctx.parts.work.body } else { none }
      let ctx = ctx + (
        source: src,
        credit: who,
        work: work,
        artboard: artboard,
        options: (seed: seed, guides: guides),
        variant: name,
        page: arguments(src.body, author: who, work: work, artboard: artboard, theme: ctx.tm, font: ctx.font,
          brand: ctx.brand, guides: guides),
      )
      // una cita de Typst se dibuja como su cuerpo: las comillas las pone la variante
      show quote: it => it.body
      (v.rules)(ctx)
    },
  )
}

// El formato que prefiere cada variante (`frame(artboard: auto)`); las demás, retrato.
#let artboards = _variants.pairs().filter(((_, v)) => v.at("artboard", default: auto) != auto).map(((n, v)) => (n, v.artboard)).to-dict()

#let preset = (name: "quotation", make: make, variants: variants, artboards: artboards, renamed: renamed)
#let quotation = frame.with(preset: preset)
