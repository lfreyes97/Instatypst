// mosaic / V2 — los mismos casos del preset de v1, con la sintaxis nueva.
// Cada caso es una página; tests/harness/ref/mosaico.typ es su par en v1.
// (v1: variante "u-inversa" = variant "u-inverted"; frase/etiqueta/remate = main/tag/conclusion;
//  obra = work; arte = art-scale; ancla = anchor.)
#import "../src/lib.typ": *

#let comun = (author: [B. B. Warfield], work: [La imputación])
#let frase = [El que tiene entendimiento, calcule el número de la bestia. No pide cómputo, pide sabiduría: ver con claridad lo que el mundo llama prudencia.]

// 1-3 — las tres variantes, sin texto de cita
#frame(preset: "mosaic", variant: "c", ..comun)[]
#frame(preset: "mosaic", variant: "u", ..comun)[]
#frame(preset: "mosaic", variant: "u-inverted", ..comun)[]

// 4-6 — con texto
#for v in ("c", "u", "u-inverted") {
  frame(preset: "mosaic", variant: v, ..comun)[
    #tag[Apocalipsis 13:18]
    #main[#frase]
    #conclusion[Sabiduría]
  ]
}

// 7 — story, otra paleta por tema
#frame(preset: "mosaic", variant: "u", artboard: "story", ..comun,
  theme: (paper: rgb("#f4f1de"), ink: rgb("#1b1b1b"), quiet: rgb("#8d99ae"),
          accent: rgb("#e9c46a"), deep: rgb("#264653")))[]

// 8-10 — el texto busca el hueco que deja el arte en cada formato
#frame(preset: "mosaic", variant: "u", artboard: "story", ..comun)[
  #tag[Apocalipsis 13:18]
  #main[#frase]
  #conclusion[Sabiduría]
]
#frame(preset: "mosaic", variant: "c", artboard: "instagram", ..comun)[
  #tag[Gracia]
  #main[#frase]
  #conclusion[Fe]
]
#frame(preset: "mosaic", variant: "u-inverted", artboard: "twitter", ..comun)[
  #tag[Apocalipsis 13:18]
  #main[#frase]
  #conclusion[Sabiduría]
]

// 11 — título largo (se parte en dos líneas) y palabra larga (la pila cede)
#frame(preset: "mosaic", variant: "u", ..comun)[
  #tag[La justicia imputada de Cristo]
  #main[Bienaventurados los de limpio corazón.]
  #conclusion[Entendimiento]
]

// 12 — el área de trabajo
#frame(preset: "mosaic", variant: "c", area: 70%, ..comun)[
  #tag[Gracia]
  #main[Bienaventurados los de limpio corazón.]
  #conclusion[Fe]
]
// 13 — la «U» con la lámina al 85 % y apoyada abajo
#frame(preset: "mosaic", variant: "u", art-scale: 0.85, anchor: bottom, ..comun)[
  #tag[Apocalipsis 13:18]
  #main[#frase]
  #conclusion[Sabiduría]
]
// 14 — en apaisado, la lámina a la derecha
#frame(preset: "mosaic", variant: "u", artboard: "twitter", anchor: right, ..comun)[
  #tag[Apocalipsis 13:18]
  #main[#frase]
  #conclusion[Sabiduría]
]
// 15 — `art-scale: auto`
#frame(preset: "mosaic", variant: "c", artboard: "instagram", art-scale: auto, ..comun)[
  #tag[La justicia imputada de Cristo]
  #main[Bienaventurados los de limpio corazón.]
  #conclusion[Entendimiento]
]
