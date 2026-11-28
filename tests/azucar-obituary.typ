// Spec, casos 1 y 2 para obituary: la forma explícita, el azúcar de lib y un
// preset pasado como función (caso 1) dan la misma página. Tres páginas idénticas.
#import "../src/lib.typ": *
#import "../src/presets/obituary/obituary.typ": make as obituary-fn

#let args = (artboard: "instagram", author: [B. B. Warfield], work: [«Redentor» y «redención»])
#let cuerpo = [
  #headline[Redención]
  #subhead[Estamos asistiendo al lecho \ de muerte de una palabra.]
  #prose[Y es triste presenciar la muerte \ de cualquier cosa valiosa.]
]

#frame(preset: "obituary", ..args)[#cuerpo]
#obituary(..args)[#cuerpo]
#frame(preset: obituary-fn, ..args)[#cuerpo]
