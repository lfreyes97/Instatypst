// Juegos con tipografía, quinta ronda: glitch (RGB split, rebanadas, scanlines, bloques corruptos, estiramiento, VHS, aberración, jitter, CRT…)
// Compilar: typst compile --root . --font-path Fonts .labs/typography/rounds/round-5.typ "salida/typography/round-5-{p}.png" --ppi 72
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

// pseudo-azar determinista en [0,1)
#let azar(k) = calc.abs(calc.rem(calc.sin(k * 12.9898 + 4.1) * 43758.5453, 1.0))

// Rebanar: cortes = ((desde, hasta, dx), …) en fracciones de la altura; cada franja se desplaza dx
#let rebanar(cuerpo, cortes, pad: 160pt) = context {
  let m = measure(cuerpo)
  box(width: m.width, height: m.height, {
    for (a, b, dx) in cortes {
      place(top + left, dx: dx - pad, dy: m.height * a,
        box(width: m.width + 2 * pad, height: m.height * (b - a), clip: true,
          move(dx: pad, dy: -m.height * a, cuerpo)))
    }
  })
}


#let T(t, size, font, c, peso: 800) = text(font: font, size: size, weight: peso, fill: c)[#t]

// Inversión por franja: una banda con colores invertidos
#let invertir(t, size, font, a, b, y0, y1) = context {
  let base = T(t, size, font, a)
  let m = measure(base)
  box(width: m.width, height: m.height, {
    base
    place(top + left, dy: m.height * y0, box(width: m.width, height: m.height * (y1 - y0), clip: true, fill: a,
      move(dy: -m.height * y0, T(t, size, font, b))))
  })
}

// Escalera: franjas con desplazamiento progresivo
#let escalera(cuerpo, n: 8, paso: 12pt) = {
  let cortes = ()
  for k in range(0, n) { cortes.push((k / n, (k + 1) / n, paso * (k - n / 2))) }
  context {
    let m = measure(cuerpo)
    box(width: m.width, height: m.height, {
      for (a, b, dx) in cortes {
        place(top + left, dx: dx - 200pt, dy: m.height * a, box(width: m.width + 400pt, height: m.height * (b - a), clip: true, move(dx: 200pt, dy: -m.height * a, cuerpo)))
      }
    })
  }
}

// Espejo de franja
#let espejo(cuerpo, a, b) = context {
  let m = measure(cuerpo)
  box(width: m.width, height: m.height, {
    cuerpo
    place(top + left, dy: m.height * a, box(width: m.width, height: m.height * (b - a), clip: true, fill: noche,
      scale(x: -100%, origin: center + horizon, reflow: false, move(dy: -m.height * a, cuerpo))))
  })
}

// Barras de color como relleno
#let barras = gradient.linear((rojo, 0%), (rojo, 16.6%), (verde, 16.6%), (verde, 33.3%), (cian, 33.3%), (cian, 50%), (magenta, 50%), (magenta, 66.6%), (crema, 66.6%), (crema, 83.3%), (rgb("#ffd21f"), 83.3%), (rgb("#ffd21f"), 100%), angle: 0deg)

// Esqueleto: solo contorno, fantasma desplazado
#let esqueleto(t, size, font, c1, c2, d: 10pt) = box({
  place(center + horizon, dx: d, dy: d * 0.5, text(font: font, size: size, weight: 800, fill: rgb("#00000000"), stroke: 2.5pt + c2)[#t])
  text(font: font, size: size, weight: 800, fill: rgb("#00000000"), stroke: 2.5pt + c1)[#t]
})

// Corte: mitad superior a la izquierda, inferior a la derecha, con rendija
#let corte(cuerpo, dx: 30pt, y: 0.5) = context {
  let m = measure(cuerpo)
  box(width: m.width, height: m.height, {
    place(top + left, dx: -dx, box(width: m.width + 2 * dx, height: m.height * y, clip: true, move(dx: dx, cuerpo)))
    place(top + left, dx: dx, dy: m.height * y + 5pt, box(width: m.width + 2 * dx, height: m.height * (1 - y) - 5pt, clip: true, move(dx: dx, dy: -m.height * y - 5pt, cuerpo)))
  })
}

// Ruido: puntitos al azar sobre una banda del texto
#let ruido(cuerpo, n: 220, colores: (crema, rojo, cian, noche)) = context {
  let m = measure(cuerpo)
  box(width: m.width, height: m.height, {
    cuerpo
    for k in range(0, n) {
      let x = azar(k * 1.3) * m.width
      let y = (0.3 + azar(k * 2.7 + 1) * 0.4) * m.height
      let w = 3pt + azar(k * 5.1) * 16pt
      place(top + left, dx: x, dy: y, rect(width: w, height: 3pt, fill: colores.at(calc.rem(k, colores.len()))))
    }
  })
}

// Pérdida de sincronía vertical: el texto repetido en tres, desfasado
#let rollo(t, size, font, c) = box(width: 700pt, height: size * 1.9, clip: true, {
  for (i, dy, dx, a) in ((0, -size * 0.95, -40pt, 30%), (1, 0pt, 0pt, 0%), (2, size * 0.95, 40pt, 30%)) {
    place(center + horizon, dx: dx, dy: dy, T(t, size, font, c.transparentize(a)))
  }
})

// Disolución en tramado: relleno de puntos que se aclaran
#let trama = tiling(size: (7pt, 7pt), place(center + horizon, rect(width: 4.4pt, height: 4.4pt, fill: crema)))
#let disolver(t, size, font) = box({
  text(font: font, size: size, weight: 800, fill: trama)[#t]
  place(top + left, text(font: font, size: size, weight: 800, fill: gradient.linear((crema, 0%), (crema, 35%), (crema.transparentize(100%), 100%)))[#t])
})

// Ráfaga de zoom
#let rafaga(t, size, font, c) = box({
  for k in range(10, 0, step: -1) {
    place(center + horizon, scale(100% + 4% * k, text(font: font, size: size, weight: 800, fill: c.transparentize(100% - 60% / k))[#t]))
  }
  T(t, size, font, crema)
})

// Neón de contornos cian y magenta cruzados
#let doble-neon(t, size, font) = box({
  place(center + horizon, dx: -6pt, text(font: font, size: size, weight: 800, fill: rgb("#00000000"), stroke: 3pt + magenta)[#t])
  place(center + horizon, dx: 6pt, text(font: font, size: size, weight: 800, fill: rgb("#00000000"), stroke: 3pt + cian)[#t])
  T(t, size, font, noche)
})

// Bloques de color planos tras las letras (cada letra sobre su recorte)
#let marcado(t, size, font) = {
  for (i, c) in t.clusters().enumerate() {
    let col = (rojo, cian, magenta, verde).at(calc.rem(i, 4))
    box(fill: if azar(i * 2.2) > 0.5 { col } else { none }, inset: (x: 3pt), T(c, size, font, if azar(i * 2.2) > 0.5 { noche } else { crema }))
  }
}

#grid(columns: (1fr, 1fr), column-gutter: 28pt, row-gutter: 26pt,
  celda("Inversión por franja", "una banda con los colores invertidos", fondo: noche,
    invertir("odio humani", 96pt, "Bricolage Grotesque", crema, noche, 0.38, 0.66)),

  celda("Escalera", "franjas que se corren de forma progresiva", fondo: noche,
    escalera(T("humani", 150pt, "Bricolage Grotesque", crema), n: 9, paso: 7pt)),

  celda("Espejo de franja", "una banda reflejada con fondo propio", fondo: noche,
    espejo(T("generis", 140pt, "Bricolage Grotesque", crema), 0.40, 0.68)),

  celda("Barras de color", "carta de ajuste como relleno del texto", fondo: noche,
    text(font: "Bricolage Grotesque", size: 96pt, weight: 800, fill: barras)[odio humani]),

  celda("Esqueleto", "solo contorno, con fantasma desplazado", fondo: noche,
    esqueleto("humani", 140pt, "Bricolage Grotesque", cian, magenta, d: 9pt)),

  celda("Corte", "arriba a la izquierda, abajo a la derecha", fondo: carmesi,
    corte(T("odio", 170pt, "Bricolage Grotesque", crema), dx: 26pt)),

  celda("Ruido", "puntos al azar sobre una banda", fondo: noche,
    ruido(T("generis", 140pt, "Bricolage Grotesque", crema), n: 260)),

  celda("Pérdida de sincronía", "el cuadro se repite arriba y abajo", fondo: noche,
    rollo("humani", 130pt, "Bricolage Grotesque", crema)),

  celda("Disolución en tramado", "el texto se deshace en puntos hacia la derecha", fondo: noche,
    disolver("odio humani", 90pt, "Bricolage Grotesque")),

  celda("Ráfaga de zoom", "diez copias que crecen desde el centro", fondo: noche,
    rafaga("odio", 150pt, "Bricolage Grotesque", rojo)),

  celda("Doble neón", "contornos cian y magenta cruzados", fondo: noche,
    doble-neon("humani", 140pt, "Bricolage Grotesque")),

  celda("Marcado", "letras con recortes de color al azar", fondo: noche,
    marcado("odio humani", 84pt, "Bricolage Grotesque")),
)
