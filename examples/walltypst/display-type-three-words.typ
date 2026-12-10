// display-type, variante "three-words" (antes anaglyph "triple"): `cartel-tres-tintas` de WallTypst. Compilar desde la raíz del repo.
#import "/src/lib.typ": verse, work
#import "/src/lib.typ": display-type

#display-type(variant: "three-words", artboard: (1920, 1080))[
  #verse[Es por la misericordia de Jehová que no somos consumidos, porque nunca decayeron sus misericordias. Nuevas son cada mañana; grande es tu fidelidad.]
  #work[#"Lamentaciones 3:22–23  ·  RV1909"]
]
