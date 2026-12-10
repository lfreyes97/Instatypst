// ─────────────────────────────────────────────────────────────
//  superbg / paper.typ — NIVEL 2: papel viejo / escaneado + desgaste (v1 papel.typ)
//
//  bg-paper     el papel: manchas de humedad (ruido de baja
//               frecuencia), fibras, grano, puntos de óxido (foxing) y
//               bordes tostados. `scan: true` agrega lo que deja el
//               escáner: sombra del lomo (`spine:` "left" | "right" | "top" |
//               "bottom") en un borde y un velo gris. `coffee: n` le apoya
//               n tazas encima.
//  bg-coffee    manchas de café generadas (aros de taza + gotas), como
//               capa sobre cualquier fondo, o encima del texto.
//  coffee-stain, bg-coffee-stain   las cuatro manchas reales del paquete
//               LaTeX coffeestains (dominio público), recoloreables.
//  worn-ink     relleno para TEXTO (text(fill: …)): la tinta con
//               huecos transparentes donde "no cubrió", como el
//               `wear:` de ornate-dropcap (dropcaps.typ). Por
//               los huecos se ve el papel de verdad, manchas incluidas.
//
//  Con filtros SVG: Typst rasteriza estas capas (dejan de ser
//  vectoriales). Misma semilla = mismo papel. Ojo: str() de Typst
//  escribe los negativos con «−» (U+2212), que SVG no entiende: se
//  reemplaza antes de armar la imagen.
// ─────────────────────────────────────────────────────────────

#import "_util.typ": sizes, _check-size
#import "prng.typ": _sequence

// Componentes 0–1 de un color, para las matrices de feColorMatrix.
#let _rgb01(c) = c.rgb().components().slice(0, 3).map(v => str(v / 100%))

// Matriz que pinta todo de `c` y saca el alfa del canal R del ruido:
// alfa = ganancia·R + corrimiento.
#let _alpha-matrix(c, gain, shift) = {
  let (r, g, b) = _rgb01(c)
  ("0 0 0 0 " + r + "  0 0 0 0 " + g + "  0 0 0 0 " + b + "  " +
   str(gain) + " 0 0 0 " + str(shift))
}

// Manchas de café, como fragmento SVG (defs, cuerpo) para meter dentro
// de otro SVG. Cada mancha es lo que deja una taza: un aro de borde
// irregular, más oscuro en el filo que adentro (el café se seca hacia
// afuera), con un lado más cargado que el otro; a veces un segundo aro
// parcial corrido (la taza se apoyó dos veces) y unas gotas cerca.
//   n        cuántas tazas
//   gotas    gotas por taza
//   radio    auto = de taza (≈ 9–15 % del lado menor) · número en px
#let _coffee(w, h, n, drops, color, intensity, seed, radius: auto) = {
  let k = calc.clamp(intensity, 0, 1.5)
  let dark = color.darken(35%).to-hex()
  let light = color.to-hex()
  let defs = (
    "<radialGradient id='cafe-g'>",
    "<stop offset='0' stop-color='" + light + "' stop-opacity='" + str(0.07 * k) + "'/>",
    "<stop offset='0.72' stop-color='" + light + "' stop-opacity='" + str(0.1 * k) + "'/>",
    "<stop offset='0.9' stop-color='" + light + "' stop-opacity='" + str(0.22 * k) + "'/>",
    "<stop offset='0.975' stop-color='" + dark + "' stop-opacity='" + str(0.6 * k) + "'/>",
    "<stop offset='1' stop-color='" + dark + "' stop-opacity='" + str(0.75 * k) + "'/></radialGradient>",
  )
  let body-parts = ()
  let side = calc.min(w, h)
  let r = _sequence(n * 10 + n * drops * 3, seed * 13 + 5)
  let at(i) = r.at(i)
  for i in range(n) {
    let b = i * 10
    let cx = (0.08 + 0.84 * at(b)) * w
    let cy = (0.08 + 0.84 * at(b + 1)) * h
    let R = if radius == auto { side * (0.09 + 0.06 * at(b + 2)) } else { radius * (0.85 + 0.3 * at(b + 2)) }
    let ang = 360 * at(b + 3)
    let id = str(i)
    let container(m) = "x='" + str(cx - m) + "' y='" + str(cy - m) + "' width='" + str(2 * m) + "' height='" + str(2 * m) + "'"
    // borde irregular: el aro se deforma con ruido
    defs.push("<filter id='cafe-d" + id + "' filterUnits='userSpaceOnUse' " + container(R * 1.9) + ">")
    defs.push("<feTurbulence type='fractalNoise' baseFrequency='" + str(1.1 / R) + "' numOctaves='4' seed='" + str(seed + 31 * i) + "'/>")
    defs.push("<feDisplacementMap in='SourceGraphic' scale='" + str(R * 0.07) + "' xChannelSelector='R' yChannelSelector='G'/>")
    defs.push("<feGaussianBlur stdDeviation='0.7'/></filter>")
    // un lado más cargado: máscara con degradé en un ángulo al azar
    defs.push("<linearGradient id='cafe-l" + id + "' gradientTransform='rotate(" + str(ang) + " 0.5 0.5)'>")
    defs.push("<stop offset='0' stop-color='#fff' stop-opacity='1'/><stop offset='1' stop-color='#fff' stop-opacity='" + str(0.3 + 0.3 * at(b + 4)) + "'/></linearGradient>")
    defs.push("<mask id='cafe-m" + id + "' maskUnits='userSpaceOnUse' " + container(R * 1.4) + "><rect " + container(R * 1.4) + " fill='url(#cafe-l" + id + ")'/></mask>")
    // (el <rect> invisible agranda la caja del grupo: sin él, el
    //  desplazamiento corta la mancha en cuadrado a derecha y abajo)
    body-parts.push("<g mask='url(#cafe-m" + id + ")'><g filter='url(#cafe-d" + id + ")'><rect " + container(R * 1.4) + " fill='none'/><circle cx='" + str(cx) + "' cy='" + str(cy) + "' r='" + str(R) + "' fill='url(#cafe-g)'/></g></g>")

    // segundo aro, parcial y corrido (en la mitad de las tazas)
    if at(b + 5) < 0.6 {
      let a2 = 2 * calc.pi * at(b + 6)
      let (x2, y2) = (cx + R * 0.32 * calc.cos(a2 * 1rad), cy + R * 0.32 * calc.sin(a2 * 1rad))
      let container2(m) = "x='" + str(x2 - m) + "' y='" + str(y2 - m) + "' width='" + str(2 * m) + "' height='" + str(2 * m) + "'"
      defs.push("<linearGradient id='cafe-p" + id + "' gradientTransform='rotate(" + str(360 * at(b + 7)) + " 0.5 0.5)'>")
      defs.push("<stop offset='0' stop-color='#fff' stop-opacity='1'/><stop offset='0.4' stop-color='#fff' stop-opacity='0.7'/><stop offset='0.62' stop-color='#fff' stop-opacity='0'/></linearGradient>")
      defs.push("<mask id='cafe-pm" + id + "' maskUnits='userSpaceOnUse' " + container2(R * 1.4) + "><rect " + container2(R * 1.4) + " fill='url(#cafe-p" + id + ")'/></mask>")
      body-parts.push("<g mask='url(#cafe-pm" + id + ")'><g filter='url(#cafe-d" + id + ")'><rect " + container2(R * 1.4) + " fill='none'/><circle cx='" + str(x2) + "' cy='" + str(y2) + "' r='" + str(R * 0.98) + "' fill='none' stroke='" + dark + "' stroke-opacity='" + str(0.45 * k) + "' stroke-width='" + str(calc.max(1.5, R * 0.018)) + "'/></g></g>")
    }

    // gotas: chicas, cerca del aro, del mismo café
    for j in range(drops) {
      let g = n * 10 + (i * drops + j) * 3
      let a = 2 * calc.pi * at(g)
      let d = R * (1.08 + 0.7 * at(g + 1))
      let rg = calc.max(4, R * (0.04 + 0.1 * calc.pow(at(g + 2), 2)))
      let (gx, gy) = (cx + d * calc.cos(a * 1rad), cy + d * calc.sin(a * 1rad))
      defs.push("<filter id='cafe-gd" + id + "-" + str(j) + "' x='-50%' y='-50%' width='200%' height='200%'><feTurbulence type='fractalNoise' baseFrequency='" + str(1.2 / rg) + "' numOctaves='2' seed='" + str(seed + 7 * j + 101 * i) + "'/><feDisplacementMap in='SourceGraphic' scale='" + str(rg * 0.5) + "' xChannelSelector='R' yChannelSelector='G'/></filter>")
      body-parts.push("<g filter='url(#cafe-gd" + id + "-" + str(j) + ")'><rect x='" + str(gx - 2 * rg) + "' y='" + str(gy - 2 * rg) + "' width='" + str(4 * rg) + "' height='" + str(4 * rg) + "' fill='none'/><circle cx='" + str(gx) + "' cy='" + str(gy) + "' r='" + str(rg) + "' fill='url(#cafe-g)'/></g>")
    }
  }
  (defs.join(""), body-parts.join(""))
}

// Manchas de café sueltas, como capa: van sobre cualquier fondo (o encima
// del texto, si la taza se apoyó después de imprimir).
#let bg-coffee(cups: 2, drops: 3, color: rgb("#8a5a2b"), intensity: 1, radius: auto, seed: 3, size: sizes.instagram) = {
  let size = _check-size(size)
  let (w, h) = (size.at(0), size.at(1))
  let (defs, body-parts) = _coffee(w, h, cups, drops, color, intensity, seed, radius: radius)
  let svg = "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 " + str(w) + " " + str(h) + "'><defs>" + defs + "</defs>" + body-parts + "</svg>"
  place(image(bytes(svg.replace("−", "-")), format: "svg", width: 100%, height: 100%))
}

// ── Manchas de café reales (coffeestains, CTAN, dominio público) ──
// Cuatro manchas trazadas a mano, en capas de color (ver
// assets/cafe/LEEME.md):
//   "A" aro de 270° con dos salpicaduras · "B" arco de 60°
//   "C" dos salpicaduras claras          · "D" salpicadura doble
// Cada capa lleva su opacidad, como en el paquete LaTeX: donde se
// enciman, el café se oscurece.
#let coffee-stains = ("A", "B", "C", "D")

// Recolorea por luminancia: lo claro de la mancha va hacia
// tinte.lighten, lo oscuro hacia tinte.darken. Así D (naranja y rojo en
// el original) queda en la misma familia que las demás.
#let _tint(hexa, tint) = {
  let (r, g, b) = rgb(hexa).components().slice(0, 3).map(v => v / 100%)
  let x = (0.2126 * r + 0.7152 * g + 0.0722 * b - 0.45) * 2
  (if x > 0 { tint.lighten(calc.min(x, 1) * 50%) } else { tint.darken(calc.min(-x, 1) * 75%) }).to-hex()
}

// La mancha como contenido, para ponerla donde sea (place, box…).
//   which     "A" · "B" · "C" · "D"
//   width     largo
//   tint      auto = café (#8a5a2b) · un color · none = colores originales
//   opacity   de cada capa (el paquete LaTeX usa 50 %)
//   rotation  ángulo; mirror: true la da vuelta (otra mancha "nueva")
#let coffee-stain(which: "A", width: 400pt, tint: auto, opacity: 50%, rotation: 0deg, mirror: false) = {
  assert(which in coffee-stains, message: "coffee-stain: `which` is one of " + coffee-stains.join(", ") + ", not " + repr(which))
  let svg = read("assets/cafe/" + which + ".svg")
  if tint != none {
    let t = if tint == auto { rgb("#8a5a2b") } else { tint }
    svg = svg.replace(regex("fill='(#[0-9a-f]{6})'"), m => "fill='" + _tint(m.captures.at(0), t) + "'")
  }
  svg = svg.replace("<path ", "<path fill-opacity='" + str(opacity / 100%) + "' ")
  let img = image(bytes(svg), format: "svg", width: width)
  let img = if mirror { scale(x: -100%, img) } else { img }
  if rotation == 0deg { img } else { rotate(rotation, reflow: false, img) }
}

// Capa: la mancha puesta en la página. x, y = dónde cae su centro, como
// fracción del formato (0–1; fuera de ese rango se sale por el borde);
// ancho, fracción del ancho del formato.
#let bg-coffee-stain(which: "A", x: 0.7, y: 0.25, width: 0.45, tint: auto, opacity: 50%, rotation: 0deg, mirror: false, size: sizes.instagram) = {
  let size = _check-size(size)
  let (w, h) = (size.at(0) * 1pt, size.at(1) * 1pt)
  place(center + horizon, dx: (x - 0.5) * w, dy: (y - 0.5) * h,
    coffee-stain(which: which, width: width * w, tint: tint, opacity: opacity, rotation: rotation, mirror: mirror))
}

#let bg-paper(
  color: rgb("#efe4c8"),
  stain: rgb("#8a6a3a"),
  stains: 55%,
  fibers: 30%,
  grain: 35%,
  rust: 9,
  edges: 40%,
  scan: false,
  spine: "left",
  coffee: 0,
  coffee-color: rgb("#8a5a2b"),
  seed: 11,
  size: sizes.instagram,
) = {
  let size = _check-size(size)
  let (w, h) = (size.at(0), size.at(1))
  let s = str(seed)
  let (coffee-defs, coffee-body) = if coffee > 0 { _coffee(w, h, coffee, 3, coffee-color, 1, seed) } else { ("", "") }
  let full-rect(extra) = "<rect x='0' y='0' width='" + str(w) + "' height='" + str(h) + "' " + extra + "/>"
  let filter-box = "x='0' y='0' width='" + str(w) + "' height='" + str(h) + "' filterUnits='userSpaceOnUse'"

  let parts = (
    "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 " + str(w) + " " + str(h) + "'><defs>",
    // manchas de humedad: nubes grandes y lavadas
    "<filter id='manchas' " + filter-box + "><feTurbulence type='fractalNoise' baseFrequency='0.0035' numOctaves='4' seed='" + s + "'/>",
    "<feColorMatrix type='matrix' values='" + _alpha-matrix(stain, 2.6, -1.05) + "'/></filter>",
    // fibras: ruido estirado en horizontal
    // (cortas y apenas inclinadas: con baseFrequency muy dispar salen
    //  rayas parejas de metal cepillado)
    "<filter id='fibras' " + filter-box + "><feTurbulence type='fractalNoise' baseFrequency='0.035 0.16' numOctaves='3' seed='" + str(seed + 3) + "'/>",
    "<feColorMatrix type='matrix' values='" + _alpha-matrix(stain, 3.4, -1.75) + "'/></filter>",
    // grano fino
    "<filter id='grano' " + filter-box + "><feTurbulence type='fractalNoise' baseFrequency='0.7' numOctaves='2' seed='" + str(seed + 5) + "'/>",
    "<feColorMatrix type='matrix' values='" + _alpha-matrix(stain.darken(25%), 5, -2.2) + "'/></filter>",
    "<filter id='difuso'><feGaussianBlur stdDeviation='3'/></filter>",
    // bordes tostados
    "<radialGradient id='borde' cx='50%' cy='48%' r='72%'>",
    "<stop offset='60%' stop-color='" + stain.to-hex() + "' stop-opacity='0'/>",
    "<stop offset='100%' stop-color='" + stain.to-hex() + "' stop-opacity='1'/></radialGradient>",
  )
  if scan {
    let (x1, y1, x2, y2) = if spine == "left" { (0, 0, 1, 0) } else if spine == "right" { (1, 0, 0, 0) } else if spine == "top" { (0, 0, 0, 1) } else { (0, 1, 0, 0) }
    parts.push("<linearGradient id='lomo' x1='" + str(x1) + "' y1='" + str(y1) + "' x2='" + str(x2) + "' y2='" + str(y2) + "'>")
    parts.push("<stop offset='0' stop-color='#000' stop-opacity='0.55'/><stop offset='0.035' stop-color='#000' stop-opacity='0.22'/>")
    parts.push("<stop offset='0.11' stop-color='#000' stop-opacity='0.05'/><stop offset='0.2' stop-color='#000' stop-opacity='0'/></linearGradient>")
  }
  parts.push(coffee-defs)
  parts.push("</defs>")

  parts.push(full-rect("fill='" + color.to-hex() + "'"))
  parts.push(full-rect("filter='url(#manchas)' opacity='" + str(stains / 100%) + "'"))
  parts.push(full-rect("filter='url(#fibras)' opacity='" + str(fibers / 100%) + "'"))
  parts.push(full-rect("filter='url(#grano)' opacity='" + str(grain / 100%) + "'"))

  // óxido: puntos chicos de color tabaco, más densos hacia los bordes
  let r = _sequence(rust * 3, seed * 7 + 1)
  for i in range(rust) {
    let (u, v, t) = (r.at(3 * i), r.at(3 * i + 1), r.at(3 * i + 2))
    // empuja los puntos hacia afuera: u -> u³ simétrico
    let outside(x) = 0.5 + calc.pow(2 * x - 1, 3) / 2 * 0.9 + (2 * x - 1) * 0.05
    let (cx, cy) = (outside(u) * w, outside(v) * h)
    let rr = 2.5 + 9 * t
    parts.push("<circle cx='" + str(cx) + "' cy='" + str(cy) + "' r='" + str(rr) + "' fill='" + stain.to-hex() + "' opacity='" + str(0.18 + 0.25 * t) + "' filter='url(#difuso)'/>")
    parts.push("<ellipse cx='" + str(cx + rr * 0.3) + "' cy='" + str(cy - rr * 0.15) + "' rx='" + str(rr * 0.45) + "' ry='" + str(rr * 0.3) + "' fill='" + stain.darken(20%).to-hex() + "' opacity='" + str(0.2 + 0.2 * t) + "'/>")
  }

  parts.push(coffee-body)
  parts.push(full-rect("fill='url(#borde)' opacity='" + str(edges / 100%) + "'"))
  if scan {
    // el escáner aplana y agrisa un poco; la sombra del lomo, en un borde
    parts.push(full-rect("fill='#6b6b6b' opacity='0.06'"))
    parts.push(full-rect("fill='url(#lomo)'"))
  }
  parts.push("</svg>")
  place(image(bytes(parts.join("").replace("−", "-")), format: "svg", width: 100%, height: 100%))
}

// Tinta gastada: un tiling de `ink` con huecos transparentes, para usar
// como relleno de texto: text(fill: worn-ink(black))[…]. Dos
// ruidos umbralizados: manchones donde el tipo no tocó el papel y
// puntitos sueltos. `intensity` 0–1, como `wear:` de las
// capitulares; `scale` agranda los huecos (1 = pensado para texto de
// 80–200pt). El mosaico es "stitch", así que no se ven las costuras.
#let worn-ink(ink, intensity: 0.5, scale: 1, seed: 23, side: 480) = {
  let k = calc.clamp(intensity, 0, 1)
  let t = str(side)
  let (r, g, b) = _rgb01(ink)
  let threshold(gain, a) = "0 0 0 0 0  0 0 0 0 0  0 0 0 0 0  " + str(-gain) + " 0 0 0 " + str(a)
  let svg = (
    "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 " + t + " " + t + "'>",
    "<filter id='g' filterUnits='userSpaceOnUse' x='0' y='0' width='" + t + "' height='" + t + "'>",
    // manchones (umbral más alto con menos intensidad = menos huecos)
    "<feTurbulence type='fractalNoise' baseFrequency='" + str(0.09 / scale) + "' numOctaves='3' seed='" + str(seed) + "' stitchTiles='stitch' result='n1'/>",
    "<feColorMatrix in='n1' type='matrix' values='" + threshold(14, 9.3 + (1 - k) * 4.3) + "' result='m1'/>",
    // puntitos
    "<feTurbulence type='fractalNoise' baseFrequency='" + str(0.55 / scale) + "' numOctaves='1' seed='" + str(seed + 9) + "' stitchTiles='stitch' result='n2'/>",
    "<feColorMatrix in='n2' type='matrix' values='" + threshold(18, 12.4 + (1 - k) * 4) + "' result='m2'/>",
    "<feComposite in='m1' in2='m2' operator='in' result='m'/>",
    "<feFlood flood-color='" + ink.to-hex() + "'/>",
    "<feComposite in2='m' operator='in'/></filter>",
    "<rect x='0' y='0' width='" + t + "' height='" + t + "' filter='url(#g)'/></svg>",
  ).join("").replace("−", "-")
  tiling(size: (side * 1pt, side * 1pt), image(bytes(svg), format: "svg", width: side * 1pt, height: side * 1pt))
}
