// contrast / V2 — los mismos casos del preset de v1, con la sintaxis nueva.
// Cada caso es una página; tests/harness/ref/contraste.typ es su par en v1.
// Cada lado es un `versus` con su `tag` (rótulo), su `subhead` (título) y un `list`.
// Fuera: el ítem con rol propio y el medallón `[→]` (sin destino decidido).
#import "../src/lib.typ": *

#let marca = text(font: "Jost", size: 20pt, weight: 600, tracking: 0.12em)[TU MARCA]

#let ley = versus[
  #tag[La ley]
  #subhead[Muestra el pecado]
  - Dice lo que Dios exige
  - Cierra toda boca
  - No puede dar vida
]
#let evangelio = versus[
  #tag[El evangelio]
  #subhead[Da al Salvador]
  - Anuncia lo que Dios ha hecho
  - Abre la boca para alabar
  - Da vida por el Espíritu
]

// 1 — retrato (4:5): columnas
#frame(preset: "contrast", author: [B. B. Warfield], work: [La imputación], brand: marca)[
  #headline[Ley y evangelio]
  #ley
  #evangelio
]

// 2 — story (9:16): los lados se apilan
#frame(preset: "contrast", artboard: "story", brand: marca)[
  #headline[Ley y evangelio]
  #ley
  #evangelio
]

// 3 — apaisado: columnas anchas, sin titular
#frame(preset: "contrast", artboard: "twitter", brand: marca)[
  #ley
  #evangelio
]

// 4 — cuadrado, muchos ítems: se achican para caber
#frame(preset: "contrast", artboard: "instagram", brand: marca)[
  #versus[
    #tag[Antes]
    #subhead[Cargas]
    - Reunión semanal
    - Informe a mano
    - Tres hojas de cálculo
    - Aprobación por correo
    - Archivo perdido
  ]
  #versus[
    #tag[Después]
    #subhead[Alivio]
    - Cada quien su turno
    - Informe automático
    - Una sola hoja
    - Sigue pendiente el archivo
    - Todo en un sitio
  ]
]
