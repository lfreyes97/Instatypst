// REFERENCIA — las cuatro llamadas a `evento` de v1 (examples/presets/evento.typ).
// El ejemplo importa `evento` de la raíz del paquete, que v1 no lo exporta: vive en
// `carteles` (carteles.evento). Se importa la copia FIJA `@local/instatypst-ref`.
// Sus páginas son el par de las páginas de tests/event.typ.
#import "@local/instatypst-ref:0.1.0": carteles

#let marca = text(font: "Jost", size: 22pt, weight: 600, tracking: 0.12em)[TU MARCA]

// 1 — retrato (4:5), con todo
#carteles.evento(
  14, [nov], [Conferencia de otoño: la soberanía de Dios en la vida diaria],
  etiqueta: [Conferencia],
  detalle: [Sábado · 9:00 a. m. · Salón principal],
  llamada: [Reserva tu lugar →], marca: marca,
)

// 2 — story (9:16): sobra alto, el título queda abajo
#carteles.evento(
  2, [dic], [Culto de acción de gracias],
  formato: (1080, 1920), etiqueta: [Domingo],
  detalle: [10:30 a. m. · Todos invitados],
  llamada: [Confirma tu asistencia →], marca: marca,
)

// 3 — cuadrado, título largo: se achica para caber
#carteles.evento(
  21, [diciembre], [Retiro de matrimonios: edificando el hogar sobre la roca de la Palabra de Dios],
  formato: (1080, 1080), detalle: [Casa de retiros · cupos limitados],
  llamada: [Inscríbete →], marca: marca,
)

// 4 — apaisado, sin llamada ni detalle: solo fecha y título
#carteles.evento(
  7, [ene], [Reunión de líderes],
  formato: (1600, 900), marca: marca,
)
