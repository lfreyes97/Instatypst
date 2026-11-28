// REFERENCIA — las cuatro llamadas a `carteles.franjas` de v1 (examples/presets/franjas.typ).
// Se importa la copia FIJA `@local/instatypst-ref`. Sus páginas son el par de las
// de tests/bands.typ. La ilustración es un fondo de superbg, como en el ejemplo.
#import "@local/instatypst-ref:0.1.0": carteles, superbg

#let marca = text(font: "Bebas Neue", size: 34pt, tracking: 0.04em, fill: white)[TU MARCA]
#let pie = [tu-sitio.com]
#let cita = [«Por supuesto, todos los hombres tienen fe. Los incrédulos tienen fe tanto como los creyentes. Pero eso se debe al hecho de que ellos también son criaturas de Dios. Por lo tanto, la fe siempre tiene contenido.»]

#carteles.franjas(
  cita, titulo: "El autoengaño del incrédulo", marca: marca, pie: pie,
  imagen: superbg.superbg("atardecer-malla", size: (1080, 1080)),
)

#carteles.franjas(
  [Dios no necesita que lo defendamos. Él es la precondición de toda defensa.],
  titulo: "La roca de los siglos", marca: marca, pie: pie,
  imagen: superbg.superbg("aurora", size: (1080, 1080)),
)

#carteles.franjas(
  [El temor de Jehová es el principio de la sabiduría.],
  marca: marca, pie: pie, formato: (1080, 1350),
  imagen: superbg.superbg("amanecer", size: (1080, 1350)),
)

#carteles.franjas(
  cita, titulo: "Otro tema", marca: marca, pie: pie, formato: (1080, 1920),
  acento: rgb("#1d4ed8"), tira: rgb("#0b1b3b"), fondo: rgb("#050b1a"),
)
