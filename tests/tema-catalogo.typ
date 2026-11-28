// Spec §4 — un color del tema acepta una referencia al catálogo de paletas:
// (paper: "tw4-stone-100") da la misma página que el color que nombra.
#import "../src/lib.typ": *
#import "../src/modules/color/palettes.typ": palettes

#frame(theme: (paper: "tw4-stone-100", ink: "rx-tomato-11"))[Hola lola]
#frame(theme: (paper: palettes.tw4.get("stone", "100"), ink: palettes.rx.get("tomato", "11")))[Hola lola]
