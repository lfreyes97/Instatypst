// REFERENCIA — las dos llamadas a `carteles.pregunta-orlada` de v1
// (examples/presets/orlas.typ). Se importa la copia FIJA `@local/instatypst-ref`.
// Sus páginas son el par de las páginas de tests/bordered-question.typ.
#import "@local/instatypst-ref:0.1.0": carteles

// 1 — cuadrado, papel, orla izquierda, cadena ojivas
#carteles.pregunta-orlada(fuente: [Magnalia Dei, cap. I], tema: "papel", orla: "izquierda", cadena: "ojivas")[
  ¿Qué distingue a los humanos de otras criaturas en su capacidad de reconocer y buscar el sumo bien?
]
// 2 — vertical, vino, sin orla, con pista
#carteles.pregunta-orlada(fuente: [Magnalia Dei, cap. I], formato: (1080, 1350), tema: "vino", orla: "ninguna",
  pista: [Considere los atributos únicos de los humanos, como la razón y el intelecto.])[
  ¿Qué distingue a los humanos de otras criaturas en su capacidad de reconocer y buscar el sumo bien?
]
