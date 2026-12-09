// Iteración 1: respuestas a las decisiones del inventario (iterar y multiplicar), con la API de `typography.effects`.
// Compilar: typst compile --root . --font-path Fonts .labs/typography/rounds/round-7.typ "salida/typography/round-7-{p}.png" --ppi 72
#import "/src/lib.typ": typography
#let fx = typography.effects

#let papel = rgb("#f3ecdf")
#let claro = rgb("#ebe3d3")
#let tinta = rgb("#201a16")
#let carmesi = rgb("#8f2a22")
#let noche = rgb("#101218")
#let crema = rgb("#efe8d8")
#let oro = rgb("#e9a23b")
#let rojo = rgb("#ff2a3d")
#let cian = rgb("#19e6ff")
#let magenta = rgb("#ff2bd6")

#set page(width: 1500pt, height: auto, margin: 56pt, fill: papel)
#set text(font: "Bricolage Grotesque", size: 18pt, fill: tinta, lang: "es")

#let celda(titulo, nota, fondo: noche, tinta: crema, size: 100pt, alto: 270pt, cuerpo) = block(width: 100%, breakable: false)[
  #text(weight: 700, size: 20pt)[#titulo] #h(8pt) #text(size: 13pt, fill: luma(110))[#nota]
  #v(6pt)
  #block(width: 100%, height: alto, fill: fondo, radius: 8pt, clip: true, align(center + horizon, {
    set text(size: size, weight: 800, fill: tinta)
    cuerpo
  }))
]

#grid(columns: (1fr, 1fr, 1fr), column-gutter: 22pt, row-gutter: 22pt,
  // ── Desenfoque (j1-05/06)
  celda("Desenfoque suave", "capas de trazo, núcleo nítido", fondo: claro, tinta: carmesi, fx.blur(radius: 0.09em, sharp: true)[humani]),
  celda("Desenfoque como sombra", "borrón bajo el texto, sin mancha", fondo: claro, tinta: tinta, box({
    place(center + horizon, dy: 0.14em, fx.blur(radius: 0.12em, color: carmesi)[humani])
    [humani]
  })),
  celda("Desenfoque puro", "sin núcleo: foco perdido", fondo: noche, tinta: crema, fx.blur(radius: 0.08em)[humani]),

  // ── Estela (j1-07)
  celda("Estela", "copias hacia atrás, opacidad en curva", fondo: claro, tinta: carmesi, pad(left: 60pt, fx.trail(color: carmesi, n: 18, dx: 0.04em)[odio])),
  celda("Racha", "una copia estirada que se desvanece", fondo: claro, tinta: carmesi, pad(left: 120pt, fx.streak(color: carmesi, length: 3.2)[odio])),
  celda("Estela cromática", "dos estelas, rojo y cian, bajo el nítido", fondo: noche, tinta: crema, pad(left: 80pt, box({
    place(center + horizon, dy: 0.05em, fx.trail(color: rojo, n: 14, dx: 0.04em)[odio])
    place(center + horizon, dy: -0.05em, fx.trail(color: cian, n: 14, dx: 0.03em)[odio])
    [odio]
  }))),

  // ── Círculo (j1-09)
  celda("Círculo: arco", "ancho real de cada letra", fondo: noche, size: 40pt, fx.on-circle(radius: 3.6em, start: -90deg)[odio humani generis · odio humani generis]),
  celda("Círculo: anillo", "reparto por 360° con palabra al centro", fondo: noche, size: 34pt, box({
    fx.on-circle(radius: 4.2em, start: -90deg, arc: 335deg)[odio humani generis ·]
    place(center + horizon, text(size: 2.4em, fill: oro)[odio])
  })),
  celda("Círculo: cinta", "tres vueltas concéntricas", fondo: carmesi, size: 28pt, box({
    fx.on-circle(radius: 4.9em, arc: 340deg)[odio humani generis · odio humani ·]
    place(center + horizon, fx.on-circle(radius: 3.3em, arc: 330deg)[humani generis · odio ·])
    place(center + horizon, fx.on-circle(radius: 1.7em, arc: 300deg)[odio · humani ·])
  })),

  // ── Danza (j1-11)
  celda("Danza", "semilla 1, un acento cada cinco", fondo: claro, tinta: tinta, size: 64pt, fx.dance(accent: carmesi, seed: 1)[odio humani]),
  celda("Danza: más giro", "semilla 4, más inclinación", fondo: claro, tinta: tinta, size: 64pt, fx.dance(tilt: 16deg, grow: 0.35, bounce: 0.18em, accent: carmesi, every: 3, seed: 4)[odio humani]),
  celda("Danza: serifa", "otra semilla, tinta crema", fondo: noche, size: 64pt, text(font: "Fraunces", fx.dance(tilt: 12deg, accent: oro, seed: 7)[odio humani])),

  // ── Contorno (j1-12)
  celda("Contorno: capas", "tres contornos girados y relleno sólido", fondo: claro, tinta: tinta, size: 190pt, box({
    for (a, c) in ((-7deg, carmesi), (0deg, tinta), (7deg, carmesi.lighten(45%))) {
      place(center + horizon, rotate(a, text(fill: rgb("#00000000"), stroke: 2.2pt + c)[odio]))
    }
    place(center + horizon, text(fill: tinta.transparentize(88%))[odio])
    hide[odio]
  })),
  celda("Contorno: órbita", "seis copias que giran alrededor", fondo: noche, size: 190pt, box({
    for k in range(0, 6) {
      place(center + horizon, rotate(-9deg + 3.6deg * k, text(fill: rgb("#00000000"), stroke: 2pt + (rojo, oro, crema, cian, magenta, oro).at(k))[odio]))
    }
    hide[odio]
  })),
  celda("Contorno: eco", "el contorno se repite hacia dentro", fondo: carmesi, size: 190pt, box({
    for k in range(0, 5) {
      place(center + horizon, scale(100% - 5% * k, text(fill: rgb("#00000000"), stroke: 2.2pt + crema.transparentize(15% * k))[odio]))
    }
    hide[odio]
  })),

  // ── Rebanadas y glitch (j2-01, j2-02, j4-02, fx-10)
  celda("Rebanadas calmas", "tres cortes legibles", fondo: claro, tinta: tinta, size: 100pt, fx.slices(((0, 0.33, 0pt), (0.33, 0.66, 20pt), (0.66, 1, -12pt)))[humani]),
  celda("Rebanadas por canal", "cada canal se corta distinto; el blanco, nítido", fondo: noche, size: 130pt, box({
    place(center + horizon, fx.slices(((0, 0.3, -18pt), (0.3, 0.62, 10pt), (0.62, 1, -6pt)), text(fill: rojo.transparentize(20%))[odio]))
    place(center + horizon, fx.slices(((0, 0.3, 16pt), (0.3, 0.62, -12pt), (0.62, 1, 12pt)), text(fill: cian.transparentize(20%))[odio]))
    [odio]
  })),
  celda("Rebanadas con rendijas", "veinte cortes y líneas de corte", fondo: carmesi, size: 150pt, fx.scanlines(color: carmesi, period: 9pt, thickness: 3pt, fx.slices(range(0, 10).map(k => (k / 10, (k + 1) / 10, if calc.even(k) { 12pt } else { -12pt })))[odio])),

  // ── Tramas (j2-03 multiplicar, j2-04 iterar)
  celda("Trama de puntos: finos", "r 2 pt, paso 7 pt", fondo: carmesi, size: 190pt, text(fill: fx.dots(color: crema, r: 2.2pt, gap: 7pt))[odio]),
  celda("Trama de puntos: gruesos", "r 6 pt, paso 14 pt", fondo: carmesi, size: 190pt, text(fill: fx.dots(color: crema, r: 5.6pt, gap: 14pt))[odio]),
  celda("Trama de puntos: tresbolillo", "filas desplazadas", fondo: carmesi, size: 190pt, text(fill: fx.dots(color: crema, r: 3.6pt, gap: 10pt, stagger: true))[odio]),
  celda("Trama de píxeles", "tablero de cuadrados", fondo: carmesi, size: 190pt, text(fill: fx.checks(color: crema, cell: 6pt))[odio]),
  celda("Rayas diagonales", "45°, trazo medio", fondo: claro, tinta: tinta, size: 100pt, text(fill: fx.stripes(color: carmesi, thickness: 5pt, gap: 14pt, diagonal: true))[humani]),
  celda("Rayas finas sobre noche", "horizontales, paso corto", fondo: noche, size: 100pt, text(fill: fx.stripes(color: oro, thickness: 2pt, gap: 7pt))[humani]),

  // ── Ola con giro (j3-12)
  celda("Ola con tangente", "cada letra gira según la pendiente real", fondo: claro, tinta: tinta, size: 54pt, fx.wave(amp: 0.3em, freq: 0.62)[odio humani]),
  celda("Ola en campana", "la amplitud crece hacia el centro", fondo: noche, size: 54pt, fx.wave(amp: 0.55em, freq: 0.7, swell: 1)[odio humani]),
  celda("Ola sin giro", "solo baseline, para comparar", fondo: carmesi, size: 54pt, fx.wave(amp: 0.3em, freq: 0.62, tangent: false)[odio humani]),

  // ── Bloques y macrobloques (j4-04)
  celda("Bloques densos", "30 rectángulos pequeños", fondo: noche, size: 100pt, fx.blocks(n: 30)[humani]),
  celda("Bloques muy densos", "60, más pequeños", fondo: noche, size: 100pt, fx.blocks(n: 60, size: 0.6, seed: 2)[humani]),
  celda("Macrobloques", "celdas de rejilla sustituidas por otro trozo", fondo: noche, size: 100pt, fx.macroblocks(cols: 14, rows: 3, odds: 0.3, shift: 3)[humani]),

  // ── Estiramiento (j4-05, fx-14)
  celda("Arrastre de píxeles", "una columna estirada deja rayas horizontales", fondo: noche, size: 100pt, fx.smear(from: 0.42, to: 0.432, length: 0.55)[humani]),
  celda("Arrastre doble", "dos columnas, dos largos", fondo: carmesi, size: 100pt, fx.smear(from: 0.2, to: 0.21, length: 0.4, fx.smear(from: 0.62, to: 0.632, length: 0.3)[humani])),
  celda("Arrastre con RGB", "columna estirada y aberración", fondo: noche, size: 100pt, fx.smear(from: 0.5, to: 0.51, length: 0.45, fx.aberration(grow: 3%)[humani])),

  // ── Goteo (j4-10)
  celda("Goteo", "gotas desde el borde inferior", fondo: noche, size: 100pt, fx.drip(n: 18, longest: 0.8em, thickness: 0.04em)[humani]),
  celda("Goteo rojo", "gota de sangre sobre crema", fondo: claro, tinta: carmesi, size: 130pt, fx.drip(n: 22, longest: 0.9em, thickness: 0.05em, seed: 3)[odio]),
  celda("Goteo largo", "gotas más delgadas y largas", fondo: carmesi, size: 100pt, fx.drip(n: 26, longest: 1.2em, thickness: 0.03em, seed: 5)[humani]),

  // ── VHS con aberración (j4-06)
  celda("VHS cromático", "onda con canales rojo y cian opuestos", fondo: noche, size: 120pt, fx.vhs(amp: 0.14em, chroma: ((rojo, 1), (cian, -0.8)))[odio]),
  celda("VHS con aberración radial", "onda + canal ampliado", fondo: noche, size: 120pt, fx.vhs(amp: 0.1em, chroma: ((rojo, 0.6), (cian, 1.3), (magenta, -0.5)))[odio]),
  celda("VHS suave", "banda ancha, poca amplitud", fondo: carmesi, size: 120pt, fx.vhs(amp: 0.05em, from: 0.15, to: 0.95, chroma: ((cian, 1.4),))[odio]),

  // ── CRT (j4-12 multiplicar)
  celda("CRT ámbar", "fósforo P3", fondo: fx.phosphors.amber.last(), tinta: crema, size: 60pt, fx.crt(phosphor: "amber")[odio humani]),
  celda("CRT verde", "fósforo P1", fondo: fx.phosphors.green.last(), size: 60pt, fx.crt(phosphor: "green")[odio humani]),
  celda("CRT blanco", "fósforo P4", fondo: fx.phosphors.white.last(), size: 60pt, fx.crt(phosphor: "white")[odio humani]),
  celda("CRT azul", "fósforo azulado", fondo: fx.phosphors.blue.last(), size: 60pt, fx.crt(phosphor: "blue")[odio humani]),
  celda("CRT hielo", "cian pálido", fondo: fx.phosphors.ice.last(), size: 60pt, fx.crt(phosphor: "ice")[odio humani]),
  celda("CRT rojo", "monitor de cuarto oscuro", fondo: fx.phosphors.red.last(), size: 60pt, fx.crt(phosphor: "red")[odio humani]),
)
