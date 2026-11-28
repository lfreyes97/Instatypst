// bands / V2 — los mismos casos del preset de v1, con la sintaxis nueva.
// Cada caso es una página; tests/harness/ref/bands.typ es su par en v1.
// `image` (v1 `imagen`) es opción del preset hasta que exista el recurso `image`.
#import "../src/lib.typ": *
#import "../src/modules/superbg/lib.typ": superbg

#let marca = text(font: "Bebas Neue", size: 34pt, tracking: 0.04em, fill: white)[TU MARCA]
#let comun = (brand: [#marca], footer: [tu-sitio.com])
#let cita = [«Por supuesto, todos los hombres tienen fe. Los incrédulos tienen fe tanto como los creyentes. Pero eso se debe al hecho de que ellos también son criaturas de Dios. Por lo tanto, la fe siempre tiene contenido.»]

// 1 — cuadrado, con titular, marca, pie e ilustración
#frame(preset: "bands", artboard: "cuadrado", ..comun, headline: [El autoengaño del incrédulo],
  image: superbg("atardecer-malla", size: (1080, 1080)))[#quote(cita)]

// 2 — otro fondo
#frame(preset: "bands", artboard: "cuadrado", ..comun, headline: [La roca de los siglos],
  image: superbg("aurora", size: (1080, 1080)))[
  #quote[Dios no necesita que lo defendamos. Él es la precondición de toda defensa.]
]

// 3 — sin titular no hay regla; en 4:5
#frame(preset: "bands", artboard: "retrato", ..comun,
  image: superbg("amanecer", size: (1080, 1350)))[
  #quote[El temor de Jehová es el principio de la sabiduría.]
]

// 4 — vertical, sin ilustración y con los roles del tema cambiados. Como en v1,
// cambiar `paper` conserva el `ink` y el `quiet` del tema del preset (no se derivan)
#frame(preset: "bands", artboard: "story", ..comun, headline: [Otro tema],
  theme: (paper: rgb("#050b1a"), accent: rgb("#1d4ed8"), strip: rgb("#0b1b3b")))[#quote(cita)]
