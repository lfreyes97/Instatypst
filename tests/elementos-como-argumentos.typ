// Spec §1.4 — un elemento que el preset reconoce también se pasa como argumento:
// `author: [X]` es azúcar de `#author[X]` en el cuerpo. Si están los dos, gana el
// del cuerpo (como `brand`).
#import "../src/lib.typ": *

#let cuerpo = [#tag[DEL ENSAYO] #main[El calvinismo es simplemente la religión en su] #conclusion[PUREZA.]]

// 1 y 2 — argumento == elemento en el cuerpo
#frame(preset: "swiss", author: [B. B. WARFIELD], dates: [1851 – 1921])[#cuerpo]
#frame(preset: "swiss")[#author[B. B. WARFIELD] #dates[1851 – 1921] #cuerpo]

// 3 — los dos: gana el del cuerpo (igual a la página 2)
#frame(preset: "swiss", author: [OTRO AUTOR], dates: [1900])[#author[B. B. WARFIELD] #dates[1851 – 1921] #cuerpo]

// 4 y 5 — en plain "post", igual
#frame(variant: "post", author: [B. B. Warfield])[#main[Todo es gracia.]]
#frame(variant: "post")[#main[Todo es gracia.] #author[B. B. Warfield]]
