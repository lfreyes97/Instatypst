// frame se puede anidar: dentro de `embed` el lienzo es un bloque escalado y no una página,
// con el mismo papel, el margen y el paginador (foreground). Fuera de `embed` sigue siendo `page`.
#import "../src/lib.typ": *
#import "../src/core/sheet.typ": embed

#set page(width: 400pt, height: auto, margin: 10pt)
#embed(0.25)[#swiss(artboard: "square", author: [B. B. Warfield])[#main[El calvinismo]]]
#embed(0.25)[#plain(artboard: "portrait", pager: true)[#main[Con paginador]]]
