// tableboard: la hoja sobre la mesa. page, cover (la forma explícita, el azúcar y una función dan lo mismo) y fluid (varias láminas).
#import "../src/lib.typ": *
#import "../src/presets/tableboard/tableboard.typ": make as tb-fn

#let cuerpo = [= Capítulo 1 #lorem(40)]
#frame(preset: "tableboard")[#cuerpo]
#tableboard()[#cuerpo]
#frame(preset: tb-fn)[#cuerpo]
#tableboard(variant: "cover", headline: [Mi libro], subhead: [una hoja sobre la mesa], author: [Luis Reyes])[Portada de prueba.]
#tableboard(artboard: "story", variant: "page", distance: 150mm, angle: -1.2deg)[#cuerpo #tabletop.note[Nota suelta.]]
#tableboard(artboard: "twitter")[#cuerpo]
#tableboard(variant: "fluid")[= Capítulo 1 #lorem(260)]
#plain[Otra lámina después]
