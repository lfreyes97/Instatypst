// `frame(pager:)`: apagado por defecto; `true` cuenta las páginas; el diccionario es la cuenta manual.
#import "/src/lib.typ": frame, main, next
#let f = frame.with(preset: "swiss", artboard: (1080, 1350), pager: true)
#f[#main[Uno]#next[Desliza →]]
#f[#main[Dos]#next[Desliza →]]
#f[#main[Tres]#next[Desliza →]]
#frame(preset: "plain", artboard: (1080, 1350), pager: (index: 2, total: 12))[#main[Manual]#next[→]]
#f(pager: false)[#main[Apagado en local]]
#frame(preset: "swiss", artboard: (1080, 1350))[#main[Sin pager: `next` es contenido suelto]#next[→]]
