// Spec, casos 1 y 2 para proof: la forma explícita, el azúcar de lib y un
// preset pasado como función (caso 1) dan la misma página. Tres páginas idénticas.
// Incluye la entrada (`headline`) y los elementos como argumentos.
#import "../src/lib.typ": *
#import "../src/presets/proof/proof.typ": make as proof-fn

#let args = (artboard: "story", author: [B. B. Warfield], work: [Apologética])
#let cuerpo = [
  #headline[Creemos en Cristo porque es]
  #list([racional creer en él,], main[racional])
  #list([no aunque sea], versus[irracional.])
]

#frame(preset: "proof", ..args)[#cuerpo]
#proof(..args)[#cuerpo]
#frame(preset: proof-fn, ..args)[#cuerpo]
