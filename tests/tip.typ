// Los cuatro casos de v1 (examples/presets/consejo.typ) en sintaxis V2, una página por caso.
// Referencia: tests/harness/ref/consejo.typ.
#import "../src/lib.typ": *

#let marca = text(font: "Jost", size: 26pt, weight: 700, tracking: 0.1em)[\@IGLESIARAAH]

// 1 — retrato (4:5), con todo
#tip(brand: marca)[
  #numeral[3]
  #tag[Consejo 3]
  #headline[Ora antes de decidir]
  #prose[Antes de pedir consejo a los demás, preséntale tu necesidad a Dios y espera en su Palabra.]
]

// 2 — story (9:16)
#tip(artboard: (1080, 1920), brand: marca)[
  #numeral[7]
  #tag[Hábito 7]
  #headline[Lee la Escritura en voz alta]
  #prose[Oír la Palabra afirma lo que la vista deja pasar.]
]

// 3 — cuadrado, dos dígitos y título largo
#tip(artboard: (1080, 1080), brand: marca)[
  #numeral[12]
  #tag[Paso 12]
  #headline[Perdona pronto, aunque no te lo hayan pedido]
]

// 4 — apaisado, solo número y título, con un tema propio (azul)
#tip(
  artboard: (1600, 900), brand: marca,
  theme: (paper: rgb("#1d4ed8"), ink: rgb("#ffffff"), quiet: rgb("#dbe7ff")),
)[
  #numeral[1]
  #headline[Todo comienza con la gracia]
]
