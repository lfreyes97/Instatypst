// display-type, variante "glyph": `cartel-capas` de WallTypst. Compilar desde la raíz del repo.
#import "/src/lib.typ": main, author, work, glyph
#import "/src/lib.typ": display-type

#display-type(variant: "glyph", artboard: (1920, 1080))[
  #glyph[?]
  #main[Nos hiciste, Señor, para ti, y nuestro corazón está inquieto hasta que descanse en ti.]
  #author[Agustín de Hipona]
  #work[Confesiones, I, 1]
]
