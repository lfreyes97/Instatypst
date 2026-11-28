// REFERENCIA — las cuatro llamadas a `carteles.contraste` de v1 (examples/presets/contraste.typ)
// que tienen equivalente en v2. Se importa la copia FIJA `@local/instatypst-ref`.
// El ejemplo de v1 importa `contraste` de la raíz del paquete, que no lo exporta:
// el paquete lo expone en el namespace `carteles` (carteles.contraste).
// Sus páginas son el par de las páginas de tests/contrast.typ.
// Diferencias con el ejemplo: el caso 4 pierde el ítem con rol propio (`rol: "neutro"`)
// y el medallón `[→]`, que no tienen destino decidido en v2.
#import "@local/instatypst-ref:0.1.0": carteles

#let contraste = carteles.contraste

#let marca = text(font: "Jost", size: 20pt, weight: 600, tracking: 0.12em)[TU MARCA]

#let ley = (
  rotulo: [La ley],
  titulo: [Muestra el pecado],
  items: ([Dice lo que Dios exige], [Cierra toda boca], [No puede dar vida]),
)
#let evangelio = (
  rotulo: [El evangelio],
  titulo: [Da al Salvador],
  items: ([Anuncia lo que Dios ha hecho], [Abre la boca para alabar], [Da vida por el Espíritu]),
)

// 1 — retrato (4:5): columnas
#contraste(ley, evangelio, titulo: [Ley y evangelio], autor: [B. B. Warfield], obra: [La imputación], marca: marca)

// 2 — story (9:16): los lados se apilan
#contraste(ley, evangelio, formato: (1080, 1920), titulo: [Ley y evangelio], marca: marca)

// 3 — apaisado: columnas anchas, sin titular
#contraste(ley, evangelio, formato: (1600, 900), marca: marca)

// 4 — cuadrado, muchos ítems: se achican para caber
#contraste(
  (rotulo: [Antes], titulo: [Cargas], items: ([Reunión semanal], [Informe a mano], [Tres hojas de cálculo], [Aprobación por correo], [Archivo perdido])),
  (rotulo: [Después], titulo: [Alivio], items: ([Cada quien su turno], [Informe automático], [Una sola hoja], [Sigue pendiente el archivo], [Todo en un sitio])),
  formato: (1080, 1080), marca: marca,
)
