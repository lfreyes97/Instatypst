// REFERENCIA — las cinco llamadas a `carteles.liso` de v1, tal como las escribía v1.
// Se importa la copia FIJA `@local/instatypst-ref` (ver harness/instalar-ref.py), no
// ningún checkout. Sus páginas son el par de las páginas 2 a 6 de tests/plain.typ.
#import "@local/instatypst-ref:0.1.0": carteles, sizes

#let marca = text(font: "Inter", size: 18pt, weight: 700, tracking: 0.12em)[TU MARCA]
#let largo = [El que tiene entendimiento, calcule el número de la bestia. No pide cómputo, pide sabiduría: ver con claridad lo que el mundo llama prudencia.]

#carteles.liso([Todo es gracia.], autor: [B. B. Warfield], marca: marca)
#carteles.liso([Todo es gracia.], autor: [B. B. Warfield], marca: marca,
  epigrafe: [La gracia no destruye la naturaleza: la perfecciona.], epigrafe-fuente: [Calvino])
#carteles.liso([Todo es gracia.], autor: [B. B. Warfield], formato: sizes.story, alinear: center, cuerpo: 120pt, peso: 400)
#carteles.liso(largo, autor: [B. B. Warfield], marca: marca)
#carteles.liso([La constancia entrena al algoritmo.], formato: sizes.instagram, fondo: white, marca: marca)
