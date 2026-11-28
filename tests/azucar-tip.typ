// Spec, casos 1 y 2 para tip: la forma explícita, el azúcar de lib y un preset pasado
// como función dan la misma página. Tres páginas idénticas.
#import "../src/lib.typ": *
#import "../src/presets/tip/tip.typ": make as tip-fn

#let args = (artboard: "story", numeral: [7])
#let cuerpo = [
  #tag[Hábito 7]
  #headline[Lee la Escritura en voz alta]
  #prose[Oír la Palabra afirma lo que la vista deja pasar.]
]

#frame(preset: "tip", ..args)[#cuerpo]
#tip(..args)[#cuerpo]
#frame(preset: tip-fn, ..args)[#cuerpo]
