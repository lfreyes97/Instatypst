// REFERENCIA — las cuatro llamadas a `carteles.cita-orlada` de v1
// (examples/presets/orlas.typ). Se importa la copia FIJA `@local/instatypst-ref`.
// Sus páginas son el par de las páginas de tests/bordered-quote.typ.
#import "@local/instatypst-ref:0.1.0": carteles

#let mag = (encabezado: [Magnalia Dei], autor: [Herman Bavinck])

// 1 — cuadrado, vino, tamaño dado
#carteles.cita-orlada(..mag, fuente: [Magnalia Dei, cap. I · El sumo bien], tema: "vino", tamano: 70pt)[
  El hombre es un enigma que solo halla su solución en Dios.
]
// 2 — papel, orla arriba, cadena cartuchos
#carteles.cita-orlada(..mag, fuente: [Magnalia Dei, cap. I · El sumo bien], tema: "papel", orla: "arriba", cadena: "cartuchos")[
  El hombre es un enigma que solo halla su solución en Dios.
]
// 3 — vertical, orla arriba y abajo, cadena follaje
#carteles.cita-orlada(..mag, fuente: [Magnalia Dei, cap. I · El sumo bien], formato: (1080, 1350), tema: "vino", orla: "arriba-abajo", cadena: "follaje")[
  Pero la Escritura comprende ambas cosas, arrojando luz sobre el hombre y la humanidad,
  resolviendo contradicciones, disipando nieblas y descubriendo verdades ocultas.
]
// 4 — orla solo abajo, cadena flores
#carteles.cita-orlada(..mag, fuente: [Magnalia Dei, cap. I], tema: "vino", orla: "abajo", cadena: "flores")[
  El hombre es un enigma que solo halla su solución en Dios.
]
