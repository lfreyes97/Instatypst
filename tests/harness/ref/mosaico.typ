// REFERENCIA — las quince llamadas a `carteles.mosaico` de v1 (examples/presets/mosaico.typ).
// Se importa la copia FIJA `@local/instatypst-ref`. Sus páginas son el par de las
// páginas de tests/mosaic.typ, en el mismo orden.
#import "@local/instatypst-ref:0.1.0": carteles, sizes

#let caso(variante, ..args) = carteles.mosaico(
  autor: [B. B. Warfield], obra: [La imputación], variante: variante, ..args,
)
#let frase = [El que tiene entendimiento, calcule el número de la bestia. No pide cómputo, pide sabiduría: ver con claridad lo que el mundo llama prudencia.]

// 1-3 — las tres variantes, en el retrato 1080×1350, sin texto de cita
#caso("c")
#caso("u")
#caso("u-inversa")

// 4-6 — con texto, como en teselas: título, párrafo y una palabra pesada apilada
#for v in ("c", "u", "u-inversa") {
  caso(v, frase: frase, etiqueta: [Apocalipsis 13:18], remate: [Sabiduría])
}

// 7 — el mismo motivo en story, con otra paleta por tema
#caso("u", formato: sizes.story,
  tema: (fondo: rgb("#f4f1de"), tinta: rgb("#1b1b1b"), suave: rgb("#8d99ae"),
         acento: rgb("#e9c46a"), hondo: rgb("#264653")))

// 8-10 — el texto busca el hueco que deja el arte en cada formato
#caso("u", formato: sizes.story, frase: frase, etiqueta: [Apocalipsis 13:18], remate: [Sabiduría])
#caso("c", formato: sizes.instagram, frase: frase, etiqueta: [Gracia], remate: [Fe])
#caso("u-inversa", formato: sizes.twitter, frase: frase, etiqueta: [Apocalipsis 13:18], remate: [Sabiduría])

// 11 — título largo (se parte en dos líneas) y palabra larga (la pila cede)
#caso("u", frase: [Bienaventurados los de limpio corazón.], etiqueta: [La justicia imputada de Cristo], remate: [Entendimiento])

// 12 — el área de trabajo
#caso("c", area: 70%, frase: [Bienaventurados los de limpio corazón.], etiqueta: [Gracia], remate: [Fe])
// 13 — la «U» con la lámina al 85 % y apoyada abajo
#caso("u", arte: 0.85, ancla: bottom, frase: frase, etiqueta: [Apocalipsis 13:18], remate: [Sabiduría])
// 14 — en apaisado, la lámina a la derecha
#caso("u", formato: sizes.twitter, ancla: right, frase: frase, etiqueta: [Apocalipsis 13:18], remate: [Sabiduría])
// 15 — `arte: auto`
#caso("c", formato: sizes.instagram, arte: auto, frase: [Bienaventurados los de limpio corazón.], etiqueta: [La justicia imputada de Cristo], remate: [Entendimiento])
