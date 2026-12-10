// Los presets de WallTypst se resuelven por nombre desde lib, y `quotation` trae las variantes de WallTypst.
#import "/src/lib.typ": frame, verse, work, clock, main, epigraph, author
#import "/src/presets/quotation/quotation.typ": variants as _qv
#assert(("nocturne", "horizon", "marginalia", "parchment", "ruler").all(v => v in _qv), message: "quotation: las 5 de WallTypst")
#frame(preset: "timepiece", variant: "hour", artboard: (1920, 1080))[#clock(time: "06:30", date: "2026-11-22")]
#pagebreak()
#frame(preset: "display-type", variant: "glyph-title", artboard: (1920, 1080))[#main[Soli Deo gloria]]
#pagebreak()
#frame(preset: "tableau", variant: "cross", artboard: (1920, 1080))[#main[Cruz]]
#pagebreak()
#frame(preset: "quotation", variant: "nocturne", artboard: (1920, 1080))[#epigraph[Lámpara es a mis pies tu palabra.] #work[Salmo 119:105]]
