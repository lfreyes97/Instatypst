// Spec, casos 1 y 2 para folio: la forma explícita, el azúcar de lib y un
// preset pasado como función (caso 1) dan la misma página. Tres páginas idénticas.
// Incluye `work` (v1 `referencia`) como argumento y como elemento del cuerpo.
#import "../src/lib.typ": *
#import "../src/presets/folio/folio.typ": make as folio-fn

#let args = (artboard: "cuadrado", header: "lises", author: [Reina-Valera], work: [Salmo 51])
#let cuerpo = [
  #prose[Crea en mí, oh Dios, un corazón limpio, y renueva un espíritu recto dentro de mí.]
]

#frame(preset: "folio", ..args)[#cuerpo]
#folio(..args)[#cuerpo]
#frame(preset: folio-fn, ..args)[#cuerpo]
