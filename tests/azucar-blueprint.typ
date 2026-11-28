// Spec, casos 1 y 2 para blueprint: la forma explícita, el azúcar de lib y un
// preset pasado como función dan la misma página. Tres páginas idénticas.
#import "../src/lib.typ": *
#import "../src/presets/blueprint/blueprint.typ": make as blueprint-fn

#let args = (artboard: "instagram", author: [B. B. Warfield], work: [Fe y razón], highlight: ("ensancha",))
#let cuerpo = [#prose[La fe no se opone a la razón: la ensancha.]]

#frame(preset: "blueprint", ..args)[#cuerpo]
#blueprint(..args)[#cuerpo]
#frame(preset: blueprint-fn, ..args)[#cuerpo]
