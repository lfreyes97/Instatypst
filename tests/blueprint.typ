// blueprint / V2 — los mismos casos del preset de v1, con la sintaxis nueva.
// Cada caso es una página; tests/harness/ref/plano.typ es su par en v1.
// (La cota con rótulo y apagar cota, cajetín y marcas quedan fuera: piden los
// recursos dimension, title-block y marks, que aún no existen.)
#import "../src/lib.typ": *

#let marca = text(font: "Inter", size: 18pt, weight: 700, tracking: 0.12em, fill: rgb("#e8f0ff"))[TU MARCA]

// 1 — retrato: la lámina por omisión
#frame(preset: "blueprint", author: [B. B. Warfield], work: [Fortalecimiento espiritual], brand: marca)[
  #prose[El amor es el gran ensanchador.]
]

// 2 — cuadrado, palabra en acento
#frame(preset: "blueprint", artboard: "instagram", author: [B. B. Warfield], work: [Fe y razón],
  highlight: ("ensancha",), accent: rgb("#ffb877"), brand: marca)[
  #prose[La fe no se opone a la razón: la ensancha.]
]

// 3 — apaisado, plano claro (blueprint invertido)
#frame(preset: "blueprint", artboard: "twitter",
  theme: (paper: rgb("#f3f1e8"), ink: rgb("#1d3b8b"), guide: rgb("#1d3b8b"), accent: rgb("#1d3b8b")))[
  #prose[Todo es gracia.]
]

// 4 — un tema que solo da `guide`: el texto y el acento lo siguen, como `linea` en v1
#frame(preset: "blueprint", theme: (guide: rgb("#ffd166")))[#prose[El plano sigue a la línea.]]
#frame(preset: "blueprint", theme: (guide: rgb("#ffd166"), ink: rgb("#ffd166"), accent: rgb("#ffd166")))[#prose[El plano sigue a la línea.]]
