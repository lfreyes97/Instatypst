// Spec, casos 1 y 2 para swiss: la forma explícita, el azúcar de lib y un
// preset pasado como función (caso 1) dan la misma página. Tres páginas idénticas.
#import "../src/lib.typ": *
#import "../src/presets/swiss/swiss.typ": make as swiss-fn

#let args = (artboard: "story", author: [B. B. WARFIELD], dates: [1851 – 1921])
#let cuerpo = [
  #tag[DEL ENSAYO]
  #subhead[¿Qué es el calvinismo?]
  #main[El calvinismo es simplemente la religión en su]
  #conclusion[PUREZA.]
]

#frame(preset: "swiss", ..args)[#cuerpo]
#swiss(..args)[#cuerpo]
#frame(preset: swiss-fn, ..args)[#cuerpo]
