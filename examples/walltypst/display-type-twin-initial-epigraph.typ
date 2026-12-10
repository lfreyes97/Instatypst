// display-type, variante "twin-initial" (antes anaglyph "twin") con epígrafe. Compilar desde la raíz del repo.
#import "/src/lib.typ": epigraph, author, work
#import "/src/lib.typ": display-type

#display-type(variant: "twin-initial", artboard: (1920, 1080))[
  #epigraph[El fin principal del hombre es glorificar a Dios y gozar de él para siempre.]
  #author[Catecismo Menor de Westminster]
  #work[Pregunta 1]
]
