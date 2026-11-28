// REFERENCIA — las cuatro llamadas a `carteles.demostracion` de v1
// (examples/presets/demostracion.typ). Se importa la copia FIJA `@local/instatypst-ref`.
// Sus páginas son el par de las páginas de tests/proof.typ.
#import "@local/instatypst-ref:0.1.0": carteles, sizes

#let marca = text(font: "DM Mono", size: 18pt, fill: rgb("#f4f1ea"))[TU MARCA]
#let ir = carteles.rayar(color: rgb("#f2b33d"), vaciar: (fondo: rgb("#0d1014"), contorno: 3.5pt + rgb("#8b95a1")))[ir]
#let caso(formato, grupos, ..args) = carteles.demostracion(
  grupos, formato: formato, autor: [B. B. Warfield], obra: [Apologética], marca: marca, ..args,
)
#let racional = (
  ([Creemos en Cristo porque es], (afirma: [racional]), [creer en él,]),
  ([no aunque sea], (niega: [#ir#text(fill: rgb("#8b95a1"))[racional.]])),
)

// 1 — dos grupos, prefijo vaciado y tachado recto, cuadrado
#caso(sizes.instagram, racional)
// 2 — vertical
#caso(sizes.story, racional)
// 3 — apaisado
#caso(sizes.twitter, racional)

// 4 — un solo grupo, tachado a lápiz
#caso(sizes.instagram, (
  [Si Dios es soberano,], [y el hombre es responsable,], [entonces la gracia es],
  (afirma: [eficaz]),
  [y no un mero],
  (niega: [#carteles.rayar(trazo: "lapiz")[intento.]]),
))
