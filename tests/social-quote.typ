// social-quote / V2 — los mismos casos del preset de v1, con la sintaxis nueva.
// Cada caso es una página; tests/harness/ref/social-quote.typ es su par en v1.
// Páginas 1-6: la variante "classic" tal cual; 7: con los campos de contenido;
// 8-16: una variante por página, en formatos varios.
// La foto es un recurso pendiente: se pasa como bytes (como en la referencia).
#import "../src/lib.typ": *

#let larga = [Una obra pseudónima que presenta una síntesis neoplatónica cristianizada bajo el nombre de un discípulo de los apóstoles adquiere autoridad precisamente por una identidad apostólica que no posee. Si esa obra contribuye posteriormente a consolidar determinadas estructuras metafísicas de la teología y liturgia medieval, uno puede describir teológicamente esa falsificación como una #highlight[obra diabólica]: no porque podamos demostrar la agencia personal del diablo, sino porque el mecanismo es exactamente el tipo de engaño que la teología cristiana atribuye a Satanás.]
#let corta = [La constancia entrena al algoritmo… y a tu #highlight[audiencia].]
#let quien = [Luis Felipe Reyes de los Reyes]
#let foto = read("harness/ref/examples/avatar.jpg", encoding: none)

// el cuerpo común: la cita y el autor, con la posición de la atribución
#let social(cita, position: "bottom", ..args) = frame(preset: "social-quote", initials: "LR", ..args)[
  #author(position: position)[#quien]
  #quote[#cita]
]

// story, tarjeta con foto y atribución arriba, fondo verde
#social(larga, position: "top", photo: foto, artboard: (1080, 1920), theme: (paper: rgb("#13ddab")))
// cuadrado, cita corta: el cuerpo sube hasta el máximo
#social(corta, artboard: (1080, 1080), quote-mark: true)
// de sangre
#social(larga, photo: foto, style: "bleed", artboard: (1080, 1350))
// abierta, atribución al lado
#social(corta, position: "side", photo: foto, style: "open", artboard: (1080, 1350), quote-mark: true)
// apaisado (twitter)
#social(corta, photo: foto, artboard: "twitter")
// con marca y notas
#social(corta, artboard: (1080, 1350),
  brand: text(weight: 700, tracking: 0.12em, size: 18pt)[TU MARCA],
  note-left: (icon: "🔒", text: "privado"), note-right: (icon: "🔑", text: "llave"))

// ── contenido extra y variantes ──
#let media = [Lo que no se mide no se mejora, pero lo que se mide mal se empeora con toda #highlight[confianza]: elige bien la métrica antes de optimizarla.]
#let breve = [Menos, pero #highlight[mejor].]
#let datos = (handle: "@luisreyes", date: "5 nov 2026", verified: true)
#let cifras = (comments: 48, shares: 1310, likes: 12345, views: 2500000)

// 7. el clásico con usuario, fecha, insignia, contexto y métricas
#social(media, photo: foto, artboard: (1080, 1350), ..datos,
  tag: [En respuesta a \@marta], metrics: cifras)
// 8. publicación, con la cita anidada y las métricas
#social(media, photo: foto, variant: "post", artboard: (1080, 1350),
  ..datos, metrics: cifras,
  reply: (name: [Marta Gil], handle: "@marta", text: [¿Qué métrica usarías para medir el alcance real?]))
// 9. mensaje, story
#social(corta, photo: foto, variant: "chat", artboard: (1080, 1920),
  ..datos, tag: [Hoy], metrics: (likes: 214, comments: 12),
  reply: (name: [Marta Gil], text: [¿Publicar todos los días sirve de algo?]))
// 10. editorial, cuadrado, firma al lado
#social(media, position: "side", variant: "editorial", artboard: (1080, 1080),
  tag: [De _Notas sobre medir_], date: "2026")
// 11. papel, con comilla y foto
#social(media, photo: foto, variant: "paper", artboard: (1080, 1350),
  quote-mark: true, tag: [Cuaderno, p. 12], date: "5 nov 2026")
// 12. pizarra, apaisada
#social(media, variant: "chalkboard", artboard: "twitter",
  tag: [Clase de métricas], date: [5 de noviembre], verified: true)
// 13. recorte, la cita larga
#social(larga, photo: foto, variant: "clipping", artboard: (1080, 1350),
  tag: [Teología e historia], date: "Miércoles, 5 de noviembre de 2026", handle: "@luisreyes")
// 14. aura, LinkedIn
#social(corta, photo: foto, variant: "aura", artboard: (1200, 1200),
  ..datos, tag: [Lo más leído de la semana], metrics: (likes: 3400, shares: 120))
// 15. minimal, cuadrado
#social(breve, variant: "minimal", artboard: (1080, 1080), date: "2026")
// 16. subrayado, story, atribución arriba
#social(media, position: "top", variant: "underline", artboard: (1080, 1920),
  quote-mark: true, tag: [Idea del día], handle: "@luisreyes")
