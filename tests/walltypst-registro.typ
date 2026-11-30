// Los presets de WallTypst se resuelven por nombre desde lib, y `inscription` trae sus 20 variantes.
#import "/src/lib.typ": frame, verse, work, clock, main, epigraph, author
#import "/src/presets/inscription/extended.typ": variants as _iv
#assert(_iv.len() == 20, message: "inscription: 15 de v1 + 5 de WallTypst")
#frame(preset: "timepiece", variant: "hour", artboard: (1920, 1080))[#clock(time: "06:30", date: "2026-11-22")]
#pagebreak()
#frame(preset: "anaglyph", variant: "poster", artboard: (1920, 1080))[#main[Soli Deo gloria]]
#pagebreak()
#frame(preset: "tableau", variant: "cross", artboard: (1920, 1080))[#main[Cruz]]
#pagebreak()
#frame(preset: "inscription", variant: "night", artboard: (1920, 1080))[#epigraph[Lámpara es a mis pies tu palabra.] #work[Salmo 119:105]]
