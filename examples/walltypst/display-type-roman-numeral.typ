// display-type, variante "roman-numeral" (antes anaglyph "roman"): `epigrafe` de WallTypst. Compilar desde la raíz del repo.
#import "/src/lib.typ": epigraph, author, work
#import "/src/lib.typ": display-type

#display-type(variant: "roman-numeral", artboard: (1920, 1080))[
  #epigraph[El fin principal del hombre es glorificar a Dios y gozar de él para siempre.]
  #author[Catecismo Menor de Westminster]
  #work[Pregunta 1]
]
