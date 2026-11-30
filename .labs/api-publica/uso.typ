// Cómo lo usan Post, Kuyper y los demás (de un grep de sus llamadas).
#import "/src/lib.typ": fleurones, superbg, curvas, palettes, pairings, capitular-ornamentada, capitular
#set page(width: 600pt, height: 400pt)
#set text(font: "EB Garamond")

#fleurones.vineta("cruz", 20pt, black)
#fleurones.divisor(300pt, 20pt, black, 1pt)
#fleurones.separador(300pt, black)
#fleurones.orla("celosia", 200pt, 100pt, black)
#fleurones.credito

#superbg.superbg(((tipo: "plano", color: red),), size: (200pt, 100pt))
#assert(type(palettes.tw4.get("blue", 500)) == color)
#assert("suizo" in (pairings.names)())
#let p = (pairings.resolve)("suizo")
#assert(type(p) == dictionary, message: repr(p))
#let c = (curvas.campo)("topo", diapositivas: 1, formato: (1080, 1080))
#(curvas.ventana)(c, 0)
#capitular-ornamentada[Lorem ipsum dolor sit amet.]
