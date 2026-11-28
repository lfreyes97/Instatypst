// REFERENCIA — los cinco casos de `gozne` de v1 (examples/presets/gozne.typ).
// Se importa la copia FIJA `@local/instatypst-ref`. Sus páginas son el par de las
// páginas de tests/hinge.typ. El ejemplo de v1 importa `gozne` y `llamada` de la
// raíz del paquete, que no los exporta: viven en `carteles` (src/carteles.typ).
// `llamada` (no traducida) se usa aquí tal cual; en V2 se escribe a mano.
#import "@local/instatypst-ref:0.1.0": carteles
#let gozne = carteles.gozne
#let llamada = carteles.llamada

#let marca = text(font: "Inter", size: 18pt, weight: 700, tracking: 0.12em)[TU MARCA]
#let caso(formato, cita, centro, hojas, ..args) = gozne(
  cita, centro, hojas, formato: formato,
  autor: [B. B. Warfield], obra: [La imputación], marca: marca, ..args,
)

// 1 — apaisado, 3 hojas: la cita de la lámina 07
#caso((1600, 900),
  [#text(fill: rgb("#a8361f"))[\[La imputación\]] es el gozne sobre el cual giran estas tres grandes doctrinas —la pecaminosidad de la raza#llamada(1), la satisfacción de Cristo#llamada(2), la justificación por la fe#llamada(3)— y la guardiana de su pureza.],
  [La \ imputación],
  ([La pecaminosidad \ de la raza], [La satisfacción \ de Cristo], [La justificación \ por la fe]))

// 2 — apaisado grande, 4 hojas, otra paleta
#caso((1920, 1080),
  [La Escritura es necesaria#llamada(1), suficiente#llamada(2), clara#llamada(3) y tiene autoridad#llamada(4) porque Dios mismo habla en ella.],
  [La \ Escritura],
  ([Necesidad], [Suficiencia], [Claridad], [Autoridad]),
  papel: rgb("#eef0ec"), tinta: rgb("#1d2b26"), acento: rgb("#2f6b4f"))

// 3 — retrato, 2 hojas
#caso((1080, 1350),
  [La ley muestra el pecado#llamada(1); el evangelio muestra al Salvador#llamada(2). Confundirlas es perder las dos.],
  [Ley y \ evangelio],
  ([La ley], [El evangelio]))

// 4 — story, 5 hojas
#caso((1080, 1920),
  [La gracia de Dios no es un suceso aislado: elección#llamada(1), llamamiento#llamada(2), justificación#llamada(3), adopción#llamada(4) y glorificación#llamada(5) giran sobre la unión con Cristo.],
  [Unión \ con Cristo],
  ([Elección], [Llamamiento], [Justificación], [Adopción], [Glorificación]))

// 5 — cuadrado, 3 hojas
#caso((1080, 1080),
  [[La imputación] es el gozne sobre el cual giran estas tres grandes doctrinas —la pecaminosidad de la raza#llamada(1), la satisfacción de Cristo#llamada(2), la justificación por la fe#llamada(3)— y la guardiana de su pureza.],
  [La \ imputación],
  ([La pecaminosidad \ de la raza], [La satisfacción \ de Cristo], [La justificación \ por la fe]))
