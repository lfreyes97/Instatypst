// Laboratorio tipográfico UNIFICADO POR FAMILIA: junta round-1.typ … round-7.typ y efectos.typ, con la taxonomía
// de TAXONOMY.md. Cada celda lleva una etiqueta: «módulo» = ya sale de `typography.effects`; «lab» = solo existe aquí
// (las funciones locales están en la sección «Candidatos» de este archivo).
// Compilar: typst compile --root . --font-path Fonts .labs/typography/gallery/families.typ "salida/typography/families-{p}.png" --ppi 72
//
//  Familia             Contrato  Qué hace                                         Lab que queda
//  1 Rellenos          R         gradiente o trama para `text(fill:)`              foco, degradado lineal, cónico doble
//  2 Copias            C         pasadas de tinta bajo el cuerpo (layers)          vibra (≈ trail)
//  3 Contornos         C         letra hueca, trazos                               —
//  4 Recortes          C         franjas, columnas y celdas                        rollo
//  5 Superposiciones   C         marcas sobre la caja                              —
//  6 Geometría         C         transforma el bloque entero                       abanico, caleidoscopio, suelo, reflejo, rueda, cursiva
//  7 Letras            L         una decisión por letra o palabra                  espiral, corrupto, cónico por letra
//  8 Recetas           C         varias familias con un nombre                     —
//  · Disposición       D         varios cuerpos o la hoja (fuera del módulo)       cascada, cinta, doble exposición, letra gigante,
//                                                                                  sobreposición, disco, cónico negativo
#import "/src/lib.typ": typography
#let fx = typography.effects

#let papel = rgb("#f3ecdf")
#let claro = rgb("#ebe3d3")
#let tinta = rgb("#201a16")
#let carmesi = rgb("#8f2a22")
#let noche = rgb("#101218")
#let crema = rgb("#efe8d8")
#let oro = rgb("#e9a23b")
#let azul = rgb("#2b5d8a")
#let rojo = rgb("#ff2a3d")
#let cian = rgb("#19e6ff")
#let verde = rgb("#39ff88")
#let magenta = rgb("#ff2bd6")
#let hueco = rgb("#00000000")

#set page(width: 1500pt, height: auto, margin: 56pt, fill: papel)
#set text(font: "Bricolage Grotesque", size: 18pt, lang: "es")

// ── Maquetación de la galería ────────────────────────────────

#let celda(nombre, firma, origen: "módulo", fondo: noche, ink: crema, size: 100pt, alto: 250pt, cuerpo) = block(width: 100%, breakable: false)[
  #text(weight: 700, size: 19pt)[#nombre] #h(6pt)
  #text(size: 11.5pt, fill: if origen == "módulo" { azul } else { carmesi }, weight: 700)[#upper(origen)] #h(6pt)
  #text(size: 12pt, fill: luma(110), font: "DejaVu Sans Mono")[#firma]
  #v(5pt)
  #block(width: 100%, height: alto, fill: fondo, radius: 8pt, clip: true, align(center + horizon, {
    set text(size: size, weight: 800, fill: ink)
    cuerpo
  }))
]
#let lab(nombre, firma, ..args, cuerpo) = celda(nombre, firma, origen: "lab", ..args, cuerpo)

#let familia(n, titulo, nota, ..celdas) = {
  v(26pt)
  block(width: 100%, stroke: (top: 2pt + tinta), inset: (top: 8pt), below: 14pt)[
    #text(size: 26pt, weight: 800)[#n · #titulo] #h(10pt) #text(size: 14pt, fill: luma(110))[#nota]
  ]
  grid(columns: (1fr, 1fr, 1fr), column-gutter: 22pt, row-gutter: 22pt, ..celdas)
}

// ── Candidatos: solo existen en el laboratorio ───────────────
// Portados al módulo (ya no están aquí): pegatina → concentric((borde, relleno)), relieve → emboss,
// contorno → outlines, pesos y lupa → ramp("weight" | "size"), ransom, fichas y marcado → tiles.

// vibración: copias horizontales muy tenues (≈ trail a los dos lados)
#let vibra(color: rojo, n: 24, ancho: 0.8em, body) = box({
  for k in range(0, n) {
    place(center + horizon, dx: -ancho / 2 + ancho * k / (n - 1), text(fill: color.transparentize(93%), body))
  }
  text(fill: color, body)
})
// abanico: copias giradas desde un pivote a la izquierda
#let abanico(color: rojo, desde: -60deg, hasta: 0deg, n: 9, body) = box(width: 6em, height: 3.2em, {
  for k in range(0, n) {
    let a = desde + (hasta - desde) * k / (n - 1)
    place(left + horizon, dx: 0.3em, rotate(a, origin: left + horizon, text(fill: color.transparentize(100% - 12% - 88% * k / (n - 1)), body)))
  }
})
// caleidoscopio: cuatro giros del mismo texto
#let caleidoscopio(color: carmesi, body) = box(width: 4em, height: 4em, {
  for a in (0deg, 90deg, 180deg, 270deg) {
    place(center + horizon, rotate(a, origin: center + horizon, move(dx: -0.8em, dy: 0.05em, text(fill: color.transparentize(30%), body))))
  }
})
// rollo: pérdida de sincronía vertical (el cuadro repetido arriba y abajo)
#let rollo(color: crema, body) = box(width: 6em, height: 1.9em, clip: true, {
  for (dy, dx, a) in ((-0.95em, -40pt, 30%), (0pt, 0pt, 0%), (0.95em, 40pt, 30%)) {
    place(center + horizon, dx: dx, dy: dy, text(fill: color.transparentize(a), body))
  }
})
// caracteres corruptos: algunas letras caen a bloques
#let corrupto(mala: rojo, texto) = {
  let basura = ("█", "▓", "▒", "░", "▚", "▞", "#", "/", "§")
  for (i, c) in texto.clusters().enumerate() {
    if c != " " and calc.abs(calc.rem(calc.sin(i * 1.9 + 0.5 * 12.9898 + 4.1) * 43758.5453, 1.0)) > 0.72 {
      text(font: "DejaVu Sans Mono", size: 0.9em, fill: mala)[#basura.at(calc.rem(i * 3, basura.len()))]
    } else { c }
  }
}
// relleno radial: brillante al centro, apagado al borde
#let foco(c, f) = gradient.radial(c, f, focal-center: (50%, 50%), radius: 70%)
// cónico con el ángulo desfasado en cada letra
#let por-letra(cols, paso: 40deg, texto) = for (i, c) in texto.clusters().enumerate() { text(fill: gradient.conic(..cols, angle: paso * i))[#c] }
// disco cónico recortado en círculo con el texto encima
#let disco(grad, d: 3em, body) = box({
  place(center + horizon, circle(radius: d / 2, fill: grad))
  place(center + horizon, text(fill: crema, body))
  hide(rect(width: d, height: d))
})
// espiral: letras que giran y se acercan al centro
#let espiral(texto, r0: 4em, vueltas: 1.4) = {
  let cs = texto.clusters()
  box(width: r0 * 2 + 1em, height: r0 * 2 + 1em, for (i, c) in cs.enumerate() {
    let u = i / calc.max(cs.len() - 1, 1)
    let a = -90deg + 360deg * vueltas * u
    let r = r0 * (1 - 0.8 * u)
    place(center + horizon, dx: r * calc.cos(a), dy: r * calc.sin(a), rotate(a + 90deg, text(size: 1em * (1 - 0.35 * u))[#c]))
  })
}
// cascada: cada palabra mayor y más a la derecha
#let cascada(palabras, colores) = stack(dir: ttb, spacing: 4pt,
  ..palabras.enumerate().map(((i, w)) => pad(left: 0.9em * i, text(size: 0.5em + 0.22em * i, fill: colores.at(i))[#w])))
// suelo: plano inclinado con reflejo
#let suelo(color: tinta, body) = stack(dir: ttb, spacing: 0pt,
  skew(ax: -28deg, text(fill: color, body)),
  scale(y: -45%, origin: top + left, reflow: true, skew(ax: 28deg, text(fill: gradient.linear(color.transparentize(35%), color.transparentize(100%), angle: 90deg), body))))
// reflejo: copia invertida que se desvanece
#let reflejo(color: tinta, body) = stack(dir: ttb, spacing: 0pt,
  text(fill: color, body),
  scale(y: -100%, origin: top + left, reflow: true, text(fill: gradient.linear(color.transparentize(30%), papel, angle: 90deg), body)))
// cinta: una línea repetida e inclinada
#let cinta(color: crema, ang: -12deg, texto) = rotate(ang, block(width: 40em, text(fill: color)[#((texto + " · ") * 14)]))
// rueda de rotaciones: una palabra girada cada 30°
#let rueda(color: crema, texto) = box(width: 6em, height: 6em, for k in range(0, 12) {
  place(center + horizon, rotate(k * 30deg, origin: left + horizon, text(fill: color.transparentize(100% - 12% - 6% * k))[#h(0.6em)#texto]))
})

// ══════════════════════════════════════════════════════════════
#text(size: 46pt, weight: 800)[Efectos tipográficos por familia] \
#text(fill: luma(110))[Ocho familias y la disposición (fuera del módulo). Etiqueta azul MÓDULO: ya en `typography.effects`. Etiqueta carmesí LAB: solo en el laboratorio.]

// ── 1 · Rellenos ─────────────────────────────────────────────
#familia(1, "Rellenos", "R: un gradiente o una trama para el relleno; halftone e image-fill miden el cuerpo",
  celda("hard-split", "(colors:, at:, angle:)", fx.paint(fx.hard-split(colors: (carmesi, crema)))[odio]),
  celda("hard-stops", "(colors:, angle:)", fx.paint(fx.hard-stops(colors: (rojo, verde, cian, magenta)))[odio]),
  celda("conic-ring", "(colors:, angle:, center:, sharp:)", fx.paint(fx.conic-ring(colors: (carmesi, oro, azul)))[odio]),
  celda("conic-ring · arcoíris", "colors: color.map.rainbow", fx.paint(fx.conic-ring(colors: color.map.rainbow))[odio]),
  celda("dots", "(color:, r:, gap:, stagger:)", fondo: carmesi, size: 190pt, fx.paint(fx.dots(color: crema, r: 3.6pt, gap: 10pt, stagger: true))[odio]),
  celda("stripes", "(color:, thickness:, gap:, diagonal:)", fondo: claro, ink: tinta, fx.paint(fx.stripes(color: carmesi, thickness: 5pt, gap: 14pt, diagonal: true))[humani]),
  celda("checks", "(color:, cell:)", fondo: carmesi, size: 190pt, fx.paint(fx.checks(color: crema, cell: 6pt))[odio]),
  celda("halftone", "(color:, r:, gap:, angle:, base:)", fondo: claro, size: 150pt, fx.halftone(color: carmesi, r: (0.5pt, 4.6pt), gap: 9pt)[odio]),
  celda("image-fill", "(src, fit:)", fondo: claro, size: 170pt, fx.image-fill(image("/src/resources/tabletop/assets/table1.jpg"))[odio]),
  lab("foco", "gradient.radial(c, f)", size: 150pt, fx.paint(foco(rgb("#fff6dc"), rgb("#2b2f3c")))[odio]),
  lab("degradado lineal", "gradient.linear(…) · nativo", size: 110pt, fx.paint(gradient.linear(carmesi, oro, azul))[humani]),
  lab("cónico doble", "relleno + trazo opuestos · nativo", size: 130pt, text(fill: gradient.conic(carmesi, oro, azul, carmesi), stroke: (paint: gradient.conic(azul, oro, carmesi, azul), thickness: 8pt, join: "round"))[odio]),
)

// ── 2 · Copias ───────────────────────────────────────────────
#familia(2, "Copias", "C: pasadas de tinta bajo el cuerpo · registro, volumen, luz, movimiento",
  celda("rgb-split", "(d:, colors:, opacity:)", fx.rgb-split[odio]),
  celda("aberration", "(grow:, colors:, opacity:)", fx.aberration[odio]),
  celda("shadow", "(dx:, dy:, color:, soft:)", fondo: claro, ink: carmesi, fx.shadow(soft: 0.05em, dx: 0.05em, dy: 0.07em)[odio]),
  celda("long-shadow", "(color:, n:, fade:, to:)", fx.long-shadow(color: carmesi, n: 50, fade: 100%)[odio]),
  celda("emboss", "(light:, shadow:, d:)", fondo: rgb("#d9d0bf"), ink: rgb("#d9d0bf"), fx.emboss[odio]),
  celda("halo", "(color:, radius:, n:)", fx.halo(color: oro, radius: 0.12em)[odio]),
  celda("blur", "(radius:, n:, color:, sharp:)", fondo: claro, ink: carmesi, fx.blur(radius: 0.09em, sharp: true)[humani]),
  celda("echo", "(color:, n:, dx:, dy:)", fx.echo(color: rojo, n: 6)[odio]),
  celda("trail", "(color:, n:, dx:, curve:, head:)", fondo: claro, ink: carmesi, pad(left: 60pt, fx.trail(color: carmesi, n: 18, dx: 0.04em)[odio])),
  celda("streak", "(color:, length:, n:)", fondo: claro, ink: carmesi, pad(left: 120pt, fx.streak(color: carmesi, length: 3.2)[odio])),
  celda("zoom-burst", "(color:, n:, grow:)", fx.zoom-burst()[odio]),
  lab("vibra", "(color:, n:, ancho:) · ≈ trail", fondo: claro, ink: carmesi, vibra(color: carmesi, n: 28, ancho: 1.1em)[odio]),
)

// ── 3 · Contornos ────────────────────────────────────────────
#familia(3, "Contornos", "C: letra hueca o trazos como protagonistas",
  celda("ghost", "(colors:, d:, thickness:)", fx.ghost()[odio]),
  celda("neon-cross", "(colors:, core:, d:)", fx.neon-cross()[odio]),
  celda("concentric", "(colors:, thickness:)", fx.concentric(colors: (carmesi, crema, oro, noche, crema), thickness: 0.22em)[odio]),
  celda("concentric · pegatina", "colors: (borde, relleno)", fx.concentric(colors: (crema, carmesi), thickness: 0.14em)[odio]),
  celda("outlines", "(colors:, turn:, shrink:)", fondo: claro, ink: tinta, size: 150pt, fx.outlines(colors: (carmesi, tinta, carmesi.lighten(45%)))[odio]),
  celda("outlines · órbita", "seis colores, turn: 9deg", size: 150pt, fx.outlines(colors: (rojo, oro, crema, cian, magenta, oro), turn: 9deg, thickness: 2pt)[odio]),
)

// ── 4 · Recortes ─────────────────────────────────────────────
#familia(4, "Recortes", "C: franjas, columnas y celdas recortadas y movidas",
  celda("slices", "(cuts, pad:, axis:)", fx.slices(((0, 0.3, 0pt), (0.3, 0.5, 14pt), (0.5, 0.55, -26pt), (0.55, 1, 6pt)))[odio]),
  celda("slices · columnas", "axis: \"x\"", fx.slices(((0, 0.3, -10pt), (0.3, 0.55, 12pt), (0.55, 0.8, -4pt), (0.8, 1, 8pt)), axis: "x")[odio]),
  celda("slices · por canal", "slices × 2 sobre el nítido", size: 130pt, box({
    place(center + horizon, fx.slices(((0, 0.3, -18pt), (0.3, 0.62, 10pt), (0.62, 1, -6pt)), text(fill: rojo.transparentize(20%))[odio]))
    place(center + horizon, fx.slices(((0, 0.3, 16pt), (0.3, 0.62, -12pt), (0.62, 1, 12pt)), text(fill: cian.transparentize(20%))[odio]))
    [odio]
  })),
  celda("staircase", "(n:, d:, axis:)", fx.staircase(n: 9, d: 0.05em)[odio]),
  celda("vhs", "(n:, from:, to:, amp:, chroma:)", size: 120pt, fx.vhs(amp: 0.14em, chroma: ((rojo, 1), (cian, -0.8)))[odio]),
  celda("cut", "(dx:, at:, gap:)", fondo: carmesi, fx.cut(dx: 0.12em)[odio]),
  celda("band", "(from:, to:, f, fill:, pad:)", fx.band(from: 0.35, to: 0.65, fill: noche, fx.rgb-split.with(d: 0.08em))[odio]),
  celda("mirror-band", "(from:, to:, fill:)", fx.mirror-band[odio]),
  celda("invert-band", "(from:, to:, fill:, ink:)", fx.invert-band(fill: crema, ink: noche)[odio]),
  celda("stutter", "(from:, to:, color:, n:, dx:)", fx.stutter[odio]),
  celda("stretch", "(from:, to:, k:)", fx.stretch(from: 0.45, to: 0.55, k: 3)[odio]),
  celda("smear", "(from:, to:, length:)", fx.smear(from: 0.42, to: 0.432, length: 0.55)[humani]),
  celda("drip", "(n:, longest:, thickness:, from:, color:)", fondo: claro, ink: carmesi, size: 130pt, fx.drip(n: 22, longest: 0.9em, thickness: 0.05em, seed: 3)[odio]),
  celda("macroblocks", "(cols:, rows:, odds:, shift:)", fx.macroblocks(cols: 14, rows: 3, odds: 0.3, shift: 3)[humani]),
  lab("rollo", "(color:)", size: 70pt, rollo[odio]),
)

// ── 5 · Superposiciones ──────────────────────────────────────
#familia(5, "Superposiciones", "C: marcas sobre la caja del cuerpo (también entre letras)",
  celda("noise", "(n:, colors:, from:, to:, seed:)", fx.noise(n: 160)[odio]),
  celda("blocks", "(n:, colors:, size:, seed:)", fx.blocks(n: 30)[humani]),
  celda("scanlines", "(color:, period:, thickness:)", fx.scanlines(color: carmesi)[odio]),
)

// ── 6 · Geometría ────────────────────────────────────────────
#familia(6, "Geometría", "C: transforma el bloque entero (todo lab)",
  lab("abanico", "(color:, desde:, hasta:)", fondo: claro, ink: carmesi, size: 60pt, abanico(color: carmesi)[odio humani]),
  lab("caleidoscopio", "(color:)", fondo: claro, ink: carmesi, size: 42pt, caleidoscopio(color: carmesi)[odio]),
  lab("suelo", "plano inclinado con reflejo", fondo: claro, ink: tinta, size: 110pt, alto: 330pt, suelo[humani]),
  lab("reflejo", "copia invertida con degradado", fondo: claro, ink: tinta, size: 110pt, alto: 330pt, reflejo[odio]),
  lab("rueda", "(color:, texto)", size: 40pt, alto: 330pt, rueda("generis")),
  lab("cursiva inclinada", "skew -18° · nativo", fondo: claro, ink: tinta, skew(ax: -18deg, text(font: "Bodoni Moda", style: "italic", size: 120pt)[humani])),
)

// ── 7 · Letras ───────────────────────────────────────────────
#familia(7, "Letras", "L: una decisión por letra o palabra · trayectoria, rampas, cajas, palabras",
  celda("jitter", "(amp:, color:, seed:)", size: 80pt, fx.jitter[odio]),
  celda("wave", "(amp:, freq:, tangent:, swell:)", size: 54pt, fx.wave(amp: 0.55em, freq: 0.7, swell: 1)[odio humani]),
  celda("on-circle", "(radius:, start:, arc:)", size: 40pt, fx.on-circle(radius: 3.6em, start: -90deg)[odio humani generis · odio humani generis]),
  celda("ramp · tracking", "tracking-ramp(from:, to:)", size: 64pt, fx.tracking-ramp(from: -0.08em, to: 0.5em)[odio]),
  celda("ramp · weight", "ramp(\"weight\") · antes pesos", fondo: claro, ink: tinta, size: 80pt, text(font: "Bricolage Grotesque 96pt", fx.ramp("weight")[odio humani])),
  celda("ramp · size bell", "ramp(\"size\", curve: \"bell\") · antes lupa", fondo: claro, ink: tinta, size: 36pt, fx.ramp("size", from: 1, to: 2.8, curve: "bell")[odio humani generis]),
  celda("dance", "(tilt:, grow:, bounce:, accent:, phase:)", fondo: claro, ink: tinta, size: 64pt, fx.dance(accent: carmesi, seed: 1)[odio humani]),
  celda("tiles · fichas", "square: true, caps: true", fondo: claro, size: 34pt, fx.tiles(fills: (carmesi, tinta, azul, oro), inks: (crema,), square: true, caps: true)[odio humani]),
  celda("tiles · rescate", "fonts:, tilt:, grow:", fondo: papel, ink: tinta, size: 36pt,
    fx.tiles(fills: (papel, carmesi, noche, oro, crema, azul), inks: (tinta, crema, crema, tinta, carmesi, crema),
      fonts: ("Bodoni Moda", "Bebas Neue", "Fraunces", "Syne", "Jost", "Marcellus", "Prata"), tilt: 7deg, grow: 0.35, stroke: 0.6pt + tinta.transparentize(60%))[odio humani generis]),
  celda("tiles · marcado", "odds: 0.5", size: 54pt, fx.tiles(odds: 0.5, inks: (noche,))[odio humani]),
  celda("redact", "(words:, color:, partial:)", size: 40pt, fx.redact(words: ("género",), color: crema)[odio al género humano]),
  celda("marker", "(words:, color:, height:, tilt:)", fondo: claro, ink: tinta, size: 40pt, fx.marker(words: ("género",))[odio al género humano]),
  lab("espiral", "(texto, r0:, vueltas:)", size: 34pt, alto: 300pt, espiral("odio humani generis · odio humani generis")),
  lab("corrupto", "(mala:, texto)", size: 56pt, corrupto("odio humani")),
  lab("cónico por letra", "(cols, paso:)", size: 130pt, por-letra((rojo, oro, cian, magenta, rojo), "odio")),
)

// ── 8 · Recetas ──────────────────────────────────────────────
#familia(8, "Recetas", "varias familias con un nombre",
  celda("crt · amber", "(phosphor:, glow:, lines:)", fondo: fx.phosphors.amber.last(), size: 60pt, fx.crt(phosphor: "amber")[odio humani]),
  celda("crt · neón", "lines: false", size: 60pt, fx.crt(phosphor: magenta, lines: false)[odio humani]),
  celda("dissolve", "(color:, dot:, cell:, from:)", fx.dissolve[odio]),
)

// ── Disposición (fuera de `effects`: presets o layout) ───────
#familia("D", "Disposición", "D: varios cuerpos o la hoja; no cumple el contrato de tamaño natural",
  lab("cascada", "(palabras, colores)", size: 80pt, alto: 330pt, cascada(("odio", "humani", "generis"), (crema.transparentize(40%), crema.transparentize(15%), oro))),
  lab("cinta", "(color:, ang:, texto)", fondo: carmesi, size: 50pt, cinta("odio humani generis")),
  lab("doble exposición", "dos palabras casi transparentes", fondo: claro, ink: tinta, {
    place(center + horizon, dx: -60pt, dy: -20pt, text(size: 170pt, fill: carmesi.transparentize(35%))[ODIO])
    place(center + horizon, dx: 40pt, dy: 40pt, text(size: 120pt, fill: noche.transparentize(40%))[GENERIS])
  }),
  lab("letra gigante", "una O a sangre bajo el texto", fondo: carmesi, {
    place(center + horizon, dx: 100pt, dy: 10pt, text(font: "Bodoni Moda", size: 480pt, fill: crema.transparentize(78%))[O])
    place(left + horizon, dx: 40pt, text(size: 46pt)[odio \ humani \ generis])
  }),
  lab("sobreposición", "palabras apiladas con espaciado negativo", fondo: claro, size: 110pt, stack(dir: ttb, spacing: -0.28em, text(fill: carmesi.transparentize(15%))[odio], text(fill: tinta.transparentize(15%))[humani])),
  lab("disco cónico", "(grad:, d:)", size: 70pt, disco(fx.conic-ring(colors: (rojo, oro, cian, magenta)), d: 3.6em)[odio]),
  lab("cónico negativo", "el texto deja pasar el cónico", size: 110pt, fondo: papel, box(fill: fx.conic-ring(colors: (carmesi, oro, azul)), inset: (x: 30pt, y: 20pt), radius: 6pt, text(fill: papel)[odio])),
)
