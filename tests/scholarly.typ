// scholarly: el texto con griego y hebreo dentro de un cuerpo en otra escritura. El scaffold fija la lista
// (body, greek, hebrew) y Typst toma, glifo a glifo, la primera fuente que lo tiene. Sin cuadros vacíos.
#import "../src/lib.typ": *

#plain(variant: "post", fonts: "scholarly", artboard: "square")[
  #epigraph[Romanos 8:38, Génesis 1:1]
  #main[«πέπεισμαι γὰρ ὅτι οὔτε θάνατος» y #languages.he(fonts: "scholarly")[בְּרֵאשִׁ֖ית בָּרָ֣א אֱלֹהִ֑ים] #languages.gr(fonts: "scholarly")[ἐν Χριστῷ Ἰησοῦ].]
]
