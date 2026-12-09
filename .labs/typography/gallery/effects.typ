// Galería del módulo `typography.effects`: un efecto por celda, todos desde la API pública, por las ocho familias
// de TAXONOMY.md (la cabecera de `src/modules/typography/effects.typ` las resume).
// Compilar: typst compile --root . --font-path Fonts .labs/typography/gallery/effects.typ "salida/typography/effects-{p}.png" --ppi 72
#import "/src/lib.typ": typography
#let fx = typography.effects

#let noche = rgb("#101218")
#let claro = rgb("#ebe3d3")
#let crema = rgb("#efe8d8")
#let tinta = rgb("#201a16")
#let carmesi = rgb("#8f2a22")
#let oro = rgb("#e9a23b")
#let azul = rgb("#2b5d8a")
#let rojo = rgb("#ff2a3d")
#let cian = rgb("#19e6ff")
#let verde = rgb("#39ff88")
#let magenta = rgb("#ff2bd6")

#set page(width: 1500pt, height: auto, margin: 56pt, fill: rgb("#f3ecdf"))
#set text(font: "Bricolage Grotesque", size: 18pt, lang: "es")

#let celda(nombre, firma, fondo: noche, ink: crema, size: 96pt, cuerpo) = block(width: 100%, breakable: false)[
  #text(weight: 700, size: 20pt)[#nombre] #h(8pt) #text(size: 13pt, fill: luma(110), font: "DejaVu Sans Mono")[#firma]
  #v(6pt)
  #block(width: 100%, height: 250pt, fill: fondo, radius: 8pt, clip: true, align(center + horizon, {
    set text(size: size, weight: 800, fill: ink)
    cuerpo
  }))
]

#let familia(titulo, nota, ..celdas) = {
  v(22pt)
  block(width: 100%, stroke: (top: 2pt + tinta), inset: (top: 8pt), below: 14pt)[
    #text(size: 26pt, weight: 800)[#titulo] #h(10pt) #text(size: 14pt, fill: luma(110))[#nota]
  ]
  grid(columns: (1fr, 1fr, 1fr), column-gutter: 22pt, row-gutter: 22pt, ..celdas)
}

#let foto = image("/src/resources/tabletop/assets/table1.jpg")

#familia("1 · Rellenos", "R: gradientes y tramas para text(fill:); halftone e image-fill miden el cuerpo",
  celda("hard-split", "(colors:, at:, angle:)", fx.paint(fx.hard-split(colors: (carmesi, crema)))[odio]),
  celda("hard-stops", "(colors:, angle:)", fx.paint(fx.hard-stops(colors: (rojo, verde, cian, magenta)))[odio]),
  celda("conic-ring", "(colors:, angle:, center:, sharp:)", fx.paint(fx.conic-ring(colors: (carmesi, oro, azul)))[odio]),
  celda("dots", "(color:, r:, gap:, stagger:)", fondo: carmesi, size: 190pt, fx.paint(fx.dots(color: crema, r: 3.6pt, gap: 10pt, stagger: true))[odio]),
  celda("stripes", "(color:, thickness:, gap:, diagonal:)", fondo: claro, fx.paint(fx.stripes(color: carmesi, thickness: 5pt, gap: 14pt, diagonal: true))[humani]),
  celda("checks", "(color:, cell:)", fondo: carmesi, size: 190pt, fx.paint(fx.checks(color: crema, cell: 6pt))[odio]),
  celda("halftone", "(color:, r:, gap:, angle:, base:)", fondo: claro, size: 150pt, fx.halftone(color: carmesi, r: (0.5pt, 4.6pt), gap: 9pt)[odio]),
  celda("halftone · vertical", "angle: 90deg, base:", fondo: noche, size: 150pt, fx.halftone(color: oro, r: (5pt, 0.5pt), gap: 10pt, angle: 90deg, base: carmesi)[odio]),
  celda("image-fill", "(src, fit:)", fondo: claro, size: 170pt, fx.image-fill(foto)[odio]),
)

#familia("2 · Copias", "C: pasadas de tinta bajo el cuerpo (layers)",
  celda("layers", "(passes, head:)", fx.layers(((color: carmesi, dx: 0.05em, dy: 0.05em), (stroke: oro, thickness: 2pt, rotate: -4deg)))[odio]),
  celda("rgb-split", "(d:, colors:, opacity:)", fx.rgb-split[odio]),
  celda("rgb-split · 2 canales", "colors: (rojo, cian)", fx.rgb-split(colors: (rojo, cian), d: 0.05em)[odio]),
  celda("aberration", "(grow:, colors:, opacity:)", fx.aberration[odio]),
  celda("shadow", "(dx:, dy:, color:, soft:)", fondo: claro, ink: carmesi, fx.shadow(soft: 0.05em, dx: 0.05em, dy: 0.07em)[odio]),
  celda("long-shadow", "(color:, n:, fade:, to:)", fx.long-shadow(color: carmesi, n: 50, fade: 100%)[odio]),
  celda("long-shadow · to", "extrusión degradada", fondo: claro, ink: oro, fx.long-shadow(color: carmesi, to: tinta, n: 30)[odio]),
  celda("emboss", "(light:, shadow:, d:)", fondo: rgb("#d9d0bf"), ink: rgb("#d9d0bf"), fx.emboss[odio]),
  celda("halo", "(color:, radius:, n:)", fx.halo(color: oro, radius: 0.12em)[odio]),
  celda("blur", "(radius:, n:, color:, sharp:)", fondo: claro, ink: carmesi, fx.blur(radius: 0.09em, sharp: true)[humani]),
  celda("echo", "(color:, n:, dx:, dy:)", fx.echo(color: rojo, n: 6)[odio]),
  celda("trail", "(color:, n:, dx:, curve:, head:)", fondo: claro, ink: carmesi, pad(left: 60pt, fx.trail(color: carmesi, n: 18, dx: 0.04em)[odio])),
  celda("streak", "(color:, length:, n:, opacity:)", fondo: claro, ink: carmesi, pad(left: 120pt, fx.streak(color: carmesi, length: 3.2)[odio])),
  celda("zoom-burst", "(color:, n:, grow:)", fx.zoom-burst()[odio]),
)

#familia("3 · Contornos", "C: letra hueca o trazos como protagonistas",
  celda("ghost", "(colors:, d:, thickness:)", fx.ghost()[odio]),
  celda("neon-cross", "(colors:, core:, d:)", fx.neon-cross()[odio]),
  celda("concentric", "(colors:, thickness:)", fx.concentric(colors: (carmesi, crema, oro, noche, crema), thickness: 0.22em)[odio]),
  celda("concentric · pegatina", "colors: (borde, relleno)", fx.concentric(colors: (crema, carmesi), thickness: 0.14em)[odio]),
  celda("outlines", "(colors:, turn:, shrink:)", fondo: claro, size: 150pt, fx.outlines(colors: (carmesi, tinta, carmesi.lighten(45%)))[odio]),
  celda("outlines · eco", "turn: 0deg, shrink: 5%", fondo: carmesi, size: 150pt, fx.outlines(colors: range(0, 5).map(k => crema.transparentize(15% * k)), turn: 0deg, shrink: 5%)[odio]),
)

#familia("4 · Recortes", "C: franjas, columnas y celdas recortadas y movidas",
  celda("slices", "(cuts, pad:, axis:)", fx.slices(((0, 0.3, 0pt), (0.3, 0.5, 14pt), (0.5, 0.55, -26pt), (0.55, 1, 6pt)))[odio]),
  celda("slices · columnas", "axis: \"x\"", fx.slices(((0, 0.3, -10pt), (0.3, 0.55, 12pt), (0.55, 0.8, -4pt), (0.8, 1, 8pt)), axis: "x")[odio]),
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
)

#familia("5 · Superposiciones", "C: marcas sobre la caja del cuerpo",
  celda("noise", "(n:, colors:, from:, to:, seed:)", fx.noise(n: 160)[odio]),
  celda("blocks", "(n:, colors:, size:, seed:)", fx.blocks(n: 30)[humani]),
  celda("scanlines", "(color:, period:, thickness:)", fondo: carmesi, fx.scanlines(color: carmesi)[odio]),
)

#familia("7 · Letras", "L: una decisión por letra o palabra; conservan los estilos de dentro",
  celda("jitter", "(amp:, color:, seed:)", size: 80pt, fx.jitter[odio]),
  celda("wave", "(amp:, freq:, tangent:, swell:)", size: 54pt, fx.wave(amp: 0.55em, freq: 0.7, swell: 1)[odio humani]),
  celda("on-circle", "(radius:, start:, arc:)", size: 40pt, fx.on-circle(radius: 3.6em, start: -90deg)[odio humani generis · odio humani generis]),
  celda("ramp · tracking", "tracking-ramp(from:, to:)", size: 64pt, fx.tracking-ramp(from: -0.08em, to: 0.5em)[odio]),
  celda("ramp · size bell", "ramp(\"size\", curve: \"bell\")", fondo: claro, ink: tinta, size: 36pt, fx.ramp("size", from: 1, to: 2.8, curve: "bell")[odio humani generis]),
  celda("ramp · fill", "ramp(\"fill\", from:, to:)", size: 80pt, fx.ramp("fill", from: rojo, to: cian)[odio humani]),
  celda("dance", "(tilt:, grow:, bounce:, accent:, phase:)", fondo: claro, ink: tinta, size: 64pt, fx.dance(accent: carmesi, seed: 1)[odio humani]),
  celda("tiles · fichas", "square: true, caps: true", fondo: claro, size: 34pt, fx.tiles(fills: (carmesi, tinta, azul, oro), inks: (crema,), square: true, caps: true)[odio humani]),
  celda("tiles · rescate", "fonts:, tilt:, grow:", fondo: rgb("#f3ecdf"), ink: tinta, size: 36pt,
    fx.tiles(fills: (rgb("#f3ecdf"), carmesi, noche, oro, crema, azul), inks: (tinta, crema, crema, tinta, carmesi, crema),
      fonts: ("Bodoni Moda", "Bebas Neue", "Fraunces", "Syne", "Jost", "Marcellus", "Prata"), tilt: 7deg, grow: 0.35, stroke: 0.6pt + tinta.transparentize(60%))[odio humani generis]),
  celda("tiles · marcado", "odds: 0.5", size: 54pt, fx.tiles(odds: 0.5, inks: (noche,))[odio humani]),
  celda("redact", "(words:, color:, partial:)", size: 40pt, fx.redact(words: ("género",), color: crema)[odio al género humano]),
  celda("marker", "(words:, color:, height:, tilt:)", fondo: claro, ink: tinta, size: 40pt, fx.marker(words: ("género",))[odio al género humano]),
)

#familia("8 · Recetas", "varias familias con un nombre",
  celda("crt · amber", "(phosphor:, glow:, lines:)", fondo: fx.phosphors.amber.last(), size: 60pt, fx.crt(phosphor: "amber")[odio humani]),
  celda("crt · neón", "lines: false", fondo: noche, size: 60pt, fx.crt(phosphor: magenta, lines: false)[odio humani]),
  celda("dissolve", "(color:, dot:, cell:, from:)", fx.dissolve[odio]),
)
