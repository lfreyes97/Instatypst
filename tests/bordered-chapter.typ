// bordered-chapter / V2 — los mismos casos del preset de v1 (capitulo-orlado),
// con la sintaxis nueva. Cada caso es una página; tests/harness/ref/bordered-chapter.typ
// es su par en v1. `numero` es `numeral`, `titulo` `headline`, `subtitulo` `subhead`.
#import "../src/lib.typ": *

// 1 — cuadrado, vino, orla columna
#frame(preset: "bordered-chapter", work: [Magnalia Dei], author: [H. Bavinck], theme: "vino", border: "columna")[
  #numeral[1]
  #headline[El sumo bien]
  #subhead[El sumo bien del hombre es solo Dios]
]
// 2 — historia, papel, orla lateral, cadena cartuchos
#frame(preset: "bordered-chapter", work: [Magnalia Dei], author: [H. Bavinck], artboard: "story", theme: "papel", border: "lateral", chain: "cartuchos")[
  #numeral[2]
  #headline[El conocimiento \ de Dios]
]
