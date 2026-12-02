// obituary / V2 — los mismos casos del preset de v1, con la sintaxis nueva.
// Cada caso es una página; tests/harness/ref/esquela.typ es su par en v1.
#import "../src/lib.typ": *

#let warfield = (author: [B. B. Warfield], work: [«Redentor» y «redención»])
#let frases = [
  #subhead[Estamos asistiendo al lecho \ de muerte de una palabra.]
  #prose[Y es triste presenciar la muerte \ de cualquier cosa valiosa.]
]

// 1 — la lámina: banda de luto y filete
#frame(preset: "obituary", ..warfield)[
  #headline[Redención]
  #frases
]

// 2 — banda de luto con crucetas por dentro
#frame(preset: "obituary", inner: "crosslets", ..warfield)[
  #headline[Redención]
  #frases
]

// 3 — orla de celosía, cuadrado; viñetas por nombre
#frame(preset: "obituary", artboard: "instagram", border: "lattice",
  vignette: "trefoil", footer-vignette: "cross", ..warfield)[
  #headline[Expiación]
  #frases
]

// 4 — historia, orla de ojivas sin filete; nombre largo (se ajusta al ancho)
#frame(preset: "obituary", artboard: "story", border: "ogees", inner: none,
  theme: (paper: rgb("#ece6da")), ..warfield)[
  #headline[Propiciación]
  #frases
]
