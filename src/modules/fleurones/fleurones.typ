// ─────────────────────────────────────────────────────────────
//  fleurones.typ — orlas, bandas y mallas con IM FELL FLOWERS 1 y 2
//
//  Motor de ornamentos de la maqueta de Magnalia Dei
//  (~/Proyectos/Magnalia/typst/ornamentos.typ), traído al paquete: cada
//  glifo de flores se mete en una caja EXACTA (su tinta, no su línea de
//  texto) y las cajas se encadenan en bandas, marcos y mallas sin
//  costuras. Nada de glifos sueltos ni `repeat` con clip.
//
//  Namespace (`fleurones.banda`, `fleurones.marco`…), como `formas`. No
//  se llama `ornamentos` para no confundirlo con otros nombres del repo.
//
//  Las medidas de cada glifo (avance, ymin, ymax en 1/1000 em) salen de
//  assets/fleurones.json, que genera scripts/measure-fleurones.py desde
//  Fonts/IM_Fell_Flowers/. Sin color fijo: todo recibe el suyo.
//
//  Licencia de las fuentes (Fonts/IM_Fell_Flowers/LICENCIA.txt): toda
//  publicación que las use lleva la nota de `credito` y se le avisa al
//  diseñador dónde se usaron. El paquete NO la estampa en las piezas:
//  dónde va depende del medio (página de créditos de un libro, pie de
//  foto en redes, última diapositiva de un deck…).
// ─────────────────────────────────────────────────────────────

// La nota que pide la licencia, tal cual.
#let credit = "The Fell Types are digitally reproduced by Igino Marini. www.iginomarini.com"

// Las dos familias de flores salen del registro de tipografía, no de un texto
// fijo: así la dependencia de fleurones con typography es una arista del grafo.
#import "/src/modules/typography/font-tokens.typ": tokens as _font-tokens, family as _family
#let f1 = _font-tokens.at("im-fell-flowers-1").family
#let f2 = _font-tokens.at("im-fell-flowers-2").family

#let metrics = json("assets/fleurones.json")
#let _met(f, c) = metrics.at(f).at(c)

// Avance total y alto de tinta (ymin, ymax) de una secuencia de glifos.
#let _gauge(f, cs) = {
  let ms = cs.clusters().map(c => _met(f, c))
  (
    ms.map(m => m.at(0)).sum(),
    ms.map(m => m.at(1)).fold(ms.first().at(1), calc.min),
    ms.map(m => m.at(2)).fold(ms.first().at(2), calc.max),
  )
}

// Glifo ajustado a su caja de tinta.
#let gl(f, c, s, color) = text(font: f, size: s, fill: color, top-edge: "bounds", bottom-edge: "bounds")[#c]

// Glifo (o secuencia) forzado a una caja exacta w × h.
#let glyph-box(f, cs, w, h, color) = {
  let (adv, lo, hi) = _gauge(f, cs)
  let s = h / ((hi - lo) / 1000)
  let wnat = s * adv / 1000
  box(width: w, height: h, clip: false, place(top + left, scale(
    x: (w / wnat) * 100%, origin: top + left, reflow: false,
    gl(f, cs, s, color),
  )))
}

// Banda continua: repite `cs` hasta cubrir exactamente `largo`. Con
// `hueco`, deja ese aire entre motivo y motivo (y el largo sigue exacto).
#let glyph-band(f, cs, length, height, color, gap: 0pt) = {
  let (adv, lo, hi) = _gauge(f, cs)
  let u = height * adv / (hi - lo)
  let n = calc.max(1, int(calc.round((length + gap) / (u + gap))))
  let w = (length - (n - 1) * gap) / n
  box(width: length, height: height, stack(dir: ltr, spacing: gap, ..range(n).map(_ => glyph-box(f, cs, w, height, color))))
}

// Malla a toda superficie (rejilla de módulos).
#let diaper(f, cs, width, height, module-size, color) = {
  let rows = calc.max(1, int(calc.round(height / module-size)))
  let h = height / rows
  box(width: width, height: height, clip: true, stack(dir: ttb, ..range(rows).map(_ => glyph-band(f, cs, width, h, color))))
}

// Marco de orla: bandas en los 4 lados + esquinas cuadradas.
#let glyph-frame(width, height, thickness, f, cs, fe, ce, color, gap: 0pt) = box(width: width, height: height, {
  let lh = width - 2 * thickness
  let lv = height - 2 * thickness
  let b(length) = glyph-band(f, cs, length, thickness, color, gap: gap)
  place(top + left, dx: thickness, b(lh))
  place(bottom + left, dx: thickness, rotate(180deg, b(lh)))
  place(top + left, dy: thickness, box(width: thickness, height: lv, place(center + horizon,
    rotate(-90deg, reflow: true, b(lv)))))
  place(top + right, dy: thickness, box(width: thickness, height: lv, place(center + horizon,
    rotate(90deg, reflow: true, b(lv)))))
  for (al, g) in ((top + left, 0deg), (top + right, 90deg), (bottom + right, 180deg), (bottom + left, 270deg)) {
    place(al, rotate(g, glyph-box(fe, ce, thickness, thickness, color)))
  }
})

// Rectángulo de filete doble (hierro en seco): `oscuro` afuera, `claro` adentro.
#let rules(w, h, dark, light, sep: 2.2pt) = box(width: w, height: h, {
  place(rect(width: w, height: h, stroke: 0.9pt + dark))
  place(dx: sep, dy: sep, rect(width: w - 2 * sep, height: h - 2 * sep, stroke: 0.45pt + light))
})

// Ancho natural de `cs` a un alto de tinta `h` (sin estirar la caja).
#let natural-width(f, cs, h) = {
  let (adv, lo, hi) = _gauge(f, cs)
  h * adv / (hi - lo)
}

// Banda que alterna el motivo derecho y girado 180°: con un glifo
// asimétrico arma la guarda de ida y vuelta de las orlas de imprenta.
// (En FLOWERS 2 cada minúscula ya es su mayúscula girada: "Aa" en una
// banda común da lo mismo.)
#let alternate(f, c, length, height, color, gap: 0pt) = {
  let u = natural-width(f, c, height)
  let n = calc.max(1, int(calc.round((length + gap) / (u + gap))))
  let w = (length - (n - 1) * gap) / n
  box(width: length, height: height, stack(dir: ltr, spacing: gap, ..range(n).map(i => {
    let g = glyph-box(f, c, w, height, color)
    if calc.odd(i) { rotate(180deg, g) } else { g }
  })))
}

// Roseta en espejo: el glifo en un cuadrante, reflejado en los otros
// tres (los ejes de reflexión se cruzan en el centro).
#let mirror4(f, c, side, color) = {
  let q = glyph-box(f, c, side / 2, side / 2, color)
  let fx(b) = scale(x: -100%, b)
  let fy(b) = scale(y: -100%, b)
  box(width: side, height: side, grid(columns: 2, rows: 2, fy(q), fy(fx(q)), q, fx(q)))
}

// Roseta por giro: el glifo cuatro veces, girando 90° alrededor del
// centro (molinete).
#let rotate4(f, c, side, color) = {
  let q = glyph-box(f, c, side / 2, side / 2, color)
  box(width: side, height: side, grid(
    columns: 2, rows: 2,
    q, rotate(90deg, q),
    rotate(270deg, q), rotate(180deg, q),
  ))
}

// ═════════════════════════════════════════════════════════════
//  PRESETS — cada glifo en el uso que le sienta
//
//  No todo fleurón sirve para todo: un motivo con «arriba» (crestería,
//  lises, copas) se ve mal de costado en un marco; uno denso y sin
//  dirección (celosía, trenza) sí aguanta los cuatro lados. Las tablas
//  que siguen fijan glifo, esquina, grosor y aire de cada uso, elegidos
//  a ojo sobre la hoja de pruebas (docs/fleurones/galeria.pdf). Las
//  medidas están pensadas para lienzos de ~1080 px de lado.
// ═════════════════════════════════════════════════════════════

// ── Marcos: cadenas que aguantan los cuatro lados ──
// motivo y esquina son (fuente, glifos); `hueco` es el aire entre
// motivos para los sueltos (crucetas, margaritas).
#let chains = (
  // las cinco de Magnalia
  ogees: (motif: (f1, "RS"), corner: (f1, "U"), thickness: 50pt),
  cartouches: (motif: (f1, "IJ"), corner: (f1, "U"), thickness: 46pt),
  foliage: (motif: (f2, "N"), corner: (f1, "U"), thickness: 42pt),
  flowers: (motif: (f2, "D"), corner: (f1, "b"), thickness: 32pt),
  links: (motif: (f2, "U"), corner: (f1, "b"), thickness: 22pt),
  // densas, de imprenta (FLOWERS 1)
  lattice: (motif: (f1, "C"), corner: (f1, "U"), thickness: 40pt),
  braid: (motif: (f1, "B"), corner: (f1, "b"), thickness: 40pt),
  damask: (motif: (f1, "L"), corner: (f1, "W"), thickness: 36pt),
  embroidery: (motif: (f1, "E"), corner: (f1, "G"), thickness: 36pt),
  rings: (motif: (f1, "P"), corner: (f1, "P"), thickness: 36pt),
  // aireadas (FLOWERS 1)
  fleurs-de-lis: (motif: (f1, "AD"), corner: (f1, "U"), thickness: 46pt),
  tendrils: (motif: (f1, "KM"), corner: (f1, "U"), thickness: 38pt),
  lace: (motif: (f1, "OQ"), corner: (f1, "U"), thickness: 36pt),
  // de trazo grueso (FLOWERS 2)
  hearts: (motif: (f2, "S"), corner: (f2, "C"), thickness: 30pt),
  waves: (motif: (f2, "V"), corner: (f1, "b"), thickness: 28pt),
  spirals: (motif: (f2, "B"), corner: (f2, "O"), thickness: 30pt),
  chain-stitch: (motif: (f2, "I"), corner: (f2, "O"), thickness: 34pt),
  // sueltas
  crosslets: (motif: (f2, "C"), corner: (f2, "C"), thickness: 22pt, gap: 10pt),
  daisies: (motif: (f2, "O"), corner: (f2, "O"), thickness: 26pt, gap: 10pt),
  rosettes: (motif: (f2, "P"), corner: (f2, "C"), thickness: 24pt, gap: 8pt),
)

// Marco con una cadena de la tabla. Con otro `grosor`, el aire entre
// motivos se escala en proporción.
#let border(name, width, height, color, thickness: auto) = {
  let c = chains.at(name)
  let g = if thickness == auto { c.thickness } else { thickness }
  let gap = c.at("gap", default: 0pt) * (g / c.thickness)
  let ((f, cs), (fe, ce)) = (c.motif, c.corner)
  glyph-frame(width, height, g, f, cs, fe, ce, color, gap: gap)
}

// ── Guardas: bandas con arriba y abajo, solo en horizontal ──
// Para cabeceras, pies y separadores; de costado se ven caídas.
#let bands = (
  garland: (motif: (f2, "D"), height: 30pt),
  scrolls: (motif: (f2, "G"), height: 30pt, gap: 12pt),
  leaves: (motif: (f2, "A"), height: 30pt, gap: 5pt),
  leaf-litter: (motif: (f2, "Aa"), height: 46pt, gap: 6pt),
  cresting: (motif: (f2, "W"), height: 26pt),
  fleurs-de-lis: (motif: (f2, "Q"), height: 26pt, gap: 10pt),
  cups: (motif: (f2, "R"), height: 26pt, gap: 8pt),
  palmettes: (motif: (f2, "Y"), height: 30pt),
  foliage: (motif: (f2, "N"), height: 34pt),
  acanthus: (motif: (f2, "E"), height: 34pt),
  ovals: (motif: (f2, "Z"), height: 20pt),
  sway: (motif: (f2, "Dd"), height: 44pt),
  tendrils: (motif: (f1, "KM"), height: 24pt),
  lace: (motif: (f1, "OQ"), height: 22pt),
)

#let band(name, length, color, height: auto) = {
  let g = bands.at(name)
  let a = if height == auto { g.height } else { height }
  let (f, cs) = g.motif
  glyph-band(f, cs, length, a, color, gap: g.at("gap", default: 0pt) * (a / g.height))
}
#let _band = band

// ── Viñetas: glifos sueltos ──
// Las primeras son de un golpe (marcan, separan, cierran); las
// apaisadas sirven solas como cabecera o pie de un bloque.
#let ornaments = (
  cross: (f2, "C"),
  flower: (f2, "O"),
  rose: (f2, "P"),
  fleur-de-lis: (f2, "Q"),
  cup: (f2, "R"),
  sprig: (f2, "X"),
  palmette: (f2, "Y"),
  leaf: (f2, "A"),
  pinwheel: (f2, "J"),
  hand: (f2, "1"),
  hand-left: (f2, "2"),
  // apaisadas
  acanthus: (f2, "E"),
  candelabrum: (f2, "H"),
  clasp: (f2, "I"),
  trefoil: (f2, "G"),
  garland: (f2, "D"),
  foliage: (f2, "N"),
  crest: (f2, "W"),
)

// Viñeta a su proporción natural, de alto `alto`.
#let ornament(name, height, color) = {
  let (f, c) = ornaments.at(name)
  glyph-box(f, c, natural-width(f, c, height), height, color)
}
#let _ornament = ornament // las composiciones reciben `vineta:` como parámetro

// ── Rosetas: un glifo multiplicado alrededor de un centro ──
#let _rosettes = (
  medallion: ("mirror", f1, "Q"),
  fleurs-de-lis: ("mirror", f1, "A"),
  ogival: ("rotate", f1, "R"),
  star: ("rotate", f1, "K"),
  leaves: ("rotate", f2, "A"),
  hearts: ("mirror", f2, "S"),
  vanes: ("rotate", f2, "J"),
  lilies: ("mirror", f2, "Q"),
)
#let rosettes = ("pinwheel",) + _rosettes.keys()

// Roseta. «molinete» son los cuatro molinetes de F2 en cruz.
#let rosette(side, color, kind: "pinwheel") = {
  if kind == "pinwheel" {
    return box(width: side, height: side, grid(
      columns: 2,
      glyph-box(f2, "J", side / 2, side / 2, color), glyph-box(f2, "K", side / 2, side / 2, color),
      glyph-box(f2, "L", side / 2, side / 2, color), glyph-box(f2, "M", side / 2, side / 2, color),
    ))
  }
  let (mode, f, c) = _rosettes.at(kind)
  if mode == "mirror" { mirror4(f, c, side, color) } else { rotate4(f, c, side, color) }
}

// Medallón: F1 «Q» espejado en cuatro cuadrantes.
#let medallion(side, color) = rosette(side, color, kind: "medallion")

// ── Composiciones ──

// Separador: filete — viñeta — filete. `linea` es el color del filete.
#let separator(width, color, ornament: "cross", rule: auto, height: 18pt, thickness: 1pt) = box(width: width, grid(
  columns: (1fr, auto, 1fr), align: horizon, column-gutter: height * 0.6,
  line(length: 100%, stroke: thickness + if rule == auto { color } else { rule }),
  _ornament(ornament, height, color),
  line(length: 100%, stroke: thickness + if rule == auto { color } else { rule }),
))

// Asterismo: tres viñetas en triángulo (⁂), el corte de sección clásico.
#let asterism(height, color, ornament: "cross") = {
  let v = _ornament(ornament, height / 2, color)
  box(stack(dir: ttb, spacing: height * 0.06, align(center, v), stack(dir: ltr, spacing: height * 0.12, v, v)))
}

// Remate (cul-de-lampe): viñetas en triángulo invertido que cierran un
// texto. `filas` cuenta las viñetas de cada fila, de arriba abajo.
#let tailpiece(height, color, ornament: "cross", rows: (3, 2, 1)) = {
  let h = height / rows.len()
  let v = _ornament(ornament, h * 0.8, color)
  box(stack(dir: ttb, spacing: h * 0.2, ..rows.map(n => align(center, stack(dir: ltr, spacing: h * 0.25, ..(v,) * n)))))
}

// Cabecera: una guarda entre dos filetes, a todo el ancho.
#let headpiece(width, color, band: "garland", rule: auto, height: auto) = {
  let l = if rule == auto { color } else { rule }
  stack(
    dir: ttb, spacing: 5pt,
    line(length: width, stroke: 1.3pt + l),
    _band(band, width, color, height: height),
    line(length: width, stroke: 0.6pt + l),
  )
}
// Tira: una cadena entre filetes, pensada para UN borde. El lado
// «exterior» (hacia el borde de la imagen) es el de arriba.
#let strip(length, chain, color, dark, light) = {
  let c = chains.at(chain)
  let ((fa, ga), T) = (c.motif, c.thickness)
  stack(
    dir: ttb,
    line(length: length, stroke: 1.2pt + dark),
    v(7pt),
    glyph-band(fa, ga, length, T, color, gap: c.at("gap", default: 0pt)),
    v(7pt),
    line(length: length, stroke: 2pt + dark),
    v(4pt),
    line(length: length, stroke: 0.9pt + light),
  )
}
#let strip-thickness(chain) = chains.at(chain).thickness + 7pt + 7pt + 4pt + 4.1pt

// Divisor: filete — florón — filete.
#let divider(width, height, color, rule) = box(width: width, grid(
  columns: (1fr, auto, 1fr), align: horizon, column-gutter: 10pt,
  line(length: 100%, stroke: 1.4pt + rule),
  glyph-box(f2, "B", height * 962 / 490, height, color),
  line(length: 100%, stroke: 1.4pt + rule),
))

// Friso: banda de cartuchos entre dos filetes.
#let frieze(width, color, rule, height: 40pt) = stack(
  dir: ttb, spacing: 5pt,
  line(length: width, stroke: 1.3pt + rule),
  glyph-band(f1, "IJ", width, height, color),
  line(length: width, stroke: 1.3pt + rule),
)

// ─────────────────────────────────────────────────────────────
//  `orn` — ornamentos de un carácter (v1 lo traía en `idiomas.typ`)
// ─────────────────────────────────────────────────────────────
// Ornamentos tipográficos (fleurons) — remates decorativos de apertura o
// cierre de cita, como el `orn[e]`/`orn[s]` de un diseño de referencia que
// usaba la fuente "Orments" (dingbats: cada letra del alfabeto mapea a una
// floritura horizontal distinta, no a texto legible — confirmado
// renderizando el alfabeto completo). Esa fuente SÍ está en el proyecto
// (`Fonts/Orments/Orments.otf`, registrada como token "orments" en
// font-tokens.typ), así que cualquier letra suelta cae directo a ella —
// úsala tal como en el diseño original: #orn[e], #orn[s].
//
// Además, para remates más discretos (un solo carácter, no una filigrana
// ancha), orn() trae 4 llaves (en inglés) con nombre que resuelven a fleurons Unicode
// reales, cada uno confirmado (fc-scan) en tipografía ya verificada:
//   #orn[close]    ❧ U+2767 — Libertinus Serif · remate de cita/párrafo
//   #orn[open]  ☙ U+2619 — Libertinus Serif · simétrico a "cierre"
//   #orn[flower]      ❦ U+2766 — Cormorant · más orgánico/cursivo
//   #orn[pilcrow]   ❡ U+2761 — Bodoni Moda · pilcrow ornamentado
// Cualquier otro contenido (una letra, un glifo ya elegido) pasa por
// Orments tal cual: #orn(fill: color)[e]
#let orn(body, size: 1em, fill: none) = {
  let key = if type(body) == str {
    body
  } else if type(body) == content and body.func() == text {
    body.text
  } else {
    none
  }
  let (font, glyph-char) = (
    close: (_family("libertinus-serif"), "❧"),
    open: (_family("libertinus-serif"), "☙"),
    flower: (_family("cormorant"), "❦"),
    pilcrow: (_family("bodoni-moda"), "❡"),
  ).at(key, default: (_family("orments"), body))
  if fill == none {
    text(font: font, size: size, glyph-char)
  } else {
    text(font: font, size: size, fill: fill, glyph-char)
  }
}

