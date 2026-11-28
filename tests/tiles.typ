// tiles / V2 — los mismos casos del preset de v1, con la sintaxis nueva.
// Cada caso es una página; tests/harness/ref/teselas.typ es su par en v1.
// (v1: frase/etiqueta/remate/autor = main/tag/conclusion/author; cuerpo = main(size:).)
#import "../src/lib.typ": *

#let marca = text(font: "Outfit", size: 14pt, weight: 700, tracking: 0.12em)[TU MARCA]
#let frase = [El que tiene entendimiento, calcule el número de la bestia. No pide cómputo, pide sabiduría: ver con claridad lo que el mundo llama prudencia.]

// 1 — el retrato 1080×1350, con autor
#frame(preset: "tiles", author: [B. B. Warfield], brand: marca)[
  #tag[Apocalipsis 13:18]
  #main[#frase]
  #conclusion[Sabiduría]
]

// 2 — cuadrado
#frame(preset: "tiles", artboard: "instagram")[
  #tag[Sabiduría]
  #main[#frase]
  #conclusion[Pureza]
]

// 3 — story, paleta propia por tema
#frame(preset: "tiles", artboard: "story",
  theme: (paper: rgb("#fbfaf5"), ink: rgb("#14213d"), quiet: rgb("#5b6478"),
          accent: rgb("#e76f51"), deep: rgb("#264653"), light: rgb("#f4e3b1")))[
  #tag[Gracia]
  #main[#frase]
  #conclusion[Gracia]
]

// 4 — sin párrafo corto: la frase larga se achica para caber
#frame(preset: "tiles", author: [Autor])[
  #tag[Una frase muy larga]
  #main[#frase #frase]
  #conclusion[Fe]
]

// 5 — palabra larga: la pila se escala; el tamaño mayor del párrafo, como `cuerpo: 9`
// (en el retrato la lámina de 300 × 425 mide 1350/425 u por unidad: 9 unidades = 9 · 1350 / 425 u)
#frame(preset: "tiles")[
  #tag[Tres palabras]
  #main(size: 9 * 1350 / 425)[#frase]
  #conclusion[Entendimiento]
]
