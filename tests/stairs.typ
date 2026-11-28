// stairs / V2 — los mismos casos del preset de v1, con la sintaxis nueva.
// Cada caso es una página; tests/harness/ref/escalera.typ es su par en v1.
// Un grupo es un `list`; un peldaño con estilo propio lleva un `main` con sus
// propiedades; `main` suelto lleva los valores base y la alineación del clímax.
#import "../src/lib.typ": *

#let marca = text(size: 18pt, weight: 600, tracking: 0.12em, fill: rgb("#b9cfc3"))[TU MARCA]
#let comun = (author: [B. B. WARFIELD], work: [La teología de Calvino], brand: [#marca])

// En grupos: cada grupo vuelve a empezar su escalón desde el margen.
// (Dos listas de `- …` seguidas serían una sola: cada grupo es una llamada `list`.)
#let calvino = [
  #list(
    main(size: 64)[El calvinista es el hombre],
    main(size: 104, weight: 600, tracking: -0.01em)[que ve a Dios],
  )
  #list(
    main(style: "italic")[detrás de todos],
    main(style: "italic")[los fenómenos,],
  )
  #list(
    main(size: 56, fill: "quiet")[y en todo lo que ocurre],
    main(size: 56, fill: "quiet")[reconoce],
  )
]

// Plano: una sola escalera que baja en diagonal.
#let fe = [
  - No es la fe
  - #main(style: "italic")[la que salva,]
  - #main(size: 96, weight: 600)[sino Cristo]
  - #main(fill: "quiet")[por medio de ella;]
  - #main(fill: "quiet")[la fe es solo la mano]
]
#let noche = (paper: rgb("#1b1530"), accent: rgb("#ffb4a2"))

// 1 — story
#frame(preset: "stairs", artboard: "story", ..comun)[
  #calvino
  #conclusion[la mano \ de Dios,]
  #coda[obrando su voluntad.]
]

// 2 — retrato
#frame(preset: "stairs", artboard: "retrato", ..comun)[
  #calvino
  #conclusion[la mano \ de Dios,]
  #coda[obrando su voluntad.]
]

// 3 — cuadrado, clímax a la izquierda
#frame(preset: "stairs", artboard: "cuadrado", theme: noche, ..comun)[
  #main(align: left)[]
  #fe
  #conclusion[que la recibe.]
]

// 4 — diapositiva 16:9 chica
#frame(preset: "stairs", artboard: "twitter", ..comun)[
  #calvino
  #conclusion[la mano de Dios,]
  #coda[obrando su voluntad.]
]

// 5 — diapositiva 16:9 Full HD, clímax a la derecha
#frame(preset: "stairs", artboard: (1920, 1080), theme: noche, ..comun)[
  #main(align: right)[]
  #fe
  #conclusion[que la recibe.]
]
