#import "/src/lib.typ": frame, main, next, author
#let f = frame.with(preset: "swiss", pager: true)
#f(artboard: (1080, 1350))[#main[Porque Dios habla en ella]#next[Desliza →]]
#f(artboard: (1080, 1350))[#main[Porque nos enseña a vivir]#next[Desliza →]]
#f(artboard: (1080, 1350))[#main[Porque nos lleva a Cristo]#next[Desliza →]]
#frame(preset: "plain", artboard: (1080, 1350), pager: (index: 2, total: 12))[#main[manual]#next[→]]
#frame(preset: "plain", artboard: (1080, 1350))[#main[sin pager, `next` queda como contenido]#next[→]]
#f(artboard: (1080, 1350), pager: false)[#main[apagado en local]]
