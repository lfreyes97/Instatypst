// ─────────────────────────────────────────────────────────────
//  docs/manual.typ — Manual de Instatypst v2
//
//  Compilar:  typst compile --root . --font-path Fonts docs/manual.typ docs/manual.pdf
//
//  Cada ejemplo se evalúa en vivo: el código que se ve es el que se ejecuta, y la lámina se
//  reduce a su sitio con `en-caja` (src/core/pliego.typ). Las listas de formatos, temas,
//  parejas tipográficas y variantes salen del código, no están copiadas. La referencia de
//  presets (elementos y opciones) está escrita a mano desde la cabecera de cada preset: si un
//  preset cambia, hay que tocarla aquí (DEUDA.md).
// ─────────────────────────────────────────────────────────────

#import "../src/lib.typ" as lib
#import "../src/core/pliego.typ": en-caja
#import "../src/core/pager.typ": styles as pager-styles
#import "../src/modules/color/color.typ": themes
#import "../src/modules/typography/font-pairings.typ": library as pairings
#import "../src/modules/blockquotes/blockquotes.typ" as bq
#import "../src/modules/languages/languages.typ": lat, gr, he, translit, interlinear
#import "../src/modules/fleurones/fleurones.typ" as fleurones
#import "../src/resources/dropcaps/dropcaps.typ": capitular
#import "../showcase/definicion.typ": definicion

#let escope = dictionary(lib) + (bq: bq, lat: lat, gr: gr, he: he, translit: translit, interlinear: interlinear,
  capitular: capitular, definicion: definicion, fleurones: fleurones)
#let evaluar(codigo) = {
  let sin = codigo.split("\n").filter(l => not l.starts-with("#import")).join("\n")
  // el justificado y el interlineado del manual no deben colarse en las láminas
  set par(justify: false, leading: 0.65em, spacing: 0.65em)
  eval(sin, mode: "markup", scope: escope)
}

// ── estilo ──
#let tinta = rgb("#1b1b1f")
#let suave = rgb("#6a6a72")
#let acento = rgb("#b3412e")
#let caja = rgb("#f1f0ea")
#let borde = 0.5pt + rgb("#d9d9d1")

#set document(title: "Instatypst v2 — Manual")
#set page(paper: "a4", margin: (x: 2cm, top: 2.2cm, bottom: 2cm), fill: rgb("#fdfdfb"),
  header: context {
    set text(size: 8pt, fill: suave)
    if counter(page).get().first() > 1 [Instatypst v2 · Manual #h(1fr) #counter(page).display()]
  })
#set text(font: ("Inter", "Libertinus Serif"), size: 10pt, fill: tinta, lang: "es")
#set par(justify: true, leading: 0.72em, spacing: 0.95em)
#set heading(numbering: none)
#show heading.where(level: 1): it => {
  pagebreak(weak: true)
  v(0pt)
  text(size: 24pt, weight: 800, it.body)
  v(0.15cm)
  line(length: 100%, stroke: 1.2pt + acento)
  v(0.4cm)
}
#show heading.where(level: 2): it => block(sticky: true, above: 0.9cm, below: 0.2cm, text(size: 13pt, weight: 700, fill: acento, it.body))
#show heading.where(level: 3): it => block(sticky: true, above: 0.6cm, below: 0.12cm, text(size: 10.5pt, weight: 700, it.body))
#show raw: set text(font: ("DM Mono", "Liberation Mono"), size: 8pt)
#show raw.where(block: false): set text(size: 0.92em)
#show raw.where(block: false): it => box(fill: caja, inset: (x: 2.5pt), outset: (y: 2.5pt), radius: 2pt, it)

// ── piezas ──
#let codigo(c, tam: 7.8pt) = block(fill: caja, radius: 3pt, inset: 8pt, width: 100%, breakable: false, text(size: tam, raw(c, lang: "typ", block: true)))

// una lámina evaluada, a un ancho dado (w × h son los del artboard, en px)
#let lamina(c, w, h, ancho) = {
  let k = ancho / (w * 1pt)
  box(width: ancho, height: h * 1pt * k, stroke: borde, radius: 2pt, clip: true, en-caja(k, evaluar(c)))
}

// código a la izquierda y lámina a la derecha
#let ejemplo(c, w: 1080, h: 1350, ancho: 4.4cm) = block(breakable: false, above: 0.4cm, below: 0.4cm,
  grid(columns: (1fr, ancho), column-gutter: 0.6cm, align: (left + horizon, center + horizon), codigo(c), lamina(c, w, h, ancho)))

// contenido (no lámina): código y resultado en caja
#let ejemplo-bloque(c) = block(breakable: false, above: 0.4cm, below: 0.4cm,
  grid(columns: (1fr, 1fr), column-gutter: 0.5cm, align: (left + horizon, left + horizon), codigo(c),
    block(width: 100%, stroke: borde, radius: 3pt, inset: 9pt, fill: rgb("#f7f7f3"), evaluar(c))))

// un bloque pensado para un lienzo de `w` pt (las citas), reducido a media columna
#let ejemplo-escala(c, w: 900pt) = block(breakable: false, above: 0.4cm, below: 0.4cm,
  grid(columns: (1fr, 1fr), column-gutter: 0.5cm, align: (left + horizon, left + horizon), codigo(c),
    layout(sz => {
      let k = sz.width / w
      box(width: sz.width, stroke: borde, radius: 3pt, clip: true,
        scale(x: k * 100%, y: k * 100%, reflow: true, origin: top + left,
          block(width: w, fill: rgb("#f7f7f3"), inset: 40pt, evaluar(c))))
    })))

#let tabla(..filas, cols: (auto, 1fr)) = table(columns: cols, stroke: (x: none, y: 0.4pt + rgb("#d9d9d1")), inset: (x: 5pt, y: 4.5pt),
  align: left + top, ..filas.pos())
#let n(x) = raw(x)
#let aparte(body) = block(fill: rgb("#fbf3ef"), stroke: (left: 2.5pt + acento), radius: (right: 3pt), inset: 9pt, width: 100%, text(size: 9.2pt, body))

// ── portada ──
#page(margin: 2.2cm, header: none)[
  #v(3.5cm)
  #text(size: 50pt, weight: 900)[Instatypst]
  #v(-0.3cm)
  #text(size: 18pt, weight: 500, fill: acento)[Manual de la v2]
  #v(1.2cm)
  #set text(size: 11pt, fill: suave)
  Láminas para redes y pantallas, hechas en Typst: una cita, un anuncio, una portada de capítulo, un cartel.
  Se escribe el texto, se elige un estilo y se compone en el formato que pidas.
  #v(1fr)
  #text(size: 9pt)[Rama `feat-v2` · cada ejemplo de este manual se evalúa en vivo desde el código que se ve.]
]

#outline(title: text(size: 18pt, weight: 800)[Contenido], depth: 1, indent: 0pt)

// ═══════════════════════════════════════════════════════════
= Primeros pasos

Instatypst es un paquete de Typst. Una *lámina* es una página con un formato (story, cuadrado, retrato,
apaisado…); un *preset* es un estilo que decide cómo se compone el contenido en esa lámina. Todo pasa por una
sola función, `frame`.

== Una lámina

#ejemplo("#import \"/src/lib.typ\": *

#frame(preset: \"swiss\", artboard: \"story\")[
  #tag[DEL ENSAYO]
  #main[El calvinismo es simplemente la religión en su]
  #conclusion[PUREZA.]
]", w: 1080, h: 1920, ancho: 3.6cm)

`frame` recibe el preset, el formato y el contenido. Cada preset del paquete también es una función con su nombre,
que es `frame` con el preset ya puesto. Estas dos líneas son lo mismo:

#codigo("#frame(preset: \"swiss\", artboard: \"story\")[…]\n#swiss(artboard: \"story\")[…]")

Compila con `typst compile --root . --font-path Fonts archivo.typ`. Cada `#frame` es *una página*: cuatro láminas
en el archivo son un PDF de cuatro páginas.

== Qué cambia entre una lámina y otra

#tabla(
  [*El preset*], [`preset: "swiss"` — el estilo. Hay 26 (ver «Presets»).],
  [*La variante*], [`variant: "luto"` — un aspecto del mismo preset. Algunos presets traen decenas.],
  [*El formato*], [`artboard: "story"` — el tamaño de la lámina.],
  [*El contenido*], [los elementos: `#tag[…]`, `#main[…]`, `#author[…]`…],
  [*El color y la letra*], [`theme:`, `accent:`, `fonts:`.],
)

El contenido es independiente del preset: el mismo texto se puede componer con otro preset sin reescribirlo.
Lo que cada preset sabe leer está en su ficha, en «Presets».

// ═══════════════════════════════════════════════════════════
= Los conceptos

== Elementos

El contenido de una lámina no son párrafos sueltos, sino *elementos con nombre*: `tag` es la línea breve de arriba,
`main` es lo que la pieza dice, `author` es quién lo dijo. El nombre dice *qué es* el texto; el preset decide
*cómo se ve*. Los elementos más usados:

#tabla(cols: (auto, 1fr),
  n("tag"), [Línea breve, antes del texto, que dice de qué trata la pieza.],
  n("headline"), [Encabezado de un texto que continúa debajo en `prose`.],
  n("subhead"), [Enmarca el texto principal: una pregunta, una bajada.],
  n("main"), [El texto que la pieza dice: una frase, un párrafo o una cita.],
  n("prose"), [Texto corrido, el desarrollo bajo un `headline`.],
  n("conclusion"), [Lo que cierra o resuelve el texto principal.],
  n("quote"), [Palabra ajena. Es el `quote` de Typst: el preset lo reconoce y lo estiliza.],
  n("epigraph"), [Cita breve de apertura.],
  n("verse"), [Texto en líneas de verso.],
  n("author"), [Quién dijo o escribió el texto.],
  n("work"), [De dónde procede el texto.],
  n("dates"), [Los años de vida o de la obra del autor.],
  n("numeral"), [Número protagonista.],
  n("date"), [Día y mes de un evento.],
  n("call"), [La llamada a la acción («Inscríbete»).],
  n("brand"), [Quién emite la pieza.],
  n("footer"), [Información secundaria, al final.],
)

Además hay elementos propios de un preset (`hint` en `bordered-question`, `gloss` en `folio`, `pivot` en `hinge`,
`calendar` y `clock` en `timepiece`…), y `list` y `quote`, que son los de Typst. La lista completa, con su
historia, está en `spec/vocabulario.md`.

Cada preset reconoce *solo algunos*. Lo que no reconoce se dibuja como su cuerpo, igual que un título sin estilar.

== Elementos como argumentos

Un elemento también puede ir como argumento de `frame`. Es azúcar:

#ejemplo("#swiss(artboard: \"cuadrado\", author: [B. B. Warfield])[
  #main[La fe no se opone a la razón: la ensancha.]
]", w: 1080, h: 1080, ancho: 4cm)

Es lo mismo que escribir `#author[B. B. Warfield]` dentro del cuerpo.

Si un elemento está de las dos formas, gana el del cuerpo. Un nombre que el preset no reconoce da error y propone
el parecido (un `autor:` en vez de `author:` no pasa en silencio).

== Formatos y la unidad `u`

`artboard` es un nombre, un `(ancho, alto)` en px, o `auto` (retrato). Los formatos con nombre:

#tabla(cols: (auto, auto, 1fr),
  ..lib.formats.pairs().map(((k, v)) => (n(k), [#v.at(0) × #v.at(1)], [#(if k == "retrato" { "el que se usa si no pides ninguno" } else { "" })])).flatten())

La unidad `u` es el lado corto de la lámina entre 1080. En la API, *un número es una cantidad en `u`* y *una longitud
es absoluta*: `margin: 96` se escala con la lámina; `margin: 96pt` no. Así un mismo preset se ve igual en un cuadrado
de 1080 y en un story de 1080 × 1920.

== Tema

El color es un *tema*: cinco roles.

#tabla(cols: (auto, 1fr),
  n("paper"), [El fondo de la lámina.],
  n("ink"), [El texto.],
  n("quiet"), [El texto secundario.],
  n("accent"), [El color que destaca.],
  n("guide"), [Líneas y guías, tenues.],
)

Si no das `quiet` ni `guide`, se derivan de `paper` e `ink`. `theme:` acepta el nombre de un tema, o un diccionario
con los roles que quieras cambiar (los demás quedan como los trae el preset). `accent:` es un atajo para el acento.

#ejemplo("#swiss(theme: \"noche\", artboard: \"cuadrado\")[
  #tag[TEMA NOCHE]
  #main[Cambiar de tema cambia todo el color.]
]", w: 1080, h: 1080, ancho: 4cm)

Temas incluidos: #themes.keys().map(k => n(k)).join([, ]). Los presets traen además el suyo propio (el de `tip` es mostaza,
el de `bordered-quote` es vino); `theme:` lo cambia.

#ejemplo("#swiss(artboard: \"cuadrado\", theme: (accent: rgb(\"#1d6fd1\"), paper: rgb(\"#eef2f8\")))[
  #tag[ACENTO PROPIO]
  #main[Cambiar dos roles basta.]
]", w: 1080, h: 1080, ancho: 4cm)

== Fuentes

`fonts:` elige la tipografía: una pareja con nombre o un diccionario de roles (`display`, `body`, `mono`, `hand`,
`annotation`). Parejas incluidas: #pairings.keys().map(k => n(k)).join([, ]).

#codigo("#swiss(fonts: \"editorial-clasico\")[…]\n#swiss(fonts: (display: \"Bebas Neue\", body: \"Inter\"))[…]")

Un nombre que no sea de la tabla se toma como una familia de Typst, y las que traen los presets vienen en `Fonts/`.

== La marca

`brand:` es lo que firma la pieza: contenido, o una función `(tinta, artboard) => contenido` que recibe el color de
tinta y el tamaño. Es el único elemento que también acepta ese camino; `#brand[…]` en el cuerpo gana a `brand:`.

== Series y paginador

Varias láminas seguidas son una serie. `pager:` pone el lugar de cada una (`3 / 8`) y, salvo en la última, el
«Desliza →»: es el elemento `next`.

#ejemplo("#swiss(artboard: \"cuadrado\", pager: (index: 3, total: 8))[
  #main[Tercera de ocho]
  #next[Desliza →]
]", w: 1080, h: 1080, ancho: 4cm)

Con `pager: true` cuenta solas las láminas con paginador del documento; `reset: true` abre una serie nueva. `style:`
elige cómo se dibuja la cuenta: #pager-styles.keys().map(k => n(k)).join([, ]). Para dárselo a todas:
`#let lamina = frame.with(pager: true)`.

// ═══════════════════════════════════════════════════════════
= Presets

Cada ficha dice qué elementos lee el preset, qué opciones trae además de las comunes (`artboard`, `theme`, `accent`,
`brand`, `fonts`) y en qué formato sale si no pides ninguno. Las variantes salen del código.

#let datos = json("../demo/muestras.json")
#let formato(s) = s

// (id, qué es, elementos, opciones, formato por defecto)
#let fichas = (
  ("plain", "El lienzo y su color; la base de todos los demás. Sin variante, lo que escribes se dibuja tal cual.", "ninguno propio (variante post: main, epigraph, author, brand)", "variant, margin (96)", "retrato"),
  ("swiss", "Tipografía suiza: etiqueta, subtítulo, frase grande y remate.", "tag, subhead, main, conclusion, author, dates, brand", "—", "retrato"),
  ("bauhaus", "La estructura de swiss con las formas primarias del Bauhaus.", "tag, subhead, main, conclusion, author, dates, brand", "lowercase (true)", "retrato"),
  ("inscription", "Un epígrafe como inscripción: una superficie por variante.", "epigraph, author, work, brand", "variant (\"luto\"), guides (false)", "retrato"),
  ("blueprint", "Plano técnico: cuadrícula, cotas y una frase con palabras resaltadas.", "prose, main, author, work, brand", "highlight, step, major-every, scale, sheet, margin", "retrato"),
  ("bands", "Franjas de color con una cita y un pie, sobre una imagen opcional.", "quote, headline, footer, brand", "image, veil, text-to, stretch, header, rule, margin, text-margin", "cuadrado"),
  ("proof", "Una demostración: premisas enlazadas por una lista.", "headline, author, work, brand, y en cada ítem de la lista: main, versus", "margin (84pt), rule-gap, start", "cuadrado"),
  ("mosaic", "Un mosaico de formas con una frase central.", "author, work, brand, tag, main, conclusion", "variant (\"c\"), thickness, guides, area, anchor, art-scale", "retrato"),
  ("tiles", "Teselas: un patrón de piezas con la frase encima.", "tag, main, conclusion, author, brand", "tile", "retrato"),
  ("leaves", "Hojas: composiciones geométricas de color con titular y texto.", "headline, prose, caption, footer, tag, note, brand", "variant (\"flower\"), side, ring-radius, hole-radius, guides", "retrato"),
  ("obituary", "Esquela: un cuadro de luto para anunciar el fin de algo.", "headline, subhead, prose, author, work, brand", "border, inner, symbol, vignette, footer-vignette, texture", "retrato"),
  ("folio", "Un folio de libro: cabecera, texto y glosa al margen.", "prose, gloss, work, author, brand", "header, fill", "cuadrado"),
  ("timeline", "Línea de tiempo de un origen a un fin, con hitos.", "list, conclusion, main, tag, author, work, brand", "origin, end, y", "retrato"),
  ("bordered-quote", "Una cita sobre una orla de fleurones.", "quote, headline, author, work, brand", "size, border, chain", "cuadrado"),
  ("bordered-chapter", "Portada de capítulo con orla.", "numeral, headline, subhead, call, tag, work, author, brand", "border, chain", "cuadrado"),
  ("bordered-question", "Una pregunta con orla y una pista.", "main, headline, work, hint, brand", "border, chain", "cuadrado"),
  ("event", "Anuncio de un evento: fecha, título, detalle y llamada.", "date, headline, prose, tag, call, brand", "margin (84pt)", "retrato"),
  ("contrast", "Dos cosas enfrentadas, lado a lado.", "headline, main, author, work, brand, y dos versus", "layout, margin (72pt)", "retrato"),
  ("tip", "Un consejo numerado: el número es una letra gigante, tono sobre tono.", "numeral, headline, prose, tag, brand", "margin (88pt)", "retrato"),
  ("hinge", "Gozne: una frase con notas, un pivote y una lista.", "quote, list, pivot, author, work, brand", "angles, positions", "twitter (1600 × 900)"),
  ("stairs", "Escalera: líneas que bajan, cada una con su peso y tamaño.", "main, conclusion, coda, author, work, brand, y list (los peldaños)", "step, margin, summit", "story"),
  ("social-quote", "Una cita de red social con su autor.", "main, author, handle, date, tag, brand (la cita es el quote)", "variant (\"classic\"), style, initials, photo, quote-mark, note-left, note-right, area, anchor, verified, metrics, reply", "retrato"),
  ("passage", "Un pasaje bíblico con filete, capitular y versículos (vs, ch).", "headline (la referencia), tag (la versión), verse, brand", "margin (88pt), size, drop (2)", "retrato"),
  ("timepiece", "Calendarios y relojes.", "calendar, clock, verse, work, brand", "variant (\"month\"), margin (120)", "apaisado (1920 × 1080)"),
  ("anaglyph", "Texto en capas de tinta: la tipografía es la imagen.", "main, epigraph, verse, author, work, glyph, tag, subhead, brand", "variant (\"triple\"), seed (1)", "apaisado (1920 × 1080)"),
  ("tableau", "Composición libre: el arte manda y el texto acompaña.", "tag, main, subhead, verse, work, brand", "variant (\"eclipse\"), seed (1)", "apaisado (1920 × 1080)"),
)

#let variantes-de(id) = lib._presets.at(id).at("variants", default: ())

#for (id, desc, elementos, opciones, formato) in fichas [
  #let g = datos.find(x => x.id == id)
  #let m = g.muestras.first()
  #block(breakable: false, above: 0.7cm, below: 0.3cm)[
    #grid(columns: (1fr, 3.7cm), column-gutter: 0.6cm, align: (left + top, center + top),
      [
        #text(size: 12.5pt, weight: 700, fill: acento, raw(id))
        #v(0.05cm)
        #desc
        #v(0.2cm)
        #set text(size: 8.6pt)
        #table(columns: (2.2cm, 1fr), stroke: none, inset: (x: 0pt, y: 2.2pt), align: left + top,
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
= Fuera de `frame`

Algunas piezas no son láminas: son bloques de contenido que se meten en cualquier página de Typst, o recursos para
armar la tuya. Son módulos que no dependen de los presets.

== Citas en bloque

`blockquotes` trae doce estilos de cita como bloques de ancho completo. Mismos argumentos en todos: el cuerpo
primero, `author` y `work` con nombre, `accent`, `size` y `theme`.

#ejemplo-escala("#import \"/src/modules/blockquotes/blockquotes.typ\" as bq
#bq.editorial(author: [Bavinck], work: [Magnalia Dei])[El hombre es un enigma que solo halla su solución en Dios.]")

#ejemplo-escala("#import \"/src/modules/blockquotes/blockquotes.typ\" as bq
#bq.bar(variant: \"tinted\", author: [Warfield])[La fe no se opone a la razón: la ensancha.]")

Estilos: `editorial`, `bar`, `card`, `hero`, `pull`, `lateral`, `avatar`, `hand`, `poetry`, `callout`, `timeline`,
`parallel` (y `grid` para varias tarjetas). Las piezas con que se arman son `mark`, `rule`, `attribution` y `frame`.

== Otros guiones

`languages` da latín, griego y hebreo con la fuente correcta, transliteración e interlineal.

#ejemplo-bloque("#import \"/src/modules/languages/languages.typ\": lat, gr, he
#set text(size: 18pt)
#lat[creatio ex nihilo] · #gr(authentic: true)[λόγος] · #he[בְּרֵאשִׁית]")

== Capitulares y ornamentos

`capitular` pone la letra inicial grande, y `fleurones` trae orlas, guardas y ornamentos.

#ejemplo-bloque("#import \"/src/resources/dropcaps/dropcaps.typ\": capitular
#capitular(alto: 2)[En el principio creó Dios los cielos y la tierra. Y la tierra estaba desordenada y vacía.]")

== Más módulos

#tabla(cols: (auto, 1fr),
  n("color"), [Temas, roles y paletas curadas; el contraste (`lc`) y la derivación de colores.],
  n("typography"), [Fuentes, parejas tipográficas y ajuste de texto.],
  n("superbg"), [Fondos: auras, degradados, tramas de puntos, viñetas.],
  n("topography"), [Curvas de nivel, ondas y flujos para fondos.],
  n("fleurones"), [Orlas, guardas, viñetas y ornamentos.],
  n("calendar"), [Un mes en cuadrícula.],
  n("clock"), [La esfera, el cielo por hora y el reloj digital.],
  n("i18n"), [Nombres de meses y días por idioma (hoy, español).],
)

Cada uno está descrito en `src/modules/README.md`, con lo que puede importar.

// ═══════════════════════════════════════════════════════════
= Tu propio preset

`frame` acepta como `preset:` una función. Un preset es `plain` más unas reglas; el `scaffold` hace lo común (mide
la lámina, resuelve el tema y las fuentes, lee los elementos) y las reglas devuelven el contenido.

#codigo("#import \"/src/lib.typ\": frame, main
#import \"/src/plain/scaffold.typ\": scaffold

#let mi-preset(body, artboard: (1080, 1080), theme: auto, accent: auto, brand: none, fonts: auto, ..elements) = scaffold(
  body, artboard: artboard, theme: theme, accent: accent, brand: brand, fonts: fonts,
  default-theme: \"suizo\", default-fonts: none,
  known: (\"main\",), fn: \"mi-preset\", elements: elements,
  rules: ctx => {
    let main = ctx.parts.at(\"main\", default: none)
    align(center + horizon, text(size: 120 * ctx.u, weight: 800, fill: ctx.tm.accent, main.body))
  },
)

#frame(preset: mi-preset)[#main[Hola]]")

#aparte[El `scaffold` es la interfaz interna de los presets del paquete: sirve para escribir uno propio, pero no
tiene la estabilidad de `frame` y los elementos. Lo que haga un preset tuyo es cosa tuya; el contrato (los
elementos, el tema, el artboard) es lo que mantiene el paquete.]

// ═══════════════════════════════════════════════════════════
= Lo que falta

Esta rama es la v2 en construcción. Está anotado en `DEUDA.md`; lo principal:

- Un fondo continuo entre láminas (`repeat`), que espera a `topography`.
- Los recursos `initials`, `rubric`, `quote-mark`, `grain` y `medallion`.
- La plantilla editorial y la escena de mesa (`showcase/articulo`, `showcase/mesa`), que necesitan reescribir sus
  importaciones.
- Esta referencia de presets está escrita a mano desde las cabeceras; la idea es generarla del código.
