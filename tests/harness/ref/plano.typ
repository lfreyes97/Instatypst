// REFERENCIA — las llamadas a `carteles.plano` de v1 (examples/presets/plano.typ).
// Se importa la copia FIJA `@local/instatypst-ref`. Sus páginas son el par de las
// páginas de tests/blueprint.typ.
// Dos casos se adaptan: `cota: [ANCHO LIBRE]` (página 2) y `cota: none, cajetin: false,
// marcas: false` (página 3) piden apagar o rotular recursos (dimension, title-block,
// marks) que V2 aún no tiene; aquí van con la cota, el cajetín y las marcas por defecto.
#import "@local/instatypst-ref:0.1.0": carteles, sizes

#let marca = text(font: "Inter", size: 18pt, weight: 700, tracking: 0.12em, fill: rgb("#e8f0ff"))[TU MARCA]

// 1 — retrato: la lámina por omisión
#carteles.plano(
  [El amor es el gran ensanchador.],
  autor: [B. B. Warfield], obra: [Fortalecimiento espiritual], marca: marca,
)

// 2 — cuadrado, palabra en acento (sin rótulo en la cota)
#carteles.plano(
  [La fe no se opone a la razón: la ensancha.],
  formato: sizes.instagram, autor: [B. B. Warfield], obra: [Fe y razón],
  destacar: ("ensancha",), acento: rgb("#ffb877"), marca: marca,
)

// 3 — apaisado, plano claro (blueprint invertido), con cota, cajetín y marcas
#carteles.plano(
  [Todo es gracia.],
  formato: sizes.twitter, fondo: rgb("#f3f1e8"), linea: rgb("#1d3b8b"),
)
