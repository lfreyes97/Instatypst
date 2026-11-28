// Spec, casos 1 y 2 para timeline: la forma explícita, el azúcar de lib y un
// preset pasado como función (caso 1) dan la misma página. Tres páginas idénticas.
// Incluye `author` y `work` como argumento y `conclusion` como elemento del cuerpo.
#import "../src/lib.typ": *
#import "../src/presets/timeline/timeline.typ": make as timeline-fn

#let args = (artboard: "story", origin: [Abraham · Génesis 17], end: [Hoy], author: [B. B. Warfield], work: [La polémica del pedobautismo])
#let cuerpo = [
  - Dios estableció su Iglesia en los días de Abraham y puso en ella a los hijos.
  - Deben permanecer allí hasta que Él los saque.
  #conclusion[Él en ninguna parte los ha sacado.]
]

#frame(preset: "timeline", ..args)[#cuerpo]
#timeline(..args)[#cuerpo]
#frame(preset: timeline-fn, ..args)[#cuerpo]
