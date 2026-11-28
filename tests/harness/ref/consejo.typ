// REFERENCIA — las cuatro llamadas a `carteles.consejo` de v1 (examples/presets/consejo.typ).
// Se importa la copia FIJA `@local/instatypst-ref`. El ejemplo de v1 importa `consejo` de la
// raíz del paquete, que no lo exporta: aquí se toma de `carteles` (carteles.consejo).
// Sus páginas son el par de las páginas de tests/tip.typ.
#import "@local/instatypst-ref:0.1.0": carteles

#let marca = text(font: "Jost", size: 26pt, weight: 700, tracking: 0.1em)[\@IGLESIARAAH]

// 1 — retrato (4:5), con todo
#carteles.consejo(
  3, [Ora antes de decidir],
  etiqueta: [Consejo 3],
  texto: [Antes de pedir consejo a los demás, preséntale tu necesidad a Dios y espera en su Palabra.],
  marca: marca,
)

// 2 — story (9:16)
#carteles.consejo(
  7, [Lee la Escritura en voz alta],
  formato: (1080, 1920), etiqueta: [Hábito 7],
  texto: [Oír la Palabra afirma lo que la vista deja pasar.], marca: marca,
)

// 3 — cuadrado, dos dígitos y título largo
#carteles.consejo(
  12, [Perdona pronto, aunque no te lo hayan pedido],
  formato: (1080, 1080), etiqueta: [Paso 12], marca: marca,
)

// 4 — apaisado, solo número y título, con un tema propio (azul)
#carteles.consejo(
  1, [Todo comienza con la gracia],
  formato: (1600, 900), marca: marca,
  tema: (fondo: rgb("#1d4ed8"), tinta: rgb("#ffffff"), suave: rgb("#dbe7ff")),
)
