// ─────────────────────────────────────────────────────────────
//  inscription.typ — el preset `inscription` (en v1, `epigrafe`)
//
//  Los 15 estilos son VARIANTES de frame, no un argumento `style:` propio:
//  la tabla de traducción decía `estilo` → `preset:style`, pero los 15 estilos de
//  `epigrafe` son `variant`.
//
//  Se llama `inscription` y no `epigraph` porque `epigraph` es el elemento de la
//  cita (un preset y un elemento no comparten nombre).
//
//  Elementos del cuerpo: epigraph (la cita), author, work, brand.
//  Todos están en elements.typ y se leen por su clave.
//  Todavía no es plain + reglas: cada estilo de v1 dibuja su propia página
//  (`DEUDA.md`).
//  Argumentos: artboard, theme, variant, brand, guides.
//
//  Cada estilo es una variante en su archivo, `variants/<nombre>.typ`, que
//  exporta `variant`; lo común de cada tanda de v1 está en
//  `variants/_comun-a/b/c.typ`, y las piezas de v1 que solo usan estos estilos,
//  en `_legado/`. Todavía no es plain + reglas: cada estilo dibuja su propia
//  página (`DEUDA.md`).
// ─────────────────────────────────────────────────────────────

#import "/src/core/parts.typ": read-parts
#import "/src/modules/color/color.typ": resolve-theme
#import "/src/frame.typ": frame
#import "variants/vellum.typ" as _vellum
#import "variants/title-page.typ" as _title_page
#import "variants/headstone.typ" as _headstone
#import "variants/epistle.typ" as _epistle
#import "variants/cartouche.typ" as _cartouche
#import "variants/leaves.typ" as _leaves
#import "variants/bauhaus.typ" as _bauhaus
#import "variants/arches.typ" as _arches
#import "variants/mesh.typ" as _mesh
#import "variants/lines.typ" as _lines
#import "variants/aura.typ" as _aura
#import "variants/chalkboard.typ" as _chalkboard
#import "variants/stained-glass.typ" as _stained_glass
#import "variants/mourning.typ" as _mourning
#import "variants/sunrise.typ" as _sunrise

// Cada variante es un archivo de variants/ que exporta `variant`; el orden es el
// de v1 (tandas A, B y C).
#let estilos = (
  "vellum": _vellum.variant,
  "title-page": _title_page.variant,
  "headstone": _headstone.variant,
  "epistle": _epistle.variant,
  "cartouche": _cartouche.variant,
  "leaves": _leaves.variant,
  bauhaus: _bauhaus.variant,
  "arches": _arches.variant,
  "mesh": _mesh.variant,
  "lines": _lines.variant,
  aura: _aura.variant,
  "chalkboard": _chalkboard.variant,
  "stained-glass": _stained_glass.variant,
  "mourning": _mourning.variant,
  "sunrise": _sunrise.variant,
)
#let variants = estilos.keys()

// V2 → roles del motor de v1.
#let _a-v1(tm) = (
  fondo: tm.paper,
  tinta: tm.ink,
  suave: tm.quiet,
  acento: tm.accent,
  linea: tm.guide,
)

#let _default-v2 = (
  paper: white,
  ink: black,
  quiet: luma(62%),
  accent: rgb("#c8102e"),
  guide: luma(88%),
)

#let make(
  body,
  artboard: (1080, 1350),
  theme: auto,
  brand: none,
  variant: "mourning",
  guides: false,
) = {
  let estilo = if variant == auto { "mourning" } else { variant }
  if estilo not in estilos {
    panic("inscription: variante desconocida " + repr(estilo) + " (hay: " + variants.join(", ") + ")")
  }

  let r = read-parts(body, known: ("epigraph", "author", "work", "brand"))
  let p = r.parts
  let cita = p.at("epigraph", default: none)
  let cita = if cita == none { r.loose } else if r.has-loose { cita.body + parbreak() + r.loose } else { cita.body }
  let autor = if "author" in p { p.author.body } else { none }
  let obra = if "work" in p { p.work.body } else { none }
  let marca = if "brand" in p { p.brand.body } else { brand }
  let tema = if theme == auto { auto } else { _a-v1(resolve-theme(theme, _default-v2, fn: "inscription")) }

  (estilos.at(estilo))(
    cita,
    autor: autor,
    obra: obra,
    formato: artboard,
    tema: tema,
    marca: marca,
    guias: guides,
  )
}

// El preset y su frame: una línea, sin firma propia.
#let preset = (name: "inscription", make: make, variants: variants)
#let inscription = frame.with(preset: preset)
