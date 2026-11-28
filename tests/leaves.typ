// leaves / V2 — los mismos casos del preset de v1 (hojas), con la sintaxis nueva.
// Cada caso es una página; tests/harness/ref/hojas.typ es su par en v1.
// Variantes: flor → flower, diagonal → diagonal, patron → pattern.
#import "../src/lib.typ": *

#let caption-text = [Company geometric design]
#let prose-text = [*Lorem ipsum* dolor sit amet, the consectetuer adipiscing elit, sed diam nonummy nibh]
#let flower-parts = (
  prose: [*Lorem ipsum is a adipiscing business elit.* \ Lorem ipsum dolor sitare amet, consectetuer the adipiscing elit, sed diam],
  caption: caption-text, footer: [Abstract \ Design], tag: [Business],
  note: [Lorem ipsum dolor sitare amet, consectetuer the adipiscing elit, sed.],
)

// 1–3: las tres portadas de la referencia (1080 × 1500)
#let ref = (1080, 1500)
#frame(preset: "leaves", artboard: ref, ..flower-parts)[#headline[Yellow \ &Blue]]
#frame(preset: "leaves", variant: "diagonal", artboard: ref, prose: prose-text, caption: caption-text)[#headline[Cover \ Gradient \ Shapes]]
#frame(preset: "leaves", variant: "pattern", artboard: ref, prose: prose-text, caption: [Geometric design])[#headline[Geo- \ Metric]]

// 4–6: el retrato por defecto, el cuadrado y la story
#frame(preset: "leaves", ..flower-parts)[#headline[Yellow \ &Blue]]
#frame(preset: "leaves", variant: "diagonal", artboard: "instagram", prose: prose-text, caption: caption-text)[#headline[Cover \ Gradient \ Shapes]]
#frame(preset: "leaves", variant: "pattern", artboard: "story", prose: prose-text, caption: [Geometric design])[#headline[Geo- \ Metric]]

// 7–9: apaisado (twitter)
#frame(preset: "leaves", artboard: "twitter", ..flower-parts)[#headline[Yellow \ &Blue]]
#frame(preset: "leaves", variant: "diagonal", artboard: "twitter", prose: prose-text, caption: caption-text)[#headline[Cover \ Gradient \ Shapes]]
#frame(preset: "leaves", variant: "pattern", artboard: "twitter", prose: prose-text, caption: [Geometric design])[#headline[Geo- \ Metric]]

// 10: paleta propia por tema (los cinco roles: paper, ink, quiet, accent, deep)
#frame(preset: "leaves", variant: "pattern",
  prose: [*Juan 1:16* — Porque de su plenitud tomamos todos, y gracia sobre gracia.],
  caption: [Evangelio de Juan],
  theme: (paper: rgb("#fbf6ea"), ink: rgb("#1b1b1b"), quiet: rgb("#33302a"),
          accent: rgb("#e76f51"), deep: rgb("#1f6f78")))[#headline[Gracia \ sobre gracia]]

// 11–13: casos límite
#frame(preset: "leaves", variant: "diagonal",
  prose: [*Apocalipsis 13:18.* Aquí hay sabiduría. El que tiene entendimiento, cuente el número de la bestia, pues es número de hombre. Y su número es seiscientos sesenta y seis.],
  caption: [Sabiduría y entendimiento])[#headline[El que tiene entendimiento]]
#frame(preset: "leaves", artboard: "instagram")[#headline[Sola fide]]
#frame(preset: "leaves", variant: "pattern", artboard: "instagram",
  prose: [Lo que se hace, para la gloria de Dios. Lo que se hace, para la gloria de Dios. Lo que se hace, para la gloria de Dios.])[#headline[Soli Deo gloria]]
