// Spec, caso 2 — el azúcar es exactamente la forma explícita: tres páginas idénticas.
#import "../src/lib.typ": *

#let plain-az = frame.with(preset: "plain")
#let args = (variant: "post", artboard: "story", theme: (paper: black, ink: white))
#let cuerpo = [#main(size: auto, weight: 700)[Todo es gracia.] #author[B. B. Warfield]]

#frame(preset: "plain", ..args)[#cuerpo]
#plain-az(..args)[#cuerpo]
#plain(..args)[#cuerpo]
