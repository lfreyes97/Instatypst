// REFERENCIA — las cuatro llamadas a `carteles.bauhaus` de v1 (examples/presets/bauhaus.typ)
// que tienen equivalente en v2. Se importa la copia FIJA `@local/instatypst-ref`.
// Sus páginas son el par de las páginas de tests/bauhaus.typ.
// La paleta alternativa (página 5) usa los roles propios de bauhaus, `yellow` y `blue`.
#import "@local/instatypst-ref:0.1.0": carteles, sizes

#let marca = text(font: "Jost", size: 18pt, weight: 700, tracking: 0.12em)[TU MARCA]
#let caso(formato, frase, remate, ..args) = carteles.bauhaus(
  frase, remate, formato: formato,
  autor: [B. B. WARFIELD], fechas: [1851 – 1921], marca: marca, ..args,
)

// 1 — cuadrado, frase larga
#caso(sizes.instagram,
  [El que tiene entendimiento, calcule el número de la bestia. No pide cómputo, pide],
  [SABIDURÍA.],
  etiqueta: [APOCALIPSIS 13:18], planteo: [¿Capacidad o entendimiento?])

// 2 — retrato, el formato de origen
#caso((1080, 1350), [El calvinismo es simplemente la religión en su], [PUREZA.],
  etiqueta: [DEL ENSAYO], planteo: [¿Qué es el calvinismo?])

// 3 — apaisado
#caso(sizes.twitter, [El calvinismo es simplemente la religión en su], [PUREZA.],
  etiqueta: [DEL ENSAYO], planteo: [¿Qué es el calvinismo?])

// 4 — caso límite: cabecera larga, frase larga y sin planteo
#carteles.bauhaus(
  [Si alguna vez ha habido un hombre que entendiera que toda su vida dependía de la gracia soberana de Dios, ese hombre aprendió a decir con el salmista que la salvación es],
  [DEL SEÑOR.], formato: (1080, 1350),
  autor: [CHARLES HADDON SPURGEON], fechas: [1834 – 1892], etiqueta: [SALMO 3:8], marca: marca)

// 5 — story, paleta alternativa por tema (fondo oscuro; usa amarillo y azul)
#caso(sizes.story, [Todo es], [GRACIA.], etiqueta: [UNA PALABRA],
  tema: (fondo: rgb("#14213d"), tinta: rgb("#f4efe3"), suave: rgb("#b8c0d4"),
         acento: rgb("#e63946"), amarillo: rgb("#fca311"), azul: rgb("#4a6fa5")))
