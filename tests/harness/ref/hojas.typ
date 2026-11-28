// REFERENCIA — las trece llamadas a `carteles.hojas` de v1 (examples/presets/hojas.typ).
// Se importa la copia FIJA `@local/instatypst-ref`. Sus páginas son el par de las
// páginas de tests/leaves.typ, en el mismo orden.
#import "@local/instatypst-ref:0.1.0": carteles, sizes

#let rotulo = [Company geometric design]
#let frase = [*Lorem ipsum* dolor sit amet, the consectetuer adipiscing elit, sed diam nonummy nibh]
#let flor = (
  composicion: "flor",
  frase: [*Lorem ipsum is a adipiscing business elit.* \ Lorem ipsum dolor sitare amet, consectetuer the adipiscing elit, sed diam],
  rotulo: rotulo, pie: [Abstract \ Design], etiqueta: [Business],
  nota: [Lorem ipsum dolor sitare amet, consectetuer the adipiscing elit, sed.],
)

// 1–3: las tres portadas de la referencia (1080 × 1500)
#let ref = (1080, 1500)
#carteles.hojas([Yellow \ &Blue], formato: ref, ..flor)
#carteles.hojas([Cover \ Gradient \ Shapes], formato: ref, composicion: "diagonal", frase: frase, rotulo: rotulo)
#carteles.hojas([Geo- \ Metric], formato: ref, composicion: "patron", frase: frase, rotulo: [Geometric design])

// 4–6: el retrato por defecto, el cuadrado y la story
#carteles.hojas([Yellow \ &Blue], ..flor)
#carteles.hojas([Cover \ Gradient \ Shapes], formato: sizes.instagram, composicion: "diagonal", frase: frase, rotulo: rotulo)
#carteles.hojas([Geo- \ Metric], formato: sizes.story, composicion: "patron", frase: frase, rotulo: [Geometric design])

// 7–9: apaisado (twitter)
#carteles.hojas([Yellow \ &Blue], formato: sizes.twitter, ..flor)
#carteles.hojas([Cover \ Gradient \ Shapes], formato: sizes.twitter, composicion: "diagonal", frase: frase, rotulo: rotulo)
#carteles.hojas([Geo- \ Metric], formato: sizes.twitter, composicion: "patron", frase: frase, rotulo: [Geometric design])

// 10: paleta propia por tema
#carteles.hojas([Gracia \ sobre gracia], composicion: "patron",
  frase: [*Juan 1:16* — Porque de su plenitud tomamos todos, y gracia sobre gracia.],
  rotulo: [Evangelio de Juan],
  tema: (fondo: rgb("#fbf6ea"), tinta: rgb("#1b1b1b"), suave: rgb("#33302a"),
         acento: rgb("#e76f51"), hondo: rgb("#1f6f78")))

// 11–13: casos límite
#carteles.hojas([El que tiene entendimiento], composicion: "diagonal",
  frase: [*Apocalipsis 13:18.* Aquí hay sabiduría. El que tiene entendimiento, cuente el número de la bestia, pues es número de hombre. Y su número es seiscientos sesenta y seis.],
  rotulo: [Sabiduría y entendimiento])
#carteles.hojas([Sola fide], composicion: "flor", formato: sizes.instagram)
#carteles.hojas([Soli Deo gloria], composicion: "patron", formato: sizes.instagram,
  frase: [Lo que se hace, para la gloria de Dios. Lo que se hace, para la gloria de Dios. Lo que se hace, para la gloria de Dios.])
