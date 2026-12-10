// Typography lab UNIFIED BY FAMILY: gathers round-1.typ … round-7.typ and effects.typ, following the taxonomy of
// TAXONOMY.md. Each cell carries a tag: «module» = already comes from `typography.effects`; «lab» = exists only here
// (the local functions are in the «Candidates» section of this file).
// Compilar: typst compile --root . --font-path Fonts .labs/typography/gallery/families.typ "salida/typography/families-{p}.png" --ppi 72
//
//  Family              Contract  What it does                                     Lab leftovers
//  1 Fills             R         gradient or pattern for `text(fill:)`             spotlight, linear gradient, double conic
//  2 Copies            C         ink passes under the body (layers)                —
//  3 Contornos         C         letra hueca, trazos                               —
//  4 Recortes          C         franjas, columnas y cells                        rollo
//  5 Overlays          C         marks over the box                                —
//  6 Geometry          C         copies around a pivot, reflections                slanted italic (native)
//  7 Letters           L         one decision per letter or word                   —
//  8 Recipes          C         several families under one name                   —
//  · Layout            D         several bodies or the sheet (outside the module)  cascade, ribbon, double exposure, giant letter,
//                                                                                  overlap
#import "/src/lib.typ": typography
#let fx = typography.effects

#let paper = rgb("#f3ecdf")
#let light = rgb("#ebe3d3")
#let dark = rgb("#201a16")
#let crimson = rgb("#8f2a22")
#let night = rgb("#101218")
#let cream = rgb("#efe8d8")
#let gold = rgb("#e9a23b")
#let steel = rgb("#2b5d8a")
#let scarlet = rgb("#ff2a3d")
#let cyan = rgb("#19e6ff")
#let mint = rgb("#39ff88")
#let magenta = rgb("#ff2bd6")
#let clear = rgb("#00000000")

#set page(width: 1500pt, height: auto, margin: 56pt, fill: paper)
#set text(font: "Bricolage Grotesque", size: 18pt, lang: "es")

// ── Gallery layout ────────────────────────────────

#let cell(name, sig, origin: "module", bg: night, ink: cream, size: 100pt, height: 250pt, body) = block(width: 100%, breakable: false)[
  #text(weight: 700, size: 19pt)[#name] #h(6pt)
  #text(size: 11.5pt, fill: if origin == "module" { steel } else { crimson }, weight: 700)[#upper(origin)] #h(6pt)
  #text(size: 12pt, fill: luma(110), font: "DejaVu Sans Mono")[#sig]
  #v(5pt)
  #block(width: 100%, height: height, fill: bg, radius: 8pt, clip: true, align(center + horizon, {
    set text(size: size, weight: 800, fill: ink)
    body
  }))
]
#let lab(name, sig, ..args, body) = cell(name, sig, origin: "lab", ..args, body)

#let family(n, title, note, ..cells) = {
  v(26pt)
  block(width: 100%, stroke: (top: 2pt + dark), inset: (top: 8pt), below: 14pt)[
    #text(size: 26pt, weight: 800)[#n · #title] #h(10pt) #text(size: 14pt, fill: luma(110))[#note]
  ]
  grid(columns: (1fr, 1fr, 1fr), column-gutter: 22pt, row-gutter: 22pt, ..cells)
}

// ── Candidates: exist only in the lab ────────────────────────
// Ported to the module (no longer here): sticker → concentric((border, fill)), relief → emboss, outline → outlines,
// weights and magnifier → ramp("weight" | "size"), ransom, chips and marked → tiles, fan / wheel / kaleidoscope → radial,
// floor and mirror → reflect, vibration / roll → echo(both:), spiral → on-circle(end-radius:), corrupt → corrupt.

// radial fill: bright in the centre, dim at the edge
#let spotlight(c, f) = gradient.radial(c, f, focal-center: (50%, 50%), radius: 70%)
// cascade: each word larger and further right
#let cascade(words, colors) = stack(dir: ttb, spacing: 4pt,
  ..words.enumerate().map(((i, w)) => pad(left: 0.9em * i, text(size: 0.5em + 0.22em * i, fill: colors.at(i))[#w])))
// ribbon: one line repeated and tilted
#let ribbon(color: cream, angle: -12deg, txt) = rotate(angle, block(width: 40em, text(fill: color)[#((txt + " · ") * 14)]))

// ══════════════════════════════════════════════════════════════
#text(size: 46pt, weight: 800)[Typographic effects by family] \
#text(fill: luma(110))[Eight families plus layout (outside the module). Blue tag MODULE: already in `typography.effects`. Crimson tag LAB: only in the lab.]

// ── 1 · Rellenos ─────────────────────────────────────────────
#family(1, "Fills", "R: a gradient or a pattern for the fill; halftone and image-fill measure the body",
  cell("hard-split", "(colors:, at:, angle:)", fx.paint(fx.hard-split(colors: (crimson, cream)))[odio]),
  cell("hard-stops", "(colors:, angle:)", fx.paint(fx.hard-stops(colors: (scarlet, mint, cyan, magenta)))[odio]),
  cell("conic-ring", "(colors:, angle:, center:, sharp:)", fx.paint(fx.conic-ring(colors: (crimson, gold, steel)))[odio]),
  cell("conic-ring · rainbow", "colors: color.map.rainbow", fx.paint(fx.conic-ring(colors: color.map.rainbow))[odio]),
  cell("dots", "(color:, r:, gap:, stagger:)", bg: crimson, size: 190pt, fx.paint(fx.dots(color: cream, r: 3.6pt, gap: 10pt, stagger: true))[odio]),
  cell("stripes", "(color:, thickness:, gap:, diagonal:)", bg: light, ink: dark, fx.paint(fx.stripes(color: crimson, thickness: 5pt, gap: 14pt, diagonal: true))[humani]),
  cell("checks", "(color:, cell:)", bg: crimson, size: 190pt, fx.paint(fx.checks(color: cream, cell: 6pt))[odio]),
  cell("halftone", "(color:, r:, gap:, angle:, base:)", bg: light, size: 150pt, fx.halftone(color: crimson, r: (0.5pt, 4.6pt), gap: 9pt)[odio]),
  cell("image-fill", "(src, fit:)", bg: light, size: 170pt, fx.image-fill(image("/src/resources/tabletop/assets/table1.jpg"))[odio]),
  lab("spotlight", "gradient.radial(c, f)", size: 150pt, fx.paint(spotlight(rgb("#fff6dc"), rgb("#2b2f3c")))[odio]),
  lab("linear gradient", "gradient.linear(…) · native", size: 110pt, fx.paint(gradient.linear(crimson, gold, steel))[humani]),
  lab("double conic", "opposite fill + stroke · native", size: 130pt, text(fill: gradient.conic(crimson, gold, steel, crimson), stroke: (paint: gradient.conic(steel, gold, crimson, steel), thickness: 8pt, join: "round"))[odio]),
)

// ── 2 · Copias ───────────────────────────────────────────────
#family(2, "Copies", "C: ink passes under the body · registration, volume, light, motion",
  cell("rgb-split", "(d:, colors:, opacity:)", fx.rgb-split[odio]),
  cell("aberration", "(grow:, colors:, opacity:)", fx.aberration[odio]),
  cell("shadow", "(dx:, dy:, color:, soft:)", bg: light, ink: crimson, fx.shadow(soft: 0.05em, dx: 0.05em, dy: 0.07em)[odio]),
  cell("long-shadow", "(color:, n:, fade:, to:)", fx.long-shadow(color: crimson, n: 50, fade: 100%)[odio]),
  cell("emboss", "(light:, shadow:, d:)", bg: rgb("#d9d0bf"), ink: rgb("#d9d0bf"), fx.emboss[odio]),
  cell("halo", "(color:, radius:, n:)", fx.halo(color: gold, radius: 0.12em)[odio]),
  cell("blur", "(radius:, n:, color:, sharp:)", bg: light, ink: crimson, fx.blur(radius: 0.09em, sharp: true)[humani]),
  cell("echo", "(color:, n:, dx:, dy:)", fx.echo(color: scarlet, n: 6)[odio]),
  cell("trail", "(color:, n:, dx:, curve:, head:)", bg: light, ink: crimson, pad(left: 60pt, fx.trail(color: crimson, n: 18, dx: 0.04em)[odio])),
  cell("streak", "(color:, length:, n:)", bg: light, ink: crimson, pad(left: 120pt, fx.streak(color: crimson, length: 3.2)[odio])),
  cell("zoom-burst", "(color:, n:, grow:)", fx.zoom-burst()[odio]),
)

// ── 3 · Contornos ────────────────────────────────────────────
#family(3, "Outlines", "C: letra hueca o trazos como protagonistas",
  cell("ghost", "(colors:, d:, thickness:)", fx.ghost()[odio]),
  cell("neon-cross", "(colors:, core:, d:)", fx.neon-cross()[odio]),
  cell("concentric", "(colors:, thickness:)", fx.concentric(colors: (crimson, cream, gold, night, cream), thickness: 0.22em)[odio]),
  cell("concentric · sticker", "colors: (border, fill)", fx.concentric(colors: (cream, crimson), thickness: 0.14em)[odio]),
  cell("outlines", "(colors:, turn:, shrink:)", bg: light, ink: dark, size: 150pt, fx.outlines(colors: (crimson, dark, crimson.lighten(45%)))[odio]),
  cell("outlines · orbit", "six colors, turn: 9deg", size: 150pt, fx.outlines(colors: (scarlet, gold, cream, cyan, magenta, gold), turn: 9deg, thickness: 2pt)[odio]),
)

// ── 4 · Recortes ─────────────────────────────────────────────
#family(4, "Cuts", "C: franjas, columnas y cells recortadas y movidas",
  cell("slices", "(cuts, pad:, axis:)", fx.slices(((0, 0.3, 0pt), (0.3, 0.5, 14pt), (0.5, 0.55, -26pt), (0.55, 1, 6pt)))[odio]),
  cell("slices · columns", "axis: \"x\"", fx.slices(((0, 0.3, -10pt), (0.3, 0.55, 12pt), (0.55, 0.8, -4pt), (0.8, 1, 8pt)), axis: "x")[odio]),
  cell("slices · per channel", "slices × 2 over the sharp copy", size: 130pt, box({
    place(center + horizon, fx.slices(((0, 0.3, -18pt), (0.3, 0.62, 10pt), (0.62, 1, -6pt)), text(fill: scarlet.transparentize(20%))[odio]))
    place(center + horizon, fx.slices(((0, 0.3, 16pt), (0.3, 0.62, -12pt), (0.62, 1, 12pt)), text(fill: cyan.transparentize(20%))[odio]))
    [odio]
  })),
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

// ── 5 · Superposiciones ──────────────────────────────────────
#family(5, "Overlays", "C: marks over the body box (also between letters)",
  cell("noise", "(n:, colors:, from:, to:, seed:)", fx.noise(n: 160)[odio]),
  cell("blocks", "(n:, colors:, size:, seed:)", fx.blocks(n: 30)[humani]),
  cell("scanlines", "(color:, period:, thickness:)", fx.scanlines(color: crimson)[odio]),
)

// ── 6 · Geometry ────────────────────────────────────────────
#family(6, "Geometry", "C: copies rotated around a pivot, and reflections",
  cell("radial · abanico", "n: 9, from: -70deg, to: 0deg, fade: 85%", size: 30pt, height: 330pt, fx.radial(n: 9, from: -70deg, to: 0deg, fade: 85%)[odio humani]),
  cell("radial · rueda", "n: 14, fade: 75%", size: 26pt, height: 330pt, fx.radial(n: 14, fade: 75%)[generis]),
  cell("radial · caleidoscopio", "n: 8, mirror: true, color: (…)", size: 30pt, height: 330pt, fx.radial(n: 8, mirror: true, color: (scarlet, gold), fade: 30%)[odio]),
  cell("reflect", "(color:, ax:, k:, fill:)", bg: light, ink: dark, size: 110pt, height: 330pt, fx.reflect(fill: light)[odio]),
  cell("reflect · floor", "ax: -28deg, k: 45 %", bg: light, ink: dark, size: 110pt, height: 330pt, fx.reflect(ax: -28deg, k: 45%, fill: light)[humani]),
  cell("echo · both", "(both: true) vibration / roll", size: 90pt, fx.echo(n: 24, dx: 0.02em, both: true, color: scarlet)[odio]),
  cell("on-circle · spiral", "(arc: 500deg, end-radius:, shrink:)", size: 24pt, height: 330pt, fx.on-circle(radius: 4em, arc: 500deg, end-radius: 1em, shrink: 60%)[odio humani generis · odio humani generis]),
  cell("corrupt", "(color:, odds:, seed:)", size: 56pt, fx.corrupt(odds: 0.3)[odio humani]),
  lab("slanted italic", "skew -18° · native", bg: light, ink: dark, skew(ax: -18deg, text(font: "Bodoni Moda", style: "italic", size: 120pt)[humani])),
)

// ── 7 · Letras ───────────────────────────────────────────────
#family(7, "Letters", "L: one decision per letter or word · path, ramps, boxes, words",
  cell("jitter", "(amp:, color:, seed:)", size: 80pt, fx.jitter[odio]),
  cell("wave", "(amp:, freq:, tangent:, swell:)", size: 54pt, fx.wave(amp: 0.55em, freq: 0.7, swell: 1)[odio humani]),
  cell("on-circle", "(radius:, start:, arc:)", size: 40pt, fx.on-circle(radius: 3.6em, start: -90deg)[odio humani generis · odio humani generis]),
  cell("ramp · tracking", "tracking-ramp(from:, to:)", size: 64pt, fx.tracking-ramp(from: -0.08em, to: 0.5em)[odio]),
  cell("ramp · weight", "ramp(\"weight\") · formerly weights", bg: light, ink: dark, size: 80pt, text(font: "Bricolage Grotesque 96pt", fx.ramp("weight")[odio humani])),
  cell("ramp · size bell", "ramp(\"size\", curve: \"bell\") · formerly magnifier", bg: light, ink: dark, size: 36pt, fx.ramp("size", from: 1, to: 2.8, curve: "bell")[odio humani generis]),
  cell("dance", "(tilt:, grow:, bounce:, accent:, phase:)", bg: light, ink: dark, size: 64pt, fx.dance(accent: crimson, seed: 1)[odio humani]),
  cell("tiles · chips", "square: true, caps: true", bg: light, size: 34pt, fx.tiles(fills: (crimson, dark, steel, gold), inks: (cream,), square: true, caps: true)[odio humani]),
  cell("tiles · ransom", "fonts:, tilt:, grow:", bg: paper, ink: dark, size: 36pt,
    fx.tiles(fills: (paper, crimson, night, gold, cream, steel), inks: (dark, cream, cream, dark, crimson, cream),
      fonts: ("Bodoni Moda", "Bebas Neue", "Fraunces", "Syne", "Jost", "Marcellus", "Prata"), tilt: 7deg, grow: 0.35, stroke: 0.6pt + dark.transparentize(60%))[odio humani generis]),
  cell("tiles · marked", "odds: 0.5", size: 54pt, fx.tiles(odds: 0.5, inks: (night,))[odio humani]),
  cell("redact", "(words:, color:, partial:)", size: 40pt, fx.redact(words: ("género",), color: cream)[odio al género humano]),
  cell("marker", "(words:, color:, height:, tilt:)", bg: light, ink: dark, size: 40pt, fx.marker(words: ("género",))[odio al género humano]),
)

// ── 8 · Recetas ──────────────────────────────────────────────
#family(8, "Recipes", "several families under one name",
  cell("crt · amber", "(phosphor:, glow:, lines:)", bg: fx.phosphors.amber.last(), size: 60pt, fx.crt(phosphor: "amber")[odio humani]),
  cell("crt · neon", "lines: false", size: 60pt, fx.crt(phosphor: magenta, lines: false)[odio humani]),
  cell("dissolve", "(color:, dot:, cell:, from:)", fx.dissolve[odio]),
)

// ── Layout (outside `effects`: presets or layout) ───────
#family("D", "Layout", "D: several bodies or the sheet; does not meet the natural-size contract",
  lab("cascade", "(words, colors)", size: 80pt, height: 330pt, cascade(("odio", "humani", "generis"), (cream.transparentize(40%), cream.transparentize(15%), gold))),
  lab("ribbon", "(color:, angle:, txt)", bg: crimson, size: 50pt, ribbon("odio humani generis")),
  lab("double exposure", "two nearly transparent words", bg: light, ink: dark, {
    place(center + horizon, dx: -60pt, dy: -20pt, text(size: 170pt, fill: crimson.transparentize(35%))[ODIO])
    place(center + horizon, dx: 40pt, dy: 40pt, text(size: 120pt, fill: night.transparentize(40%))[GENERIS])
  }),
  lab("giant letter", "ALREADY EXISTS: tip, timepiece·hour, glitcher.glyph", bg: crimson, {
    place(center + horizon, dx: 100pt, dy: 10pt, text(font: "Bodoni Moda", size: 480pt, fill: cream.transparentize(78%))[O])
    place(left + horizon, dx: 40pt, text(size: 46pt)[odio \ humani \ generis])
  }),
  lab("overlap", "stacked words with negative spacing", bg: light, size: 110pt, stack(dir: ttb, spacing: -0.28em, text(fill: crimson.transparentize(15%))[odio], text(fill: dark.transparentize(15%))[humani])),
)
