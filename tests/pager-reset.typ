// `pager: (reset: true)` abre una serie nueva: la cuenta vuelve a 1 y el total es el de esa serie.
// Una página sin pager (la portada) no cuenta.
#import "/src/lib.typ": frame, main, next
#let f = frame.with(preset: "plain", artboard: (1080, 1350), pager: true)
#f[#main[A1]]
#f[#main[A2]]
#f[#main[A3]]
#frame(preset: "plain", artboard: (1080, 1350))[#main[portada: no cuenta]]
#f(pager: (reset: true))[#main[B1]]
#f[#main[B2]]
