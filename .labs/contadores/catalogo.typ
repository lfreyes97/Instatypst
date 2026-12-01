#import "estilos.typ": estilos
#set page(width: 1500pt, height: auto, margin: 56pt, fill: rgb("#f3ece2"))
#set text(font: "Bricolage Grotesque", size: 20pt, fill: rgb("#691322"), lang: "es")
#let ink = rgb("#691322")
#let acc = rgb("#b8864a")
#let total = 8

#text(size: 40pt, weight: 700)[Estilos de contador] \
#text(size: 20pt, fill: ink.transparentize(30%))[Para `pager`. Cada fila: el estilo en las láminas 1, 4 y 8 de una serie de 8.]
#v(24pt)
#let fila(clave, e) = grid(columns: (360pt, 1fr, 1fr, 1fr), column-gutter: 24pt, align: horizon,
  [#text(weight: 700)[#clave · #e.nombre] \ #text(size: 15pt, fill: ink.transparentize(30%))[#e.nota]],
  ..(1, 4, 8).map(i => box(width: 100%, height: 100pt, align(left + horizon, (e.f)(i, total, ink, acc, 26pt)))))
#for (k, e) in estilos {
  fila(k, e)
  line(length: 100%, stroke: 0.5pt + ink.transparentize(75%))
  v(6pt)
}
