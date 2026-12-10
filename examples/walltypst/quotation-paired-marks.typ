// quotation, variante "paired-marks" (antes anaglyph "quote-echo"): `cartel-cita-eco` de WallTypst. Compilar desde la raíz del repo.
#import "/src/lib.typ": main, author, work
#import "/src/lib.typ": quotation

#quotation(variant: "paired-marks", artboard: (1920, 1080))[
  #main[Nos hiciste, Señor, para ti, y nuestro corazón está inquieto hasta que descanse en ti.]
  #author[Agustín de Hipona]
  #work[Confesiones, I, 1]
]
