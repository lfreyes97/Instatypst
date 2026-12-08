// ─────────────────────────────────────────────────────────────
// galeria.typ — Galería de `fleurones`: IM FELL FLOWERS 1 y 2, sus piezas y Orments
//
// Los 80 glifos con tinta de las dos fuentes de flores de Igino Marini,
// cada uno en su caja de tinta exacta (src/modules/fleurones/fleurones.typ), con lo que
// el clasificador midió de su forma: simetrías, el glifo que es su giro
// de 180° o de 90°, y si encadena (su tinta toca los dos costados).
// Después, la hoja de pruebas: cada glifo como banda, como banda
// alternada con su giro, como roseta en espejo y por giro, y como marco.
// Sirve para ELEGIR: qué funciona como orla, qué como viñeta suelta. Al final, Orments: una
// letra, una floritura (`orn[e]`).
//
// Datos: docs/fleurones/clasificacion.json, generado por
//   python3 docs/fleurones/clasificar.py        (necesita numpy, PIL y fontTools)
// Compilar (desde la raíz del repo):
//   typst compile --root . --font-path Fonts docs/fleurones/galeria.typ docs/fleurones/galeria.pdf
//
// The Fell Types are digitally reproduced by Igino Marini.
// www.iginomarini.com
// ─────────────────────────────────────────────────────────────

#import "/src/modules/fleurones/fleurones.typ" as fl

#let datos = json("clasificacion.json")
#let tinta = rgb("#2b1916")
#let rojo = rgb("#8e3b3b")
#let gris = rgb("#8a817c")
#let papel = rgb("#fbf8f2")

#set page(paper: "a4", margin: (x: 1.4cm, y: 1.5cm), fill: papel,
  footer: context align(center, text(size: 7pt, fill: gris)[
    The Fell Types are digitally reproduced by Igino Marini · www.iginomarini.com · #counter(page).display()]))
#set text(font: "IM FELL English", size: 9.5pt, fill: tinta, lang: "es")
#set par(leading: 0.55em)

#let corto(f) = if f == fl.f1 { "F1" } else { "F2" }
#let nombre(c) = if c.to-unicode() >= 0xE000 { "U+" + upper(str(c.to-unicode(), base: 16)) } else { c }
#let etiqueta(f, c) = text(font: "IM FELL English SC", size: 10pt, tracking: 0.06em)[#corto(f) · #nombre(c)]
#let dato(cuerpo) = text(size: 7.5pt, fill: gris, cuerpo)

// Glifo a su proporción natural, con la caja de tinta en filete fino.
#let muestra(f, c, alto, color: tinta) = {
  let w = fl.natural-width(f, c, alto)
  box(width: w, height: alto, stroke: 0.3pt + rojo.transparentize(50%), fl.glyph-box(f, c, w, alto, color))
}

// ── Portada ──
#align(center)[
  #v(2.2cm)
  #fl.glyph-band(fl.f1, "RS", 12cm, 0.9cm, rojo)
  #v(0.8cm)
  #text(font: "IM FELL English SC", size: 26pt, tracking: 0.12em)[Fleurones]
  #v(0.2cm)
  #text(size: 13pt, style: "italic")[IM FELL FLOWERS 1 y 2 — catálogo y hoja de pruebas]
  #v(0.8cm)
  #fl.glyph-band(fl.f1, "RS", 12cm, 0.9cm, rojo)
]
#v(1cm)
#block(width: 100%, inset: (x: 1.2cm))[
  #set par(justify: true)
  Cada glifo aparece en su *caja de tinta* (el filete rojo): así lo
  coloca `fleurones.caja`, sin el aire de la línea de texto. Debajo, lo
  que el clasificador midió de su forma (son grabados digitalizados, las
  simetrías nunca son exactas: se aceptan desde 0,80 de coincidencia):

  - *simetría* — vertical (izquierda/derecha), horizontal (arriba/abajo)
    o de giro (igual girado 180°).
  - *giro ↔ X* — el glifo X es este mismo girado 180°: la pieza
    complementaria. En FLOWERS 2 cada minúscula es su mayúscula girada.
  - *90° → X* — el glifo X es este girado 90° (los molinetes).
  - *encadena* — la tinta toca los dos costados del avance: pieza
    dibujada para unirse con la siguiente. En FLOWERS 1 lo hacen todas:
    la fuente entera es material de orla.

  Primero, los *presets*: lo que el paquete ya trae configurado, cada
  glifo en el uso que le sienta (no todos sirven para marco). Después,
  las fichas y la *hoja de pruebas* que sigue a las fichas pone cada glifo en cinco
  usos: banda, banda alternada con su giro, roseta en espejo, roseta por
  giro y marco. Las cadenas que usa Magnalia (`fleurones.cadenas`) son
  ojivas RS, cartuchos IJ (F1), follaje N, flores D y eslabones U (F2).
]

// ── Presets: cada glifo en su uso ──
#let nom(n) = text(font: "IM FELL English SC", size: 10pt, tracking: 0.05em, n)
#let pie(cuerpo) = text(size: 7.5pt, fill: gris, cuerpo)
#let desc(f, cs) = corto(f) + " " + cs.clusters().map(nombre).join()

#pagebreak()
#heading(level: 1, text(font: "IM FELL English SC", size: 16pt, tracking: 0.08em)[Presets · marcos])
#dato[`fleurones.border(name, width, height, color)` — cadenas que aguantan los cuatro lados. Grosor y aire vienen dados; los marcos van aquí a la mitad.]
#v(6pt)
#grid(
  columns: (1fr,) * 4, column-gutter: 10pt, row-gutter: 12pt,
  ..fl.chains.pairs().map(((n, c)) => align(center, {
    fl.border(n, 4cm, 2.9cm, tinta, thickness: c.thickness / 2)
    v(3pt)
    nom(n)
    linebreak()
    pie[#desc(..c.motif) · esq. #desc(..c.corner)]
  })),
)

#pagebreak()
#heading(level: 1, text(font: "IM FELL English SC", size: 16pt, tracking: 0.08em)[Presets · guardas])
#dato[`fleurones.band(name, length, color)` — tienen arriba y abajo: solo en horizontal (cabeceras, pies, separadores).]
#v(6pt)
#for (n, g) in fl.bands.pairs() {
  grid(columns: (2.6cm, 1fr), align: horizon,
    [#nom(n) \ #pie(desc(..g.motif))],
    fl.band(n, 15.4cm, tinta, height: g.height * 0.7))
  v(5pt)
}

#pagebreak()
#heading(level: 1, text(font: "IM FELL English SC", size: 16pt, tracking: 0.08em)[Presets · viñetas y rosetas])
#dato[`fleurones.ornament(name, height, color)` — sueltas; las apaisadas sirven solas de cabecera o pie.]
#v(6pt)
#grid(
  columns: (1fr,) * 6, column-gutter: 8pt, row-gutter: 14pt,
  ..fl.ornaments.pairs().map(((n, g)) => align(center, {
    box(height: 1.3cm, align(horizon, fl.ornament(n, if fl.natural-width(..g, 1cm) > 1.6cm { 0.75cm } else { 1cm }, tinta)))
    v(2pt)
    nom(n)
  })),
)
#v(12pt)
#dato[`fleurones.rosette(side, color, kind: name)` — un glifo cuatro veces, en espejo o por giro.]
#v(6pt)
#grid(
  columns: (1fr,) * 5, column-gutter: 8pt, row-gutter: 14pt,
  ..fl.rosettes.map(n => align(center, {
    fl.rosette(2.2cm, rojo, kind: n)
    v(2pt)
    nom(n)
  })),
)

#pagebreak()
#heading(level: 1, text(font: "IM FELL English SC", size: 16pt, tracking: 0.08em)[Presets · composiciones])
#v(6pt)
#let muestra-comp(titulo, codigo, cuerpo) = block(breakable: false, below: 16pt, grid(
  columns: (5.2cm, 1fr), align: (left + horizon, center + horizon),
  [#nom(titulo) \ #pie(raw(codigo))], cuerpo))
#muestra-comp("cabecera", "headpiece(width, color, band: …)", stack(spacing: 10pt,
  fl.headpiece(11cm, tinta, rule: rojo),
  fl.headpiece(11cm, rojo, band: "cresting", rule: tinta),
  fl.headpiece(11cm, tinta, band: "leaf-litter", rule: rojo)))
#muestra-comp("separador", "separator(width, color, ornament: …)", stack(spacing: 12pt,
  fl.separator(9cm, rojo, rule: tinta),
  fl.separator(9cm, tinta, ornament: "acanthus", height: 26pt, rule: rojo),
  fl.separator(9cm, tinta, ornament: "fleur-de-lis", height: 22pt, thickness: 0.6pt)))
#muestra-comp("asterismo", "asterism(height, color, ornament: …)", stack(dir: ltr, spacing: 30pt,
  fl.asterism(1.2cm, tinta), fl.asterism(1.2cm, rojo, ornament: "flower"), fl.asterism(1.2cm, tinta, ornament: "fleur-de-lis")))
#muestra-comp("remate", "tailpiece(height, color, ornament: …, rows: …)", stack(dir: ltr, spacing: 30pt,
  fl.tailpiece(2cm, tinta), fl.tailpiece(2.4cm, rojo, ornament: "flower", rows: (5, 3, 1)), fl.tailpiece(2cm, tinta, ornament: "fleur-de-lis", rows: (4, 3, 2, 1))))

// ── Fichas ──
#for f in (fl.f1, fl.f2) {
  pagebreak()
  heading(level: 1, text(font: "IM FELL English SC", size: 16pt, tracking: 0.08em, f))
  v(4pt)
  let glifos = datos.at(f)
  grid(
    columns: (1fr,) * 5,
    column-gutter: 8pt,
    row-gutter: 12pt,
    ..glifos.keys().map(c => {
      let g = glifos.at(c)
      block(width: 100%, breakable: false, stroke: 0.4pt + gris.transparentize(60%), inset: 6pt, radius: 2pt, {
        set align(center)
        box(height: 1.5cm, align(horizon, muestra(f, c, calc.min(1.3cm, 2.6cm / calc.max(1, g.proporcion)))))
        v(4pt)
        etiqueta(f, c)
        v(2pt)
        set par(leading: 0.35em)
        dato[
          #if g.simetria.len() > 0 [sim. #g.simetria.join(", ") \ ]
          #if "giro" in g [giro ↔ #nombre(g.giro) \ ]
          #if "cuarto" in g [90° → #nombre(g.cuarto) \ ]
          #if g.encadena [encadena \ ]
          prop. #g.proporcion
        ]
      })
    }),
  )
}

// ── Hoja de pruebas ──
#let fila(f, c) = {
  let g = datos.at(f).at(c)
  let h = 0.75cm
  grid(
    columns: (1.5cm, 4.2cm, 4.2cm, 1.7cm, 1.7cm, 2.2cm),
    column-gutter: 8pt,
    align: (left + horizon,) + (center + horizon,) * 5,
    etiqueta(f, c),
    fl.glyph-band(f, c, 4.2cm, h * 0.8, tinta),
    fl.alternate(f, c, 4.2cm, h * 0.8, rojo),
    fl.mirror4(f, c, 1.5cm, tinta),
    fl.rotate4(f, c, 1.5cm, rojo),
    fl.glyph-frame(2cm, 1.5cm, 0.42cm, f, c, f, c, tinta),
  )
}

#for f in (fl.f1, fl.f2) {
  pagebreak()
  heading(level: 1, text(font: "IM FELL English SC", size: 16pt, tracking: 0.08em)[Pruebas · #f])
  v(2pt)
  grid(
    columns: (1.5cm, 4.2cm, 4.2cm, 1.7cm, 1.7cm, 2.2cm),
    column-gutter: 8pt,
    align: (left,) + (center,) * 5,
    ..([], [banda], [alternada con su giro], [espejo ×4], [giro ×4], [marco]).map(t => text(size: 8pt, style: "italic", fill: gris, t)),
  )
  v(4pt)
  for c in datos.at(f).keys() {
    block(breakable: false, below: 9pt, fila(f, c))
    line(length: 100%, stroke: 0.3pt + gris.transparentize(70%))
  }
}

// ── Orments: una letra, una floritura ──
// `orn[e]` pasa la letra por Orments (Fonts/Orments/Orments.otf): cada letra a-z, A-Z y dígito 0-9 es un motivo
// distinto, no texto legible. Esta hoja dice cuál es cuál.
#pagebreak()
#heading(level: 1, text(font: "IM FELL English SC", size: 16pt, tracking: 0.08em)[Orments · una letra, una floritura])
#v(2pt)
#dato[`orn[letra]`, `orn(size:, fill:)[letra]` — el glifo, a su tamaño natural, bajo la letra que lo pide. Además, `orn[close]`, `orn[open]`, `orn[flower]` y `orn[pilcrow]` dan cuatro fleurons Unicode sueltos.]
#v(8pt)
#let etiqueta-letra(l) = text(font: "IM FELL English", size: 10pt, fill: gris)[#l]
#let orments(letras) = grid(
  columns: (1fr,) * 8, column-gutter: 4pt, row-gutter: 9pt,
  ..letras.clusters().map(l => align(center, {
    box(height: 1.2cm, align(horizon, fl.orn(size: 20pt, fill: tinta)[#l]))
    v(1pt)
    etiqueta-letra(l)
  })),
)
#orments("abcdefghijklmnopqrstuvwxyz")
#v(10pt)
#orments("ABCDEFGHIJKLMNOPQRSTUVWXYZ")
#v(10pt)
#orments("0123456789")
