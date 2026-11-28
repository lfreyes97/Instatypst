// Spec, casos 1 y 2 para bordered-chapter: la forma explícita, el azúcar de lib y
// un preset pasado como función dan la misma página. Tres páginas idénticas.
#import "../src/lib.typ": *
#import "../src/presets/bordered-chapter/bordered-chapter.typ": make as bordered-chapter-fn

#let args = (artboard: "retrato", work: [Magnalia Dei], author: [H. Bavinck], border: "izquierda", chain: "trenza")
#let cuerpo = [#numeral[3] #headline[La gracia común] #subhead[Dios sostiene el mundo]]

#frame(preset: "bordered-chapter", ..args)[#cuerpo]
#bordered-chapter(..args)[#cuerpo]
#frame(preset: bordered-chapter-fn, ..args)[#cuerpo]
