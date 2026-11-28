// hinge / V2 — los mismos casos del preset de v1 (gozne), con la sintaxis nueva.
// Cada caso es una página; tests/harness/ref/gozne.typ es su par en v1.
// La cita es un `quote`, las hojas un `list` y el centro del diagrama un `pivot`.
// `llamada` de v1 no está traducida: aquí es una cifra volada con la etiqueta
// `<hinge-callout>`, que el preset colorea.
#import "../src/lib.typ": *

#let callout(n) = [#super(typographic: false, size: 0.62em, str(n))<hinge-callout>]

#let marca = text(font: "Inter", size: 18pt, weight: 700, tracking: 0.12em)[TU MARCA]
#let caso(artboard, cita, centro, hojas, ..args) = frame(
  preset: "hinge", artboard: artboard,
  author: [B. B. Warfield], work: [La imputación], brand: marca, ..args,
)[
  #quote(cita)
  #pivot(centro)
  #list(..hojas)
]

// 1 — apaisado, 3 hojas: la cita de la lámina 07
#caso((1600, 900),
  [#text(fill: rgb("#a8361f"))[\[La imputación\]] es el gozne sobre el cual giran estas tres grandes doctrinas —la pecaminosidad de la raza#callout(1), la satisfacción de Cristo#callout(2), la justificación por la fe#callout(3)— y la guardiana de su pureza.],
  [La \ imputación],
  ([La pecaminosidad \ de la raza], [La satisfacción \ de Cristo], [La justificación \ por la fe]))

// 2 — apaisado grande, 4 hojas, otra paleta
#caso((1920, 1080),
  [La Escritura es necesaria#callout(1), suficiente#callout(2), clara#callout(3) y tiene autoridad#callout(4) porque Dios mismo habla en ella.],
  [La \ Escritura],
  ([Necesidad], [Suficiencia], [Claridad], [Autoridad]),
  theme: (paper: rgb("#eef0ec"), ink: rgb("#1d2b26"), accent: rgb("#2f6b4f")))

// 3 — retrato, 2 hojas
#caso((1080, 1350),
  [La ley muestra el pecado#callout(1); el evangelio muestra al Salvador#callout(2). Confundirlas es perder las dos.],
  [Ley y \ evangelio],
  ([La ley], [El evangelio]))

// 4 — story, 5 hojas
#caso((1080, 1920),
  [La gracia de Dios no es un suceso aislado: elección#callout(1), llamamiento#callout(2), justificación#callout(3), adopción#callout(4) y glorificación#callout(5) giran sobre la unión con Cristo.],
  [Unión \ con Cristo],
  ([Elección], [Llamamiento], [Justificación], [Adopción], [Glorificación]))

// 5 — cuadrado, 3 hojas
#caso((1080, 1080),
  [[La imputación] es el gozne sobre el cual giran estas tres grandes doctrinas —la pecaminosidad de la raza#callout(1), la satisfacción de Cristo#callout(2), la justificación por la fe#callout(3)— y la guardiana de su pureza.],
  [La \ imputación],
  ([La pecaminosidad \ de la raza], [La satisfacción \ de Cristo], [La justificación \ por la fe]))
