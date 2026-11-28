// REFERENCIA — las dos llamadas a `carteles.capitulo-orlado` de v1
// (examples/presets/orlas.typ). Se importa la copia FIJA `@local/instatypst-ref`.
// Sus páginas son el par de las páginas de tests/bordered-chapter.typ.
#import "@local/instatypst-ref:0.1.0": carteles, sizes

// 1 — cuadrado, vino, orla columna
#carteles.capitulo-orlado(1, [El sumo bien], subtitulo: [El sumo bien del hombre es solo Dios], obra: [Magnalia Dei], autor: [H. Bavinck], tema: "vino", orla: "columna")
// 2 — historia, papel, orla lateral, cadena cartuchos
#carteles.capitulo-orlado(2, [El conocimiento \ de Dios], obra: [Magnalia Dei], autor: [H. Bavinck], formato: sizes.story, tema: "papel", orla: "lateral", cadena: "cartuchos")
