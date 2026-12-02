// frame se puede anidar: dentro de `en-caja` el lienzo es un bloque escalado y no una página,
// con el mismo papel, el margen y el paginador (foreground). Fuera de `en-caja` sigue siendo `page`.
#import "../src/lib.typ": *
#import "../src/core/pliego.typ": en-caja

#set page(width: 400pt, height: auto, margin: 10pt)
#en-caja(0.25)[#swiss(artboard: "cuadrado", author: [B. B. Warfield])[#main[El calvinismo]]]
#en-caja(0.25)[#plain(artboard: "retrato", pager: true)[#main[Con paginador]]]
