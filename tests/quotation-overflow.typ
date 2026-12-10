// quotation con una cita que no cabe: baja hasta la mitad de su mínimo legible y deja la
// marca `overflow` (<instatypst-issue>) en lugar de fallar. La prueba cuenta las marcas.
#import "/src/lib.typ": *
#import "/src/presets/quotation/quotation.typ": variants as _qv

#let largo = lorem(400)
#for v in _qv {
  frame(preset: "quotation", variant: v, artboard: "square")[
    #main[#largo]
    #author[Alguien con un nombre larguísimo que tampoco cabe en la celda de la retícula]
    #work[_Una obra_]
  ]
}
#context {
  let n = query(<instatypst-issue>).len()
  // las variantes de WallTypst (verse-block) aún no marcan: ver DEUDA.md
  assert(n >= 15, message: "quotation: se esperaban marcas de overflow, hay " + str(n))
}
