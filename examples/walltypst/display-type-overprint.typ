// display-type, variante "overprint" (antes anaglyph "monogram"): `cartel-monograma` de WallTypst. Compilar desde la raíz del repo.
#import "/src/lib.typ": epigraph, author, work
#import "/src/lib.typ": display-type

#display-type(variant: "overprint", artboard: (1920, 1080))[
  #epigraph[El fin principal del hombre es glorificar a Dios y gozar de él para siempre.]
  #author[Catecismo Menor de Westminster]
  #work[Pregunta 1]
]
