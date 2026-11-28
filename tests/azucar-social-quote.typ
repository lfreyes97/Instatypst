// Spec, casos 1 y 2 para social-quote: la forma explícita, el azúcar de lib y un
// preset pasado como función (caso 1) dan la misma página. Tres páginas idénticas.
#import "../src/lib.typ": *
#import "../src/presets/social-quote/social-quote.typ": make as social-quote-fn

#let args = (artboard: "story", variant: "paper", initials: "LR", author: [Ana Ruiz], handle: "@anaruiz")
#let cuerpo = [#quote[La constancia entrena al algoritmo… y a tu #highlight[audiencia].]]

#frame(preset: "social-quote", ..args)[#cuerpo]
#social-quote(..args)[#cuerpo]
#frame(preset: social-quote-fn, ..args)[#cuerpo]
