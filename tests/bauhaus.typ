// bauhaus / V2 — los mismos casos del preset de v1, con la sintaxis nueva.
// Cada caso es una página; tests/harness/ref/bauhaus.typ es su par en v1.
// (La paleta alternativa de v1 queda fuera: pide los roles extra amarillo/azul.)
#import "../src/lib.typ": *

#let marca = text(font: "Jost", size: 18pt, weight: 700, tracking: 0.12em)[TU MARCA]
#let comun = (author: [B. B. WARFIELD], dates: [1851 – 1921], brand: [#marca])

// 1 — cuadrado, frase larga
#frame(preset: "bauhaus", artboard: "instagram", ..comun)[
  #tag[APOCALIPSIS 13:18]
  #subhead[¿Capacidad o entendimiento?]
  #main[El que tiene entendimiento, calcule el número de la bestia. No pide cómputo, pide]
  #conclusion[SABIDURÍA.]
]

// 2 — retrato, el formato de origen
#frame(preset: "bauhaus", artboard: "portrait", ..comun)[
  #tag[DEL ENSAYO]
  #subhead[¿Qué es el calvinismo?]
  #main[El calvinismo es simplemente la religión en su]
  #conclusion[PUREZA.]
]

// 3 — apaisado
#frame(preset: "bauhaus", artboard: "twitter", ..comun)[
  #tag[DEL ENSAYO]
  #subhead[¿Qué es el calvinismo?]
  #main[El calvinismo es simplemente la religión en su]
  #conclusion[PUREZA.]
]

// 4 — caso límite: cabecera larga, frase larga y sin planteo
#frame(preset: "bauhaus", artboard: "portrait",
  author: [CHARLES HADDON SPURGEON], dates: [1834 – 1892], brand: [#marca])[
  #tag[SALMO 3:8]
  #main[Si alguna vez ha habido un hombre que entendiera que toda su vida dependía de la gracia soberana de Dios, ese hombre aprendió a decir con el salmista que la salvación es]
  #conclusion[DEL SEÑOR.]
]

// 5 — story, paleta alternativa por tema: los roles propios `yellow` y `blue`
// pasan por modules/color como los cinco
#frame(preset: "bauhaus", artboard: "story",
  author: [B. B. WARFIELD], dates: [1851 – 1921], brand: [#marca],
  theme: (paper: rgb("#14213d"), ink: rgb("#f4efe3"), quiet: rgb("#b8c0d4"),
          accent: rgb("#e63946"), yellow: rgb("#fca311"), blue: rgb("#4a6fa5")))[
  #tag[UNA PALABRA]
  #main[Todo es]
  #conclusion[GRACIA.]
]
