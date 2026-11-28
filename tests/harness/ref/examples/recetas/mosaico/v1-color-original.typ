// mosaico / COLOR ORIGINAL (v1) — los mismos casos con los roles de v1.
#import "@local/instatypst-ref:0.1.0": *
#let ficha = (autor: [B. B. Warfield], obra: [La imputación])

#carteles.mosaico(..ficha, variante: "u", formato: sizes.story,
  tema: (fondo: rgb("#f4f1de"), tinta: rgb("#1b1b1b"), suave: rgb("#8d99ae"), acento: rgb("#e9c46a"), hondo: rgb("#264653")))
#carteles.mosaico(..ficha, variante: "c",
  tema: (fondo: rgb("#f4f1de"), tinta: rgb("#1b1b1b"), acento: rgb("#e9c46a")))
