// swiss / V2 — los mismos cuatro casos del preset de v1, con la sintaxis nueva.
// Cada caso es una página; tests/harness/ref/suizo.typ es su par en v1.
#import "../src/lib.typ": *

#let marca = text(font: "Inter", size: 18pt, weight: 700, tracking: 0.12em)[TU MARCA]
#let comun = (author: [B. B. WARFIELD], years: [1851 – 1921], brand: [#marca])

// 1 — cuadrado, frase larga
#frame(preset: "swiss", artboard: "instagram", ..comun)[
  #tag[APOCALIPSIS 13:18]
  #subhead[¿Capacidad o entendimiento?]
  #main[El que tiene entendimiento, calcule el número de la bestia. No pide cómputo, pide]
  #conclusion[SABIDURÍA.]
]

// 2 — story, otro acento
#frame(preset: "swiss", artboard: "story", accent: rgb("#1d4ed8"), ..comun)[
  #tag[DEL ENSAYO]
  #subhead[¿Qué es el calvinismo?]
  #main[El calvinismo es simplemente la religión en su]
  #conclusion[PUREZA.]
]

// 3 — retrato, sin planteo, frase mínima
#frame(preset: "swiss", artboard: "portrait", ..comun)[
  #tag[UNA PALABRA]
  #main[Todo es]
  #conclusion[GRACIA.]
]

// 4 — apaisado
#frame(preset: "swiss", artboard: "twitter", ..comun)[
  #tag[DEL ENSAYO]
  #subhead[¿Qué es el calvinismo?]
  #main[El calvinismo es simplemente la religión en su]
  #conclusion[PUREZA.]
]
