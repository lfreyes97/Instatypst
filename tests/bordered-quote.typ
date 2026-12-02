// bordered-quote / V2 — los mismos casos del preset de v1 (cita-orlada), con la
// sintaxis nueva. Cada caso es una página; tests/harness/ref/bordered-quote.typ
// es su par en v1. `fuente` de v1 es `work`; `firma`, `brand`.
#import "../src/lib.typ": *

#let comun = (headline: [Magnalia Dei], author: [Herman Bavinck])

// 1 — cuadrado, vino, tamaño dado
#frame(preset: "bordered-quote", ..comun, work: [Magnalia Dei, cap. I · El sumo bien], theme: "vino", size: 70pt)[
  #quote[El hombre es un enigma que solo halla su solución en Dios.]
]
// 2 — papel, orla arriba, cadena cartuchos
#frame(preset: "bordered-quote", ..comun, work: [Magnalia Dei, cap. I · El sumo bien], theme: "papel", border: "arriba", chain: "cartuchos")[
  #quote[El hombre es un enigma que solo halla su solución en Dios.]
]
// 3 — vertical, orla arriba y abajo, cadena follaje
#frame(preset: "bordered-quote", ..comun, work: [Magnalia Dei, cap. I · El sumo bien], artboard: "portrait", theme: "vino", border: "arriba-abajo", chain: "follaje")[
  #quote[Pero la Escritura comprende ambas cosas, arrojando luz sobre el hombre y la humanidad,
  resolviendo contradicciones, disipando nieblas y descubriendo verdades ocultas.]
]
// 4 — orla solo abajo, cadena flores
#frame(preset: "bordered-quote", ..comun, work: [Magnalia Dei, cap. I], theme: "vino", border: "abajo", chain: "flores")[
  #quote[El hombre es un enigma que solo halla su solución en Dios.]
]
