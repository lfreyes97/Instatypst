// Las tres formas de dar la glosa de folio son la misma página: `work` (v1
// `referencia`, partido por el último espacio), `gloss` con salto de párrafo y
// `gloss` con salto de línea (v1 `glosa: ([1 Juan], [3:2])`). Tres páginas idénticas.
#import "../src/lib.typ": *

#let texto = prose[Amados, ahora somos hijos de Dios, y aún no se ha manifestado lo que hemos de ser.]

#folio[#texto #work[1 Juan 3:2]]
#folio[#texto #gloss[1 Juan #parbreak() 3:2]]
#folio[#texto #gloss[1 Juan \ 3:2]]
