// Cómo lo usan Post, Kuyper y los demás (de un grep de sus llamadas).
#import "/src/lib.typ": fleurones, superbg, topography, palettes, pairings, ornate-dropcap, dropcap
#set page(width: 600pt, height: 400pt)
#set text(font: "EB Garamond")

#fleurones.ornament("cross", 20pt, black)
#fleurones.divider(300pt, 20pt, black, 1pt)
#fleurones.separator(300pt, black)
#fleurones.border("lattice", 200pt, 100pt, black)
#fleurones.credit

#superbg.superbg(((kind: "solid", color: red),), size: (200pt, 100pt))
#assert(type(palettes.tw4.get("blue", 500)) == color)
#assert("swiss" in (pairings.names)())
#let p = (pairings.resolve)("swiss")
#assert(type(p) == dictionary, message: repr(p))
#let c = (topography.field)("topo", slides: 1, artboard: (1080, 1080))
#(topography.window)(c, 0)
#ornate-dropcap[Lorem ipsum dolor sit amet.]
