// Spec §1.4 — en leaves nada es obligatorio: sin `headline`, el contenido suelto es
// el título (1 == 2); el cuerpo vacío compila; `tag` en una variante que no es
// "flower" no es un error, llega como contenido suelto.
#import "../src/lib.typ": *

#frame(preset: "leaves")[Sobre la roca]
#frame(preset: "leaves")[#headline[Sobre la roca]]
#frame(preset: "leaves")[]
#frame(preset: "leaves", variant: "pattern")[#headline[Sobre la roca] #tag[ETIQUETA]]
