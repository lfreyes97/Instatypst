// passage / V2 — el pasaje de v1 (`pasaje`, `scripture`) como preset de frame.
// `referencia` → `headline`, `version` → `tag`, texto → contenido suelto o `verse`;
// `vs` y `ch` salen de lib y heredan del `set text` del pasaje.
#import "../src/lib.typ": *

#let salmo = [
  Bienaventurado el varón que no anduvo en consejo de malos, #vs[2] sino que en la ley de Jehová
  está su delicia, y en su ley medita de día y de noche. #vs[3] Será como el árbol plantado junto
  a corrientes de aguas, que da su fruto en su tiempo.
]

// 1 — por defecto
#frame(preset: "passage", headline: [Salmo 1], tag: [RVR1960])[#salmo]
// 2 — tema noche, sin capitular, formato cuadrado
#passage(headline: [Salmo 1], theme: "noche", drop: none, artboard: "cuadrado")[#salmo]
// 3 — el elemento verse y un capítulo grande
#passage[#headline[Génesis]#verse[#ch[1] En el principio creó Dios los cielos y la tierra. #vs[2] Y la tierra estaba desordenada y vacía.]]
