// Spec, casos 1 y 2 para leaves: la forma explícita, el azúcar de lib y un
// preset pasado como función (caso 1) dan la misma página. Tres páginas idénticas.
#import "../src/lib.typ": *
#import "../src/presets/leaves/leaves.typ": make as leaves-fn

#let args = (artboard: "story", variant: "diagonal", caption: [Company geometric design])
#let cuerpo = [
  #headline[Cover \ Gradient \ Shapes]
  #prose[*Lorem ipsum* dolor sit amet, the consectetuer adipiscing elit, sed diam nonummy nibh]
]

#frame(preset: "leaves", ..args)[#cuerpo]
#leaves(..args)[#cuerpo]
#frame(preset: leaves-fn, ..args)[#cuerpo]
