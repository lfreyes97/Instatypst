// bordered-question / V2 — los mismos casos del preset de v1 (pregunta-orlada),
// con la sintaxis nueva. Cada caso es una página; tests/harness/ref/bordered-question.typ
// es su par en v1. `texto` es `main`, `fuente` `work`, `pista` `hint`.
#import "../src/lib.typ": *

// 1 — cuadrado, papel, orla izquierda, cadena ojivas
#frame(preset: "bordered-question", work: [Magnalia Dei, cap. I], theme: "papel", border: "izquierda", chain: "ojivas")[
  #main[¿Qué distingue a los humanos de otras criaturas en su capacidad de reconocer y buscar el sumo bien?]
]
// 2 — vertical, vino, sin orla, con pista
#frame(preset: "bordered-question", work: [Magnalia Dei, cap. I], artboard: "portrait", theme: "vino", border: "ninguna",
  hint: [Considere los atributos únicos de los humanos, como la razón y el intelecto.])[
  #main[¿Qué distingue a los humanos de otras criaturas en su capacidad de reconocer y buscar el sumo bien?]
]
