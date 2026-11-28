// REFERENCIA — las cuatro llamadas a `carteles.esquela` de v1 (examples/presets/esquela.typ).
// Se importa la copia FIJA `@local/instatypst-ref`.
// Sus páginas son el par de las páginas de tests/obituary.typ.
#import "@local/instatypst-ref:0.1.0": carteles, sizes

#let warfield = (autor: [B. B. Warfield], obra: [«Redentor» y «redención»])
#let frases = (
  anuncio: [Estamos asistiendo al lecho \ de muerte de una palabra.],
  duelo: [Y es triste presenciar la muerte \ de cualquier cosa valiosa.],
)

// 1 — la lámina: banda de luto y filete
#carteles.esquela([Redención], ..frases, ..warfield)

// 2 — banda de luto con crucetas por dentro
#carteles.esquela([Redención], ..frases, ..warfield, interior: "crucetas")

// 3 — orla de celosía, cuadrado; viñetas por nombre
#carteles.esquela([Expiación], ..frases, ..warfield, formato: sizes.instagram,
  orla: "celosia", vineta: "trebol", vineta-pie: "cruz")

// 4 — historia, orla de ojivas sin filete; nombre largo (se ajusta al ancho).
// El ejemplo de v1 usa `papel:`, que solo retoca el papel y deja el viñeteado
// sepia de la lámina; en V2 el papel es un rol del tema y el viñeteado lo sigue.
// Por eso aquí se pasa por `tema:` (decisión pendiente: ver el informe).
#carteles.esquela([Propiciación], ..frases, ..warfield, formato: sizes.story,
  orla: "ojivas", interior: none, tema: (fondo: rgb("#ece6da")))
