// display-type `effect:`: las pasadas de la variante (auto), plano (none) o un efecto de typography.effects.
#import "/src/lib.typ": *

#let cuerpo = [#main[Nos hiciste, Señor, para ti] #author[Agustín de Hipona]]
#display-type(variant: "stacked", artboard: "square")[#cuerpo]
#display-type(variant: "stacked", artboard: "square", effect: none)[#cuerpo]
#display-type(variant: "stacked", artboard: "square", effect: typography.effects.long-shadow.with(color: rgb("#1d3fd8"), n: 24))[#cuerpo]
#display-type(variant: "glyph", artboard: "square", effect: typography.effects.rgb-split.with(d: 0.03em))[#glyph[&] #cuerpo]
