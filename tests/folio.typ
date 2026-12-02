// folio / V2 — los mismos casos del preset de v1, con la sintaxis nueva.
// Cada caso es una página; tests/harness/ref/folio.typ es su par en v1.
// La glosa de dos líneas (v1 `glosa: (arriba, abajo)`) es el cuerpo de `gloss`,
// partido por un salto de párrafo.
#import "../src/lib.typ": *

#let rojo = rgb("#9e2219")

// 1 — la lámina
#folio(author: [B. B. Warfield])[
  #prose[Solo el santo sabe qué es el pecado; #text(fill: rojo)[solo] el gozo que se pierde y luego se vuelve a encontrar se comprende plenamente.]
  #gloss[Salmo #parbreak() 51]
]

// 2 — cabecera de lises; texto más largo (el cuerpo se ajusta solo)
#folio(header: "fleurs-de-lis", author: [Reina-Valera])[
  #prose[Crea en mí, oh Dios, un corazón limpio, y renueva un espíritu recto dentro de mí. No me eches de delante de ti, y no quites de mí tu santo Espíritu. Vuélveme el gozo de tu salvación.]
  #gloss[Salmo #parbreak() 51]
]

// 3 — retrato, cabecera de crestería
#folio(artboard: (1080, 1350), header: "cresting", fill: "c", author: [Reina-Valera])[
  #prose[Lávame más y más de mi maldad, y límpiame de mi pecado. Porque yo reconozco mis rebeliones, y mi pecado está siempre delante de mí.]
  #gloss[Salmo #parbreak() 51]
]
