// ─────────────────────────────────────────────────────────────
//  modules/i18n/es.typ — Instatypst en español
//
//    #import "/src/modules/i18n/es.typ": *
//
//    #suizo(formato: "cuadrado", tema: "noche", autor: [B. B. Warfield])[
//      #etiqueta[DEL ENSAYO]
//      #principal[El calvinismo es simplemente la religión en su]
//      #conclusion[PUREZA.]
//    ]
//    #marco(preset: "cita-social", variante: "recorte")[…]
//
//  Es una capa de nombres: cada función traduce sus argumentos (claves y valores: preset,
//  variante, formato, tema, fuentes, orla, cadena, paginador, los roles de un tema en
//  diccionario) con las tablas de `i18n.typ` y llama a la inglesa. Lo que no es un alias pasa
//  tal cual, así que el inglés también vale (`#suizo(artboard: "square")`). Trae además todo lib
//  (`*`), para mezclar con lo que no tiene nombre español.
//
//  Es el único archivo del paquete que importa lib: va encima del núcleo, y lib no lo importa.
//  Quien use el paquete como `@local/instatypst` tiene lo mismo en `es` (`es.suizo`, `es.marco`…).
//  Las funciones salen de `i18n.surface`: añadir un alias en la tabla basta para la versión
//  por clave (`marco(clave: …)`); un preset o un elemento nuevo pide además su línea aquí.
// ─────────────────────────────────────────────────────────────

#import "/src/lib.typ": *

#let (
  marco,
  // presets
  lienzo, liso, suizo, lamina-cita, bauhaus, plano, franjas, demostracion, mosaico, teselas, hojas, esquela,
  folio, linea-tiempo, cita-orlada, capitulo-orlado, pregunta-orlada, evento, contraste, consejo, gozne,
  escalera, cita-social, almanaque, cartel-tipografico, cuadro, pasaje, mesa,
  // elementos
  etiqueta, subtitulo, titular, principal, prosa, conclusion, cita, epigrafe, verso, pie, marca, cifra, versus,
  lista, fecha, autor, fechas, cargo, obra, llamada, siguiente, pista, usuario, coda, glosa, nota, rotulo, perno,
  calendario, reloj, glifo, regla, paginador,
) = es

// Las mismas con tilde.
#let (subtítulo, epígrafe, rótulo, conclusión, años) = (subtitulo, epigrafe, rotulo, conclusion, fechas)
#let (inscripcion, inscripción, lámina-cita) = (lamina-cita, lamina-cita, lamina-cita)
#let (anaglifo, cartel-tipográfico) = (cartel-tipografico, cartel-tipografico)
#let (demostración, línea-tiempo, capítulo-orlado) = (demostracion, linea-tiempo, capitulo-orlado)
