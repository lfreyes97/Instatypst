// ─────────────────────────────────────────────────────────────
//  demo.typ — Instatypst v2, a la vista
//
//  Una hoja de contacto: casi todo es imagen. Cada lámina se evalúa en vivo desde su código
//  (`demo/muestras.json`) y se reduce a su sitio (`en-caja`, core/pliego.typ); el código solo
//  se ve en la última página, «Cómo se escribe».
//
//      typst compile --root . --font-path Fonts demo.typ
//
//  Para agregar una lámina: una entrada en `demo/muestras.json` (`nombre`, `codigo`, `w`, `h`)
//  y su grupo en `usos` (más abajo) para que salga en su sección.
// ─────────────────────────────────────────────────────────────

#import "src/lib.typ" as lib
#import "src/core/pliego.typ": en-caja
#import "src/modules/blockquotes/blockquotes.typ" as bq
#import "src/modules/languages/languages.typ": lat, gr, he, translit, interlinear
#import "showcase/definicion.typ": definicion

#let grupos = json("demo/muestras.json")
#let escope = dictionary(lib) + (bq: bq, lat: lat, gr: gr, he: he, translit: translit, interlinear: interlinear, definicion: definicion)

// el código se evalúa sin sus líneas `#import` (el alcance ya trae todo)
#let evaluar(codigo) = {
  let sin = codigo.split("\n").filter(l => not l.starts-with("#import")).join("\n")
  eval(sin, mode: "markup", scope: escope)
}

// ── qué sale y dónde: las secciones son por uso, no por preset ──
#let usos = (
  ("Pantalla y escritorio", ("timepiece", "anaglyph", "tableau")),
  ("Citas y versículos", ("inscription", "social-quote", "bordered-quote", "bands", "folio", "passage", "blueprint", "hinge")),
  ("Titulares y frases", ("plain", "swiss", "bauhaus", "stairs", "mosaic", "tiles", "leaves", "tip")),
  ("Anuncios, series y avisos", ("event", "contrast", "proof", "timeline", "bordered-chapter", "bordered-question", "obituary", "definicion")),
)

#let tinta = rgb("#1b1b1f")
#let suave = rgb("#76767e")
#let acento = rgb("#b3412e")
#let fondo = rgb("#fafaf7")
#let caja = rgb("#efefe9")
#let borde = 0.5pt + rgb("#d9d9d1")

#set page(paper: "a4", flipped: true, margin: (x: 1.1cm, top: 1.1cm, bottom: 1.3cm), fill: fondo,
  footer: context {
    set text(size: 7pt, fill: suave)
    if counter(page).get().first() > 1 [Instatypst v2 #h(1fr) #counter(page).display()]
  })
#set text(font: ("Inter", "Libertinus Serif"), size: 10pt, fill: tinta, lang: "es")
#set par(leading: 0.65em)
#show raw: set text(font: ("DM Mono", "Liberation Mono"), size: 7.5pt)
#show raw.where(block: false): set text(size: 0.92em)

// ── las láminas en filas justificadas (como una hoja de contacto) ──

// Una lámina, a un alto dado, con su nombre debajo.
#let lamina(m, alto) = {
  let ancho = alto * (m.w / m.h)
  let k = alto / (m.h * 1pt)
  box(width: ancho, stack(dir: ttb, spacing: 0.1cm,
    box(width: ancho, height: alto, radius: 1.5pt, clip: true, stroke: borde, en-caja(k, evaluar(m.codigo))),
    box(width: ancho, text(size: 5.8pt, fill: suave, m.nombre)),
  ))
}

// Reparte las muestras en filas: cada fila se llena y se ajusta para que ocupe el ancho justo.
#let filas(ms, ancho, alto0, hueco) = {
  let out = ()
  let fila = ()
  let suma = 0
  for m in ms {
    let a = m.w / m.h
    if fila.len() > 0 and (suma + a) * alto0 + hueco * fila.len() > ancho {
      out.push((fila, (ancho - hueco * (fila.len() - 1)) / suma))
      fila = ()
      suma = 0
    }
    fila.push(m)
    suma += a
  }
  if fila.len() > 0 { out.push((fila, calc.min(alto0, (ancho - hueco * (fila.len() - 1)) / suma))) }
  out
}

#let hoja(ms, alto0: 4.8cm, hueco: 0.28cm) = layout(sz => {
  for (fila, alto) in filas(ms, sz.width, alto0, hueco) {
    block(breakable: false, above: hueco, below: 0pt, stack(dir: ltr, spacing: hueco, ..fila.map(m => lamina(m, calc.min(alto, 13.5cm)))))
  }
})

#let muestras-de(ids) = ids.map(id => grupos.find(g => g.id == id).muestras).flatten()
#let buscar(id, i) = grupos.find(g => g.id == id).muestras.at(i)

#let rotulo(texto) = block(sticky: true, above: 0.55cm, below: 0.15cm,
  text(size: 8pt, weight: 700, tracking: 0.14em, fill: acento, upper(texto)))

// ── portada ──
#page(margin: 1.6cm, footer: none)[
  #grid(columns: (1fr, 1fr), column-gutter: 1cm,
    [
      #text(size: 46pt, weight: 900, fill: tinta)[Instatypst]
      #v(-0.2cm)
      #text(size: 15pt, weight: 500, fill: acento)[Láminas para redes y pantallas, hechas en Typst]
    ],
    align(right + bottom, text(size: 9.5pt, fill: suave)[
      Una cita, un anuncio, un cartel, un fondo de pantalla: \
      se escribe el texto, se elige un estilo y se compone \
      en el formato que pidas.
    ]),
  )
  #v(1fr)
  #hoja((("anaglyph", 0), ("tableau", 1), ("tip", 0), ("inscription", 0), ("swiss", 0), ("bordered-quote", 0), ("social-quote", 7)).map(((id, i)) => buscar(id, i)), alto0: 4.9cm)
]

// ── las secciones ──
#for (titulo, ids) in usos [
  #pagebreak(weak: true)
  #rotulo(titulo)
  #hoja(muestras-de(ids))
]

// ── lo que no es una lámina ──
#pagebreak(weak: true)
#rotulo("Para meter en cualquier página")
#layout(sz => {
  let n = 4
  let hueco = 0.4cm
  let ancho = (sz.width - hueco * (n - 1)) / n
  let ms = muestras-de(("blockquotes", "languages"))
  grid(columns: (1fr,) * n, column-gutter: hueco, row-gutter: 0.45cm, ..ms.map(m => {
    let w = m.w * 1pt
    let k = ancho / w
    stack(dir: ttb, spacing: 0.1cm,
      box(width: ancho, radius: 2pt, clip: true, stroke: borde,
        scale(x: k * 100%, y: k * 100%, reflow: true, origin: top + left,
          block(width: w, fill: rgb("#f7f7f3"), inset: 40pt, text(fill: rgb("#1b1b1f"), evaluar(m.codigo))))),
      text(size: 5.8pt, fill: suave, m.nombre))
  }))
})

// ── cómo se escribe: lo único que parece manual ──
#pagebreak(weak: true)
#rotulo("Cómo se escribe")
#text(size: 9.5pt, fill: suave)[Se escribe el contenido con elementos con nombre (`tag`, `headline`, `main`, `author`…) y se elige el preset y el formato. Cambiar de preset no cambia el texto.]
#v(0.5cm)
#layout(sz => {
  let n = 3
  let hueco = 0.6cm
  let ancho = (sz.width - hueco * (n - 1)) / n
  grid(columns: (1fr,) * n, column-gutter: hueco, ..(("swiss", 0), ("tip", 0), ("timepiece", 2)).map(((id, i)) => {
    let m = buscar(id, i)
    stack(dir: ttb, spacing: 0.25cm,
      block(fill: caja, radius: 3pt, inset: 7pt, width: 100%, raw(m.codigo, lang: "typ", block: true)),
      lamina(m, calc.min(8.3cm, ancho * m.h / m.w)))
  }))
})
