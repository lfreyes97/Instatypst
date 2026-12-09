// Juegos con tipografía, sexta ronda: degradado cónico (gradient.conic) como relleno, trazo y fondo
// Compilar: typst compile --root . --font-path Fonts .labs/typography/rounds/round-6.typ "salida/typography/round-6-{p}.png" --ppi 72
#let papel = rgb("#f3ecdf")
#let claro = rgb("#ebe3d3")
#let tinta = rgb("#201a16")
#let carmesi = rgb("#8f2a22")
#let noche = rgb("#101218")
#let crema = rgb("#efe8d8")
#let rojo = rgb("#ff2a3d")
#let cian = rgb("#19e6ff")
#let verde = rgb("#39ff88")
#let magenta = rgb("#ff2bd6")

#set page(width: 1500pt, height: auto, margin: 56pt, fill: papel)
#set text(font: "Bricolage Grotesque", size: 18pt, fill: tinta, lang: "es")

#let celda(titulo, nota, fondo: claro, alto: 340pt, cuerpo) = block(width: 100%, breakable: false)[
  #text(weight: 700, size: 20pt)[#titulo] #h(8pt) #text(size: 14pt, fill: tinta.transparentize(35%))[#nota]
  #v(6pt)
  #block(width: 100%, height: alto, fill: fondo, radius: 8pt, clip: true, inset: 0pt, align(center + horizon, cuerpo))
]

#let oro = rgb("#e9a23b")
#let azul = rgb("#2b5d8a")
#let T(t, size, font, c, peso: 800) = text(font: font, size: size, weight: peso, fill: c)[#t]
#let B = "Bricolage Grotesque"

#let c-marca = gradient.conic(carmesi, oro, azul, carmesi)
#let c-arco = gradient.conic(..color.map.rainbow, space: oklch)
#let c-reloj = gradient.conic((rojo, 0%), (rojo, 25%), (crema, 25%), (crema, 50%), (carmesi, 50%), (carmesi, 75%), (noche, 75%), (noche, 100%))
#let c-metal = gradient.conic(rgb("#f2f2f2"), rgb("#5b6068"), rgb("#e6e8ec"), rgb("#3b3f46"), rgb("#f2f2f2"), rgb("#6a7078"), rgb("#f2f2f2"))
#let c-fuego = gradient.conic(rgb("#fff2b0"), oro, rojo, carmesi, noche, carmesi, rojo, oro, rgb("#fff2b0"))
#let c-hielo = gradient.conic(white, cian, azul, noche, azul, cian, white)

// Cada letra con su propio centro y ángulo desfasado
#let por-letra(t, size, font, cols, paso: 40deg) = {
  for (i, c) in t.clusters().enumerate() {
    text(font: font, size: size, weight: 800, fill: gradient.conic(..cols, angle: paso * i))[#c]
  }
}

// Relleno cónico con trazo cónico opuesto
#let doble(t, size, font, a, b, g: 8pt) = text(font: font, size: size, weight: 800, fill: a, stroke: (paint: b, thickness: g, join: "round"))[#t]

// Recorte negativo: el cónico es el fondo y el texto lo deja pasar
#let negativo(t, size, font, grad, fondo) = box(fill: grad, inset: (x: 30pt, y: 20pt), radius: 6pt, T(t, size, font, fondo))

// Disco: un cónico enorme recortado en círculo con el texto encima
#let disco(t, size, font, grad, d: 270pt) = box({
  place(center + horizon, circle(radius: d / 2, fill: grad))
  place(center + horizon, T(t, size, font, crema))
  hide(rect(width: d, height: d))
})

// Barrido: copias con cónicos de ángulo creciente apiladas con transparencia (estela de color)
#let estela(t, size, font, n: 6) = box({
  for k in range(n, 0, step: -1) {
    place(center + horizon, dx: k * 5pt, dy: k * 3pt, text(font: font, size: size, weight: 800, fill: gradient.conic(rojo, oro, cian, magenta, rojo, angle: 40deg * k).sharp(8))[#t])
  }
  T(t, size, font, noche)
})

#grid(columns: (1fr, 1fr), column-gutter: 28pt, row-gutter: 26pt,
  celda("Cónico de marca", "carmesí, oro y azul de las láminas", fondo: noche,
    text(font: B, size: 150pt, weight: 800, fill: c-marca)[humani]),

  celda("Arcoíris en oklch", "toda la rueda, interpolada en oklch", fondo: noche,
    text(font: B, size: 150pt, weight: 800, fill: c-arco)[generis]),

  celda("Reloj", "cuatro cuadrantes de corte duro", fondo: rgb("#7a8aa0"),
    text(font: B, size: 190pt, weight: 800, fill: c-reloj)[odio]),

  celda("Cromo", "ocho reflejos: metal pulido", fondo: rgb("#1a1d23"),
    text(font: "Syne", size: 96pt, weight: 800, fill: c-metal)[humani]),

  celda("Fuego", "centro incandescente que se apaga en brasa", fondo: noche,
    text(font: B, size: 150pt, weight: 800, fill: c-fuego)[odio]),

  celda("Hielo", "blanco, cian y azul profundo", fondo: noche,
    text(font: B, size: 150pt, weight: 800, fill: c-hielo)[generis]),

  celda("Un cónico por letra", "cada letra con el ángulo desfasado", fondo: noche,
    por-letra("odio humani", 112pt, B, (rojo, oro, cian, magenta, rojo), paso: 55deg)),

  celda("Relleno y trazo opuestos", "dos cónicos girados 180 grados", fondo: noche,
    doble("humani", 150pt, B, gradient.conic(oro, carmesi, oro), gradient.conic(azul, cian, azul, angle: 180deg), g: 9pt)),

  celda("Recorte negativo", "el cónico es el fondo, el texto es hueco", fondo: papel,
    negativo("odio", 140pt, B, c-marca, papel)),

  celda("Disco", "cónico recortado en círculo con texto encima", fondo: noche,
    disco("odio", 96pt, B, c-arco, d: 280pt)),

  celda("Estela cónica", "seis copias con ángulos distintos y borde duro", fondo: claro,
    estela("humani", 150pt, B)),

  celda("Cónico centrado fuera", "centro en la esquina: abanico de color", fondo: noche,
    text(font: B, size: 150pt, weight: 800, fill: gradient.conic(rojo, oro, verde, cian, magenta, rojo, center: (0%, 100%)).sharp(6))[generis]),
)
