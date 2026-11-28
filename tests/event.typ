// event / V2 — los mismos casos del preset de v1, con la sintaxis nueva.
// Cada caso es una página; tests/harness/ref/evento.typ es su par en v1.
// La fecha (v1 `dia`, `mes`) es `date`, partida por el salto de línea: `#date[14 \ nov]`.
#import "../src/lib.typ": *

#let marca = text(font: "Jost", size: 22pt, weight: 600, tracking: 0.12em)[TU MARCA]

// 1 — retrato (4:5), con todo
#event(brand: marca)[
  #date[14 \ nov]
  #tag[Conferencia]
  #headline[Conferencia de otoño: la soberanía de Dios en la vida diaria]
  #prose[Sábado · 9:00 a. m. · Salón principal]
  #call[Reserva tu lugar →]
]

// 2 — story (9:16): sobra alto, el título queda abajo
#event(artboard: (1080, 1920), brand: marca)[
  #date[2 \ dic]
  #tag[Domingo]
  #headline[Culto de acción de gracias]
  #prose[10:30 a. m. · Todos invitados]
  #call[Confirma tu asistencia →]
]

// 3 — cuadrado, título largo: se achica para caber
#event(artboard: (1080, 1080), brand: marca)[
  #date[21 \ diciembre]
  #headline[Retiro de matrimonios: edificando el hogar sobre la roca de la Palabra de Dios]
  #prose[Casa de retiros · cupos limitados]
  #call[Inscríbete →]
]

// 4 — apaisado, sin llamada ni detalle: solo fecha y título
#event(artboard: (1600, 900), brand: marca)[
  #date[7 \ ene]
  #headline[Reunión de líderes]
]
