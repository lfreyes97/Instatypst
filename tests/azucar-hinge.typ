// Spec, casos 1 y 2 para hinge: la forma explícita, el azúcar de lib y un preset
// pasado como función (caso 1) dan la misma página. Tres páginas idénticas.
#import "../src/lib.typ": *
#import "../src/presets/hinge/hinge.typ": make as hinge-fn

#let args = (artboard: (1080, 1350), author: [B. B. Warfield], work: [La imputación])
#let cuerpo = [
  #quote[La ley muestra el pecado#super(typographic: false, size: 0.62em, "1")<hinge-callout>; el evangelio muestra al Salvador#super(typographic: false, size: 0.62em, "2")<hinge-callout>.]
  #pivot[Ley y \ evangelio]
  #list([La ley], [El evangelio])
]

#frame(preset: "hinge", ..args)[#cuerpo]
#hinge(..args)[#cuerpo]
#frame(preset: hinge-fn, ..args)[#cuerpo]
