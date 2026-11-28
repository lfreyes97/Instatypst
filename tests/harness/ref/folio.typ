// REFERENCIA — las tres llamadas a `carteles.folio` de v1 (examples/presets/folio.typ).
// Se importa la copia FIJA `@local/instatypst-ref`.
// Sus páginas son el par de las páginas de tests/folio.typ.
#import "@local/instatypst-ref:0.1.0": carteles, sizes

#let rojo = rgb("#9e2219")

// 1 — la lámina
#carteles.folio(
  [Solo el santo sabe qué es el pecado; #text(fill: rojo)[solo] el gozo que se pierde y luego se vuelve a encontrar se comprende plenamente.],
  glosa: ([Salmo], [51]),
  autor: [B. B. Warfield],
)

// 2 — cabecera de lises; texto más largo (el cuerpo se ajusta solo)
#carteles.folio(
  [Crea en mí, oh Dios, un corazón limpio, y renueva un espíritu recto dentro de mí. No me eches de delante de ti, y no quites de mí tu santo Espíritu. Vuélveme el gozo de tu salvación.],
  glosa: ([Salmo], [51]),
  cabecera: "lises",
  autor: [Reina-Valera],
)

// 3 — retrato, cabecera de crestería
#carteles.folio(
  [Lávame más y más de mi maldad, y límpiame de mi pecado. Porque yo reconozco mis rebeliones, y mi pecado está siempre delante de mí.],
  glosa: ([Salmo], [51]),
  formato: (1080, 1350),
  cabecera: "cresteria",
  relleno: "c",
  autor: [Reina-Valera],
)
