// Spec, casos 1 y 2 para stairs: la forma explícita, el azúcar de lib y un
// preset pasado como función (caso 1) dan la misma página. Tres páginas idénticas.
// El primero y el segundo no dan artboard: el descriptor declara "story" (el
// formato de escalera en v1).
#import "../src/lib.typ": *
#import "../src/presets/stairs/stairs.typ": make as stairs-fn

#let args = (author: [B. B. WARFIELD], work: [La teología de Calvino])
#let cuerpo = [
  - No es la fe
  - #main(style: "italic")[la que salva,]
  - #main(size: 96, weight: 600)[sino Cristo]
  #conclusion[que la recibe.]
  #coda[obrando su voluntad.]
]

#frame(preset: "stairs", ..args)[#cuerpo]
#stairs(..args)[#cuerpo]
#frame(preset: stairs-fn, artboard: "story", ..args)[#cuerpo]
