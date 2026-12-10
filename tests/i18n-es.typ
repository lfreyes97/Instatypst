// La capa española (src/modules/i18n/es.typ): cada lámina en español va seguida de su par en
// inglés, y las dos tienen que dar la misma página (páginas 1 = 2, 3 = 4, 5 = 6…). La
// comprobación es la de siempre: comparar los SVG por su hash.
#import "../src/modules/i18n/es.typ": *

// 1-2 — suizo: formato, tema, elementos como argumentos y en el cuerpo
#suizo(formato: "cuadrado", tema: "noche", autor: [B. B. WARFIELD], fechas: [1851 – 1921])[
  #etiqueta[DEL ENSAYO]
  #principal(tamaño: 60pt)[El calvinismo es simplemente la religión en su]
  #conclusión[PUREZA.]
]
#swiss(artboard: "square", theme: "night", author: [B. B. WARFIELD], years: [1851 – 1921])[
  #tag[DEL ENSAYO]
  #main(size: 60pt)[El calvinismo es simplemente la religión en su]
  #conclusion[PUREZA.]
]

// 3-4 — marco con preset y variante en español, tema como diccionario de roles de v1
#marco(preset: "epigrafe", variante: "luto", tema: (fondo: rgb("#101010"), tinta: rgb("#f4efe6")))[
  #epígrafe[«Cuando un pueblo ha de perecer en sus pecados, en la Iglesia comienza la lepra del alma.»]
  #autor[Willem Bilderdijk]
  #obra[_Oprakeling_]
]
#frame(preset: "quotation", variant: "mourning", theme: (paper: rgb("#101010"), ink: rgb("#f4efe6")))[
  #epigraph[«Cuando un pueblo ha de perecer en sus pecados, en la Iglesia comienza la lepra del alma.»]
  #author[Willem Bilderdijk]
  #work[_Oprakeling_]
]

// 5-6 — una orla: orla y cadena por su nombre de v1
#cita-orlada(titular: [Magnalia Dei], autor: [Herman Bavinck], tema: "papel", orla: "arriba", cadena: "cartuchos")[
  #cita[El hombre es un enigma que solo halla su solución en Dios.]
]
#bordered-quote(headline: [Magnalia Dei], author: [Herman Bavinck], theme: "paper", border: "top", chain: "cartouches")[
  #quote[El hombre es un enigma que solo halla su solución en Dios.]
]

// 7-8 — liso (v1: plain, variante post) con paginador manual y su estilo
#liso(formato: "retrato", paginador: (indice: 3, total: 8, estilo: "punto"))[
  #principal[Tercera de ocho]
  #siguiente[Desliza →]
]
#plain(variant: "post", artboard: "portrait", pager: (index: 3, total: 8, style: "dot"))[
  #main[Tercera de ocho]
  #next[Desliza →]
]

// 9-10 — el inglés también vale dentro de la capa española, y se mezcla
#cita-social(variante: "recorte", artboard: "square", iniciales: "LR")[
  #autor[Luis Reyes]
  #cita[La constancia entrena al algoritmo… y a tu audiencia.]
]
#social-quote(variant: "clipping", artboard: "square", initials: "LR")[
  #author[Luis Reyes]
  #quote[La constancia entrena al algoritmo… y a tu audiencia.]
]
