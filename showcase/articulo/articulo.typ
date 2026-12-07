// ─────────────────────────────────────────────────────────────
//  ARTICULO — plantilla editorial que junta tres piezas de la API pública:
//    color        -> `theme:` (un tema o sus roles) y `accent:` (un color o una
//                    referencia al catálogo de paletas, "tw4-orange-700")
//    tipografía   -> `fonts:` (una pareja de `pairings`, o roles sueltos)
//    letra capital -> `dropcap` (resources/dropcaps)
//
//  Uso (desde un archivo con `--root` en la raíz del repo):
//    #import "/showcase/articulo/articulo.typ": articulo, primer-parrafo
//    #show: articulo.with(
//      titulo: "...", categoria: "...", autor: "...", fecha: "...",
//      theme: "sheet", accent: "tw4-orange-700", fonts: "editorial-classic",
//    )
//    #primer-parrafo[Cuerpo del primer párrafo...]
//    Resto del cuerpo normal, con encabezados = y == si hace falta.
//  ─────────────────────────────────────────────────────────────

#import "/src/modules/color/color.typ": resolve-theme
#import "/src/modules/color/palettes.typ": palettes
#import "/src/modules/typography/fonts.typ": resolve-fonts
#import "/src/resources/dropcaps/dropcaps.typ": dropcap

// Un tema editorial: los cinco roles (paper, ink, quiet, accent, guide) y las
// fuentes (display, body…). `theme` y `fonts` aceptan lo mismo que en `frame`.
#let make-theme(theme: auto, accent: auto, fonts: auto) = (
  colors: resolve-theme(theme, "sheet", accent: accent, fn: "articulo"),
  fonts: resolve-fonts(fonts, "editorial-classic", fn: "articulo"),
)

// Color de los títulos: el acento, si se lee sobre el papel (AA); si no, la
// tinta. Una paleta monocromática o clara puede dar un acento casi igual al papel.
#let color-titulo(t) = if (palettes.is-aa)(t.colors.accent, t.colors.paper) { t.colors.accent } else { t.colors.ink }

// El tema activo se guarda en estado de documento (no en una variable #let)
// para que `primer-parrafo` — llamado por el usuario DENTRO del cuerpo,
// fuera del scope léxico de `articulo()` — pueda leerlo igual. Un #let
// normal no serviría: quedaría fijo al valor de cuando se definió esta
// función, no al tema que `articulo()` resuelva en cada uso (mismo
// problema de fondo que encontramos con el sombreado de palette/fonts en
// social.typ).
#let _tema-activo = state("articulo-tema", none)

#let articulo(
  titulo: none,
  categoria: none,
  autor: none,
  fecha: none,
  theme: auto,
  accent: auto,
  fonts: auto,
  paper: "a5",
  doc,
) = {
  let t = make-theme(theme: theme, accent: accent, fonts: fonts)
  _tema-activo.update(t)

  set page(paper: paper, margin: 2.2cm, fill: t.colors.paper, numbering: "1", number-align: center)
  set text(font: t.fonts.body, fill: t.colors.ink, size: 11pt, lang: "es")
  set par(justify: true, leading: 0.8em, first-line-indent: 1em, spacing: 1.1em)

  show heading.where(level: 1): it => block(above: 1.8em, below: 1em)[
    #set text(font: t.fonts.display, weight: 800, size: 17pt, fill: color-titulo(t))
    #set par(first-line-indent: 0pt)
    #it.body
  ]
  show heading.where(level: 2): it => block(above: 1.4em, below: 0.7em)[
    #set text(font: t.fonts.display, weight: 700, size: 13pt, fill: color-titulo(t))
    #set par(first-line-indent: 0pt)
    #it.body
  ]
  show link: it => text(fill: t.colors.accent, it)

  if titulo != none {
    align(center)[
      #if categoria != none [
        #box(fill: color-titulo(t).transparentize(85%), inset: (x: 8pt, y: 3pt), radius: 8pt)[
          #text(font: t.fonts.body, size: 7.5pt, weight: 700, tracking: 0.12em, fill: color-titulo(t), upper(categoria))
        ]
        #v(0.6em)
      ]
      #text(font: t.fonts.display, weight: 900, size: 22pt, fill: color-titulo(t), titulo)
      #if autor != none or fecha != none [
        #v(0.5em)
        #text(font: t.fonts.body, size: 8.5pt, fill: t.colors.quiet)[
          #if autor != none [#autor]
          #if autor != none and fecha != none [ · ]
          #if fecha != none [#fecha]
        ]
      ]
    ]
    v(1.6em)
  }

  doc
}

// Primer párrafo con letra capital automática (dropcap),
// en la fuente display y el color primario del tema activo — el que se le
// pasó a `articulo()` más arriba en el documento. `..args` reenvía
// cualquier parámetro extra de dropcap() (gap, indent, depth, etc.).
#let primer-parrafo(body, alto: 3, ..args) = context {
  let t = _tema-activo.get()
  dropcap(body, font: t.fonts.display, fill: color-titulo(t), height: alto, ..args)
}
