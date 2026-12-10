// display-type, variante "color-bands" (antes anaglyph "swiss-bands"): `bandas-suizas` de WallTypst. Compilar desde la raíz del repo.
#import "/src/lib.typ": main, author, work
#import "/src/lib.typ": display-type

#display-type(variant: "color-bands", artboard: (1920, 1080))[
  #main[Es por la misericordia de Jehová que no somos consumidos, porque nunca decayeron sus misericordias. Nuevas son cada mañana; grande es tu fidelidad.]
  #author[Lamentaciones 3:22–23]
  #work[RV1909]
]
