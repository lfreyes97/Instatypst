// Spec, casos 1 y 2 para bands: la forma explícita, el azúcar de lib y un
// preset pasado como función (caso 1) dan la misma página. Tres páginas idénticas.
#import "../src/lib.typ": *
#import "../src/presets/bands/bands.typ": make as bands-fn

#let args = (artboard: "story", headline: [La roca de los siglos], footer: [tu-sitio.com])
#let cuerpo = [#quote[Dios no necesita que lo defendamos.]]

#frame(preset: "bands", ..args)[#cuerpo]
#bands(..args)[#cuerpo]
#frame(preset: bands-fn, ..args)[#cuerpo]
