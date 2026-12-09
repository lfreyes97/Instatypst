// Juegos con tipografía, tercera ronda: degradados duros, foco, rescate de recortes (ransom), fichas, abanicos, suelo, lupa…
// Compilar: typst compile --root . --font-path Fonts .labs/typography/rounds/round-3.typ "salida/typography/round-3-{p}.png" --ppi 72
#let papel = rgb("#f3ecdf")
#let claro = rgb("#ebe3d3")
#let tinta = rgb("#201a16")
#let carmesi = rgb("#8f2a22")
#let noche = rgb("#14161c")
#let crema = rgb("#efe8d8")
#let oro = rgb("#e9a23b")
#let azul = rgb("#2b5d8a")

#set page(width: 1500pt, height: auto, margin: 56pt, fill: papel)
#set text(font: "Bricolage Grotesque", size: 18pt, fill: tinta, lang: "es")

#let celda(titulo, nota, fondo: claro, alto: 360pt, cuerpo) = block(width: 100%, breakable: false)[
  #text(weight: 700, size: 20pt)[#titulo] #h(8pt) #text(size: 14pt, fill: tinta.transparentize(35%))[#nota]
  #v(6pt)
  #block(width: 100%, height: alto, fill: fondo, radius: 8pt, clip: true, inset: 0pt, align(center + horizon, cuerpo))
]

// Degradado cónico como relleno
#let conico = gradient.conic(carmesi, oro, azul, carmesi, center: (50%, 50%))

// Foco: relleno radial, brillante en el centro y apagado en el borde
#let foco(c, f) = gradient.radial(c, f, focal-center: (50%, 50%), radius: 70%)

// Dos tonos con corte duro por la mitad
#let partido(a, b, ang: 90deg) = gradient.linear((a, 0%), (a, 50%), (b, 50%), (b, 100%), angle: ang)

// Inline concéntrico: trazos de grosor decreciente que alternan color
#let concentrico(t, size, font, colores, grosor: 14pt) = box({
  let n = colores.len()
  for (i, c) in colores.enumerate() {
    let g = grosor * (n - i) / n
    place(center + horizon, text(font: font, size: size, fill: c, stroke: (paint: c, thickness: g, join: "round"))[#t])
  }
  hide(text(font: font, size: size)[#t])
})

// Banda inclinada: el texto apagado y, por encima, una banda iluminada
#let banda(t, size, font, base, brillo, ang: -18deg, grueso: 70pt) = box(width: 560pt, height: size * 1.3, {
  place(center + horizon, text(font: font, size: size, fill: base)[#t])
  place(center + horizon, rotate(ang, box(width: 1400pt, height: grueso, clip: true,
    place(center + horizon, rotate(-ang, text(font: font, size: size, fill: brillo)[#t])))))
})

// Vibración: copias horizontales muy juntas, muy tenues (desenfoque de movimiento)
#let vibra(t, size, font, color, n: 24, ancho: 70pt) = box({
  for k in range(0, n) {
    place(center + horizon, dx: -ancho / 2 + ancho * k / (n - 1), text(font: font, size: size, fill: color.transparentize(93%))[#t])
  }
  text(font: font, size: size, fill: color)[#t]
})

// Abanico: copias giradas desde un mismo pivote
#let abanico(t, size, font, color, desde: -50deg, hasta: 0deg, n: 9) = box(width: 700pt, height: 330pt, {
  for k in range(0, n) {
    let a = desde + (hasta - desde) * k / (n - 1)
    place(left + horizon, dx: 40pt, rotate(a, origin: left + horizon,
      text(font: font, size: size, fill: color.transparentize(100% - 12% - 88% * k / (n - 1)))[#t]))
  }
})

// Rescate de recortes (ransom note): cada letra con su fuente, color, fondo y giro
#let ransom(t, size) = {
  let fuentes = ("Bodoni Moda", "Bebas Neue", "Fraunces", "Syne", "IM FELL English", "Jost", "Marcellus", "Caveat", "Prata")
  let fondos = (papel, carmesi, noche, oro, crema, azul)
  let tintas = (tinta, crema, crema, tinta, carmesi, crema)
  t.clusters().enumerate().map(((i, c)) => if c == " " { h(size * 0.35) } else {
    let k = calc.rem(i * 5 + 3, fuentes.len())
    let j = calc.rem(i * 7 + 1, fondos.len())
    box(inset: (x: 5pt, y: 3pt), fill: fondos.at(j), stroke: 0.6pt + tinta.transparentize(60%),
      baseline: 0pt, rotate(calc.sin(i * 2.1) * 7deg, text(font: fuentes.at(k), size: size * (0.85 + 0.35 * calc.rem(i * 3, 4) / 3), fill: tintas.at(j))[#c]))
  }).join(h(2pt))
}

// Fichas: cada letra en un cuadrado de color (estilo Scrabble o cartel de feria)
#let fichas(t, lado, font, fondos, tinta-) = {
  t.clusters().enumerate().map(((i, c)) => if c == " " { h(lado * 0.4) } else {
    box(width: lado, height: lado, fill: fondos.at(calc.rem(i, fondos.len())), radius: lado * 0.12,
      align(center + horizon, text(font: font, size: lado * 0.7, fill: tinta-, weight: 700)[#upper(c)]))
  }).join(h(4pt))
}

// Cascada: cada palabra más grande y más a la derecha que la anterior
#let cascada(palabras, font, colores) = stack(dir: ttb, spacing: 4pt,
  ..palabras.enumerate().map(((i, w)) => pad(left: 90pt * i, text(font: font, size: 52pt + 22pt * i, fill: colores.at(i))[#w])))

// Suelo: texto sobre un plano inclinado, con su reflejo
#let suelo(t, size, font, color) = stack(dir: ttb, spacing: 0pt,
  skew(ax: -28deg, text(font: font, size: size, fill: color)[#t]),
  scale(y: -45%, origin: top + left, reflow: true,
    skew(ax: 28deg, text(font: font, size: size, fill: gradient.linear(color.transparentize(35%), color.transparentize(100%), angle: 90deg))[#t])))

// Ola con giro: cada letra gira según la pendiente
#let ola-giro(t, size, font, color, amp: 28pt, freq: 0.55) = t.clusters().enumerate().map(((i, c)) =>
  box(baseline: calc.sin(i * freq * 1rad) * amp,
    rotate(-calc.cos(i * freq * 1rad) * 22deg, text(font: font, size: size, fill: color)[#c]))).join()

// Lupa: el tamaño crece hacia el centro de la palabra
#let lupa(t, base, font, color, pico: 2.2) = {
  let cs = t.clusters()
  cs.enumerate().map(((i, c)) => {
    let u = i / calc.max(cs.len() - 1, 1)
    let k = 1 + (pico - 1) * calc.exp(-calc.pow((u - 0.5) * 3.4, 2))
    text(font: font, size: base * k, fill: color)[#c]
  }).join()
}

#text(size: 44pt, weight: 700)[Juegos tipográficos · tercera ronda] \
#text(fill: tinta.transparentize(35%))[Degradados duros y cónicos, foco, trazos concéntricos, bandas, abanicos, recortes de rescate, fichas, cascada, suelo, ola con giro y lupa. Texto de prueba: «odio humani generis».]
#v(20pt)

#grid(columns: (1fr, 1fr), column-gutter: 28pt, row-gutter: 26pt,
  celda("Degradado cónico", "gradient.conic como relleno", fondo: noche,
    text(font: "Syne", size: 88pt, weight: 800, fill: conico)[humani]),
  celda("Foco", "relleno radial: brillante al centro, apagado al borde", fondo: noche,
    text(font: "Fraunces", size: 150pt, weight: 700, fill: foco(rgb("#fff6dc"), rgb("#2b2f3c")))[generis]),

  celda("Dos tonos", "corte duro por la mitad del texto", fondo: claro,
    text(font: "Bebas Neue", size: 260pt, fill: partido(carmesi, tinta))[ODIO]),
  celda("Trazos concéntricos", "cinco capas de trazo, de grueso a fino", fondo: noche,
    concentrico("humani", 120pt, "Syne", (carmesi, crema, oro, noche, crema), grosor: 22pt)),

  celda("Banda inclinada", "texto apagado con una franja iluminada", fondo: noche,
    banda("odio humani", 96pt, "Bricolage Grotesque", crema.transparentize(75%), crema, ang: -14deg, grueso: 80pt)),
  celda("Vibración", "24 copias al 10 %: movimiento horizontal", fondo: claro,
    vibra("generis", 170pt, "Bebas Neue", carmesi, n: 28, ancho: 150pt)),

  celda("Abanico", "nueve copias giradas desde un pivote", fondo: claro,
    abanico("odio humani", 80pt, "Fraunces", carmesi, desde: -60deg, hasta: 0deg)),
  celda("Rescate de recortes", "cada letra con su fuente, color y fondo", fondo: papel,
    ransom("odio humani generis", 50pt)),

  celda("Fichas", "una letra por ficha de color", fondo: claro,
    fichas("odio humani", 52pt, "Bricolage Grotesque", (carmesi, tinta, azul, oro), crema)),
  celda("Cascada", "cada palabra mayor y más a la derecha", fondo: noche, alto: 420pt,
    cascada(("odio", "humani", "generis"), "Bebas Neue", (crema.transparentize(40%), crema.transparentize(15%), oro))),

  celda("Suelo", "plano inclinado con reflejo", fondo: claro, alto: 420pt,
    suelo("humani", 150pt, "Bodoni Moda", tinta)),
  celda("Ola con giro", "cada letra sigue la tangente de la onda", fondo: claro,
    ola-giro("odio humani generis", 64pt, "Syne", carmesi)),

  celda("Lupa", "las letras del centro crecen", fondo: claro,
    lupa("odio humani generis", 40pt, "Fraunces", tinta, pico: 2.8)),
  celda("Letra gigante a sangre", "la O se sale del lienzo; el texto, encima", fondo: carmesi, {
    place(center + horizon, dx: 140pt, dy: 20pt, text(font: "Bodoni Moda", size: 700pt, fill: crema.transparentize(78%))[O])
    place(left + horizon, dx: 50pt, text(font: "Bricolage Grotesque", size: 64pt, weight: 700, fill: crema)[odio \ humani \ generis])
  }),
)
