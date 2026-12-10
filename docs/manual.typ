// ─────────────────────────────────────────────────────────────
//  docs/manual.typ — Manual de Instatypst v2
//
//  Compilar:  typst compile --root . --font-path Fonts docs/manual.typ docs/manual.pdf
//
//  Cada ejemplo se evalúa al compilar: el código mostrado es el que se ejecuta, y la lámina se
//  reduce a su sitio con `embed` (src/core/sheet.typ). Las listas de formatos, temas,
//  parejas tipográficas y variantes salen del código, no están copiadas. La referencia de
//  presets (elementos y opciones) está escrita a mano desde la cabecera de cada preset: si un
//  preset cambia, hay que tocarla aquí (DEUDA.md).
// ─────────────────────────────────────────────────────────────

#import "../src/lib.typ" as lib
#import "../src/core/sheet.typ": embed
#import "../src/core/pager.typ": styles as pager-styles
#import "../src/modules/color/color.typ": themes, resolve-theme, resolve-fill
#import "../src/modules/typography/typography.typ" as typography
#import "../src/modules/typography/font-pairings.typ": library as pairings
#import "../src/modules/typography/font-tokens.typ": tokens as font-tokens
#import "../src/modules/blockquotes/blockquotes.typ" as bq
#import "../src/modules/languages/languages.typ": lat, gr, he, translit, interlinear, translit-gr, gr-monotonic, gr-upper, he-strip
#import "../src/modules/fleurones/fleurones.typ" as fleurones
#import "../src/modules/calendar/calendar.typ" as calendar
#import "../src/modules/clock/clock.typ" as clock
#import "../src/modules/color/palettes/color-math.typ": lc, wcag
#import "../src/modules/color/palettes/derive.typ": anchored-ramp
#import "../src/resources/dropcaps/dropcaps.typ": dropcap
#import "../showcase/definicion.typ": definicion
#import "@preview/codly:1.3.0": *
#import "@preview/codly-languages:0.1.1": *
#show: codly-init.with()
#codly(languages: codly-languages, number-format: (i) => text(fill: luma(55%), size: 0.8em)[#i], display-name: false, display-icon: false, zebra-fill: none, inset: (x: 5pt, y: 2.5pt), stroke: 0.5pt + luma(85%), fill: luma(97%))

#let palettes = lib.palettes
#let escope = dictionary(lib) + (bq: bq, lat: lat, gr: gr, he: he, translit: translit, interlinear: interlinear,
  translit-gr: translit-gr, gr-monotonic: gr-monotonic, gr-upper: gr-upper, he-strip: he-strip,
  dropcap: dropcap, definicion: definicion, fleurones: fleurones, cal: calendar, clk: clock,
  lc: lc, wcag: wcag, anchored-ramp: anchored-ramp, themes: themes,
  resolve-theme: resolve-theme, resolve-fill: resolve-fill, typography: typography)
#let evaluar(codigo) = {
  let sin = codigo.split("\n").filter(l => not l.starts-with("#import")).join("\n")
  // el justificado y el interlineado del manual no deben colarse en las láminas
  set par(justify: false, leading: 0.65em, spacing: 0.65em)
  eval(sin, mode: "markup", scope: escope)
}

// ── estilo ──
// Paleta del catálogo v1: índigo, frambuesa, ámbar y grafito (src/tokens.typ).
#let tinta = rgb("#4a5467")
#let suave = rgb("#64748b")
#let acento = rgb("#4f46e5")
#let secundario = rgb("#ec4899")
#let ambar = rgb("#f59e0b")
#let caja = rgb("#f8fafc")
#let borde-color = rgb("#e2e8f0")
#let borde = 0.5pt + borde-color

#set document(title: "Instatypst v2 — Manual")
#set page(paper: "a4", margin: (x: 2cm, top: 2.2cm, bottom: 2cm), fill: rgb("#f9fafb"),
  header: context {
    set text(size: 8pt, fill: suave)
    if counter(page).get().first() > 1 [Instatypst v2 · Manual #h(1fr) #counter(page).display()]
  })
#set text(font: ("Inter", "DM Sans"), size: 10pt, fill: tinta, lang: "es")
#set par(justify: true, leading: 0.72em, spacing: 0.95em)
#set heading(numbering: "1.1")
#show heading.where(level: 1): it => {
  pagebreak(weak: true)
  v(0pt)
  text(font: "Poppins", size: 24pt, weight: 800, {
    show raw.where(block: false): r => text(size: 21pt, font: ("DM Mono", "Liberation Mono"), r)
    if it.numbering != none { counter(heading).display(it.numbering); h(0.3em) }
    it.body
  })
  v(0.15cm)
  line(length: 100%, stroke: 1.2pt + acento)
  v(0.4cm)
}
#show heading.where(level: 2): it => block(sticky: true, above: 0.9cm, below: 0.2cm, text(font: "Poppins", size: 13pt, weight: 700, fill: acento, {
  show raw.where(block: false): r => text(size: 12pt, font: ("DM Mono", "Liberation Mono"), r)
  if it.numbering != none { counter(heading).display(it.numbering); h(0.4em) }
  it.body
}))
#show heading.where(level: 3): it => block(sticky: true, above: 0.6cm, below: 0.12cm, text(font: "Poppins", size: 10.5pt, weight: 700, {
  show raw.where(block: false): r => text(size: 10pt, font: ("DM Mono", "Liberation Mono"), r)
  it.body
}))
#show ref: it => {
  if it.element.func() == heading {
    let n = counter(heading).at(it.target).map(str).join(".")
    link(it.target)[#n]
  } else {
    it
  }
}
#show raw: set text(font: ("DM Mono", "Liberation Mono"), size: 8pt)
#show raw.where(block: false): set text(size: 0.92em)
#show raw.where(block: false): it => box(fill: caja, inset: (x: 2.5pt, y: 1pt), radius: 2pt, it)

// ── piezas ──
#let codigo(c, tam: 7.8pt) = {
  set text(size: tam)
  raw(c, lang: "typ", block: true)
}

// una lámina evaluada, a un ancho dado (w × h son los del artboard, en px)
#let lamina(c, w, h, ancho) = {
  let k = ancho / (w * 1pt)
  box(width: ancho, height: h * 1pt * k, stroke: borde, radius: 2pt, clip: true, embed(k, evaluar(c)))
}

// código a la izquierda y lámina a la derecha
#let ejemplo(c, w: 1080, h: 1350, ancho: 4.4cm) = block(breakable: false, above: 0.4cm, below: 0.4cm,
  grid(columns: (1fr, ancho), column-gutter: 0.6cm, align: (left + horizon, center + horizon), codigo(c), lamina(c, w, h, ancho)))

// contenido (no lámina): código y resultado en caja
#let ejemplo-bloque(c) = block(breakable: false, above: 0.4cm, below: 0.4cm,
  grid(columns: (1fr, 1fr), column-gutter: 0.5cm, align: (left + horizon, left + horizon), codigo(c),
    block(width: 100%, stroke: borde, radius: 3pt, inset: 9pt, fill: caja, evaluar(c))))

// un bloque pensado para un lienzo de `w` pt (las citas), reducido a media columna
#let ejemplo-escala(c, w: 900pt) = block(breakable: false, above: 0.4cm, below: 0.4cm,
  grid(columns: (1fr, 1fr), column-gutter: 0.5cm, align: (left + horizon, left + horizon), codigo(c),
    layout(sz => {
      let k = sz.width / w
      box(width: sz.width, stroke: borde, radius: 3pt, clip: true,
        scale(x: k * 100%, y: k * 100%, reflow: true, origin: top + left,
          block(width: w, fill: caja, inset: 40pt, evaluar(c))))
    })))

#let tabla(..filas, cols: (auto, 1fr)) = table(columns: cols, stroke: (x: none, y: 0.4pt + borde-color), inset: (x: 6pt, y: 5pt),
  align: left + top,
  fill: (x, y) => if x == 0 { rgb("#eef2ff") } else if calc.rem(y, 2) == 1 { caja } else { white },
  ..filas.pos())
#let n(x) = raw(x)
#let aparte(body) = block(fill: rgb("#eff6ff"), stroke: (left: 2.5pt + acento), radius: (right: 3pt), inset: 9pt, width: 100%, text(size: 9.2pt, body))

// ── portada ──
#page(margin: 2.2cm, header: none)[
  #v(3.5cm)
  #text(size: 50pt, weight: 900)[Instatypst]
  #v(-0.3cm)
  #text(size: 18pt, weight: 500, fill: acento)[Manual de la v2]
  #v(0.25cm)
  #grid(columns: (1fr, 1fr, 1fr), gutter: 3pt,
    rect(width: 100%, height: 2pt, fill: acento),
    rect(width: 100%, height: 2pt, fill: secundario),
    rect(width: 100%, height: 2pt, fill: ambar))
  #v(0.95cm)
  #set text(size: 11pt, fill: suave)
  Este paquete de Typst genera láminas para redes y pantallas: citas, anuncios, portadas de capítulo y carteles.
  El contenido se separa del estilo: se escribe el texto, se elige un preset y se declara un `artboard`.
  #v(1fr)
  #text(size: 9pt)[Documentación de la v2 (rama `main`). Los ejemplos se evalúan al compilar este archivo.]
]

#show outline.entry: it => {
  show raw.where(block: false): r => text(size: 9pt, font: ("DM Mono", "Liberation Mono"), r)
  it
}
#outline(title: text(size: 18pt, weight: 800)[Contenido], depth: 2, indent: 1.2em)

#aparte[Los capítulos van numerados. Las menciones `cap. N` y las entradas del índice son enlaces a la sección correspondiente.]

// ═══════════════════════════════════════════════════════════
= Primeros pasos <cap-primeros>

Instatypst es un paquete de Typst. Una *lámina* es una página generada por `frame`; su tamaño se declara en
`artboard` (por ejemplo, `story`, `square` o `portrait`). Un *preset* es el conjunto de reglas que compone el
contenido dentro de esa lámina. `frame` es la función de entrada: recibe `preset`, `artboard` y contenido.

== Una lámina

#ejemplo("#import \"/src/lib.typ\": *

#frame(preset: \"swiss\", artboard: \"story\")[
  #tag[DEL ENSAYO]
  #main[El calvinismo es simplemente la religión en su]
  #conclusion[PUREZA.]
]", w: 1080, h: 1920, ancho: 3.6cm)

`frame` recibe `preset`, `artboard` y contenido. Cada preset se exporta además como función con su nombre:
equivale a `frame` con `preset` fijo. Las dos llamadas siguientes son equivalentes:

#codigo("#frame(preset: \"swiss\", artboard: \"story\")[…]\n#swiss(artboard: \"story\")[…]")

Compila con `typst compile --root . --font-path Fonts archivo.typ`. Cada `#frame` produce una página: cuatro
llamadas producen un PDF de cuatro páginas.

== Qué cambia entre una lámina y otra

#tabla(
  [*Preset*], [`preset: "swiss"` selecciona las reglas de composición. Hay 26; véase cap. @cap-presets.],
  [*Variante*], [`variant: "mourning"` selecciona una opción dentro del preset. Algunos presets definen varias.],
  [*Formato*], [`artboard: "story"` fija el tamaño de la lámina en px.],
  [*Contenido*], [elementos: `#tag[…]`, `#main[…]`, `#author[…]`, etc.],
  [*Color y tipografía*], [`theme:`, `accent:`, `fonts:`.],
)

El contenido no depende del preset: el mismo texto puede componerse con otro preset sin modificarlo. Los
elementos que reconoce cada preset figuran en su ficha (cap. @cap-presets).

// ═══════════════════════════════════════════════════════════
= Los conceptos <cap-conceptos>

== Elementos

El contenido de una lámina se organiza en *elementos con nombre*: `tag` es la línea breve superior, `main`
contiene el texto principal y `author` su atribución. El nombre identifica la función del texto; el preset
determina su presentación. Elementos habituales:

#tabla(cols: (auto, 1fr),
  n("tag"), [Línea breve, antes del texto, que dice de qué trata la pieza.],
  n("headline"), [Encabezado de un texto que continúa debajo en `prose`.],
  n("subhead"), [Texto de apoyo que acompaña a `main`: una pregunta o una bajada.],
  n("main"), [El texto que la pieza dice: una frase, un párrafo o una cita.],
  n("prose"), [Texto corrido, el desarrollo bajo un `headline`.],
  n("conclusion"), [Lo que cierra o resuelve el texto principal.],
  n("quote"), [Cita textual. Utiliza el elemento `quote` de Typst; el preset lo reconoce y aplica su estilo.],
  n("epigraph"), [Cita breve de apertura.],
  n("verse"), [Texto en líneas de verso.],
  n("author"), [Quién dijo o escribió el texto.],
  n("work"), [De dónde procede el texto.],
  n("years"), [Los años de vida o de la obra del autor (antes `dates`).],
  n("occupation"), [Qué es el autor: «pastor», «teólogo» (antes `title-role`).],
  n("numeral"), [Número destacado.],
  n("date"), [Día y mes de un evento.],
  n("call"), [La llamada a la acción («Inscríbete»).],
  n("brand"), [Quién emite la pieza.],
  n("footer"), [Información secundaria, al final.],
)

Además están los elementos propios de cada preset (`hint` en `bordered-question`, `gloss` en `folio`, `pivot`
en `hinge`, `calendar` y `clock` en `timepiece`) y los elementos de Typst `list` y `quote`. El vocabulario
completo y su historial están en `spec/vocabulario.md`.

Cada preset reconoce solo un subconjunto de estos elementos. Los elementos no reconocidos se dibujan con el
cuerpo del elemento, sin aplicar estilos.

== Elementos como argumentos

Un elemento también puede pasarse como argumento de `frame`. Es *syntactic sugar*:

#ejemplo("#swiss(artboard: \"square\", author: [B. B. Warfield])[
  #main[La fe no se opone a la razón: la ensancha.]
]", w: 1080, h: 1080, ancho: 4cm)

Equivale a escribir `#author[B. B. Warfield]` dentro del cuerpo.

Si un elemento aparece en las dos formas, prevalece el del cuerpo. Un nombre de elemento no reconocido produce
un error con una sugerencia; por ejemplo, `autor:` en lugar de `author:` no se acepta.

== Formatos y la unidad `u`

`artboard` acepta un nombre de `formats`, un par `(ancho, alto)` en px o `auto` (equivalente a `portrait`).
Los nombres disponibles:

#tabla(cols: (auto, auto, 1fr),
  ..lib.formats.pairs().map(((k, v)) => (n(k), [#v.at(0) × #v.at(1)], [#(if k == "portrait" { "el que se usa si no pides ninguno" } else { "" })])).flatten())

La unidad `u` equivale al lado corto de la lámina dividido entre 1080. En la API, un número sin unidad se
interpreta como una cantidad de `u` y se escala con la lámina; un valor con unidad de Typst, como `96pt`, es
absoluto. En `square` (1080 × 1080) y en `story` (1080 × 1920), `u` vale 1pt y la composición conserva sus
proporciones.

== Tema

El color se declara mediante un *tema*, compuesto por cinco roles:

#tabla(cols: (auto, 1fr),
  n("paper"), [El fondo de la lámina.],
  n("ink"), [El texto.],
  n("quiet"), [El texto secundario.],
  n("accent"), [El color que destaca.],
  n("guide"), [Líneas y guías, tenues.],
)

Si no se declaran `quiet` ni `guide`, se derivan de `paper` e `ink`. `theme:` acepta el nombre de un tema o un
diccionario con los roles que se modifican; los restantes conservan los valores del preset. `accent:` modifica
solo el rol `accent`.

#ejemplo("#swiss(theme: \"night\", artboard: \"square\")[
  #tag[TEMA NOCHE]
  #main[Cambiar de tema cambia todo el color.]
]", w: 1080, h: 1080, ancho: 4cm)

Temas incluidos: #themes.keys().map(k => n(k)).join([, ]). Los presets `tip` y `bordered-quote` traen un tema
propio (mostaza y vino, respectivamente); `theme:` lo reemplaza.

#ejemplo("#swiss(artboard: \"square\", theme: (accent: rgb(\"#1d6fd1\"), paper: rgb(\"#eef2f8\")))[
  #tag[ACENTO PROPIO]
  #main[Cambiar dos roles basta.]
]", w: 1080, h: 1080, ancho: 4cm)

== Fuentes <cap-fuentes>

`fonts:` acepta el nombre de una pareja tipográfica o un diccionario de roles (`display`, `body`, `mono`,
`hand`, `annotation`). Parejas incluidas: #pairings.keys().map(k => n(k)).join([, ]).

#codigo("#swiss(fonts: \"editorial-classic\")[…]\n#swiss(fonts: (display: \"Bebas Neue\", body: \"Inter\"))[…]")

Un nombre que no figure en la lista se interpreta como una familia de Typst. Las fuentes que traen los presets
están en `Fonts/`.

#grid(columns: (1fr, 1fr), gutter: 0.6cm,
  ..("editorial-expressive", "revival-vintage").map(nombre => {
    let p = pairings.at(nombre)
    let familia(k) = font-tokens.at(k).family
    block(stroke: borde, radius: 3pt, inset: 8pt, fill: white)[
      #text(size: 8pt, fill: suave)[#nombre]
      #v(2pt)
      #text(font: familia(p.display), size: 15pt)[Aa Bb Cc]
      #text(font: familia(p.body), size: 8pt)[#familia(p.display) · #familia(p.body) · #familia(p.mono)]
    ]
  }))

#block(width: 100%)[
  #set text(size: 8.5pt)
  #tabla(cols: (3.2cm, 2.8cm, 3cm, 3cm), [*Pareja*], [*display*], [*body*], [*mono*],
    ..pairings.keys().map(k => {
      let p = pairings.at(k)
      let m = p.at("mono", default: p.body)
      (n(k), font-tokens.at(p.display).family, font-tokens.at(p.body).family, font-tokens.at(m).family)
    }).flatten())
]

== La marca

`brand:` acepta contenido o una función `(tinta, artboard) => contenido` que recibe el color de tinta y el
tamaño de la lámina. Es el único elemento con esa forma de argumento. Si un elemento `#brand[…]` aparece en el
cuerpo, prevalece sobre el argumento `brand:`.

== Series y paginador

Varias láminas consecutivas forman una serie. `pager:` añade la posición de cada lámina (`3 / 8`) y, en todas
excepto la última, el texto «Desliza →» mediante el elemento `next`.

#ejemplo("#swiss(artboard: \"square\", pager: (index: 3, total: 8))[
  #main[Tercera de ocho]
  #next[Desliza →]
]", w: 1080, h: 1080, ancho: 4cm)

Con `pager: true`, el conteo incluye solo las láminas del documento que declaran `pager`. `reset: true` inicia
una serie nueva. `style:` selecciona el formato del conteo: #pager-styles.keys().map(k => n(k)).join([, ]).
Para aplicar `pager` a todas las láminas: `#let lamina = frame.with(pager: true)`.

== Crear tu propio preset <cap-propio>

Un preset puede vivir fuera del paquete: `frame(preset:)` acepta un descriptor `(name:, make:, variants:)` o una función
`make(body, artboard:, theme:, ..opciones)`. `build` reexporta con lo que están escritos los presets del paquete:
`scaffold` (tema, fuentes, elementos, marca y paginador), `canvas`, `read-parts`, `fit-down`, `fit-width`,
`resolve-artboard`, `pager-layer`, `sheet`/`embed`, `blocks` y `dropcap`. Su firma es pública: un cambio es un cambio de
versión. El contexto que reciben las reglas está descrito en `src/plain/scaffold.typ`; un ejemplo completo y compilable
es `tests/external.typ`.

```typ
#import "@local/instatypst:0.2.0": frame, build, main, tag
#let mio(body, artboard: (1080, 1350), theme: auto, accent: auto, brand: none, fonts: auto, ..elements) = build.scaffold(
  body, artboard: artboard, theme: theme, accent: accent, brand: brand, fonts: fonts,
  default-theme: (paper: rgb("#f4ecd8"), ink: rgb("#222222"), quiet: gray, accent: rgb("#aa3333")),
  default-fonts: none, known: ("main", "tag"), fn: "mio", elements: elements,
  rules: ctx => { /* ctx.parts, ctx.tm, ctx.width, ctx.fonts… */ },
)
#let preset = (name: "mio", make: mio, variants: ())
#frame(preset: preset)[#main[Hola]]
```

=== Variantes propias

`frame` valida `variant:` contra `variants:` del descriptor, y tu `make` la recibe: cada variante son sus reglas
(`rules: ctx => …`) y sus elementos (`known:`), que `make` pasa a `scaffold`. Con una función suelta en vez de un descriptor,
`frame` no valida la variante.

=== Variantes para un preset del paquete

`presets` trae los descriptores por nombre (`presets.swiss`, `presets.plain`…). `build.extend(base, name:, variants:)` devuelve un
descriptor nuevo con tus variantes añadidas. Las del paquete (y la normal) siguen en el `make` original; las tuyas pasan por
`scaffold`. Cada variante lleva `rules` y `known`, y opcionalmente `default-theme`, `default-fonts`, `extra-roles`,
`default-pager`, `page-margin`, `flow`, `page-background` y `options: (margin: 96)`, sus opciones propias con valor por defecto,
que llegan en `ctx.options`. Una variante nueva no puede llamarse como una del paquete. Una variante tuya no hereda las
opciones del preset base (`margin`, `size`…): se declaran en `options`.

```typ
#import "@local/instatypst:0.2.0": frame, build, presets, main
#let plain-marco = frame.with(preset: build.extend(presets.plain, name: "plain-marco", variants: (
  marco: (
    known: ("main",), options: (grosor: 4pt),
    rules: ctx => rect(stroke: ctx.options.grosor + ctx.tm.accent, ctx.parts.main.body),
  ),
)))
#plain-marco(variant: "marco", grosor: 8pt)[#main[Hola]]
#plain-marco(variant: "post")[#main[La del paquete]]
```

// ═══════════════════════════════════════════════════════════
= Presets <cap-presets>

Cada ficha registra los elementos que lee el preset, sus opciones además de las comunes (`artboard`, `theme`,
`accent`, `brand`, `fonts`) y su `artboard` por defecto. La lista de variantes se genera desde el código.

#let datos = json("../demo/muestras.json")
#let formato(s) = s

// (id, qué es, elementos, opciones, formato por defecto)
#let fichas = (
  ("plain", "Define la lámina y su color; es la base de los demás presets. Sin variante, dibuja el contenido sin aplicar estilos a los elementos.", "ninguno propio; la variante post usa main, epigraph, author y brand", "variant, margin (96)", "portrait"),
  ("swiss", "Disposición tipográfica jerárquica: etiqueta, subtítulo, texto principal y cierre.", "tag, subhead, main, conclusion, author, years, brand", "—", "portrait"),
  ("bauhaus", "Estructura de swiss con formas geométricas primarias.", "tag, subhead, main, conclusion, author, years, brand", "lowercase (true)", "portrait"),
  ("quotation", "Una cita que es la lámina (antes inscription): estilos de v1, de WallTypst y bloques de blockquotes. La cita: quote > main > verse > epigraph > suelto.", "quote, main, verse, epigraph, author, years, occupation, work, brand (ruler)", "variant (\"editorial\"), seed (1), guides (false)", "portrait; desktop en las de WallTypst"),
  ("blueprint", "Cuadrícula y cotas de plano técnico, con palabras resaltadas en el texto principal.", "prose, main, author, work, brand", "highlight, step, major-every, scale, sheet, margin", "portrait"),
  ("bands", "Franjas de color que enmarcan la cita y el pie, sobre una imagen opcional.", "quote, headline, footer, brand", "image, veil, text-to, stretch, header, rule, margin, text-margin", "square"),
  ("proof", "Demostración: una lista enlaza las premisas.", "headline, author, work, brand, y en cada ítem de la lista: main, versus", "margin (84pt), rule-gap, start", "square"),
  ("mosaic", "Formas en mosaico alrededor del texto principal.", "author, work, brand, tag, main, conclusion", "variant (\"c\"), thickness, guides, area, anchor, art-scale", "portrait"),
  ("tiles", "Patrón de piezas repetidas con el texto principal superpuesto.", "tag, main, conclusion, author, brand", "tile", "portrait"),
  ("leaves", "Composiciones geométricas de color con encabezado y texto corrido.", "headline, prose, caption, footer, tag, note, brand", "variant (\"flower\"), side, ring-radius, hole-radius, guides", "portrait"),
  ("obituary", "Esquela: recuadro de luto con borde, símbolo y viñeta.", "headline, subhead, prose, author, work, brand", "border, inner, symbol, vignette, footer-vignette, texture", "portrait"),
  ("folio", "Página de libro con cabecera, texto corrido y glosa al margen.", "prose, gloss, work, author, brand", "header, fill", "square"),
  ("timeline", "Línea de tiempo entre un origen y un fin, con hitos en una lista.", "list, conclusion, main, tag, author, work, brand", "origin, end, y", "portrait"),
  ("bordered-quote", "Cita sobre una orla de fleurones.", "quote, headline, author, work, brand", "size, border, chain", "square"),
  ("bordered-chapter", "Portada de capítulo con orla.", "numeral, headline, subhead, call, tag, work, author, brand", "border, chain", "square"),
  ("bordered-question", "Pregunta con orla y pista.", "main, headline, work, hint, brand", "border, chain", "square"),
  ("event", "Anuncio con fecha, título, texto y llamada a la acción.", "date, headline, prose, tag, call, brand", "margin (84pt)", "portrait"),
  ("contrast", "Comparación de dos textos en columnas enfrentadas.", "headline, main, author, work, brand, y dos versus", "layout, margin (72pt)", "portrait"),
  ("tip", "Consejo con número de gran tamaño sobre fondo del mismo tono.", "numeral, headline, prose, tag, brand", "margin (88pt)", "portrait"),
  ("hinge", "Frase con notas, pivote y lista alrededor de un eje.", "quote, list, pivot, author, work, brand", "angles, positions", "twitter = (1600, 900)"),
  ("stairs", "Líneas escalonadas, cada una con su peso y tamaño.", "main, conclusion, coda, author, work, brand, y list (los peldaños)", "step, margin, summit", "story"),
  ("social-quote", "Cita de red social con autor y usuario.", "main, author, handle, date, tag, brand (la cita es el quote)", "variant (\"classic\"), style, initials, photo, quote-mark, note-left, note-right, area, anchor, verified, metrics, reply", "portrait"),
  ("passage", "Un pasaje bíblico con filete, capitular y versículos (vs, ch).", "headline (la referencia), tag (la versión), verse, brand", "margin (88pt), size, drop (2; ninguna con `dir: rtl`), dir (ltr | rtl, para hebreo), lang", "portrait"),
  ("timepiece", "Calendarios y relojes.", "calendar, clock, verse, work, brand", "variant (\"month\"), margin (120)", "(1920, 1080) (sin nombre)"),
  ("display-type", "La tipografía es la imagen (antes anaglyph): palabras en tinta y glifos protagonistas.", "main, epigraph, verse, author, work, glyph, numeral, tag, subhead, brand", "variant (\"three-words\"), seed (1), effect (auto)", "desktop = (1920, 1080)"),
  ("tableau", "Composición libre en la que el elemento visual ocupa el lugar principal y el texto se adapta a él.", "tag, main, subhead, verse, work, brand", "variant (\"eclipse\"), seed (1)", "(1920, 1080) (sin nombre)"),
  ("tableboard", "Una hoja de papel fotografiada sobre una mesa de madera; la variante `fluid` deja fluir el texto por varias láminas.", "headline, subhead, author, brand (en cover)", "variant (\"page\"), orientation (auto), distance (250mm), angle (0.55deg), paper-size (\"a5\")", "portrait (1080 × 1350)"),
)

#let variantes-de(id) = lib._presets.at(id).at("variants", default: ())

#let por-formato = fichas.map(f => f.at(4)).dedup()
#tabla(cols: (4.2cm, 1fr), [*Formato*], [*Presets*],
  ..por-formato.map(f => {
    let del-formato = fichas.filter(x => x.at(4) == f)
    (raw(f), [#del-formato.len() · #del-formato.map(x => raw(x.at(0))).join([, ])])
  }).flatten())

#let formato-corto(f) = if f.starts-with("(") { f.split(")").first() + ")" } else { f.split(" ").first() }

#for (i, ficha) in fichas.enumerate() [
  #let (id, desc, elementos, opciones, formato) = ficha
  #let g = datos.find(x => x.id == id)
  #let m = g.muestras.first()
  #let num = if i + 1 < 10 { "0" + str(i + 1) } else { str(i + 1) }
  #block(fill: white, stroke: 0.5pt + borde-color, radius: 4pt, inset: 9pt, breakable: false, above: 0.55cm, below: 0.3cm)[
    #grid(columns: (auto, 1fr, auto), column-gutter: 0.5em, align: (horizon, horizon, horizon),
      text(size: 8pt, fill: suave)[#num],
      text(size: 12.5pt, weight: 700, fill: acento, raw(id)),
      text(size: 8pt, fill: suave)[#formato-corto(formato)])
    #v(0.12cm)
    #line(length: 100%, stroke: 0.4pt + borde-color)
    #v(0.18cm)
    #grid(columns: (1fr, 3.7cm), column-gutter: 0.6cm, align: (left + top, center + top),
      [
        #desc
        #v(0.2cm)
        #set text(size: 8.6pt)
        #table(columns: (2.2cm, 1fr), stroke: (x: none, y: 0.4pt + borde-color), inset: (x: 4pt, y: 2.2pt), align: left + top,
          fill: (x, y) => if x == 0 { rgb("#eef2ff") } else { white },
          text(fill: suave)[Elementos], elementos,
          text(fill: suave)[Opciones], opciones,
          text(fill: suave)[Formato], formato,
          ..if variantes-de(id).len() > 0 { (text(fill: suave)[Variantes], variantes-de(id).join(", ")) } else { () })
        #v(0.2cm)
        #codigo(m.codigo, tam: 6.8pt)
      ],
      lamina(m.codigo, m.w, m.h, 3.7cm),
    )
  ]
]

// ═══════════════════════════════════════════════════════════
= Fuera de `frame` <cap-fuera>

Algunas piezas no son láminas: son bloques de contenido que se insertan en cualquier página de Typst, o recursos
para construir una lámina. Son módulos independientes de los presets.

== Citas en bloque

`blockquotes` define doce estilos de cita de ancho completo. Todos reciben el cuerpo como primer argumento y
`author`, `work`, `accent`, `size` y `theme` como argumentos con nombre. La pieza contenedora es `panel`
(antes `frame`, que se llamaba como la puerta de entrada). Nueve de estos bloques son también láminas: las
variantes `editorial`, `accent-bar`, `tinted-bar`, `card`, `opening`, `pull-quote`, `side-attribution`,
`handwritten` y `poem` del preset `quotation`.

#ejemplo-escala("#import \"/src/modules/blockquotes/blockquotes.typ\" as bq
#bq.editorial(author: [Bavinck], work: [Magnalia Dei])[El hombre es un enigma que solo halla su solución en Dios.]")

#ejemplo-escala("#import \"/src/modules/blockquotes/blockquotes.typ\" as bq
#bq.bar(variant: \"tinted\", author: [Warfield])[La fe no se opone a la razón: la ensancha.]")

Estilos: `editorial`, `bar`, `card`, `hero`, `pull`, `lateral`, `avatar`, `hand`, `poetry`, `callout`, `timeline`,
`parallel` (y `grid` para varias tarjetas). Los componentes internos son `mark`, `rule`, `attribution` y `frame`.

== Idiomas, capitulares y ornamentos

`languages` compone latín, griego y hebreo con la fuente correspondiente, transliteración e interlineal.

#ejemplo-bloque("#import \"/src/modules/languages/languages.typ\": lat, gr, he
#set text(size: 18pt)
#lat[creatio ex nihilo] · #gr(authentic: true)[λόγος] · #he[בְּרֵאשִׁית]")

Además de `gr` y `he` (con `fonts:` para tomar la fuente de una pareja y `he(cantillation: true)` para dibujar los taamim),
trae utilidades sobre texto (`str`): `he-strip` quita la cantilación o los puntos vocales para mostrar un mismo texto
con o sin ellos; `gr-plain`, `gr-monotonic`, `gr-upper` y `gr-sigma` normalizan el griego (`upper()` de Typst deja los
acentos y espíritus, que en capitales no se usan); `translit-gr` transliteriza el griego al estilo académico (SBL);
`he-block` compone un párrafo hebreo de derecha a izquierda. El griego usa `lang: "el"`: con él Typst separa el
politónico por sílabas, y con `grc` no separa nada.

#ejemplo-bloque("#import \"/src/modules/languages/languages.typ\": translit-gr, gr-monotonic, gr-upper, he-strip
#set text(size: 18pt)
#translit-gr(\"ἐν ἀρχῇ ἦν ὁ λόγος\") · #gr-monotonic(\"ἐν ἀρχῇ ἦν ὁ λόγος\") · #gr-upper(\"Χριστῷ\") · #he-strip(\"בְּרֵאשִׁ֖ית\")")

== Capitulares y ornamentos

`dropcap` amplía la letra inicial. `fleurones` define orlas, bandas y ornamentos.

#ejemplo-bloque("#import \"/src/resources/dropcaps/dropcaps.typ\": dropcap
#dropcap(height: 2)[En el principio creó Dios los cielos y la tierra. Y la tierra estaba desordenada y vacía.]")

== Más módulos

#tabla(cols: (auto, 1fr),
  n("color"), [Temas, roles y paletas predefinidos; contraste (`lc`) y derivación de colores.],
  n("typography"), [Fuentes, parejas tipográficas y ajuste de texto.],
  n("superbg"), [Fondos: auras, degradados, tramas de puntos, viñetas.],
  n("topography"), [Curvas de nivel, ondas y flujos para fondos.],
  n("fleurones"), [Orlas, bandas y ornamentos.],
  n("calendar"), [Un mes en cuadrícula.],
  n("clock"), [La esfera, el cielo por hora y el reloj digital.],
  n("i18n"), [Meses y días por idioma, y la tabla de nombres en español (`names.es`, `translate`). Las funciones en español están en `es` y en `src/modules/i18n/es.typ` (`#import …: *` da `marco`, `suizo`, `etiqueta`…).],
)

Cada módulo y sus exportaciones están descritos en `src/modules/README.md`. Los siete primeros se ejemplifican
en el cap. @cap-modulos.

// ═══════════════════════════════════════════════════════════
= Módulos independientes <cap-modulos>

Los módulos no dependen de Instatypst: tienen su propia API y pueden usarse sin `frame`. Los presets los conectan
con el tema y las fuentes. Esta sección describe los siete módulos que intervienen en la composición y muestra una
llamada mínima para cada uno; los ejemplos se evalúan al compilar.

== `color:` temas, contraste y rampas

El módulo de color tiene tres capas: los *temas* (cinco roles que usan los presets), el *catálogo* de paletas
(colores que se piden por nombre) y las *herramientas* para medir contraste y generar rampas. Las dos últimas se
publican como `palettes`.

=== Temas

Un tema consta de cinco roles: `paper`, `ink`, `quiet`, `accent` y `guide`. `quiet` y `guide` se derivan de `paper`
e `ink` si nadie los da (12 % de tinta sobre el papel para `guide`, 62 % para `quiet`). Temas del paquete:

#ejemplo-bloque("#for (nombre, t) in themes {
  box(width: 100%, inset: 4pt, fill: t.paper, text(fill: t.ink, size: 9pt)[
    #raw(nombre) #h(1fr)
    #for r in (\"quiet\", \"accent\", \"guide\") {
      if r in t { box(width: 8pt, height: 8pt, fill: t.at(r)) }
    }
  ])
}")

`resolve-theme(theme, default, accent: auto)` es la función que usan los presets: aplica `default` (el tema del
preset), luego `theme:` y por último `accent:`. Los valores de un rol pueden ser un color, una clave del registro
o una referencia al catálogo. Un tema que cambia solo `paper` conserva el `quiet` y el `guide` del preset.

#ejemplo-bloque("#let t = resolve-theme((paper: \"tw4-stone-100\", ink: \"rx-indigo-12\"), \"swiss\",
  accent: \"oc-grape-7\")
#for (rol, c) in t {
  box(width: 100%, inset: 3pt, fill: c,
    text(fill: if rol == \"ink\" { t.paper } else { t.ink }, size: 8pt, raw(rol)))
}")

=== Nombres de color

En cualquier argumento de color de un preset se admiten cuatro formas:

#tabla(cols: (4cm, 1fr), [*Forma*], [*Ejemplo y significado*],
  [Color de Typst], [#n("rgb(\"#c8102e\")"), o un gradiente.],
  [Rol del tema], [#n("\"accent\""): el color que ese rol tiene en el tema activo.],
  [Clave del registro], [#n("\"mandarina\""), #n("\"stone-850\""): colores con nombre del paquete.],
  [Catálogo], [#n("\"tw4-blue-600\""), #n("\"rx-indigo-9\""), #n("\"rx-tomato-9-dark\""), #n("\"oc-teal-6\""): prefijo, familia, paso y, solo en `rx`, variante `light` o `dark`.],
)

Los errores son estrictos y sugieren la corrección: un nombre suelto como `"red-200"`, un prefijo desconocido o un
separador `/` (el de la v1) se rechazan con un mensaje que dice qué escribir. Proveedores del catálogo:

#tabla(cols: (2cm, 4.2cm, 1fr), [*Prefijo*], [*Origen*], [*Familias y pasos*],
  n("tw4"), [Tailwind v4 (OKLCH)], [#palettes.families("tw4").len() familias; pasos #palettes.steps("tw4").join(", ").],
  n("rx"), [Radix, light y dark], [#palettes.families("rx").len() familias; pasos #palettes.steps("rx").join(", ").],
  n("oc"), [Open Color], [#palettes.families("oc").len() familias; pasos #palettes.steps("oc").join(", ").],
)

`palettes.palette-get(proveedor, familia, paso)` devuelve un color y `palettes.family-grid` dibuja una familia
completa, para elegir a ojo:

#ejemplo-bloque("#palettes.family-grid(\"tw4\", \"teal\")
#v(4pt)
#palettes.ramp-row(\"oc-grape\", palettes.palette-family(\"oc\", \"grape\"))
#v(4pt)
#palettes.swatches(
  (palettes.palette-get(\"tw4\", \"blue\", \"600\"),
   palettes.palette-get(\"rx\", \"tomato\", \"9\", variant: \"dark\")),
  columns: 2, width: 60pt, height: 26pt)")

=== Contraste

El módulo mide el contraste con varios verificadores que comparten una interfaz. `wcag` (razón WCAG 2.x) es la
norma vigente; `lc` (luminosidad perceptual, APCA) es más fiel en texto claro sobre oscuro, pero solo vale para
pantallas.

#ejemplo-bloque("#let papel = rgb(\"#f3f0e9\")
#for tinta in (black, rgb(\"#5c5850\"), rgb(\"#c8102e\")) [
  #box(fill: papel, inset: 4pt, text(fill: tinta)[Texto])
  WCAG #calc.round(wcag(tinta, papel), digits: 1) · Lc #calc.round(lc(tinta, papel), digits: 0) \\
]")

`palettes.verify` agrupa los verificadores (`wcag`, `lc`, `delta-e`, `gamut` y otros). Cada uno declara en qué
medios vale (`screen`, `wallpaper`, `print`) y el umbral por nivel: `body` (texto corrido), `large` (titulares) y
`line` (filetes). Informan, no deciden: `pass` es `none` si no hay umbral. `verify.theme` revisa los pares de un
tema completo:

#ejemplo-bloque("#let filas = palettes.verify.theme(themes.swiss,
  only: (palettes.verify.wcag,))
#for f in filas [
  #text(size: 8pt, palettes.verify.format(f))
  #if f.pass == false [ ✗] \\
]")

Otras funciones de contraste son `palettes.contrast(a, b)`, `is-aa`, `is-aaa` y `readable-on(fondo, ..candidatos)`,
que elige el candidato más legible; `auto-pair(fondo)` da el par `(bg, fg)` con AA garantizado, porque blanco y
negro siempre están entre los candidatos.

#ejemplo-bloque("#for fondo in (\"tw4-blue-700\", \"tw4-yellow-300\", \"oc-lime-4\") {
  let bg = resolve-fill(fondo, none)
  let par = palettes.auto-pair(bg)
  box(width: 100%, inset: 4pt, fill: par.bg,
    text(fill: par.fg, size: 8pt)[#raw(fondo) #h(1fr) #calc.round(palettes.contrast(par.fg, par.bg), digits: 1):1])
}")

=== Rampas

Una rampa es una escala de pasos de un mismo matiz, de claro a oscuro. Hay varias formas de generarla; todas
devuelven un diccionario paso → color:

#tabla(cols: (3.6cm, 1fr), [*Función*], [*Regla*],
  n("anchored-ramp"), [La semilla ocupa el paso más cercano a su claridad (o el de `anchor:`) y el resto reparte la claridad de `light` a `dark`. Con `rotate:` el matiz gira por paso.],
  n("gamut-ramp"), [Claridad en línea recta y croma como fracción del máximo posible para cada claridad.],
  n("contrast-ramp"), [Cada paso alcanza un contraste dado contra un fondo (`targets:`, `against:`, `metric:`).],
  n("new-ramp"), [Rampa OKLCH de 11 pasos (50 a 950) con el matiz y el croma de la semilla.],
)

#ejemplo-bloque("#let semilla = rgb(\"#0f766e\")
#let fila(t, r) = [#box(width: 3.2em, text(size: 7pt, t))#for (k, c) in r [#box(width: 1.1em, height: 1.1em, fill: c)]\\ ]
#fila(\"anchored\", anchored-ramp(semilla))
#fila(\"rotate\", anchored-ramp(semilla, rotate: 6))
#fila(\"gamut\", palettes.gamut-ramp(hue: 190))
#fila(\"new-ramp\", palettes.new-ramp(semilla))")

`anchored-ramp(semilla, n: 5, names: ("bg", "soft", "base", "strong", "ink"))` cambia el número de pasos y sus
nombres; así se arma una paleta de marca a partir de un solo color.

== `typography:` parejas y fuentes

El módulo de tipografía resuelve tres cosas: qué *familia* se usa para cada rol de texto (parejas), qué *tamaño* y
*peso* tiene cada rol (escala y estilos) y cómo se *ajusta* un texto a una caja (`glitcher`).

=== Registro de fuentes y parejas

Las familias salen siempre de un registro verificado (`font-tokens`): cada entrada trae el nombre real de la
familia que Typst resuelve, su categoría y, si es variable, el rango de sus ejes. El registro tiene
#font-tokens.len() fuentes: #font-tokens.values().filter(f => f.category == "display").len() de titulares,
#font-tokens.values().filter(f => f.category == "body").len() de texto, #font-tokens.values().filter(f => f.category == "mono").len() monoespaciadas,
#font-tokens.values().filter(f => f.category == "ornament").len() de ornamento y
#font-tokens.values().filter(f => f.category == "hand").len() de escritura manual.

Una *pareja* asigna una clave del registro a cada rol de fuente; `fonts:` la acepta por nombre (cap. @cap-fuentes).

#tabla(cols: (2.8cm, 1fr), [*Rol*], [*Uso*],
  n("display"), [Titulares y cifras.],
  n("body"), [Texto principal y corrido; `main` es su alias.],
  n("mono"), [Código y etiquetas.],
  n("hand"), [Escritura manual, cuando la pareja la define.],
  n("annotation"), [Notas, índices y pies; por defecto toma `mono`, y si no hay, `body`.],
  n("greek"), [La fuente del griego dentro de un cuerpo en otra escritura; si la pareja no la da, es `body`.],
  n("hebrew"), [Igual para el hebreo; `scholarly` pone Noto Serif Hebrew, que dibuja los acentos de cantilación.],
)

El scaffold fija la lista `body`, `greek`, `hebrew` y Typst toma, glifo a glifo, la primera fuente que lo tiene:
el griego o el hebreo escrito dentro de un preset sale con la fuente de su rol sin llamar a `gr()` ni a `he()`.
Estos siguen haciendo falta para `lang` y para `dir: rtl` (el hebreo). Todas las parejas dan griego politónico y
hebreo con cantilación en el texto (sans con sans, serif con serif); solo `scholarly` y `scholarly-sans` los cubren
también en el `display`, que cada estilo fija por su cuenta y no usa la lista. `scripts/audit-fonts.py --tabla`
regenera la tabla de soporte y falla si un token declara una escritura que la fuente no cubre; con `--render` compara
además el dibujo de textos Unicode equivalentes (griego precompuesto y combinante, hebreo con las marcas en otro orden).

`pairings.names()` lista las parejas, `pairings.get(nombre)` devuelve sus claves y `pairings.resolve(nombre)`
devuelve rol → familia lista para `fonts:`. Un diccionario parcial cambia solo esos roles y conserva los de la
pareja del preset; un nombre que no está en el registro se toma como familia suelta de Typst.

#ejemplo-bloque("#for (rol, fam) in (pairings.resolve)(\"editorial-expressive\") {
  box(width: 100%, text(size: 8pt)[#raw(rol) #h(1fr) #text(font: fam, size: 11pt)[#fam]])
}")

#ejemplo("#frame(preset: \"swiss\", artboard: \"square\", fonts: (display: \"fraunces\", body: \"inter\"))[
  #tag[PAREJA PROPIA]
  #main[La letra también es mensaje]
]", w: 1080, h: 1080, ancho: 4cm)

=== Escala y estilos

Los tamaños salen de una escala de razón 5:4 desde 16 unidades de referencia: el paso `n` mide 16 × 1,25ⁿ y admite
fracciones. Siete alias dan nombre a los grupos habituales.

#let escala = typography.step-aliases
#tabla(cols: (2.8cm, 1.4cm, 2.2cm, 1fr), [*Alias*], [*Paso*], [*Unidades*], [*Uso*],
  ..(
    ("fine", [Anotación.]), ("service", [Dato de servicio.]), ("reading", [Lectura.]), ("emphasis", [Énfasis.]),
    ("banner", [Titular con figura.]), ("poster", [Titular que es la figura.]), ("monumental", [Titular gigante.]),
  ).map(((k, uso)) => (n(k), str(escala.at(k)), str(calc.round(16 * calc.pow(1.25, escala.at(k)), digits: 0)), uso)).flatten())

Un *estilo* es un diccionario con `font` (rol o clave), `step` (o `size`), `weight`, `tracking`, `fill` y, en los
presets, `leading` y `case`. Además, para la composición: `style` (`normal`, `italic`, `oblique`), `numbers` (`lining`, `oldstyle`), `figures` (`tabular`, `proportional`), `ligatures` (`true`/`false`), `caps` (`small`, `all-small`: versalitas) y `features` (etiquetas OpenType: `("ss01",)` o `(ss01: 2)`). Son opcionales: sin ellas el texto sale como antes. `tracking` admite longitudes o los nombres #typography.tracking-names.keys().map(n).join[, ]. Los presets definen diez roles de texto con valores por defecto, que cada uno puede
sobrescribir:

#tabla(cols: (2.4cm, 2.4cm, 1.6cm, 1fr), [*Rol*], [*Fuente*], [*Paso*], [*Resto*],
  ..typography.role-defaults.pairs().map(((k, e)) => (
    n(k), n(e.font), str(e.step),
    [peso #e.weight · apriete #repr(e.tracking) · color #n(e.fill)#if "case" in e [ · mayúsculas]],
  )).flatten())

`typeset(estilo, cuerpo, ctx)` compone un texto con un estilo. `ctx` lleva la unidad (`unit`), los colores (el tema) y
las fuentes ya resueltas. Se usa dentro del preset propio (cap. @cap-preset), pero también suelto:

#ejemplo-bloque("#let ctx = (unit: 0.5pt, colors: themes.swiss, fonts: (pairings.resolve)(\"swiss\"))
#for e in (
  (font: \"display\", step: \"banner\", tracking: \"tight\"),
  (font: \"body\", step: \"reading\"),
  (font: \"annotation\", step: \"fine\", case: \"upper\", tracking: \"wide\", fill: \"accent\"),
) {
  typography.typeset(e, [Soli Deo gloria], ctx)
  linebreak()
}")

=== Cortes y características OpenType

Typst no avisa si pides un peso, una cursiva o una característica que la fuente no tiene: usa el peso más cercano, la
romana o ignora la característica, sin decir nada. `scripts/measure-fonts.py` mide lo que Typst ve en `Fonts/` (estilos y
pesos, o el rango del eje `wght`) y las características de compostura que trae cada archivo (`onum`, `smcp`, `tnum`,
`ss01`…), y lo guarda en `font-faces.typ`. `typography` lo expone:

#tabla(cols: (4.2cm, 1fr), [*Función*], [*Qué da*],
  [#n("faces(k)")], [Los cortes y características del token `k`.],
  [#n("has-style(k, \"italic\")"), #n("has-weight(k, 700, style:)")], [Si existe ese estilo o peso (en una estática, exacto; en una variable, dentro del rango).],
  [#n("has-feature(k, \"onum\")")], [Si la trae; `none` si no se midió (la que va dentro de Typst).],
  [#n("nearest-weight(k, w)")], [El peso que Typst usará de verdad.],
  [#n("support(k, weight:, style:, features:)")], [Los problemas de un pedido, como lista de textos; vacía = todo existe.],
  [#n("style-support(estilo, fonts)")], [Lo mismo para un estilo con las fuentes ya resueltas; solo juzga familias del registro.],
)

#ejemplo-bloque("#let ctx = (unit: 1pt, colors: themes.swiss, fonts: (body: \"Cardo\"))
#let e = (font: \"body\", step: \"reading\", numbers: \"oldstyle\", caps: \"small\", features: (\"ss01\",))
#typography.typeset(e, [Año 1984], ctx)
#typography.style-support(e, ctx.fonts)")

=== Ajuste de texto: `glitcher`

`glitcher` es el motor de las láminas de texto expresivo: ajusta una frase a una caja y la pinta en varias
*pasadas* superpuestas (cada una con su color, desplazamiento y trazo). Sus funciones son `line` (una línea),
`stacked` (varias, apiladas), `paragraph` (párrafo ajustado), `glyph` (un carácter protagonista), `bands` (una
banda de color por línea) y `at` (anclar un cuerpo en una caja). El azar es determinista: depende de `seed` y de
la clave de cada pasada. Es una herramienta para composiciones que no usan un preset; el preset `display-type` es el ejemplo de uso.
Desde diciembre de 2026 glitcher solo maqueta: las pasadas las pinta `effects.layers`, y el estado
`glitcher.effect` (lo fija la opción `effect:` de `display-type`) cambia todas las pasadas por un efecto.

=== Efectos de texto: `effects`

`typography.effects` reúne los efectos de texto en ocho familias: *rellenos* (`hard-split`, `conic-ring`, `halftone`,
`image-fill`: devuelven un relleno para `text(fill: …)`), *copias* (`rgb-split`, `shadow`, `halo`, `trail`, `emboss`),
*contornos* (`ghost`, `neon-cross`, `outlines`), *recortes* (`slices`, `vhs`, `cut`, `drip`), *superposiciones*
(`noise`, `scanlines`), *letras* (`wave`, `ramp`, `tiles`, `redact`, `marker`) y *recetas* (`crt`, `dissolve`).
El cuerpo va siempre último y el efecto hereda la fuente y el tamaño del contexto. `layers` y `band` son las
dos primitivas: copias bajo el texto y un efecto aplicado a una sola franja.

#ejemplo("#frame(preset: \"plain\", artboard: \"square\", theme: (paper: black, ink: white))[
  #align(center + horizon, text(size: 200pt, weight: 800)[#typography.effects.rgb-split[odio]])
]", w: 1080, h: 1080, ancho: 4cm)

== `superbg:` fondos

Tres niveles de uso: un nombre predefinido, los constructores `bg-*` para un fondo concreto y el motor de capas.
El fondo se sitúa con `place` bajo el contenido y toma el `size` de la lámina.

#ejemplo("#frame(preset: \"plain\", artboard: \"square\")[
  #place(top + left, superbg.superbg(\"neon-aura\", size: (1080, 1080)))
  #place(center + horizon, text(size: 130pt, weight: 800, fill: white)[Aura])
]", w: 1080, h: 1080, ancho: 4cm)

#ejemplo("#frame(preset: \"plain\", artboard: \"square\")[
  #place(top + left, superbg.superbg((layers: (
    (kind: \"solid\", color: rgb(\"#1c1917\")),
    (kind: \"pattern\", pattern: \"dots\", opacity: 25%),
    (kind: \"vignette\", intensity: 40%),
  )), size: (1080, 1080)))
]", w: 1080, h: 1080, ancho: 4cm)

Fondos predefinidos (`superbg.catalog-names()`):

#{
  set text(size: 8.6pt)
  lib.superbg.catalog-names().map(n => raw(n)).join[ · ]
}

== `topography:` curvas para fondos

`field` define un campo (familia, semilla y número de láminas) y `window` dibuja la lámina `i`. Las láminas
contiguas comparten el mismo campo, por lo que sus bordes empalman. Familias:

#{
  set text(size: 8.6pt)
  lib.topography.kinds.map(n => raw(n)).join[ · ]
}

#ejemplo("#let campo = topography.field(\"topo\", artboard: (1080, 1350), slides: 3, seed: 7)
#frame(preset: \"plain\", artboard: \"portrait\")[
  #place(top + left, topography.window(campo, 0))
]", w: 1080, h: 1350)

`panorama(campo)` devuelve el campo completo en una sola pieza, para revisarlo antes de dividirlo.

== `fleurones:` orlas y ornamentos

Los fleurones son los adornos de imprenta: marcos, guardas, viñetas y rosetas hechas con los glifos de IM Fell
Flowers 1 y 2. Cada glifo se encierra en una caja exacta (su tinta, no su línea de texto) y las cajas se encadenan
sin costuras, de modo que una banda mide justo el largo pedido. Nada lleva color fijo: toda pieza recibe el suyo.
Hay cuatro piezas básicas (`border`, `band`, `ornament`, `rosette`) y un grupo de composiciones que las combinan.
Las listas de nombres salen del código:

#tabla(cols: (2.8cm, 1fr), [*Pieza*], [*Nombres*],
  n("border"), [#fleurones.chains.keys().join(", ")],
  n("band"), [#fleurones.bands.keys().join(", ")],
  n("ornament"), [#fleurones.ornaments.keys().join(", ")],
  n("rosette"), [#fleurones.rosettes.join(", ")],
)

=== Marcos: `border` y `strip`

`border(nombre, ancho, alto, color)` dibuja un marco de cuatro lados con esquinas cuadradas. Solo están en la tabla
las cadenas que aguantan los cuatro lados: un motivo con «arriba» (crestería, copas) se ve caído de costado y por eso
es una guarda, no un marco. Cada cadena trae su grosor; `thickness:` lo cambia y el aire entre motivos se escala en
proporción.

#ejemplo-bloque("#for (nombre, g) in ((\"ogees\", 15pt), (\"lattice\", 13pt), (\"daisies\", 11pt)) {
  fleurones.border(nombre, 64pt, 64pt, rgb(\"#7a2e1d\"), thickness: g)
  h(5pt)
}")

`strip(largo, cadena, color, oscuro, claro)` es una cadena entre filetes, pensada para *un solo* borde (el pie de
una lámina, por ejemplo); el lado exterior es el de arriba. `strip-thickness(cadena)` da su alto total, para reservar
el espacio.

#ejemplo-bloque("#fleurones.strip(150pt, \"braid\", rgb(\"#7a2e1d\"),
  rgb(\"#3a1a10\"), rgb(\"#b9856f\"))
#v(3pt)
#text(size: 7pt)[alto: #fleurones.strip-thickness(\"braid\")]")

=== Guardas: `band` y `headpiece`

`band(nombre, largo, color)` repite un motivo hasta cubrir exactamente el largo. Son horizontales: sirven de
cabecera, pie o separador. `height:` cambia el alto y el aire se escala igual.

#ejemplo-bloque("#for nombre in (\"garland\", \"scrolls\", \"cresting\", \"acanthus\", \"lace\") {
  fleurones.band(nombre, 150pt, rgb(\"#1f4d4a\"))
  v(3pt)
}
#fleurones.band(\"garland\", 150pt, rgb(\"#1f4d4a\"), height: 16pt)")

`headpiece(ancho, color, band: ...)` pone una guarda entre dos filetes, a todo el ancho, y `frieze(ancho, color, filete)`
hace lo mismo con una banda de cartuchos. El filete usa el color de la pieza salvo que se pase `rule:`.

#ejemplo-bloque("#fleurones.headpiece(150pt, rgb(\"#1f4d4a\"), band: \"palmettes\")
#v(6pt)
#fleurones.frieze(150pt, rgb(\"#1f4d4a\"), rgb(\"#6b8f8c\"), height: 24pt)")

=== Viñetas y cortes de sección

`ornament(nombre, alto, color)` es un glifo suelto, a su proporción natural. Los primeros de la lista son de un
golpe (marcan, separan, cierran); los últimos (`acanthus`, `candelabrum`, `clasp`…) son apaisados y sirven solos
como cabecera o pie de un bloque.

#ejemplo-bloque("#grid(columns: 6, gutter: 8pt, align: center + horizon,
  ..fleurones.ornaments.keys().slice(0, 11)
    .map(n => fleurones.ornament(n, 16pt, rgb(\"#b3412e\"))))
#v(6pt)
#grid(columns: 2, gutter: 8pt, align: center + horizon,
  ..(\"acanthus\", \"candelabrum\", \"clasp\", \"trefoil\")
    .map(n => fleurones.ornament(n, 14pt, rgb(\"#b3412e\"))))")

Con las viñetas se arman los cortes que la imprenta usaba entre secciones. Todos aceptan `ornament:` para elegir
la viñeta:

#tabla(cols: (3cm, 1fr), [*Composición*], [*Qué dibuja*],
  n("separator"), [Filete, viñeta, filete: el corte más simple.],
  n("divider"), [Filete, florón grande, filete; el florón es fijo.],
  n("asterism"), [Tres viñetas en triángulo (⁂).],
  n("tailpiece"), [Remate (_cul-de-lampe_): viñetas en triángulo invertido que cierran un texto; `rows:` fija cuántas hay en cada fila.],
)

#ejemplo-bloque("#let c = rgb(\"#4a3b8f\")
#fleurones.separator(150pt, c, ornament: \"flower\")
#v(8pt)
#fleurones.divider(150pt, 14pt, c, c.lighten(40%))
#v(8pt)
#align(center, fleurones.asterism(30pt, c, ornament: \"rose\"))
#v(8pt)
#align(center, fleurones.tailpiece(40pt, c, ornament: \"cross\", rows: (4, 3, 2, 1)))")

=== Rosetas

`rosette(lado, color, kind: ...)` multiplica un glifo alrededor de un centro: en espejo (`mirror`) o girado 90°
(`rotate`). La roseta por defecto, `pinwheel`, son cuatro molinetes de FLOWERS 2 en cruz; `medallion(lado, color)`
es atajo de `kind: "medallion"`.

#ejemplo-bloque("#for k in fleurones.rosettes {
  box(inset: 2pt, fleurones.rosette(34pt, rgb(\"#1f4d4a\"), kind: k))
}")

=== Ornamentos de un carácter: `orn`

Para un remate discreto (una sola marca al final de una cita o de un párrafo) está `orn`, que no usa las fuentes
Fell sino fleurones Unicode. Cuatro nombres resuelven a un glifo verificado: `close` (❧), `open` (☙), `flower` (❦)
y `pilcrow` (❡). Cualquier otro texto pasa por la fuente Orments, donde cada letra es una floritura distinta.

#ejemplo-bloque("#for k in (\"close\", \"open\", \"flower\", \"pilcrow\") {
  fleurones.orn(k, size: 20pt, fill: rgb(\"#b3412e\"))
  h(8pt)
}
#h(1fr)
#fleurones.orn(\"e\", size: 20pt, fill: rgb(\"#b3412e\"))")

=== En una lámina

Las piezas se componen con `place` como cualquier contenido. Lo habitual es un marco de fondo, una guarda como
cabecera y un corte antes de la firma; las medidas por defecto están pensadas para lienzos de unos 1080 px de lado.

#ejemplo("#frame(preset: \"plain\", artboard: \"square\")[
  #place(center + horizon, fleurones.border(\"ogees\", 1000pt, 1000pt, rgb(\"#7a2e1d\")))
  #place(top + center, dy: 120pt, fleurones.headpiece(560pt, rgb(\"#7a2e1d\"), band: \"garland\"))
  #place(center + horizon, text(size: 90pt, weight: 700)[Soli Deo])
  #place(bottom + center, dy: -120pt, fleurones.asterism(70pt, rgb(\"#7a2e1d\"), ornament: \"rose\"))
]", w: 1080, h: 1080, ancho: 4.4cm)

#aparte[*Crédito.* Los fleurones usan IM Fell Flowers 1 y 2, registradas en `typography`. La licencia exige que toda
publicación que las incluya lleve la nota de `fleurones.credit`, y que se avise a la diseñadora o al diseñador de dónde
se usaron. El paquete no la estampa en las piezas, porque el lugar depende del medio: la página de créditos de un
libro, el pie de una publicación en redes, la última lámina de una serie.]

== `calendar` y `clock`

`month` (de `calendar`) dibuja un mes en cuadrícula; `clock` incluye la esfera (`dial`), el cielo según la hora
y el reloj. Ninguno consulta el tema: reciben colores y `font` (función de nombre a fuente) como argumentos,
además de una unidad `k` en pt que escala todas las medidas.

#ejemplo-bloque("#import \"/src/modules/calendar/calendar.typ\" as cal
#cal.month((year: 2026, month: 12, marks: (25,), week: \"lunes\"), 0.34pt,
  ink: rgb(\"#1b1b1f\"), accent: rgb(\"#b3412e\"), paper: white)")

#ejemplo-bloque("#import \"/src/modules/calendar/calendar.typ\" as cal
#import \"/src/modules/clock/clock.typ\" as clk
#cal.month((year: 2026, month: 12, today: 3), 0.2pt)
#h(1fr)
#clk.dial(10, 10, 60pt, accent: rgb(\"#b3412e\"))")

`clock.sky("HH:MM")` devuelve los colores del cielo para esa hora en cuatro franjas (amanecer, día, tarde,
noche); `clock.readout` compone hora y fecha, y el preset `timepiece` combina ambos. Los nombres de meses y días
proceden de `i18n` (actualmente solo `es`).

// ═══════════════════════════════════════════════════════════
= Tu propio preset <cap-preset>

`frame` acepta una función en `preset:`. Un preset se construye como `plain` más un conjunto de reglas:
`scaffold` realiza las operaciones comunes (medir la lámina, resolver tema y fuentes, leer elementos) y las
reglas producen el contenido.

#codigo("#import \"/src/lib.typ\": frame, main
#import \"/src/plain/scaffold.typ\": scaffold

#let mi-preset(body, artboard: (1080, 1080), theme: auto, accent: auto, brand: none, fonts: auto, ..elements) = scaffold(
  body, artboard: artboard, theme: theme, accent: accent, brand: brand, fonts: fonts,
  default-theme: \"swiss\", default-fonts: none,
  known: (\"main\",), fn: \"mi-preset\", elements: elements,
  rules: ctx => {
    let main = ctx.parts.at(\"main\", default: none)
    align(center + horizon, text(size: 120 * ctx.u, weight: 800, fill: ctx.tm.accent, main.body))
  },
)

#frame(preset: mi-preset)[#main[Hola]]")

#aparte[`scaffold` es la interfaz interna de los presets del paquete. Puede usarse para escribir un preset propio,
pero no ofrece la estabilidad de `frame` ni de los elementos. El comportamiento de un preset externo queda
fuera del contrato del paquete; el contrato cubre los elementos, el tema y el `artboard`.]

// ═══════════════════════════════════════════════════════════
= Trabajo pendiente <cap-pendiente>

La v2 está en desarrollo. Las tareas pendientes se registran en `DEUDA.md`; las principales:

- Fondo continuo entre láminas (`repeat`): depende de `topography`.
- Los recursos `initials`, `rubric`, `quote-mark`, `grain` y `medallion`.
- La referencia de presets se mantiene a mano a partir de las cabeceras; está previsto generarla desde el código.
