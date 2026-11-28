// Spec, casos 1 y 2 para bordered-question: la forma explícita, el azúcar de lib y
// un preset pasado como función dan la misma página. Tres páginas idénticas.
#import "../src/lib.typ": *
#import "../src/presets/bordered-question/bordered-question.typ": make as bordered-question-fn

#let args = (artboard: "retrato", work: [Magnalia Dei, cap. I], hint: [Piense en la razón.], border: "columna", chain: "celosia")
#let cuerpo = [#main[¿Qué distingue a los humanos de otras criaturas?]]

#frame(preset: "bordered-question", ..args)[#cuerpo]
#bordered-question(..args)[#cuerpo]
#frame(preset: bordered-question-fn, ..args)[#cuerpo]
