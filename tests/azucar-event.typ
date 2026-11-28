// Spec, casos 1 y 2 para event: la forma explícita, el azúcar de lib y un
// preset pasado como función (caso 1) dan la misma página. Tres páginas idénticas.
// Incluye elementos como argumentos (`tag:`, `call:`).
#import "../src/lib.typ": *
#import "../src/presets/event/event.typ": make as event-fn

#let args = (artboard: "story", tag: [Domingo], call: [Confirma tu asistencia →])
#let cuerpo = [
  #date[2 \ dic]
  #headline[Culto de acción de gracias]
  #prose[10:30 a. m. · Todos invitados]
]

#frame(preset: "event", ..args)[#cuerpo]
#event(..args)[#cuerpo]
#frame(preset: event-fn, ..args)[#cuerpo]
