// Spec, casos 1 y 2 para bordered-quote: la forma explícita, el azúcar de lib y
// un preset pasado como función dan la misma página. Tres páginas idénticas.
#import "../src/lib.typ": *
#import "../src/presets/bordered-quote/bordered-quote.typ": make as bordered-quote-fn

#let args = (artboard: "retrato", headline: [Magnalia Dei], author: [Herman Bavinck], border: "lateral", chain: "lises")
#let cuerpo = [#quote[El hombre es un enigma que solo halla su solución en Dios.]]

#frame(preset: "bordered-quote", ..args)[#cuerpo]
#bordered-quote(..args)[#cuerpo]
#frame(preset: bordered-quote-fn, ..args)[#cuerpo]
