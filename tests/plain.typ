// plain / V2 — los casos del preset, con la sintaxis de la spec.
// Página 1: el lienzo (variant: auto). Páginas 2 a 6: variant "post", cuyo par en v1
// es tests/harness/ref/liso.typ (`carteles.liso`).
#import "../src/lib.typ": *

#let marca = text(font: "Inter", size: 18pt, weight: 700, tracking: 0.12em)[TU MARCA]
#let largo = [El que tiene entendimiento, calcule el número de la bestia. No pide cómputo, pide sabiduría: ver con claridad lo que el mundo llama prudencia.]
#let oscuro = (paper: rgb("#141414"), ink: white)

// 1 — el caso mínimo (Spec, caso 4)
#frame[Hola Lola]

// 2 — lo que en v1 era liso por defecto: fondo oscuro, texto ajustado, autor y marca
#frame(variant: "post", theme: oscuro, fonts: "Hanken Grotesk")[
  #main(size: auto, weight: 700, tracking: -0.02em)[Todo es gracia.]
  #author[B. B. Warfield]
  #brand[#marca]
]

// 3 — con epígrafe
#frame(variant: "post", theme: oscuro, fonts: "Hanken Grotesk")[
  #epigraph(source: [Calvino])[La gracia no destruye la naturaleza: la perfecciona.]
  #main(size: auto, weight: 700, tracking: -0.02em)[Todo es gracia.]
  #author[B. B. Warfield]
  #brand[#marca]
]

// 4 — story, centrado, tamaño fijo y peso regular
#frame(variant: "post", artboard: "story", theme: oscuro, fonts: "Hanken Grotesk")[
  #main(size: 120, weight: 400, tracking: -0.02em, align: center)[Todo es gracia.]
  #author[B. B. Warfield]
]

// 5 — un texto largo que el ajuste tiene que achicar
#frame(variant: "post", theme: oscuro, fonts: "Hanken Grotesk")[
  #main(size: auto, weight: 700, tracking: -0.02em)[#largo]
  #author[B. B. Warfield]
  #brand[#marca]
]

// 6 — papel claro y cuadrado (la tinta es la de siempre: negra)
#frame(variant: "post", artboard: "instagram", fonts: "Hanken Grotesk")[
  #main(size: auto, weight: 700, tracking: -0.02em)[La constancia entrena al algoritmo.]
  #brand[#marca]
]
