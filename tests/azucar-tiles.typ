// Spec, casos 1 y 2 para tiles: la forma explícita, el azúcar de lib y un
// preset pasado como función (caso 1) dan la misma página. Tres páginas idénticas.
#import "../src/lib.typ": *
#import "../src/presets/tiles/tiles.typ": make as tiles-fn

#let args = (artboard: "story", author: [B. B. Warfield])
#let cuerpo = [
  #tag[Gracia]
  #main[Bienaventurados los de limpio corazón.]
  #conclusion[Fe]
]

#frame(preset: "tiles", ..args)[#cuerpo]
#tiles(..args)[#cuerpo]
#frame(preset: tiles-fn, ..args)[#cuerpo]
