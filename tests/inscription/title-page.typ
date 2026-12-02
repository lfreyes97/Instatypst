// inscription, variant: "title-page" — su par en v1 es una página de tests/harness/ref/epigrafe.typ.
// Un archivo por variante: así se compilan en paralelo y la caché recompila solo la que cambia.
#import "../../src/lib.typ": *

#frame(preset: "inscription", variant: "title-page")[
  #epigraph[«Cuando un pueblo ha de perecer en sus pecados, \ en la Iglesia comienza la lepra del alma.»]
  #author[Willem Bilderdijk]
  #work[_Oprakeling_]
]
