// plain, variant: auto — un elemento sin reglas se dibuja como su cuerpo (Spec, caso 4):
// `#main[Hola]` sale igual que `Hola`, suelto o anidado.
#import "../src/lib.typ": *

#let wine = (paper: rgb("#5a1a2b"), ink: rgb("#f4e9dc"))

// 1 y 2 — suelto
#frame(theme: wine)[#main[Hola lola]]
#frame(theme: wine)[Hola lola]

// 3 y 4 — anidado, compuesto a mano
#frame(theme: wine)[#align(horizon + center)[#text(4em)[#main[Hola lola]]]]
#frame(theme: wine)[#align(horizon + center)[#text(4em)[Hola lola]]]
