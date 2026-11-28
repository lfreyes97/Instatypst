// Spec, casos 1 y 2 para mosaic: la forma explícita, el azúcar de lib y un
// preset pasado como función (caso 1) dan la misma página. Tres páginas idénticas.
#import "../src/lib.typ": *
#import "../src/presets/mosaic/mosaic.typ": make as mosaic-fn

#let args = (artboard: "story", variant: "u", author: [B. B. Warfield], work: [La imputación])
#let cuerpo = [
  #tag[Gracia]
  #main[Bienaventurados los de limpio corazón.]
  #conclusion[Fe]
]

#frame(preset: "mosaic", ..args)[#cuerpo]
#mosaic(..args)[#cuerpo]
#frame(preset: mosaic-fn, ..args)[#cuerpo]
