// timeline / V2 — los mismos casos del preset de v1, con la sintaxis nueva.
// Cada caso es una página; tests/harness/ref/linea-tiempo.typ es su par en v1.
// Las estaciones son una lista (`- …`); la conclusión es v1 `remate`.
#import "../src/lib.typ": *

#let marca = text(font: "Jost", size: 20pt, weight: 600, tracking: 0.12em)[TU MARCA]
#let comun = (author: [B. B. Warfield], work: [La polémica del pedobautismo], brand: [#marca])

// 1 — retrato, 2 + conclusión (la lámina 16)
#frame(preset: "timeline", artboard: (1080, 1350), origin: [Abraham · Génesis 17], end: [Hoy], ..comun)[
  - Dios estableció su Iglesia en los días de Abraham y puso en ella a los hijos.
  - Deben permanecer allí hasta que Él los saque.
  #conclusion[Él en ninguna parte los ha sacado.]
]

// 2 — story: sobra alto, la letra crece y el aire no pasa de 4 cuerpos
#frame(preset: "timeline", artboard: (1080, 1920), origin: [Abraham · Génesis 17], end: [Hoy], ..comun)[
  - Dios estableció su Iglesia en los días de Abraham y puso en ella a los hijos.
  - Deben permanecer allí hasta que Él los saque.
  #conclusion[Él en ninguna parte los ha sacado.]
]

// 3 — cuadrado, 2 sin conclusión
#frame(preset: "timeline", artboard: (1080, 1080), origin: [Pentecostés · Hechos 2], end: [Hoy], ..comun)[
  - La promesa es para vosotros y para vuestros hijos.
  - y para todos los que están lejos.
]

// 4 — cuadrado, 5 + conclusión: se achica para que quepan
#frame(preset: "timeline", artboard: (1080, 1080), origin: [Génesis 1], end: [Hoy], ..comun)[
  - En el principio creó Dios los cielos y la tierra.
  - Llamó a Abraham y le prometió una descendencia.
  - Dio la Ley en el Sinaí.
  - Envió a su Hijo, nacido de mujer.
  - Derramó su Espíritu en Pentecostés.
  #conclusion[Y volverá.]
]

// 5 — apaisado, 2 + conclusión: la línea sigue vertical, el texto se ensancha
#frame(preset: "timeline", artboard: (1600, 900), origin: [Abraham · Génesis 17], end: [Hoy], ..comun)[
  - Dios estableció su Iglesia en los días de Abraham y puso en ella a los hijos.
  - Deben permanecer allí hasta que Él los saque.
  #conclusion[Él en ninguna parte los ha sacado.]
]
