// Spec, casos 1 y 2 para bauhaus: la forma explícita, el azúcar de lib y un
// preset pasado como función (caso 1) dan la misma página. Tres páginas idénticas.
#import "../src/lib.typ": *
#import "../src/presets/bauhaus/bauhaus.typ": make as bauhaus-fn

#let args = (artboard: "story", author: [B. B. WARFIELD], dates: [1851 – 1921])
#let cuerpo = [
  #tag[DEL ENSAYO]
  #subhead[¿Qué es el calvinismo?]
  #main[El calvinismo es simplemente la religión en su]
  #conclusion[PUREZA.]
]

#frame(preset: "bauhaus", ..args)[#cuerpo]
#bauhaus(..args)[#cuerpo]
#frame(preset: bauhaus-fn, ..args)[#cuerpo]
