// Spec, casos 1 y 2 para contrast: la forma explícita, el azúcar de lib y un
// preset pasado como función (caso 1) dan la misma página. Tres páginas idénticas.
#import "../src/lib.typ": *
#import "../src/presets/contrast/contrast.typ": make as contrast-fn

#let args = (artboard: "story", author: [B. B. Warfield], work: [La imputación])
#let cuerpo = [
  #headline[Ley y evangelio]
  #versus[
    #tag[La ley]
    #subhead[Muestra el pecado]
    - Cierra toda boca
    - No puede dar vida
  ]
  #versus[
    #tag[El evangelio]
    #subhead[Da al Salvador]
    - Abre la boca para alabar
    - Da vida por el Espíritu
  ]
]

#frame(preset: "contrast", ..args)[#cuerpo]
#contrast(..args)[#cuerpo]
#frame(preset: contrast-fn, ..args)[#cuerpo]
