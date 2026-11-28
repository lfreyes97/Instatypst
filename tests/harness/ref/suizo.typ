// REFERENCIA — las cuatro llamadas a `carteles.suizo` de v1 (examples/presets/suizo.typ).
// Se importa la copia FIJA `@local/instatypst-ref` (ver harness/instalar-ref.py).
// Sus páginas son el par de las cuatro páginas de tests/swiss.typ.
#import "@local/instatypst-ref:0.1.0": carteles, sizes

#let marca = text(font: "Inter", size: 18pt, weight: 700, tracking: 0.12em)[TU MARCA]
#let caso(formato, frase, remate, ..args) = carteles.suizo(
  frase, remate, formato: formato,
  autor: [B. B. WARFIELD], fechas: [1851 – 1921], marca: marca, ..args,
)

// cuadrado, frase larga
#caso(sizes.instagram,
  [El que tiene entendimiento, calcule el número de la bestia. No pide cómputo, pide],
  [SABIDURÍA.],
  etiqueta: [APOCALIPSIS 13:18], planteo: [¿Capacidad o entendimiento?])

// story, otro acento
#caso(sizes.story, [El calvinismo es simplemente la religión en su], [PUREZA.],
  etiqueta: [DEL ENSAYO], planteo: [¿Qué es el calvinismo?], acento: rgb("#1d4ed8"))

// retrato, sin planteo, frase mínima
#caso((1080, 1350), [Todo es], [GRACIA.], etiqueta: [UNA PALABRA])

// apaisado
#caso(sizes.twitter, [El calvinismo es simplemente la religión en su], [PUREZA.],
  etiqueta: [DEL ENSAYO], planteo: [¿Qué es el calvinismo?])
