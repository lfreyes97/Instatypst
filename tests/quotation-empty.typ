// quotation sin cita: nada es obligatorio (spec/contrato.md §1.4). Cada variante dibuja el
// resto de su composición (fondo, orla, cruz, luna…) en lugar de fallar.
#import "/src/lib.typ": *
#import "/src/presets/quotation/quotation.typ": variants as _qv

#for v in _qv {
  frame(preset: "quotation", variant: v, artboard: "square")[]
}
