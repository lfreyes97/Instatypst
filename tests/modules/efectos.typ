// typography.effects: cada efecto compila con sus valores por defecto y con el cuerpo de un texto;
// y los fallos corregidos no vuelven (letras con estilo, rgb-split con n colores, blur sobre gradiente, gota de drip).
#import "/src/modules/typography/typography.typ": effects as fx

#set page(width: 400pt, height: auto, margin: 8pt)
#set text(size: 40pt, weight: 800)

// 1 · Rellenos
#text(fill: fx.hard-split())[odio] #text(fill: fx.hard-stops())[odio] #text(fill: fx.conic-ring())[odio]
#text(fill: fx.dots(stagger: true))[odio] #text(fill: fx.stripes(diagonal: true))[odio] #text(fill: fx.checks())[odio]
#fx.paint(fx.hard-split(angle: 0deg))[odio] #fx.halftone[odio] #fx.halftone(angle: 90deg, base: luma(90%))[odio]
#fx.image-fill(image("/src/resources/tabletop/assets/table1.jpg"))[odio]
#fx.image-fill(read("/src/resources/tabletop/assets/table1.jpg", encoding: none), fit: "contain")[odio]
#assert(type(fx.hard-split()) == gradient, message: "effects: hard-split devuelve un gradiente")

// 2 · Copias
#fx.layers(((color: red, dx: 2pt), (stroke: blue, thickness: 1pt, rotate: 4deg, scale: 104%)))[odio]
#fx.rgb-split[odio] #fx.rgb-split(colors: (red, blue))[odio] #fx.rgb-split(colors: (red, blue, green, yellow), opacity: 60%)[odio]
#fx.aberration[odio] #fx.shadow[odio] #fx.shadow(soft: 0.05em)[odio] #fx.long-shadow()[odio] #fx.long-shadow(to: blue, fade: 50%)[odio]
#fx.emboss[odio] #fx.halo()[odio] #fx.blur[odio] #fx.blur(sharp: true)[odio]
#text(fill: gradient.linear(red, blue), fx.blur[odio])
#fx.echo()[odio] #fx.trail[odio] #fx.trail(head: red)[odio] #fx.streak[odio] #fx.zoom-burst()[odio]

// 3 · Contornos
#fx.ghost()[odio] #fx.neon-cross()[odio] #fx.concentric(colors: (red, blue))[odio] #fx.outlines[odio] #fx.outlines(turn: 0deg, shrink: 5%)[odio]

// 4 · Recortes
#let capas = (fx.slices.with(((0, 0.5, 4pt), (0.5, 1, -4pt))), fx.slices.with(((0, 0.5, 4pt), (0.5, 1, -4pt)), axis: "x"),
  fx.staircase, fx.staircase.with(axis: "x"), fx.vhs, fx.vhs.with(chroma: ((red, 1), (blue, -0.6))), fx.cut, fx.stretch,
  fx.mirror-band, fx.invert-band, fx.stutter, fx.smear, fx.macroblocks, fx.drip, fx.drip.with(color: red),
  fx.band.with(fx.rgb-split), fx.noise, fx.blocks, fx.scanlines, fx.dissolve, fx.crt, fx.crt.with(lines: false))
#for f in capas { f[odio]; linebreak() }

// 7 · Letras (con texto plano, con contenido y con estilos dentro)
#fx.jitter("odio") #fx.jitter[#strong[od]io] #fx.wave[odio] #fx.wave(amp: 4pt, tangent: false)[odio] #fx.on-circle[odio humani]
#fx.dance[odio] #fx.dance(accent: red, phase: 0)[odio]
#fx.tracking-ramp("odio humani") #fx.ramp("size", curve: "bell")[odio] #fx.ramp("weight")[odio] #fx.ramp("fill", from: red, to: blue)[odio]
#fx.tiles[odio] #fx.tiles(square: true, caps: true, odds: 0.5, tilt: 7deg, grow: 0.3, inks: (white,))[odio]
#fx.redact("odio al género humano", words: ("género",)) #fx.redact(words: ("GÉNERO",), partial: true)[odio al *género* humano]
#fx.marker[odio] #fx.marker(words: ("humano",))[odio al género humano]

// Composición: C(L(…)) y C(C(…))
#fx.halo(fx.jitter("odio")) #fx.vhs(fx.halo[odio]) #fx.band(from: 0.3, to: 0.7, fill: black, fx.rgb-split)[odio]

// Fallos corregidos
#let vacio(c) = measure(c).width == 0pt
#context assert(not vacio(fx.wave(text(fill: red)[odio])), message: "wave con cuerpo con estilo no puede quedar vacío")
#context assert(not vacio(fx.on-circle(text(fill: red)[odio])), message: "on-circle con cuerpo con estilo")
#context assert(measure(fx.jitter[*odio*]).width > measure(fx.jitter[odio]).width * 0.9, message: "jitter conserva la negrita")
#context assert(not vacio(fx.redact(words: ("odio",), text(fill: red)[odio y más])), message: "redact con estilo")
ok
#fx.radial[odio] #fx.radial(n: 9, from: -60deg, to: 0deg, fade: 80%)[odio humani] #fx.radial(n: 8, mirror: true, color: (red, blue))[odio]
#fx.reflect(color: black)[odio] #fx.reflect(ax: -28deg, k: 45%)[odio] #fx.echo(both: true)[odio] #fx.corrupt[odio humani]
#fx.on-circle(arc: 500deg, end-radius: 1em, shrink: 50%)[odio humani generis]
#context assert(measure(fx.radial[odio]).width > measure[odio].width, message: "radial: la caja abarca las copias")
#context assert(not vacio(fx.corrupt[*odio humani*]), message: "corrupt con cuerpo con estilo")
