// mosaico / ORIGINAL (v1) — las mismas llamadas con `carteles.mosaico` directo.
#import "@local/instatypst-ref:0.1.0": *

#let frase = [El que tiene entendimiento, calcule el número de la bestia. No pide cómputo, pide sabiduría: ver con claridad lo que el mundo llama prudencia.]
#let caso(variante, ..args) = carteles.mosaico(autor: [B. B. Warfield], obra: [La imputación], variante: variante, ..args)

#caso("c")
#caso("u")
#caso("u-inversa")

#caso("c", frase: frase, etiqueta: [Apocalipsis 13:18], remate: [Sabiduría])
#caso("u", frase: frase, etiqueta: [Apocalipsis 13:18], remate: [Sabiduría])
#caso("u-inversa", frase: frase, etiqueta: [Apocalipsis 13:18], remate: [Sabiduría])

#caso("u", formato: sizes.story,
  tema: (fondo: rgb("#f4f1de"), tinta: rgb("#1b1b1b"), suave: rgb("#8d99ae"), acento: rgb("#e9c46a"), hondo: rgb("#264653")))
#caso("c", formato: sizes.instagram, frase: frase, etiqueta: [Gracia], remate: [Fe])
#caso("u-inversa", formato: sizes.twitter, frase: frase, etiqueta: [Apocalipsis 13:18], remate: [Sabiduría])
