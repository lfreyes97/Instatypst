// Juegos con tipografía, cuarta ronda: glitch (RGB split, rebanadas, scanlines, bloques corruptos, estiramiento, VHS, aberración, jitter, CRT…)
// Compilar: typst compile --root . --font-path Fonts .labs/typography/rounds/round-4.typ "salida/typography/round-4-{p}.png" --ppi 72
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

// 1. RGB split: tres canales desplazados
#let rgbsplit(t, size, font, d: 9pt, peso: 700) = box({
  let f(c, dx, dy) = place(center + horizon, dx: dx, dy: dy, text(font: font, size: size, weight: peso, fill: c)[#t])
  f(rojo.transparentize(25%), -d, 0pt)
  f(cian.transparentize(25%), d, 0pt)
  f(verde.transparentize(60%), 0pt, d / 2)
  text(font: font, size: size, weight: peso, fill: crema)[#t]
})

// 3. Scanlines
#let lineas = tiling(size: (6pt, 6pt), place(top, rect(width: 6pt, height: 2.4pt, fill: noche.transparentize(15%))))
#let scan(cuerpo, relleno: lineas) = context {
  let m = measure(cuerpo)
  box(width: m.width, height: m.height, { cuerpo; place(top + left, rect(width: m.width, height: m.height, fill: relleno)) })
}

// 4. Bloques corruptos: rectángulos de color sobre el texto
#let bloques(cuerpo, n: 9, colores: (rojo, cian, crema, magenta), semilla: 1) = context {
  let m = measure(cuerpo)
  box(width: m.width, height: m.height, {
    cuerpo
    for k in range(0, n) {
      let x = azar(k * 3 + semilla) * m.width * 0.85
      let y = azar(k * 5 + semilla + 1) * m.height * 0.8
      let w = (0.05 + azar(k * 7 + semilla + 2) * 0.28) * m.width
      let h = (0.03 + azar(k * 11 + semilla + 3) * 0.10) * m.height
      place(top + left, dx: x, dy: y, rect(width: w, height: h, fill: colores.at(calc.rem(k, colores.len())).transparentize(15%)))
    }
  })
}

// 5. Estiramiento: una franja se alarga horizontalmente (datamosh)
#let estirar(cuerpo, a, b, k: 5) = context {
  let m = measure(cuerpo)
  box(width: m.width, height: m.height, {
    cuerpo
    place(top + left, dy: m.height * a,
      scale(x: k * 100%, origin: left + horizon, reflow: false,
        box(width: m.width, height: m.height * (b - a), clip: true, move(dy: -m.height * a, cuerpo))))
  })
}

// 6. VHS: muchas franjas finas con onda concentrada en una banda
#let vhs(cuerpo, n: 70, centro: 0.55, ancho: 0.22, amp: 60pt) = {
  let cortes = ()
  for k in range(0, n) {
    let y = (k + 0.5) / n
    let campana = calc.exp(-calc.pow((y - centro) / ancho, 2))
    let dx = amp * campana * calc.sin(k * 1.7) + 4pt * (azar(k) - 0.5)
    cortes.push((k / n, (k + 1) / n, dx))
  }
  rebanar(cuerpo, cortes, pad: 200pt)
}

// 7. Aberración cromática radial: canales a distinta escala
#let aberra(t, size, font, peso: 700) = box({
  place(center + horizon, scale(106%, text(font: font, size: size, weight: peso, fill: rojo.transparentize(30%))[#t]))
  place(center + horizon, scale(94%, text(font: font, size: size, weight: peso, fill: cian.transparentize(30%))[#t]))
  text(font: font, size: size, weight: peso, fill: crema)[#t]
})

// 8. Jitter: cada letra con su propio desplazamiento vertical y alguna duplicada
#let jitter(t, size, font, color, fantasma, amp: 0.18) = {
  for (i, c) in t.clusters().enumerate() {
    let dy = size * amp * (azar(i * 2.3) - 0.5) * 2
    box({
      if azar(i * 4.1) > 0.55 { place(dx: size * 0.07, dy: dy * -0.6, text(font: font, size: size, weight: 800, fill: fantasma)[#c]) }
      move(dy: dy, text(font: font, size: size, weight: 800, fill: color)[#c])
    })
  }
}

// 9. Stutter: una franja repetida con eco
#let stutter(cuerpo, a, b, pasos: 5, paso: 38pt, color: rojo) = context {
  let m = measure(cuerpo)
  box(width: m.width, height: m.height, {
    cuerpo
    for k in range(1, pasos + 1) {
      place(top + left, dx: paso * k, dy: m.height * a,
        box(width: m.width, height: m.height * (b - a), clip: true,
          move(dy: -m.height * a, text(fill: color.transparentize(100% - 70% / k))[#cuerpo])))
    }
  })
}

// 10. Rayas verticales (pixel-sort): columnas estiradas hacia abajo
#let goteo(cuerpo, cols: ((0.18, 0.02), (0.41, 0.015), (0.63, 0.03), (0.82, 0.012)), k: 5) = context {
  let m = measure(cuerpo)
  box(width: m.width, height: m.height, {
    cuerpo
    for (x, w) in cols {
      place(top + left, dx: m.width * x, dy: m.height * 0.5,
        scale(y: k * 100%, origin: top + left, reflow: false,
          box(width: m.width * w, height: m.height * 0.12, clip: true, move(dx: -m.width * x, dy: -m.height * 0.5, cuerpo))))
    }
  })
}

// 11. Caracteres corruptos: sustituye algunos por bloques
#let corrupto(t, size, font, color, mala) = {
  let basura = ("█", "▓", "▒", "░", "▚", "▞", "#", "/", "§")
  for (i, c) in t.clusters().enumerate() {
    if c != " " and azar(i * 1.9 + 0.5) > 0.72 {
      text(font: "DejaVu Sans Mono", size: size * 0.9, fill: mala)[#basura.at(calc.rem(i * 3, basura.len()))]
    } else {
      text(font: font, size: size, weight: 800, fill: color)[#c]
    }
  }
}

// 12. CRT: verde con brillo y líneas
#let crt(t, size, font) = scan(box({
  for k in range(1, 6) { place(center + horizon, text(font: font, size: size, fill: verde.transparentize(100% - 10% * (6 - k) / 1), stroke: (paint: verde.transparentize(88%), thickness: k * 4pt, join: "round"))[#t]) }
  text(font: font, size: size, fill: verde.lighten(30%))[#t]
}), relleno: lineas)

#grid(columns: (1fr, 1fr), column-gutter: 28pt, row-gutter: 26pt,
  celda("RGB split", "tres canales desplazados bajo el texto nítido", fondo: noche,
    rgbsplit("odio humani", 120pt, "Bricolage Grotesque", d: 8pt)),

  celda("Rebanadas desplazadas", "franjas horizontales fuera de registro", fondo: noche, {
    let t = text(font: "Bricolage Grotesque", size: 130pt, weight: 800, fill: crema)[odio]
    rebanar(t, ((0, 0.18, 0pt), (0.18, 0.30, 10pt), (0.30, 0.47, -8pt), (0.47, 0.52, 26pt), (0.52, 0.72, 0pt), (0.72, 0.84, -16pt), (0.84, 1.0, 6pt)))
  }),

  celda("Scanlines", "líneas de barrido sobre el texto", fondo: carmesi,
    scan(text(font: "Syne", size: 96pt, weight: 800, fill: crema)[HUMANI])),

  celda("Bloques corruptos", "rectángulos de color que muerden el texto", fondo: noche,
    bloques(text(font: "Bricolage Grotesque", size: 120pt, weight: 800, fill: crema)[generis], n: 10, semilla: 3)),

  celda("Estiramiento", "una franja se arrastra: datamosh", fondo: noche,
    estirar(text(font: "Bebas Neue", size: 170pt, fill: crema)[GENERIS], 0.42, 0.56, k: 3)),

  celda("VHS", "onda de seguimiento concentrada en una banda", fondo: noche,
    vhs(text(font: "Bricolage Grotesque", size: 88pt, weight: 800, fill: crema)[odio humani], amp: 12pt)),

  celda("Aberración cromática", "rojo crece, cian se encoge", fondo: noche,
    aberra("generis", 150pt, "Bricolage Grotesque")),

  celda("Jitter", "cada letra se descuelga; algunas se duplican", fondo: noche,
    jitter("odio humani", 84pt, "Bricolage Grotesque", crema, rojo.transparentize(20%))),

  celda("Stutter", "una franja se repite con eco", fondo: noche,
    stutter(text(font: "Bricolage Grotesque", size: 130pt, weight: 800, fill: crema)[odio], 0.30, 0.62, pasos: 5, paso: 26pt, color: cian)),

  celda("Goteo", "columnas estiradas hacia abajo", fondo: noche,
    goteo(text(font: "Bricolage Grotesque", size: 150pt, weight: 800, fill: crema)[HUMANI])),

  celda("Caracteres corruptos", "algunas letras caen a bloques", fondo: noche,
    corrupto("odio humani generis", 48pt, "Bricolage Grotesque", crema, rojo)),

  celda("CRT", "fósforo verde con halo y líneas", fondo: rgb("#04120a"),
    crt("odio humani", 110pt, "Bricolage Grotesque")),
)
