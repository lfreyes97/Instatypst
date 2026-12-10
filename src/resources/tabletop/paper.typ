// ─────────────────────────────────────────────────────────────
//  tabletop/paper.typ — la hoja de papel, dibujada como SVG
//
//  Una sola imagen vectorial por hoja, con los filtros de SVG (que Typst
//  resuelve al exportar) en vez de capas de rectángulos:
//    · trapecio      la perspective: el edge superior más corto que el inferior
//    · edge         un desplazamiento fino por turbulencia: el corte no es una regla
//    · grain y manchas  dos turbulencias (fina y lenta) en tinta parda, muy suaves
//    · light y curvature  un degradado a lo largo de la dirección de la luz: brillo
//                    en el lado que da a la ventana y una banda de sombra en el
//                    opuesto, como si la hoja se alabeara un poco
//
//  Sin ninguna imagen embebida: no pesa nada y la seed fija el aspecto.
// ─────────────────────────────────────────────────────────────

#let _hex(c) = c.rgb().to-hex()
#let _n(x) = str(calc.round(x, digits: 3))

// Dibuja la hoja.
//   width, height   la hoja visible (width medio, en longitud)
//   perspective   fracción en que el edge superior es más corto (0 = rectángulo)
//   light           ángulo (en el marco de la hoja) hacia el que viaja la light;
//                 0deg = de izquierda a derecha, 90deg = de arriba abajo
//   curvature     0–1: fuerza de la banda de sombra
//   grain         0–1: fuerza del grain y las manchas
//   edge         0–1: irregularidad del corte (0 = recto)
#let draw-paper(
  width, height,
  paper: rgb("#fff9ec"), stroke-color: rgb("#e6dcc0"),
  perspective: 0, light: 45deg, curvature: 0.5, grain: 0.6, edge: 0.5,
  seed: 3,
) = {
  // unidades del SVG: décimas de milímetro
  let k = perspective
  let w = width / 1mm * 10 * (1 + k)
  let h = height / 1mm * 10
  let top = width / 1mm * 10 * (1 - k)
  let bot = width / 1mm * 10 * (1 + k)
  let (x0t, x1t) = (w / 2 - top / 2, w / 2 + top / 2)
  let (x0b, x1b) = (w / 2 - bot / 2, w / 2 + bot / 2)
  let points = _n(x0t) + "," + "0 " + _n(x1t) + ",0 " + _n(x1b) + "," + _n(h) + " " + _n(x0b) + "," + _n(h)

  // la luz: eje del degradado, de lado a lado de la hoja
  let (cx, cy) = (w / 2, h / 2)
  let extent = calc.abs(w * calc.cos(light)) + calc.abs(h * calc.sin(light))
  let (dx, dy) = (calc.cos(light) * extent / 2, calc.sin(light) * extent / 2)

  let g = calc.max(0, calc.min(grain, 1))
  let cv = calc.max(0, calc.min(curvature, 1))
  let b = calc.max(0, calc.min(edge, 1))

  let svg = (
    "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 " + _n(w) + " " + _n(h) + "'>"
    + "<defs>"
    + "<clipPath id='p'><polygon points='" + points + "'/></clipPath>"
    // corte irregular
    + "<filter id='corte' x='-3%' y='-3%' width='106%' height='106%'>"
    + "<feTurbulence type='fractalNoise' baseFrequency='0.07' numOctaves='2' seed='" + str(seed) + "' result='r'/>"
    + "<feDisplacementMap in='SourceGraphic' in2='r' scale='" + _n(b * 5) + "' xChannelSelector='R' yChannelSelector='G'/>"
    + "</filter>"
    // grain fino (alfa = ruido)
    + "<filter id='grain' x='0' y='0' width='100%' height='100%'>"
    + "<feTurbulence type='fractalNoise' baseFrequency='0.85' numOctaves='2' seed='" + str(seed + 1) + "'/>"
    + "<feColorMatrix type='matrix' values='0 0 0 0 0.36  0 0 0 0 0.27  0 0 0 0 0.15  1.1 0 0 0 -0.42'/>"
    + "</filter>"
    // manchas lentas, la fibra desigual del papel
    + "<filter id='mancha' x='0' y='0' width='100%' height='100%'>"
    + "<feTurbulence type='fractalNoise' baseFrequency='0.006 0.004' numOctaves='3' seed='" + str(seed + 2) + "'/>"
    + "<feColorMatrix type='matrix' values='0 0 0 0 0.55  0 0 0 0 0.42  0 0 0 0 0.22  0.9 0 0 0 -0.38'/>"
    + "</filter>"
    // light + curvature: brillo por donde entra, sombra por donde sale
    + "<linearGradient id='light' gradientUnits='userSpaceOnUse' x1='" + _n(cx - dx) + "' y1='" + _n(cy - dy) + "' x2='" + _n(cx + dx) + "' y2='" + _n(cy + dy) + "'>"
    + "<stop offset='0' stop-color='#fff' stop-opacity='0.14'/>"
    + "<stop offset='0.4' stop-color='#fff' stop-opacity='0'/>"
    + "<stop offset='0.78' stop-color='#2a1a05' stop-opacity='" + _n(0.03 * cv) + "'/>"
    + "<stop offset='0.93' stop-color='#2a1a05' stop-opacity='" + _n(0.13 * cv) + "'/>"
    + "<stop offset='1' stop-color='#2a1a05' stop-opacity='" + _n(0.05 * cv) + "'/>"
    + "</linearGradient>"
    + "</defs>"
    + "<g filter='url(#corte)'>"
    + "<polygon points='" + points + "' fill='" + _hex(paper) + "' stroke='" + _hex(stroke-color) + "' stroke-width='5'/>"
    + "<g clip-path='url(#p)'>"
    + "<rect width='" + _n(w) + "' height='" + _n(h) + "' filter='url(#mancha)' opacity='" + _n(0.32 * g) + "'/>"
    + "<rect width='" + _n(w) + "' height='" + _n(h) + "' filter='url(#grain)' opacity='" + _n(0.7 * g) + "'/>"
    + "<rect width='" + _n(w) + "' height='" + _n(h) + "' fill='url(#light)'/>"
    + "</g></g></svg>"
  )
  image(bytes(svg), format: "svg", width: width * (1 + k), height: height)
}
