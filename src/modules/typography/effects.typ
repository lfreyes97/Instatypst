// ─────────────────────────────────────────────────────────────
//  typography/effects.typ — efectos de texto en ocho familias
//
//  Salió de las rondas de juegos de `.labs/typography/` (round-1 … round-7); la clasificación y sus razones están en
//  `.labs/typography/TAXONOMY.md`. No fija fuente ni tamaño: hereda el `text` del contexto. Los colores son
//  argumentos con un valor por defecto de pantalla (rojo, cian, verde). Parte del módulo `typography` (lo
//  exporta como `effects`); solo importa `helpers`.
//
//  Contratos (deciden cómo se componen):
//    R  relleno  devuelve un gradiente o una trama para `text(fill: …)`; no recibe cuerpo. Typst pinta los
//                rellenos de texto relativos al contenedor: `paint(fill)[…]` encierra el cuerpo en su caja.
//    C  cuerpo   contenido → contenido del tamaño del cuerpo (las copias pueden salirse); anidable: C(C(…)).
//    L  letras   reparten el cuerpo por letra o palabra y conservan los estilos de dentro (negrita, color…).
//                Van dentro de la cadena: C(L(…)). Lo que no es texto (una caja, otro efecto) cuenta como una letra.
//  Convenciones de parámetros:
//    color (uno) · colors (lista) · fill (fondo de una caja) · ink (tinta del texto) · n (copias o elementos)
//    d, dx, dy, amp, pad, thickness, radius: longitudes · from, to: región en fracciones (del alto en franjas,
//    del ancho en columnas) · head: lo que queda encima de las copias (auto = el cuerpo tal cual, none = nada,
//    un color = el cuerpo en ese color) · seed: azar determinista (`helpers.random`)
//
//  1 Rellenos
//    1a gradientes  hard-split(colors, at, angle) · hard-stops(colors, angle) · conic-ring(colors, angle, center, sharp)
//    1b tramas      dots(color, r, gap, stagger) · stripes(color, thickness, gap, diagonal) · checks(color, cell)
//                   halftone(color, r: (desde, hasta), gap, angle, base)      C: puntos que crecen; mide el cuerpo
//    1c imagen      image-fill(src, fit)                                       C: una foto dentro de las letras
//                   paint(fill)                                                C: un relleno R en la caja del cuerpo
//  2 Copias         layers(passes, head)   primitiva: pasadas de tinta bajo el cuerpo
//    2a registro    rgb-split(d, colors, opacity) · aberration(grow, colors, opacity)
//    2b volumen     shadow(dx, dy, color, soft) · long-shadow(color, n, dx, dy, fade, to) · emboss(light, shadow, d)
//    2c luz         halo(color, radius, n) · blur(radius, n, color, sharp)
//    2d movimiento  echo(color, n, dx, dy, both) · trail(color, n, dx, dy, curve) · streak(color, length, n, opacity)
//                   zoom-burst(color, n, grow)
//  3 Contornos      ghost(colors, d, thickness) · neon-cross(colors, core, d, thickness) · concentric(colors, thickness)
//                   outlines(colors, turn, shrink, thickness)
//  4 Recortes
//    4a franjas     slices(cuts, pad, axis) · staircase(n, d, axis) · vhs(n, from, to, amp, chroma) · cut(dx, at, gap)
//                   band(from, to, f, fill, pad)   primitiva: f aplicado solo a una franja
//                   mirror-band(from, to, fill) · invert-band(from, to, fill, ink) · stutter(from, to, color, n, dx)
//    4b estirar     stretch(from, to, k) · smear(from, to, length) · drip(n, longest, thickness, from, color)
//    4c celdas      macroblocks(cols, rows, odds, shift, fill)
//  5 Superposiciones  noise(n, colors, from, to) · blocks(n, colors, size) · scanlines(color, period, thickness)
//  6 Geometría      radial(n, from, to, gap, fade, color, mirror)   abanico · rueda · caleidoscopio
//                   reflect(color, ax, k, fill)       reflejo; con ax: -28deg, suelo
//  7 Letras
//    7a trayectoria jitter(amp, color) · wave(amp, freq, tangent, swell) · on-circle(radius, start, arc, end-radius, shrink)   end-radius + arc > 360° = espiral
//    7b rampas      ramp(prop, from, to, curve) · tracking-ramp(from, to) · dance(tilt, grow, bounce, accent, every, phase)
//    7c cajas       tiles(fills, inks, odds, square, fonts, tilt, grow, caps)
//    7d palabras    redact(words, color, partial) · marker(words, color, height, drop, tilt) · recolor(words, color)
//                   corrupt(color, odds, seed)
//  8 Recetas        crt(phosphor, glow, lines); phosphors · dissolve(color, dot, cell, from)
// ─────────────────────────────────────────────────────────────

#import "/src/modules/helpers/helpers.typ": random

#let _color = color
#let _clear = rgb("#00000000")

// ── Piezas comunes ───────────────────────────────────────────

// el cuerpo con otro relleno (y trazo opcional)
#let _ink(body, fill, stroke: auto) = if stroke == auto { text(fill: fill, body) } else { text(fill: fill, stroke: stroke, body) }

// una caja del tamaño del cuerpo, con lo que devuelve f(ancho, alto)
#let _sized(body, f) = context {
  let m = measure(body)
  box(width: m.width, height: m.height, f(m.width, m.height))
}

// lo que queda encima de las copias
// (añadido: `head` puede ser una función cuerpo → contenido, p. ej. el cuerpo con una palabra recoloreada)
#let _head(body, head) = if head == auto { body } else if head == none { hide(body) } else if type(head) == function { head(body) } else { _ink(body, head) }

// un color sólido a partir de un relleno: el propio color, o el centro de un gradiente
#let _solid(paint, who) = if type(paint) == _color { paint } else if type(paint) == gradient { paint.sample(50%) } else {
  panic(who + ": el relleno del texto no es un color ni un gradiente (¿una trama?): pasa `color:`")
}

// envoltorios que se reparten letra a letra conservando su estilo
#let _wrappers = (strong, emph, smallcaps, underline, overline, strike, highlight, sub, super)

// El cuerpo en letras: ((s: texto, c: contenido con su estilo), …). Recorre secuencias, estilos (`text(fill: …)[…]`)
// y envoltorios (`*…*`, `_…_`); lo demás (una caja, una imagen, otro efecto) cuenta como una letra con s: "".
#let _glyphs(c) = {
  if c == none { () }
  else if type(c) == str { c.clusters().map(g => (s: g, c: g)) }
  else if c.has("text") and type(c.text) == str {
    let fs = c.fields()
    let _ = fs.remove("text")
    c.text.clusters().map(g => (s: g, c: if fs.len() == 0 { g } else { text(..fs, g) }))
  }
  else if c.has("children") { c.children.map(_glyphs).fold((), (a, b) => a + b) }
  else if c.has("child") and c.has("styles") { _glyphs(c.child).map(g => (s: g.s, c: (c.func())(g.c, c.styles))) }
  else if c.func() in _wrappers and c.has("body") {
    let fs = c.fields()
    let b = fs.remove("body")
    _glyphs(b).map(g => (s: g.s, c: (c.func())(..fs, g.c)))
  }
  else if c.func() == [ ].func() { ((s: " ", c: " "),) }
  else { ((s: "", c: c),) }
}

// Una pieza por letra, agrupadas en una caja por palabra: así la línea solo se parte en los espacios
// (con una caja suelta por letra, Typst parte también en mitad de la palabra). `piece(i, g)` da la letra i.
#let _spelled(gs, piece) = {
  let out = ()
  let cur = ()
  for (i, g) in gs.enumerate() {
    if g.s == " " {
      if cur.len() > 0 { out.push(box(cur.join())); cur = () }
      out.push(" ")
    } else { cur.push(piece(i, g)) }
  }
  if cur.len() > 0 { out.push(box(cur.join())) }
  out.join()
}

// palabras para un `show regex`: sin signos, en minúscula; una expresión que las encuentra sin distinguir mayúsculas
#let _norm-words(words) = words.map(w => lower(w.replace(regex("[^\p{L}\p{N}]"), ""))).filter(w => w != "")
#let _words-regex(ws) = regex("(?i)\b(?:" + ws.join("|") + ")\b")

// ═════════════════════════════════════════════════════════════
// 1 · Rellenos
// ═════════════════════════════════════════════════════════════

// Un relleno R aplicado al cuerpo dentro de su propia caja: el gradiente o la trama se miden sobre el cuerpo
// y no sobre el bloque que lo contiene.
#let paint(fill, body) = box(text(fill: fill, body))

// ── 1a · Gradientes ──────────────────────────────────────────

#let hard-split(colors: (rgb("#ff2a3d"), rgb("#19e6ff")), at: 50%, angle: 90deg) = {
  let (a, b) = (colors.first(), colors.last())
  gradient.linear((a, 0%), (a, at), (b, at), (b, 100%), angle: angle)
}

#let hard-stops(colors: (rgb("#ff2a3d"), rgb("#39ff88"), rgb("#19e6ff")), angle: 0deg) = {
  let n = colors.len()
  let stops = ()
  for (i, c) in colors.enumerate() {
    stops.push((c, 100% * i / n))
    stops.push((c, 100% * (i + 1) / n))
  }
  gradient.linear(..stops, angle: angle)
}

#let conic-ring(colors: (rgb("#ff2a3d"), rgb("#e9a23b"), rgb("#19e6ff")), angle: 0deg, center: (50%, 50%), sharp: none) = {
  let g = gradient.conic(..colors, colors.first(), angle: angle, center: center)
  if sharp == none { g } else { g.sharp(sharp) }
}

// ── 1b · Tramas ──────────────────────────────────────────────

#let dots(color: white, r: 3pt, gap: 10pt, stagger: false) = if stagger {
  tiling(size: (gap, gap * 2), {
    place(top + left, dx: gap / 2, dy: gap / 2, circle(radius: r, fill: color))
    place(top + left, dx: gap, dy: gap * 1.5, circle(radius: r, fill: color))
    place(top + left, dx: 0pt, dy: gap * 1.5, circle(radius: r, fill: color))
  })
} else {
  tiling(size: (gap, gap), place(center + horizon, circle(radius: r, fill: color)))
}

#let stripes(color: white, thickness: 4pt, gap: 12pt, diagonal: false) = if diagonal {
  tiling(size: (gap, gap), {
    for o in (-gap, 0pt, gap) { place(top + left, line(start: (o, gap), end: (o + gap, 0pt), stroke: thickness + color)) }
  })
} else {
  tiling(size: (gap, gap), place(top + left, rect(width: gap, height: thickness, fill: color)))
}

#let checks(color: white, cell: 8pt) = tiling(size: (cell * 2, cell * 2), {
  place(top + left, rect(width: cell, height: cell, fill: color))
  place(top + left, dx: cell, dy: cell, rect(width: cell, height: cell, fill: color))
})

// Semitono: una rejilla al tresbolillo cuyos puntos crecen de r.first() a r.last() en la dirección `angle`
// (0deg = de izquierda a derecha). Recibe el cuerpo porque la trama tiene que medir lo mismo que él.
// `base`: color del fondo de la trama (none = solo puntos: lo que no es punto deja ver lo de detrás).
#let halftone(color: black, r: (0.4pt, 4pt), gap: 8pt, angle: 0deg, base: none, body) = _sized(body, (w, h) => {
  if w == 0pt or h == 0pt { return body }
  let g = gap.to-absolute()
  let (r0, r1) = (r.first().to-absolute(), r.last().to-absolute())
  let (ca, sa) = (calc.cos(angle), calc.sin(angle))
  let proj(x, y) = x / 1pt * ca + y / 1pt * sa
  let ps = ((0pt, 0pt), (w, 0pt), (0pt, h), (w, h)).map(p => proj(..p))
  let (lo, hi) = (calc.min(..ps), calc.max(..ps))
  let tile = box(width: w, height: h, fill: base, {
    for j in range(0, int(calc.ceil(h / g)) + 1) {
      for i in range(0, int(calc.ceil(w / g)) + 1) {
        let x = (i + if calc.odd(j) { 0.5 } else { 0 }) * g
        let y = j * g + g / 2
        let t = if hi > lo { calc.clamp((proj(x, y) - lo) / (hi - lo), 0, 1) } else { 0 }
        let rr = r0 + (r1 - r0) * t
        place(top + left, dx: x - rr, dy: y - rr, circle(radius: rr, fill: color))
      }
    }
  })
  text(fill: tiling(size: (w, h), tile), body)
})

// ── 1c · Imagen ──────────────────────────────────────────────

// Una foto dentro de las letras. `src`: bytes de la imagen (`read("foto.jpg", encoding: none)`) o cualquier
// contenido (`image("foto.jpg")`, que resuelve la ruta en el archivo que llama). `fit`: "cover" | "contain" | "stretch".
#let image-fill(src, fit: "cover", body) = _sized(body, (w, h) => {
  if w == 0pt or h == 0pt { return body }
  let pic = if type(src) == bytes { image(src, width: w, height: h, fit: fit) } else {
    let m = measure(src)
    // a su tamaño natural: una imagen sin ancho fijo se encogería al ancho de la caja
    let natural = box(width: m.width, height: m.height, src)
    let inner = if fit == "stretch" { scale(x: w / m.width * 100%, y: h / m.height * 100%, reflow: true, natural) } else {
      let k = if fit == "contain" { calc.min(w / m.width, h / m.height) } else { calc.max(w / m.width, h / m.height) }
      scale(k * 100%, reflow: true, natural)
    }
    box(width: w, height: h, clip: true, align(center + horizon, inner))
  }
  text(fill: tiling(size: (w, h), pic), body)
})

// ═════════════════════════════════════════════════════════════
// 2 · Copias
// ═════════════════════════════════════════════════════════════

// Primitiva: pasadas de tinta bajo el cuerpo, en orden (la última, encima de las demás); después, `head`.
// Una pasada es un diccionario (el vocabulario de las pasadas de `glitcher`, en longitudes de Typst):
//   color      relleno (auto = el del texto)          stroke     color del trazo | none
//   thickness  grosor del trazo (def. 0.04em)          fill       pinta el relleno (def.: sí, salvo que haya trazo)
//   opacity    ratio sobre relleno y trazo             dx, dy     desplazamiento
//   scale      ratio | (x:, y:)                        rotate     ángulo        origin  de scale y rotate (def. centro)
//   font       otra familia para esa copia (la doble tipografía de display-type: relleno en una, contorno en otra)
//   `head`: auto (el cuerpo), none (nada), un color o una función cuerpo → contenido
#let layers(passes, head: auto, body) = box({
  for p in passes {
    let op = p.at("opacity", default: 100%)
    let tint(c) = if op == 100% or type(c) != _color { c } else { c.transparentize(100% - op) }
    let st = p.at("stroke", default: none)
    let fill = if p.at("fill", default: st == none) { tint(p.at("color", default: auto)) } else { _clear }
    let copy = if st == none {
      if fill == auto { body } else { text(fill: fill, body) }
    } else {
      let s = (paint: tint(st), thickness: p.at("thickness", default: 0.04em), join: "round")
      if fill == auto { text(stroke: s, body) } else { text(fill: fill, stroke: s, body) }
    }
    let o = p.at("origin", default: center + horizon)
    let sc = p.at("scale", default: none)
    if sc != none {
      copy = if type(sc) == dictionary { scale(..sc, origin: o, reflow: false, copy) } else { scale(sc, origin: o, reflow: false, copy) }
    }
    let rot = p.at("rotate", default: none)
    if rot != none { copy = rotate(rot, origin: o, copy) }
    let face = p.at("font", default: none)
    if face != none { copy = text(font: face, copy) }
    place(center + horizon, dx: p.at("dx", default: 0pt), dy: p.at("dy", default: 0pt), copy)
  }
  _head(body, head)
})

// ── 2a · Registro ────────────────────────────────────────────

// Canales desplazados bajo el cuerpo. Con tres colores, el reparto clásico (izquierda, derecha, abajo);
// con otro número, en abanico alrededor del cuerpo. `opacity`: un ratio o uno por color (auto = 75 %, y 40 % el tercero de tres).
#let rgb-split(d: 0.06em, colors: (rgb("#ff2a3d"), rgb("#19e6ff"), rgb("#39ff88")), opacity: auto, body) = {
  let n = colors.len()
  let offs = if n == 3 { ((-d, 0pt), (d, 0pt), (0pt, d / 2)) } else {
    range(0, n).map(i => { let a = 180deg + 360deg * i / n; (d * calc.cos(a), d * calc.sin(a)) })
  }
  let ops = if opacity == auto { if n == 3 { (75%, 75%, 40%) } else { (75%,) * n } }
    else if type(opacity) == array { opacity } else { (opacity,) * n }
  layers(range(0, n).map(i => (color: colors.at(i), dx: offs.at(i).first(), dy: offs.at(i).last(), opacity: ops.at(i))), body)
}

#let aberration(grow: 6%, colors: (rgb("#ff2a3d"), rgb("#19e6ff")), opacity: 70%, body) = layers((
  (color: colors.first(), scale: 100% + grow, opacity: opacity),
  (color: colors.last(), scale: 100% - grow, opacity: opacity),
), body)

// ── 2c · Luz (antes que 2b: `shadow` la usa) ─────────────────

#let halo(color: rgb("#ff2a3d"), radius: 0.08em, n: 8, body) = layers(range(n, 0, step: -1).map(k => {
  let t = (n - k + 1) / n
  (color: color.transparentize(100% - 70% * t), stroke: color.transparentize(100% - 35% * t), fill: true, thickness: radius * k / n * 2)
}), body)

// Desenfoque suave: capas de trazo del mismo color que se acumulan hacia el borde (sin manchas).
// `sharp`: el cuerpo nítido encima. `color`: auto = el relleno del texto (de un gradiente, su color central).
#let blur(radius: 0.07em, n: 12, color: auto, sharp: false, body) = context {
  let c = if color == auto { _solid(text.fill, "blur") } else { color }
  let ink = c.transparentize(90%)
  layers(range(n, 0, step: -1).map(k => (color: ink, stroke: ink, fill: true, thickness: radius * 2 * k / n)),
    head: if sharp { auto } else { c.transparentize(60%) }, body)
}

// ── 2b · Volumen ─────────────────────────────────────────────

// Sombra paralela: una copia desplazada; `soft` (una longitud) la desenfoca.
#let shadow(dx: 0.06em, dy: 0.06em, color: rgb("#00000066"), soft: none, body) = if soft == none {
  layers(((color: color, dx: dx, dy: dy),), body)
} else {
  box({
    place(center + horizon, dx: dx, dy: dy, blur(radius: soft, color: color, body))
    body
  })
}

// Sombra larga en diagonal. `fade`: cuánto se desvanece hacia el final; `to`: color del final (extrusión degradada).
#let long-shadow(color: rgb("#ff2a3d"), n: 40, dx: 0.012em, dy: 0.012em, fade: 0%, to: none, head: auto, body) = layers(
  range(n, 0, step: -1).map(k => {
    let c = if to == none or n < 2 { color } else { let t = (k - 1) / (n - 1); _color.mix((color, 1 - t), (to, t)) }
    (color: c.transparentize(fade * k / n), dx: dx * k, dy: dy * k)
  }), head: head, body)

// Relieve (letterpress): luz arriba a la izquierda, sombra abajo a la derecha. Da el color del fondo al texto.
#let emboss(light: rgb("#ffffffcc"), shadow: rgb("#00000055"), d: 0.012em, body) = layers((
  (color: light, dx: -d, dy: -d),
  (color: shadow, dx: d, dy: d),
), body)

// ── 2d · Movimiento ──────────────────────────────────────────

// Copias hacia delante que se desvanecen (rastro).
// `both`: también hacia el otro lado (vibración si dx es pequeño y n grande; «rollo» con dy).
#let echo(color: rgb("#ff2a3d"), n: 5, dx: 0.12em, dy: 0em, both: false, head: auto, body) = layers(
  range(n, 0, step: -1).map(k => (color: color.transparentize(100% - 70% / k), dx: dx * k, dy: dy * k))
    + if both { range(n, 0, step: -1).map(k => (color: color.transparentize(100% - 70% / k), dx: -dx * k, dy: -dy * k)) } else { () },
  head: head, body)

// Estela: copias hacia atrás cuya opacidad cae en curva (no lineal).
#let trail(color: rgb("#ff2a3d"), n: 16, dx: 0.035em, dy: 0em, curve: 2, head: auto, body) = layers(
  range(n, 0, step: -1).map(k => (color: color.transparentize(100% - 80% * calc.pow(1 - k / (n + 1), curve)), dx: -dx * k, dy: -dy * k)),
  head: head, body)

// Racha: copias estiradas hacia atrás, cada una más larga y tenue (líneas de velocidad).
#let streak(color: rgb("#ff2a3d"), length: 3, n: 8, opacity: 14%, head: auto, body) = layers(
  range(n, 0, step: -1).map(k => (color: color, opacity: opacity, scale: (x: (1 + (length - 1) * k / n) * 100%), origin: right + horizon)),
  head: head, body)

// Ráfaga: copias que crecen desde el centro; `grow`: lo que crece cada una.
#let zoom-burst(color: rgb("#ff2a3d"), n: 10, grow: 4%, head: auto, body) = layers(
  range(n, 0, step: -1).map(k => (color: color.transparentize(100% - 60% / k), scale: 100% + grow * k)), head: head, body)

// ═════════════════════════════════════════════════════════════
// 3 · Contornos
// ═════════════════════════════════════════════════════════════

// Solo contorno, con un fantasma desplazado: colors = (contorno, fantasma).
#let ghost(colors: (rgb("#19e6ff"), rgb("#ff2bd6")), d: 0.07em, thickness: 2.5pt, body) = layers((
  (stroke: colors.last(), thickness: thickness, dx: d, dy: d / 2),
  (stroke: colors.first(), thickness: thickness),
), head: none, body)

// Contornos cruzados con núcleo relleno: colors = (izquierda, derecha).
#let neon-cross(colors: (rgb("#19e6ff"), rgb("#ff2bd6")), core: rgb("#101218"), thickness: 3pt, d: 0.04em, body) = layers((
  (stroke: colors.first(), thickness: thickness, dx: -d),
  (stroke: colors.last(), thickness: thickness, dx: d),
), head: core, body)

// Trazos concéntricos de grueso a fino; el último color es el relleno. Con (borde, relleno): pegatina.
#let concentric(colors: (rgb("#ff2a3d"), white, rgb("#19e6ff")), thickness: 0.18em, body) = {
  let n = colors.len()
  layers(colors.enumerate().map(((i, c)) => (color: c, stroke: c, fill: true, thickness: thickness * (n - i) / n)), head: none, body)
}

// Contornos en capas: uno por color, girados en abanico (`turn`: giro de las capas extremas) y encogidos (`shrink` por capa).
#let outlines(colors: (rgb("#8f2a22"), rgb("#201a16"), rgb("#d39b95")), turn: 7deg, shrink: 0%, thickness: 2.2pt, head: none, body) = {
  let n = colors.len()
  layers(colors.enumerate().map(((i, c)) => (
    stroke: c, thickness: thickness,
    rotate: turn * (i - (n - 1) / 2) * 2 / calc.max(n - 1, 1),
    scale: if shrink == 0% { none } else { 100% - shrink * i },
  )), head: head, body)
}

// ═════════════════════════════════════════════════════════════
// 4 · Recortes
// ═════════════════════════════════════════════════════════════

// franja [a, b] (fracciones del alto), recortada y movida dx (con margen `pad` a los lados)
#let _band(body, w, h, a, b, dx, pad) = place(top + left, dx: dx - pad, dy: h * a,
  box(width: w + 2 * pad, height: h * (b - a), clip: true, move(dx: pad, dy: -h * a, body)))

// columna [a, b] (fracciones del ancho), recortada y movida dy (con margen `pad` arriba y abajo)
#let _column(body, w, h, a, b, dy, pad) = place(top + left, dx: w * a, dy: dy - pad,
  box(width: w * (b - a), height: h + 2 * pad, clip: true, move(dx: -w * a, dy: pad, body)))

// ── 4a · Franjas ─────────────────────────────────────────────

// cuts = ((desde, hasta, desplazamiento), …). axis: "y" = franjas horizontales que se corren en x;
// "x" = columnas (desde/hasta en fracciones del ancho) que se corren en y.
#let slices(cuts, pad: 0.6em, axis: "y", body) = _sized(body, (w, h) => {
  let p = pad.to-absolute()
  let piece = if axis == "x" { _column } else { _band }
  for (a, b, d) in cuts { piece(body, w, h, a, b, d, p) }
})

// franjas (o columnas) con desplazamiento progresivo de `d` por pieza
#let staircase(n: 8, d: 0.05em, axis: "y", body) = slices(range(0, n).map(k => (k / n, (k + 1) / n, d * (k - n / 2))), axis: axis, body)

// Onda de seguimiento concentrada entre `from` y `to`.
// `chroma`: ((color, k), …): copias teñidas con la misma onda a k veces la amplitud (k negativo = al revés).
#let vhs(n: 60, from: 0.33, to: 0.77, amp: 0.1em, seed: 1, chroma: (), body) = {
  let (focus, width) = ((from + to) / 2, (to - from) / 2)
  let cuts(k) = range(0, n).map(i => {
    let y = (i + 0.5) / n
    let bell = calc.exp(-calc.pow((y - focus) / width, 2))
    (i / n, (i + 1) / n, amp * k * bell * calc.sin(i * 1.7) + 0.03em * (random(str(i), seed) - 0.5))
  })
  if chroma.len() == 0 { slices(cuts(1), pad: 1.2em, body) } else {
    box({
      for (c, k) in chroma { place(center + horizon, slices(cuts(k), pad: 1.2em, _ink(body, c.transparentize(30%)))) }
      slices(cuts(1), pad: 1.2em, body)
    })
  }
}

// por encima de `at` (fracción del alto), a la izquierda; por debajo, a la derecha, con una rendija `gap`
#let cut(dx: 0.15em, at: 0.5, gap: 0.04em, body) = _sized(body, (w, h) => {
  let p = dx.to-absolute()
  let g = gap.to-absolute()
  place(top + left, dx: -p, box(width: w + 2 * p, height: h * at, clip: true, move(dx: p, body)))
  place(top + left, dx: p, dy: h * at + g, box(width: w + 2 * p, height: h * (1 - at) - g, clip: true, move(dx: p, dy: -h * at - g, body)))
})

// Primitiva: el cuerpo, y encima la franja [from, to] de f(cuerpo) (f: contenido → contenido, del mismo tamaño).
// `fill`: fondo de la franja (tapa el cuerpo de debajo). `pad`: margen a los lados para lo que f saque de la caja.
// Ej.: band(from: 0.4, to: 0.6, fill: black, rgb-split)[odio] = el desdoblamiento solo en esa franja.
#let band(from: 0.4, to: 0.6, fill: none, pad: 0pt, f, body) = _sized(body, (w, h) => {
  let p = pad.to-absolute()
  body
  place(top + left, dx: -p, dy: h * from, box(width: w + 2 * p, height: h * (to - from), clip: true, fill: fill,
    move(dx: p, dy: -h * from, f(body))))
})

#let mirror-band(from: 0.4, to: 0.68, fill: rgb("#101218"), body) = band(from: from, to: to, fill: fill, b => scale(x: -100%, reflow: false, b), body)

#let invert-band(from: 0.38, to: 0.66, fill: black, ink: white, body) = band(from: from, to: to, fill: fill, b => text(fill: ink, b), body)

// una franja repetida con eco hacia la derecha
#let stutter(from: 0.3, to: 0.62, color: rgb("#19e6ff"), n: 5, dx: 0.26em, body) = band(from: from, to: to, pad: calc.abs(dx) * n,
  b => layers(range(1, n + 1).map(k => (color: color.transparentize(100% - 70% / k), dx: dx * k)), head: none, b), body)

// ── 4b · Estirar ─────────────────────────────────────────────

// una franja [from, to] se alarga k veces hacia la derecha (datamosh)
#let stretch(from: 0.42, to: 0.58, k: 3, body) = _sized(body, (w, h) => {
  body
  place(top + left, dy: h * from,
    scale(x: k * 100%, origin: left + horizon, reflow: false,
      box(width: w, height: h * (to - from), clip: true, move(dy: -h * from, body))))
})

// Arrastre de píxeles: la columna [from, to] (fracciones del ancho) se estira `length` (fracción del ancho) hacia la derecha.
#let smear(from: 0.45, to: 0.462, length: 0.55, body) = _sized(body, (w, h) => {
  body
  place(top + left, dx: w * from,
    scale(x: length / (to - from) * 100%, origin: left + top, reflow: false,
      box(width: w * (to - from), height: h, clip: true, move(dx: -w * from, body))))
})

// Goteo: columnas tomadas desde `from` (fracción del alto) hasta el pie de las letras, estiradas hacia abajo con la
// punta redonda. `color`: auto = la punta sale de la propia columna (el color del cuerpo, sea cual sea); o un color fijo.
#let drip(n: 16, longest: 0.7em, thickness: 0.045em, from: 0.9, color: auto, seed: 1, body) = _sized(body, (w, h) => {
  body
  let tw = thickness.to-absolute()
  let L = longest.to-absolute()
  let sh = h * (1 - from)
  for k in range(0, n) {
    let x = random("x" + str(k), seed) * (w - tw)
    let len = L * (0.25 + 0.75 * random("l" + str(k), seed))
    let col = box(width: tw, height: sh, clip: true, move(dx: -x, dy: -h * from, body))
    place(top + left, dx: x, dy: h * from, scale(y: len / sh * 100%, origin: top + left, reflow: false, col))
    let tip = if color == auto {
      box(width: tw, height: tw, radius: tw / 2, clip: true, scale(y: tw / sh * 100%, origin: top + left, reflow: false, col))
    } else { circle(radius: tw / 2, fill: color) }
    place(top + left, dx: x, dy: h + len - tw / 2, tip)
  }
})

// ── 4c · Celdas ──────────────────────────────────────────────

// Macrobloques: celdas de una rejilla sustituidas por otro trozo del cuerpo, desplazado (compresión rota).
#let macroblocks(cols: 12, rows: 3, odds: 0.22, shift: 2, fill: none, seed: 1, body) = _sized(body, (w, h) => {
  body
  let cw = w / cols
  let ch = h / rows
  for i in range(0, cols) {
    for j in range(0, rows) {
      if random(str(i) + "," + str(j), seed) < odds {
        let sx = int(calc.round((random("sx" + str(i * 7 + j), seed) - 0.5) * 2 * shift))
        let sy = int(calc.round((random("sy" + str(i * 7 + j), seed) - 0.5) * 2 * (shift / 2)))
        place(top + left, dx: cw * i, dy: ch * j,
          box(width: cw, height: ch, clip: true, fill: fill, move(dx: -cw * i + cw * sx, dy: -ch * j + ch * sy, body)))
      }
    }
  }
})

// ═════════════════════════════════════════════════════════════
// 5 · Superposiciones (pintan sobre la caja del cuerpo, también entre letras)
// ═════════════════════════════════════════════════════════════

// puntos y rayitas sobre la banda [from, to]
#let noise(n: 220, colors: (white, rgb("#ff2a3d"), rgb("#19e6ff"), black), from: 0.3, to: 0.7, seed: 1, body) = _sized(body, (w, h) => {
  body
  for k in range(0, n) {
    let x = random("x" + str(k), seed) * w
    let y = (from + random("y" + str(k), seed) * (to - from)) * h
    let rw = 0.05em + random("w" + str(k), seed) * 0.28em
    place(top + left, dx: x, dy: y, rect(width: rw, height: 0.05em, fill: colors.at(calc.rem(k, colors.len()))))
  }
})

// rectángulos de color que muerden el texto; `size` multiplica su tamaño
#let blocks(n: 30, colors: (rgb("#ff2a3d"), rgb("#19e6ff"), white, rgb("#ff2bd6")), size: 1, seed: 1, body) = _sized(body, (w, h) => {
  body
  for k in range(0, n) {
    let x = random("x" + str(k), seed) * w * 0.92
    let y = random("y" + str(k), seed) * h * 0.86
    let bw = (0.025 + random("w" + str(k), seed) * 0.17) * w * size
    let bh = (0.02 + random("h" + str(k), seed) * 0.07) * h * size
    place(top + left, dx: x, dy: y, rect(width: bw, height: bh, fill: colors.at(calc.rem(k, colors.len())).transparentize(15%)))
  }
})

// Líneas de barrido sobre toda la caja: `color` tiene que ser el del fondo. Sobre fondo liso,
// `paint(stripes(…))` da lo mismo recortado a las letras.
#let scanlines(color: rgb("#101218"), period: 6pt, thickness: 2.4pt, body) = _sized(body, (w, h) => {
  body
  place(top + left, rect(width: w, height: h, fill: tiling(size: (period, period),
    place(top, rect(width: period, height: thickness, fill: color.transparentize(15%))))))
})

// ═════════════════════════════════════════════════════════════
// 6 · Geometría
// ═════════════════════════════════════════════════════════════

// Copias del cuerpo giradas alrededor de un pivote: abanico (un arco), rueda (la vuelta entera) o caleidoscopio
// (`mirror`). El pivote queda a `gap` a la izquierda del cuerpo, centrado en vertical, así que las copias no se
// pisan en el centro y el hueco es explícito. La caja se ajusta a lo que ocupan las copias.
//   gap       distancia del pivote al cuerpo; auto = la mínima para que las copias vecinas no se pisen
//   from, to  ángulo de la primera y de la última copia; si abarcan 360° o más, la última no repite la primera
//   fade      lo que se apaga la primera copia (la última queda a plena tinta)
//   color     auto = el del texto · un color · una lista (se reparte cíclicamente entre las copias)
//   mirror    una de cada dos copias va reflejada sobre su eje (simetría de caleidoscopio)
#let radial(n: 12, from: 0deg, to: 360deg, gap: auto, fade: 0%, color: auto, mirror: false, body) = context {
  let closed = calc.abs(to - from) >= 360deg
  let step = if n < 2 { 0deg } else if closed { (to - from) / n } else { (to - from) / (n - 1) }
  // gap: auto = el radio mínimo en el que dos copias vecinas no se tocan por dentro
  let g = if gap != auto { gap.to-absolute() } else if step == 0deg { 0pt } else { 1.0 * measure(body).height / calc.abs(step.rad()) }
  let c = box(h(g) + body)
  let m = measure(c)
  let w = m.width
  let hh = m.height
  let base = if color == auto { _solid(text.fill, "radial") } else { color }
  let pick(k) = if type(base) == array { base.at(calc.rem(k, base.len())) } else { base }
  // extensión de las copias respecto al pivote (esquinas del cuerpo, giradas en sentido horario, como `rotate`)
  let xs = ()
  let ys = ()
  for k in range(0, n) {
    let a = from + step * k
    for (x, y) in ((0pt, -hh / 2), (0pt, hh / 2), (w, -hh / 2), (w, hh / 2)) {
      xs.push(x * calc.cos(a) - y * calc.sin(a))
      ys.push(x * calc.sin(a) + y * calc.cos(a))
    }
  }
  let x0 = calc.min(..xs)
  let y0 = calc.min(..ys)
  box(width: calc.max(..xs) - x0, height: calc.max(..ys) - y0, {
    for k in range(0, n) {
      let a = from + step * k
      let t = if n < 2 { 0% } else { fade * (n - 1 - k) / (n - 1) }
      let ink = pick(k)
      let ink = if type(ink) == _color { ink.transparentize(t) } else { ink }
      let copy = text(fill: ink, c)
      let copy = if mirror and calc.odd(k) { scale(y: -100%, origin: left + horizon, copy) } else { copy }
      place(top + left, dx: -x0, dy: -y0 - hh / 2, rotate(a, origin: left + horizon, copy))
    }
  })
}

// Reflejo: copia invertida que se desvanece hasta `fill`. `ax` inclina el bloque (con -28deg: el «suelo», un plano
// inclinado); `k`: cuánto del alto se refleja.
#let reflect(color: auto, ax: 0deg, k: 100%, fill: white, body) = context {
  let c = if color == auto { _solid(text.fill, "reflect") } else { color }
  stack(dir: ttb, spacing: 0pt,
    skew(ax: ax, text(fill: c, body)),
    scale(y: -k, origin: top + left, reflow: true, skew(ax: -ax, text(fill: gradient.linear(c.transparentize(30%), fill, angle: 90deg), body))))
}

// ═════════════════════════════════════════════════════════════
// 7 · Letras
// ═════════════════════════════════════════════════════════════

// ── 7a · Trayectoria ─────────────────────────────────────────

// cada letra se descuelga; algunas se duplican en `color`
#let jitter(amp: 0.18em, color: rgb("#ff2a3d"), seed: 1, body) = _spelled(_glyphs(body), (i, g) => {
  let dy = amp * (random("j" + str(i), seed) - 0.5) * 2
  box({
    if random("g" + str(i), seed) > 0.55 { place(dx: 0.07em, dy: -dy * 0.6, text(fill: color, g.c)) }
    move(dy: dy, g.c)
  })
})

// Ola: baseline en seno por letra; con `tangent` cada letra gira para seguir la curva (derivada real).
// `amp`: longitud. `swell`: 0 = amplitud constante; 1 = campana (más en el centro).
#let wave(amp: 0.25em, freq: 0.6, tangent: true, swell: 0, body) = context {
  if type(amp) != length { panic("wave: amp es una longitud (p. ej. 0.25em), no " + repr(amp)) }
  let a0 = amp.to-absolute() / text.size
  let gs = _glyphs(body)
  let n = calc.max(gs.len() - 1, 1)
  _spelled(gs, (i, g) => {
    let u = i / n
    let a = a0 * (1 - swell + swell * calc.exp(-calc.pow((u - 0.5) * 2.4, 2)))
    let ang = if tangent { calc.atan(a * freq * calc.cos(i * freq * 1rad) / 0.55) } else { 0deg }
    box(baseline: calc.sin(i * freq * 1rad) * a * 1em, rotate(-ang, g.c))
  })
}

// Texto en círculo, letra a letra con su ancho real. `arc: auto` = el texto ocupa lo que mide;
// con un ángulo (360deg = anillo completo) las letras se reparten por todo el arco.
#let on-circle(radius: 3em, start: -90deg, arc: auto, end-radius: auto, shrink: 0%, body) = context {
  let r = radius.to-absolute()
  let r2 = if end-radius == auto { r } else { end-radius.to-absolute() }
  assert(end-radius == auto or arc != auto, message: "on-circle: `end-radius` (espiral) necesita `arc:` (p. ej. 500deg)")
  let gs = _glyphs(body)
  let ws = gs.map(g => measure(g.c).width)
  let total = ws.sum(default: 0pt)
  let angs = if arc == auto {
    let a0 = start - (total / r * 1rad) / 2
    range(0, ws.len()).map(i => a0 + ((ws.slice(0, i).sum(default: 0pt) + ws.at(i) / 2) / r) * 1rad)
  } else {
    let n = gs.len()
    range(0, n).map(i => start - arc / 2 + arc * i / calc.max(n - 1, 1))
  }
  let top = calc.max(r, r2)
  let last = calc.max(gs.len() - 1, 1)
  box(width: 2 * top + 1em, height: 2 * top + 1em, {
    for (i, (g, a)) in gs.zip(angs).enumerate() {
      let u = i / last
      let ri = r + (r2 - r) * u
      let piece = if shrink == 0% { g.c } else { scale(100% - shrink * u, g.c) }
      place(center + horizon, dx: ri * calc.cos(a), dy: ri * calc.sin(a), rotate(a + 90deg, piece))
    }
  })
}

// ── 7b · Rampas ──────────────────────────────────────────────

#let _ramp-defaults = (tracking: (-0.04em, 0.3em), size: (1, 2), weight: (200, 800), fill: (none, none))

#let _curve(curve, u) = if curve == "linear" { u } else if curve == "bell" { calc.exp(-calc.pow((u - 0.5) * 3.4, 2)) } else { curve(u) }

// Un parámetro tipográfico que cambia a lo largo del cuerpo, letra a letra.
//   prop   "tracking" (longitudes: espacio tras cada letra) · "size" (factores: 1 = el tamaño del contexto)
//          "weight" (100–900: pide una familia con esos pesos) · "fill" (dos colores)
//   curve  "linear" | "bell" (campana: el máximo en el centro, la lupa) | una función u ∈ [0, 1] → t
#let ramp(prop, from: auto, to: auto, curve: "linear", body) = {
  if prop not in _ramp-defaults { panic("ramp: prop es \"tracking\", \"size\", \"weight\" o \"fill\", no " + repr(prop)) }
  let a = if from == auto { _ramp-defaults.at(prop).first() } else { from }
  let b = if to == auto { _ramp-defaults.at(prop).last() } else { to }
  if prop == "fill" and (a == none or b == none) { panic("ramp: \"fill\" pide from: y to: (dos colores)") }
  let gs = _glyphs(body)
  let n = calc.max(gs.len() - 1, 1)
  for (i, g) in gs.enumerate() {
    let t = _curve(curve, i / n)
    if prop == "tracking" { g.c; if i < gs.len() - 1 { h(a + (b - a) * t) } }
    else if prop == "size" { text(size: 1em * (a + (b - a) * t), g.c) }
    else if prop == "weight" { text(weight: int(calc.round(a + (b - a) * t)), g.c) }
    else { text(fill: _color.mix((a, 1 - t), (b, t)), g.c) }
  }
}

// el espaciado cambia a lo largo de la frase (= ramp("tracking", …))
#let tracking-ramp(from: -0.04em, to: 0.3em, body) = ramp("tracking", from: from, to: to, body)

// Danza: giro, tamaño y baseline propios por letra (con semilla) y un acento cada `every` letras.
// `phase`: en qué letra cae el primer acento (auto = depende de la semilla).
#let dance(tilt: 9deg, grow: 0.25, bounce: 0.1em, accent: none, every: 5, phase: auto, seed: 1, body) = {
  let ph = if phase == auto { calc.rem(seed, every) } else { calc.rem(phase, every) }
  _spelled(_glyphs(body), (i, g) => {
    let r(k) = (random(k + str(i), seed) - 0.5) * 2
    let hit = accent != none and calc.rem(i, every) == ph
    let t = if hit { text(size: 1em * (1 + grow * r("s")), fill: accent, g.c) } else { text(size: 1em * (1 + grow * r("s")), g.c) }
    box(baseline: bounce * r("b"), rotate(tilt * r("t"), t))
  })
}

// ── 7c · Cajas ───────────────────────────────────────────────

// Una caja de color por letra (fichas, recortes, rescate). `fills`/`inks` se reparten en ciclo (inks: auto = la tinta
// del texto). `odds`: probabilidad de que una letra lleve caja. `square`: cajas iguales de 1.1em. `fonts`: una fuente
// por letra, al azar. `tilt`/`grow`: giro y cambio de tamaño al azar. `caps`: en mayúsculas.
#let tiles(fills: (rgb("#ff2a3d"), rgb("#19e6ff"), rgb("#ff2bd6"), rgb("#39ff88")), inks: auto, odds: 1, square: false,
  fonts: (), tilt: 0deg, grow: 0, caps: false, radius: 0.08em, stroke: none, gap: 0.04em, seed: 1, body) = {
  _glyphs(body).enumerate().map(((i, g)) => if g.s == " " { h(0.3em) } else {
    let r(k) = random(k + str(i), seed)
    let on = odds >= 1 or r("o") < odds
    let c = if caps { upper(g.c) } else { g.c }
    if fonts.len() > 0 { c = text(font: fonts.at(int(r("f") * fonts.len())), c) }
    if grow != 0 { c = text(size: 1em * (1 + grow * (r("s") - 0.5) * 2), c) }
    if on and inks != auto { c = text(fill: inks.at(calc.rem(i, inks.len())), c) }
    if tilt != 0deg { c = rotate(tilt * (r("t") - 0.5) * 2, c) }
    let f = if on { fills.at(calc.rem(i, fills.len())) } else { none }
    let s = if on { stroke } else { none }
    if square { box(width: 1.1em, height: 1.1em, fill: f, stroke: s, radius: radius, align(center + horizon, c)) }
    else { box(inset: (x: 0.08em), outset: (y: 0.08em), fill: f, stroke: s, radius: radius, c) }
  }).join(h(gap))
}

// ── 7d · Palabras ────────────────────────────────────────────

// Barras sobre las palabras indicadas (sin signos; da igual mayúscula o minúscula); `partial` deja ver la primera letra.
#let redact(words: (), color: black, partial: false, body) = {
  let ws = _norm-words(words)
  if ws.len() == 0 { return body }
  show _words-regex(ws): it => {
    let cs = it.text.clusters()
    if partial and cs.len() > 2 {
      cs.first()
      box(fill: color, outset: (y: 0.08em), radius: 0.04em, hide(cs.slice(1).join()))
    } else { box(fill: color, outset: (y: 0.08em), radius: 0.04em, hide(it)) }
  }
  body
}

// la mancha de rotulador bajo un trozo de texto
#let _mark(it, color, height, drop, tilt, ext) = context {
  let m = measure(it)
  box({
    place(bottom + left, dx: -ext, dy: drop, rotate(tilt, rect(width: m.width + 2 * ext, height: height, fill: color, radius: 0.12em)))
    it
  })
}

// Rotulador detrás de las palabras indicadas (words: none = todo el cuerpo, en un trazo). `height`: alto de la mancha
// desde `drop` bajo la línea base; `tilt`: inclinación; `ext`: lo que sobresale a los lados.
#let marker(words: none, color: rgb("#ffe14d"), height: 0.62em, drop: 0.12em, tilt: -1.2deg, ext: 0.1em, body) = {
  let mk(it) = _mark(it, color, height, drop, tilt, ext)
  if words == none { return mk(body) }
  let ws = _norm-words(words)
  if ws.len() == 0 { return body }
  show _words-regex(ws): mk
  body
}

// Corrupción: algunas letras caen a bloques y símbolos (determinista por posición). `odds`: fracción afectada.
// Las palabras dadas en otro color, sin caja (la palabra clave de display-type `keyword`).
#let recolor(words: (), color: rgb("#ff2a3d"), body) = {
  let ws = _norm-words(words)
  if ws.len() == 0 { body } else {
    show _words-regex(ws): it => text(fill: color, it)
    body
  }
}

#let corrupt(color: rgb("#ff2a3d"), odds: 0.28, seed: 1, body) = {
  let junk = ("█", "▓", "▒", "░", "▚", "▞", "#", "/", "§")
  for (i, g) in _glyphs(body).enumerate() {
    if g.s != " " and random("c" + str(i), seed) < odds {
      text(font: "DejaVu Sans Mono", size: 0.9em, fill: color, junk.at(calc.rem(i * 3, junk.len())))
    } else { g.c }
  }
}

// ═════════════════════════════════════════════════════════════
// 8 · Recetas
// ═════════════════════════════════════════════════════════════

// El texto se deshace en puntos hacia la derecha (trama de puntos + copia con degradado).
#let dissolve(color: white, dot: 4.4pt, cell: 7pt, from: 35%, body) = box({
  text(fill: tiling(size: (cell, cell), place(center + horizon, rect(width: dot, height: dot, fill: color))), body)
  place(top + left, text(fill: gradient.linear((color, 0%), (color, from), (color.transparentize(100%), 100%)), body))
})

/// Fósforos de monitor antiguo: (tinta, fondo).
#let phosphors = (
  green: (rgb("#39ff88"), rgb("#04120a")),
  amber: (rgb("#ffb000"), rgb("#140d00")),
  white: (rgb("#e8f0ff"), rgb("#080a0e")),
  blue: (rgb("#6fb7ff"), rgb("#030a16")),
  ice: (rgb("#8ffff2"), rgb("#02100f")),
  red: (rgb("#ff4a3a"), rgb("#140403")),
)

// Monitor antiguo: halo y líneas de barrido. `phosphor` = una clave de `phosphors` o un color. Sin líneas: neón.
#let crt(phosphor: "green", glow: 0.04em, lines: true, body) = {
  let c = if type(phosphor) == str { phosphors.at(phosphor).first() } else { phosphor }
  let faces = layers(range(1, 6).map(k => (
    color: c.transparentize(100% - 10% * (6 - k)), stroke: c.transparentize(88%), fill: true, thickness: glow * k * 2,
  )), head: c.lighten(30%), body)
  if lines { scanlines(color: rgb("#000000"), period: 5pt, thickness: 2pt, faces) } else { faces }
}
