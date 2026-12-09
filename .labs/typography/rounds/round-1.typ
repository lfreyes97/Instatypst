// Juegos con tipografía: anaglifos, halos, desenfoques simulados, sobreposiciones, rotaciones, extrusión…
// Typst no tiene blur ni modos de mezcla: se simulan con copias desplazadas y transparencias.
// Compilar: typst compile --root . --font-path Fonts .labs/typography/rounds/round-1.typ "salida/typography/round-1-{p}.png" --ppi 72
#let papel = rgb("#f3ecdf")
#let tinta = rgb("#201a16")
#let carmesi = rgb("#8f2a22")
#let noche = rgb("#14161c")
#let claro = rgb("#ebe3d3")

#set page(width: 1500pt, height: auto, margin: 56pt, fill: papel)
#set text(font: "Bricolage Grotesque", size: 18pt, fill: tinta, lang: "es")

// Una celda: rótulo y lienzo de alto fijo, con fondo opcional.
#let celda(titulo, nota, fondo: none, alto: 360pt, cuerpo) = block(width: 100%, breakable: false)[
  #text(weight: 700, size: 20pt)[#titulo] #h(8pt) #text(size: 14pt, fill: tinta.transparentize(35%))[#nota]
  #v(6pt)
  #block(width: 100%, height: alto, fill: fondo, radius: 8pt, clip: true, inset: 0pt, align(center + horizon, cuerpo))
]

#let palabra = "odio humani generis"

// 1 · Anaglifo: dos copias desplazadas, roja y cian, superpuestas
#let anaglifo(t, size, font, d: 7pt, rojo: rgb("#ff2a2a"), cian: rgb("#00e5ff"), centro: white) = {
  box({
    place(center + horizon, dx: -d, text(font: font, size: size, fill: rojo.transparentize(10%))[#t])
    place(center + horizon, dx: d, text(font: font, size: size, fill: cian.transparentize(10%))[#t])
    place(center + horizon, text(font: font, size: size, fill: centro.transparentize(88%))[#t])
    hide(text(font: font, size: size)[#t])
  })
}

// 2 · Halo: copias en anillos, cada vez más tenues hacia fuera
#let halo(t, size, font, color, r: 14pt, pasos: 14, fill: white) = box({
  for k in range(pasos, 0, step: -1) {
    let rad = r * k / pasos
    for a in range(0, 360, step: 45) {
      place(center + horizon, dx: rad * calc.cos(a * 1deg), dy: rad * calc.sin(a * 1deg),
        text(font: font, size: size, fill: color.transparentize(100% - 6% - 2% * (pasos - k)))[#t])
    }
  }
  text(font: font, size: size, fill: fill)[#t]
})

// 3 · Desenfoque simulado: muchas copias ligeras en disco
#let blur(t, size, font, color, r: 9pt) = box({
  for k in range(0, 36) {
    let a = k * 137.5deg
    let d = r * calc.sqrt(k / 36)
    place(center + horizon, dx: d * calc.cos(a), dy: d * calc.sin(a), text(font: font, size: size, fill: color.transparentize(93%))[#t])
  }
  hide(text(font: font, size: size)[#t])
})

// 4 · Estela de movimiento
#let estela(t, size, font, color, n: 10, paso: 22pt) = box({
  for k in range(n, 0, step: -1) {
    place(center + horizon, dx: -paso * k, text(font: font, size: size, fill: color.transparentize(100% - 70% / n * (n - k + 1)))[#t])
  }
  text(font: font, size: size, fill: color)[#t]
})

// 5 · Extrusión: copias apiladas a 1pt hacia abajo-derecha
#let extrusion(t, size, font, frente, lado, n: 26) = box({
  for k in range(n, 0, step: -1) {
    place(center + horizon, dx: 1.1pt * k, dy: 1.1pt * k, text(font: font, size: size, fill: lado)[#t])
  }
  text(font: font, size: size, fill: frente)[#t]
})

// 6 · Texto sobre círculo: cada letra rotada alrededor del centro
#let circulo(t, radio, size, font, color, inicio: -200deg, arco: 220deg) = {
  let cs = t.clusters()
  box(width: radio * 2 + size, height: radio * 2 + size, {
    for (i, c) in cs.enumerate() {
      let a = inicio + arco * i / calc.max(cs.len() - 1, 1)
      place(center + horizon, dx: radio * calc.cos(a), dy: radio * calc.sin(a),
        rotate(a + 90deg, text(font: font, size: size, fill: color)[#c]))
    }
  })
}

// 7 · Peso creciente letra a letra (eje wght de Bricolage)
#let pesos(t, size, color) = {
  let cs = t.clusters()
  cs.enumerate().map(((i, c)) => text(font: "Bricolage Grotesque 96pt", size: size, fill: color, weight: int(200 + 600 * i / calc.max(cs.len() - 1, 1)))[#c]).join()
}

// 8 · Letras sueltas, cada una con tamaño y giro propios
#let danza(t, size, font, color, acento) = {
  let cs = t.clusters()
  cs.enumerate().map(((i, c)) => box(baseline: 0pt,
    rotate(calc.sin(i * 1.7) * 9deg, text(font: font, size: size * (1 + 0.28 * calc.sin(i * 2.3)), fill: if calc.rem(i, 5) == 2 { acento } else { color })[#c]))).join()
}

#text(size: 44pt, weight: 700)[Juegos tipográficos] \
#text(fill: tinta.transparentize(35%))[Sobreposiciones, rotaciones, halos, desenfoques y anaglifos hechos solo con Typst. Texto de prueba: «#palabra».]
#v(20pt)

#grid(columns: (1fr, 1fr), column-gutter: 28pt, row-gutter: 26pt,
  celda("Anaglifo", "rojo y cian a ±8 pt, centro casi blanco", fondo: noche,
    anaglifo("ODIO", 190pt, "Bebas Neue", d: 8pt)),
  celda("Anaglifo, serifa", "mismo juego, Bodoni Moda", fondo: noche,
    anaglifo("odio", 170pt, "Bodoni Moda", d: 6pt)),

  celda("Halo", "neón: copias translúcidas en anillos", fondo: noche,
    halo("humani", 130pt, "Syne", rgb("#ff3d6e"), r: 22pt, fill: rgb("#ffe9ef"))),
  celda("Halo dorado", "sobre carmesí", fondo: carmesi,
    halo("generis", 150pt, "Fraunces", rgb("#ffd27a"), r: 20pt, fill: rgb("#fff4d8"))),

  celda("Desenfoque simulado", "36 copias al 7 % en espiral áurea", fondo: claro,
    stack(dir: ttb, spacing: 6pt,
      blur("odio", 170pt, "Bricolage Grotesque", tinta, r: 12pt),
      text(font: "Bricolage Grotesque", size: 60pt)[nítido por debajo])),
  celda("Desenfoque como sombra", "texto nítido sobre su propio borrón", fondo: claro,
    box({
      place(center + horizon, dy: 16pt, blur("humani", 90pt, "Syne", carmesi, r: 18pt))
      text(font: "Syne", size: 90pt, fill: tinta, weight: 800)[humani]
    })),

  celda("Estela de movimiento", "copias que se desvanecen", fondo: claro,
    pad(left: 130pt, estela("generis", 150pt, "Bebas Neue", carmesi, n: 10, paso: 12pt))),
  celda("Extrusión", "28 copias a 1,1 pt", fondo: claro,
    extrusion("ODIO", 210pt, "Bebas Neue", papel, carmesi, n: 28)),

  celda("Círculo", "letra a letra sobre un arco", fondo: noche,
    circulo("odio humani generis · odio humani generis", 140pt, 36pt, "Fraunces", rgb("#efe8d8"), inicio: -250deg, arco: 320deg)),
  celda("Peso creciente", "eje wght de 200 a 800", fondo: claro,
    pesos("odio humani", 96pt, tinta)),

  celda("Danza", "cada letra con su giro y su tamaño", fondo: claro,
    danza("odio humani", 96pt, "Fraunces", tinta, carmesi)),
  celda("Contorno", "trazo sin relleno, tres capas rotadas", fondo: claro, {
    for (a, c) in ((-8deg, carmesi), (0deg, tinta), (8deg, carmesi.lighten(50%))) {
      place(center + horizon, rotate(a, text(font: "Bebas Neue", size: 230pt, fill: rgb("#ffffff00"), stroke: 2.4pt + c)[ODIO]))
    }
  }),

  celda("Sobreposición", "palabras apiladas con espaciado negativo", fondo: claro,
    {
      let w(t, c) = text(font: "Bebas Neue", size: 150pt, fill: c.transparentize(15%))[#t]
      stack(dir: ttb, spacing: -42pt, w("odio", carmesi), w("humani", tinta), w("generis", carmesi))
    }),
  celda("Reflejo con degradado", "copia invertida que se desvanece", fondo: claro,
    stack(dir: ttb, spacing: 0pt,
      text(font: "Bodoni Moda", size: 150pt, fill: tinta)[odio],
      scale(y: -100%, origin: top + left, reflow: true,
        text(font: "Bodoni Moda", size: 150pt, fill: gradient.linear(tinta.transparentize(30%), papel, angle: 90deg))[odio]))),

  celda("Degradado en el texto", "gradient.linear como relleno", fondo: claro,
    text(font: "Syne", size: 92pt, weight: 800, fill: gradient.linear(carmesi, rgb("#e9a23b"), rgb("#2b5d8a"), angle: 0deg))[humani]),
  celda("Rueda de rotaciones", "una palabra girada cada 30°", fondo: noche, {
    for k in range(0, 12) {
      place(center + horizon, rotate(k * 30deg, origin: left + horizon,
        text(font: "Jost", size: 52pt, fill: rgb("#efe8d8").transparentize(100% - 12% - 6% * k))[#h(30pt)generis]))
    }
  }),
)
