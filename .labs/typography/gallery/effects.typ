// Gallery of the `typography.effects` module: one effect per cell, all through the public API, grouped by the eight
// families of TAXONOMY.md (the header of `src/modules/typography/effects.typ` summarizes them).
// Compilar: typst compile --root . --font-path Fonts .labs/typography/gallery/effects.typ "salida/typography/effects-{p}.png" --ppi 72
#import "/src/lib.typ": typography
#let fx = typography.effects

#let night = rgb("#101218")
#let light = rgb("#ebe3d3")
#let cream = rgb("#efe8d8")
#let dark = rgb("#201a16")
#let crimson = rgb("#8f2a22")
#let gold = rgb("#e9a23b")
#let steel = rgb("#2b5d8a")
#let scarlet = rgb("#ff2a3d")
#let cyan = rgb("#19e6ff")
#let mint = rgb("#39ff88")
#let magenta = rgb("#ff2bd6")

#set page(width: 1500pt, height: auto, margin: 56pt, fill: rgb("#f3ecdf"))
#set text(font: "Bricolage Grotesque", size: 18pt, lang: "es")

#let cell(name, sig, bg: night, ink: cream, size: 96pt, body) = block(width: 100%, breakable: false)[
  #text(weight: 700, size: 20pt)[#name] #h(8pt) #text(size: 13pt, fill: luma(110), font: "DejaVu Sans Mono")[#sig]
  #v(6pt)
  #block(width: 100%, height: 250pt, fill: bg, radius: 8pt, clip: true, align(center + horizon, {
    set text(size: size, weight: 800, fill: ink)
    body
  }))
]

#let family(title, note, ..cells) = {
  v(22pt)
  block(width: 100%, stroke: (top: 2pt + dark), inset: (top: 8pt), below: 14pt)[
    #text(size: 26pt, weight: 800)[#title] #h(10pt) #text(size: 14pt, fill: luma(110))[#note]
  ]
  grid(columns: (1fr, 1fr, 1fr), column-gutter: 22pt, row-gutter: 22pt, ..cells)
}

#let foto = image("/src/resources/tabletop/assets/table1.jpg")

#family("1 · Fills", "R: gradients and patterns for text(fill:); halftone and image-fill measure the body",
  cell("hard-split", "(colors:, at:, angle:)", fx.paint(fx.hard-split(colors: (crimson, cream)))[odio]),
  cell("hard-stops", "(colors:, angle:)", fx.paint(fx.hard-stops(colors: (scarlet, mint, cyan, magenta)))[odio]),
  cell("conic-ring", "(colors:, angle:, center:, sharp:)", fx.paint(fx.conic-ring(colors: (crimson, gold, steel)))[odio]),
  cell("dots", "(color:, r:, gap:, stagger:)", bg: crimson, size: 190pt, fx.paint(fx.dots(color: cream, r: 3.6pt, gap: 10pt, stagger: true))[odio]),
  cell("stripes", "(color:, thickness:, gap:, diagonal:)", bg: light, fx.paint(fx.stripes(color: crimson, thickness: 5pt, gap: 14pt, diagonal: true))[humani]),
  cell("checks", "(color:, cell:)", bg: crimson, size: 190pt, fx.paint(fx.checks(color: cream, cell: 6pt))[odio]),
  cell("halftone", "(color:, r:, gap:, angle:, base:)", bg: light, size: 150pt, fx.halftone(color: crimson, r: (0.5pt, 4.6pt), gap: 9pt)[odio]),
  cell("halftone · vertical", "angle: 90deg, base:", bg: night, size: 150pt, fx.halftone(color: gold, r: (5pt, 0.5pt), gap: 10pt, angle: 90deg, base: crimson)[odio]),
  cell("image-fill", "(src, fit:)", bg: light, size: 170pt, fx.image-fill(foto)[odio]),
)

#family("2 · Copies", "C: ink passes under the body (layers)",
  cell("layers", "(passes, head:)", fx.layers(((color: crimson, dx: 0.05em, dy: 0.05em), (stroke: gold, thickness: 2pt, rotate: -4deg)))[odio]),
  cell("rgb-split", "(d:, colors:, opacity:)", fx.rgb-split[odio]),
  cell("rgb-split · 2 channels", "colors: (scarlet, cyan)", fx.rgb-split(colors: (scarlet, cyan), d: 0.05em)[odio]),
  cell("aberration", "(grow:, colors:, opacity:)", fx.aberration[odio]),
  cell("shadow", "(dx:, dy:, color:, soft:)", bg: light, ink: crimson, fx.shadow(soft: 0.05em, dx: 0.05em, dy: 0.07em)[odio]),
  cell("long-shadow", "(color:, n:, fade:, to:)", fx.long-shadow(color: crimson, n: 50, fade: 100%)[odio]),
  cell("long-shadow · to", "gradient extrusion", bg: light, ink: gold, fx.long-shadow(color: crimson, to: dark, n: 30)[odio]),
  cell("emboss", "(light:, shadow:, d:)", bg: rgb("#d9d0bf"), ink: rgb("#d9d0bf"), fx.emboss[odio]),
  cell("halo", "(color:, radius:, n:)", fx.halo(color: gold, radius: 0.12em)[odio]),
  cell("blur", "(radius:, n:, color:, sharp:)", bg: light, ink: crimson, fx.blur(radius: 0.09em, sharp: true)[humani]),
  cell("echo", "(color:, n:, dx:, dy:)", fx.echo(color: scarlet, n: 6)[odio]),
  cell("trail", "(color:, n:, dx:, curve:, head:)", bg: light, ink: crimson, pad(left: 60pt, fx.trail(color: crimson, n: 18, dx: 0.04em)[odio])),
  cell("streak", "(color:, length:, n:, opacity:)", bg: light, ink: crimson, pad(left: 120pt, fx.streak(color: crimson, length: 3.2)[odio])),
  cell("zoom-burst", "(color:, n:, grow:)", fx.zoom-burst()[odio]),
)

#family("3 · Contornos", "C: letra hueca o trazos como protagonistas",
  cell("ghost", "(colors:, d:, thickness:)", fx.ghost()[odio]),
  cell("neon-cross", "(colors:, core:, d:)", fx.neon-cross()[odio]),
  cell("concentric", "(colors:, thickness:)", fx.concentric(colors: (crimson, cream, gold, night, cream), thickness: 0.22em)[odio]),
  cell("concentric · sticker", "colors: (border, fill)", fx.concentric(colors: (cream, crimson), thickness: 0.14em)[odio]),
  cell("outlines", "(colors:, turn:, shrink:)", bg: light, size: 150pt, fx.outlines(colors: (crimson, dark, crimson.lighten(45%)))[odio]),
  cell("outlines · echo", "turn: 0deg, shrink: 5%", bg: crimson, size: 150pt, fx.outlines(colors: range(0, 5).map(k => cream.transparentize(15% * k)), turn: 0deg, shrink: 5%)[odio]),
)

#family("4 · Recortes", "C: franjas, columnas y cells recortadas y movidas",
  cell("slices", "(cuts, pad:, axis:)", fx.slices(((0, 0.3, 0pt), (0.3, 0.5, 14pt), (0.5, 0.55, -26pt), (0.55, 1, 6pt)))[odio]),
  cell("slices · columns", "axis: \"x\"", fx.slices(((0, 0.3, -10pt), (0.3, 0.55, 12pt), (0.55, 0.8, -4pt), (0.8, 1, 8pt)), axis: "x")[odio]),
  cell("staircase", "(n:, d:, axis:)", fx.staircase(n: 9, d: 0.05em)[odio]),
  cell("vhs", "(n:, from:, to:, amp:, chroma:)", size: 120pt, fx.vhs(amp: 0.14em, chroma: ((scarlet, 1), (cyan, -0.8)))[odio]),
  cell("cut", "(dx:, at:, gap:)", bg: crimson, fx.cut(dx: 0.12em)[odio]),
  cell("band", "(from:, to:, f, fill:, pad:)", fx.band(from: 0.35, to: 0.65, fill: night, fx.rgb-split.with(d: 0.08em))[odio]),
  cell("mirror-band", "(from:, to:, fill:)", fx.mirror-band[odio]),
  cell("invert-band", "(from:, to:, fill:, ink:)", fx.invert-band(fill: cream, ink: night)[odio]),
  cell("stutter", "(from:, to:, color:, n:, dx:)", fx.stutter[odio]),
  cell("stretch", "(from:, to:, k:)", fx.stretch(from: 0.45, to: 0.55, k: 3)[odio]),
  cell("smear", "(from:, to:, length:)", fx.smear(from: 0.42, to: 0.432, length: 0.55)[humani]),
  cell("drip", "(n:, longest:, thickness:, from:, color:)", bg: light, ink: crimson, size: 130pt, fx.drip(n: 22, longest: 0.9em, thickness: 0.05em, seed: 3)[odio]),
  cell("macroblocks", "(cols:, rows:, odds:, shift:)", fx.macroblocks(cols: 14, rows: 3, odds: 0.3, shift: 3)[humani]),
)

#family("5 · Overlays", "C: marks over the body box",
  cell("noise", "(n:, colors:, from:, to:, seed:)", fx.noise(n: 160)[odio]),
  cell("blocks", "(n:, colors:, size:, seed:)", fx.blocks(n: 30)[humani]),
  cell("scanlines", "(color:, period:, thickness:)", bg: crimson, fx.scanlines(color: crimson)[odio]),
)

#family("7 · Letters", "L: one decision per letter or word; inner styles are kept",
  cell("jitter", "(amp:, color:, seed:)", size: 80pt, fx.jitter[odio]),
  cell("wave", "(amp:, freq:, tangent:, swell:)", size: 54pt, fx.wave(amp: 0.55em, freq: 0.7, swell: 1)[odio humani]),
  cell("on-circle", "(radius:, start:, arc:)", size: 40pt, fx.on-circle(radius: 3.6em, start: -90deg)[odio humani generis · odio humani generis]),
  cell("ramp · tracking", "tracking-ramp(from:, to:)", size: 64pt, fx.tracking-ramp(from: -0.08em, to: 0.5em)[odio]),
  cell("ramp · size bell", "ramp(\"size\", curve: \"bell\")", bg: light, ink: dark, size: 36pt, fx.ramp("size", from: 1, to: 2.8, curve: "bell")[odio humani generis]),
  cell("ramp · fill", "ramp(\"fill\", from:, to:)", size: 80pt, fx.ramp("fill", from: scarlet, to: cyan)[odio humani]),
  cell("dance", "(tilt:, grow:, bounce:, accent:, phase:)", bg: light, ink: dark, size: 64pt, fx.dance(accent: crimson, seed: 1)[odio humani]),
  cell("tiles · chips", "square: true, caps: true", bg: light, size: 34pt, fx.tiles(fills: (crimson, dark, steel, gold), inks: (cream,), square: true, caps: true)[odio humani]),
  cell("tiles · ransom", "fonts:, tilt:, grow:", bg: rgb("#f3ecdf"), ink: dark, size: 36pt,
    fx.tiles(fills: (rgb("#f3ecdf"), crimson, night, gold, cream, steel), inks: (dark, cream, cream, dark, crimson, cream),
      fonts: ("Bodoni Moda", "Bebas Neue", "Fraunces", "Syne", "Jost", "Marcellus", "Prata"), tilt: 7deg, grow: 0.35, stroke: 0.6pt + dark.transparentize(60%))[odio humani generis]),
  cell("tiles · marked", "odds: 0.5", size: 54pt, fx.tiles(odds: 0.5, inks: (night,))[odio humani]),
  cell("redact", "(words:, color:, partial:)", size: 40pt, fx.redact(words: ("género",), color: cream)[odio al género humano]),
  cell("marker", "(words:, color:, height:, tilt:)", bg: light, ink: dark, size: 40pt, fx.marker(words: ("género",))[odio al género humano]),
)

#family("8 · Recipes", "several families under one name",
  cell("crt · amber", "(phosphor:, glow:, lines:)", bg: fx.phosphors.amber.last(), size: 60pt, fx.crt(phosphor: "amber")[odio humani]),
  cell("crt · neon", "lines: false", bg: night, size: 60pt, fx.crt(phosphor: magenta, lines: false)[odio humani]),
  cell("dissolve", "(color:, dot:, cell:, from:)", fx.dissolve[odio]),
)
