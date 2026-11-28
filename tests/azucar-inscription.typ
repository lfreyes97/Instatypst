// Spec, casos 1 y 2: los renders V2 (explícito y azúcar) del mismo contenido
// que los casos de paridad: la cita larga, Bilderdijk y _Oprakeling_.
// El render v1 de ese mismo contenido está en tests/harness/ref/epigrafe.typ,
// página 14 (estilo `luto`). Aquí solo hay sintaxis V2.
#import "../src/lib.typ": *

#let cita = [«Cuando un pueblo ha de perecer en sus pecados, \ en la Iglesia comienza la lepra del alma.»]

#frame(preset: "inscription", variant: "luto")[
  #epigraph[#cita]
  #author[Willem Bilderdijk]
  #work[_Oprakeling_]
]

#inscription(variant: "luto")[
  #epigraph[#cita]
  #author[Willem Bilderdijk]
  #work[_Oprakeling_]
]
