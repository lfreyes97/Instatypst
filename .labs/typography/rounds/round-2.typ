// Juegos con tipografía, segunda ronda: glitch, rebanadas, caleidoscopio, trama, sombra larga, ola, pegatina…
// Compilar: typst compile --root . --font-path Fonts .labs/typography/rounds/round-2.typ "salida/typography/round-2-{p}.png" --ppi 72
#let papel = rgb("#f3ecdf")
#let claro = rgb("#ebe3d3")
#let tinta = rgb("#201a16")
#let carmesi = rgb("#8f2a22")
#let noche = rgb("#14161c")
#let crema = rgb("#efe8d8")

#set page(width: 1500pt, height: auto, margin: 56pt, fill: papel)
#set text(font: "Bricolage Grotesque", size: 18pt, fill: tinta, lang: "es")

#let celda(titulo, nota, fondo: claro, alto: 360pt, cuerpo) = block(width: 100%, breakable: false)[
  #text(weight: 700, size: 20pt)[#titulo] #h(8pt) #text(size: 14pt, fill: tinta.transparentize(35%))[#nota]
  #v(6pt)
  #block(width: 100%, height: alto, fill: fondo, radius: 8pt, clip: true, inset: 0pt, align(center + horizon, cuerpo))
]

// 1 · Rebanadas: el texto cortado en franjas horizontales desplazadas
#let rebanadas(t, size, font, color, desplazos) = context {
  let m = measure(text(font: font, size: size)[#t])
  let n = desplazos.len()
  let h = m.height / n
  stack(dir: ttb, ..desplazos.enumerate().map(((i, dx)) =>
    box(width: m.width + 80pt, height: h, clip: true,
      place(top + left, dx: 40pt + dx, dy: -i * h, text(font: font, size: size, fill: color)[#t]))))
}

// 2 · Trama de puntos como relleno
#let puntos(c, r: 3pt, paso: 10pt) = tiling(size: (paso, paso))[#place(center + horizon, circle(radius: r, fill: c))]
#let rayas(c, ancho: 4pt, paso: 12pt) = tiling(size: (paso, paso))[#place(left + top, rect(width: paso, height: ancho, fill: c))]

// 3 · Sombra larga: 80 copias planas hacia abajo-derecha, mismo color
#let larga(t, size, font, frente, sombra, n: 90) = box({
  for k in range(n, 0, step: -1) {
    place(center + horizon, dx: k * 1.4pt, dy: k * 1.4pt, text(font: font, size: size, fill: sombra.transparentize(k * 0.6% + 10%))[#t])
  }
  text(font: font, size: size, fill: frente)[#t]
})

// 4 · Ola: cada letra desplazada en seno
#let ola(t, size, font, color, amp: 30pt, freq: 0.7) = t.clusters().enumerate().map(((i, c)) =>
  box(baseline: calc.sin(i * freq * 1rad) * amp, text(font: font, size: size, fill: color)[#c])).join()

// 5 · Espiral: letras que giran y se acercan al centro
#let espiral(t, size, font, color, r0: 170pt, vueltas: 1.6) = {
  let cs = t.clusters()
  box(width: r0 * 2 + size, height: r0 * 2 + size, for (i, c) in cs.enumerate() {
    let u = i / calc.max(cs.len() - 1, 1)
    let a = -90deg + 360deg * vueltas * u
    let r = r0 * (1 - 0.8 * u)
    place(center + horizon, dx: r * calc.cos(a), dy: r * calc.sin(a), rotate(a + 90deg, text(font: font, size: size * (1 - 0.35 * u), fill: color)[#c]))
  })
}

// 6 · Caleidoscopio: cuatro copias giradas y reflejadas a partir del mismo centro
#let caleidoscopio(t, size, font, color) = box(width: size * 4, height: size * 4, {
  for (k, a) in (0deg, 90deg, 180deg, 270deg).enumerate() {
    place(center + horizon, rotate(a, origin: center + horizon,
      move(dx: -size * 0.8, dy: size * 0.05, text(font: font, size: size, fill: color.transparentize(30%))[#t])))
  }
})

// 7 · Pegatina: contorno grueso por detrás en 16 direcciones + sombra suave
#let pegatina(t, size, font, relleno, borde, grosor: 9pt) = box({
  for a in range(0, 360, step: 22) {
    place(center + horizon, dx: grosor * calc.cos(a * 1deg), dy: grosor * calc.sin(a * 1deg), text(font: font, size: size, fill: borde)[#t])
  }
  text(font: font, size: size, fill: relleno)[#t]
})

// 8 · Relieve (letterpress): luz arriba-izquierda, sombra abajo-derecha
#let relieve(t, size, font, base, luz: white, sombra: rgb("#00000080")) = box({
  place(center + horizon, dx: -2pt, dy: -2pt, text(font: font, size: size, fill: luz)[#t])
  place(center + horizon, dx: 2pt, dy: 2pt, text(font: font, size: size, fill: sombra)[#t])
  text(font: font, size: size, fill: base)[#t]
})

// 9 · Cinta: una línea repetida, inclinada
#let cinta(t, size, font, color, ang: -12deg, ancho: 2400pt) = rotate(ang, block(width: ancho, text(font: font, size: size, fill: color, ((t + " · ") * 14))))

#text(size: 44pt, weight: 700)[Juegos tipográficos · segunda ronda] \
#text(fill: tinta.transparentize(35%))[Glitch, rebanadas, tramas, sombra larga, olas, espirales, caleidoscopio, pegatinas y relieves. Texto de prueba: «odio humani generis».]
#v(20pt)

#grid(columns: (1fr, 1fr), column-gutter: 28pt, row-gutter: 26pt,
  celda("Glitch", "franjas desplazadas + canales rojo y cian", fondo: noche, {
    place(center + horizon, dx: -9pt, rebanadas("ODIO", 190pt, "Bebas Neue", rgb("#ff2a4d").transparentize(15%), (0pt, 6pt, -4pt, 16pt, -10pt, 3pt)))
    place(center + horizon, dx: 9pt, rebanadas("ODIO", 190pt, "Bebas Neue", rgb("#00e5ff").transparentize(15%), (0pt, -5pt, 4pt, -14pt, 9pt, -3pt)))
  }),
  celda("Rebanadas", "tres cortes, tres desplazamientos", fondo: claro,
    rebanadas("humani", 150pt, "Fraunces", tinta, (0pt, 26pt, -20pt, 10pt))),

  celda("Trama de puntos", "tiling como relleno del texto", fondo: carmesi,
    text(font: "Bebas Neue", size: 220pt, fill: puntos(crema, r: 4.6pt, paso: 10pt))[ODIO]),
  celda("Trama de rayas", "rayas inclinadas sobre papel", fondo: claro,
    text(font: "Syne", size: 88pt, weight: 800, fill: rayas(carmesi, ancho: 6pt, paso: 14pt))[humani]),

  celda("Sombra larga", "90 copias que se desvanecen", fondo: carmesi,
    larga("generis", 150pt, "Bebas Neue", crema, rgb("#4a0f0b"))),
  celda("Ola", "baseline en seno, letra a letra", fondo: claro,
    ola("odio humani generis", 70pt, "Fraunces", tinta, amp: 26pt, freq: 0.6)),

  celda("Espiral", "letras que giran y se encogen", fondo: noche, alto: 460pt,
    espiral("odio humani generis · odio humani generis", 40pt, "Fraunces", crema, r0: 150pt, vueltas: 1.4)),
  celda("Caleidoscopio", "cuatro rotaciones del mismo texto", fondo: claro, alto: 460pt,
    caleidoscopio("odio", 120pt, "Bodoni Moda", carmesi)),

  celda("Pegatina", "contorno grueso en 17 direcciones", fondo: noche,
    pegatina("humani", 130pt, "Syne", carmesi, crema, grosor: 7pt)),
  celda("Relieve", "luz y sombra opuestas, texto del color del fondo", fondo: rgb("#d9d0bf"),
    relieve("odio", 190pt, "Bebas Neue", rgb("#d9d0bf"), luz: rgb("#ffffffcc"), sombra: rgb("#00000055"))),

  celda("Cinta inclinada", "una línea repetida, rotada -12°", fondo: carmesi,
    cinta("odio humani generis", 56pt, "Bebas Neue", crema.transparentize(10%))),
  celda("Doble exposición", "dos palabras enormes casi transparentes", fondo: claro, {
    place(center + horizon, dx: -90pt, dy: -30pt, text(font: "Bebas Neue", size: 220pt, fill: carmesi.transparentize(35%))[ODIO])
    place(center + horizon, dx: 40pt, dy: 40pt, text(font: "Bebas Neue", size: 170pt, fill: noche.transparentize(40%))[GENERIS])
  }),

  celda("Cursiva inclinada", "skew + sombra de suelo", fondo: claro, {
    skew(ax: -18deg, text(font: "Bodoni Moda", size: 150pt, style: "italic", fill: tinta)[humani])
  }),
  celda("Tachado de censura", "barras negras sobre tres de cuatro palabras", fondo: claro, {
    let b(t, tapar) = box(inset: (x: 6pt), if tapar { box(fill: tinta, text(font: "Bricolage Grotesque", size: 40pt, fill: tinta)[#t]) } else { text(font: "Bricolage Grotesque", size: 40pt, weight: 700, fill: carmesi)[#t] })
    stack(dir: ltr, spacing: 8pt, b("Una", true), b("multitud", true), b("ingente", true), b("odio", false))
  }),
)
