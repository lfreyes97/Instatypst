// proof / V2 — los mismos casos del preset de v1, con la sintaxis nueva.
// Cada caso es una página; tests/harness/ref/proof.typ es su par en v1.
// Un grupo es un `list`; `main[…]` marca el renglón que se sostiene (v1 `afirma`)
// y `versus[…]` el que se niega (v1 `niega`).
#import "../src/lib.typ": *

// `rayar` de v1 (tachado en línea): sin recurso con nombre todavía, se copia aquí.
#let rayar(cuerpo, color: rgb("#d0342c"), trazo: "recto", grosor: auto, vaciar: none) = {
  let cuerpo = if vaciar == none { cuerpo } else { text(fill: vaciar.fondo, stroke: vaciar.contorno, cuerpo) }
  if trazo == "recto" {
    let g = if grosor == auto { 0.053em } else { grosor }
    strike(stroke: g + color, offset: -0.26em, extent: 0.08em, cuerpo)
  } else {
    let g = if grosor == auto { 0.086em } else { grosor }
    box(context {
      let w = measure(cuerpo).width
      cuerpo
      place(top + left, line(
        start: (-0.24em, 0.52em), end: (w + 0.28em, 0.34em),
        stroke: (paint: color, thickness: g, cap: "round"),
      ))
    })
  }
}

#let marca = text(font: "DM Mono", size: 18pt, fill: rgb("#f4f1ea"))[TU MARCA]
#let ir = rayar(color: rgb("#f2b33d"), vaciar: (fondo: rgb("#0d1014"), contorno: 3.5pt + rgb("#8b95a1")))[ir]
#let comun = (author: [B. B. Warfield], work: [Apologética], brand: marca)
#let racional = [
  #list([Creemos en Cristo porque es], main[racional], [creer en él,])
  #list([no aunque sea], versus[#ir#text(fill: rgb("#8b95a1"))[racional.]])
]

// 1 — dos grupos, prefijo vaciado y tachado recto, cuadrado
#frame(preset: "proof", artboard: "instagram", ..comun)[#racional]
// 2 — vertical
#frame(preset: "proof", artboard: "story", ..comun)[#racional]
// 3 — apaisado
#frame(preset: "proof", artboard: "twitter", ..comun)[#racional]

// 4 — un solo grupo, tachado a lápiz
#frame(preset: "proof", artboard: "instagram", ..comun)[
  #list(
    [Si Dios es soberano,], [y el hombre es responsable,], [entonces la gracia es],
    main[eficaz],
    [y no un mero],
    versus[#rayar(trazo: "lapiz")[intento.]],
  )
]
