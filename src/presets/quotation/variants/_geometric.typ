// ─────────────────────────────────────────────────────────────
//  quotation/variants/_geometric.typ (v1 carteles/_epigrafes-b.typ) — cinco estilos geométricos
//
//  Cartel de una cita breve con su autor y su obra. En los cinco el arte de
//  los presets geométricos del paquete queda al margen y la cita manda:
//
//    heavy       la flor de cuatro hojas (_leaf-pieces.typ) como firma pequeña
//             junto al autor; la cita, un bloque pesado de sans (Poppins 800)
//             que llena la caja de arriba.
//    bauhaus     cuadrado, círculo, cuña y barra apoyados en una línea de tierra
//             (la construcción de carteles.bauhaus); bajo la tierra, la cita
//             en columna (Jost) y el autor en la columna estrecha de al lado.
//    arches      los arcos paralelos de mosaico (_arcs.typ) como un sol naciente
//             en una banda del 40 % de arriba; la cita, centrada en serif
//             (Fraunces), en el resto.
//    swiss-grid  retícula suiza de módulos casi cuadrados con una sola celda de
//             color que lleva el autor; la cita grande en bandera izquierda
//             (Hanken Grotesk) sobre las filas de arriba.
//    bleed-rule  fondo liso, un solo filete grueso que sangra por la izquierda y
//             la cita en un cuerpo enorme de Bodoni, apoyada abajo.
//
//  Contrato común (lo llama `quotation.typ` con `ctx.page`):
//    <estilo>(quotation, author:, work:, artboard:, theme:, font:, brand:, guides:) -> contenido
//  `quotation` es contenido (admite `\`) o none; `theme` es el tema ya resuelto (los
//  cinco roles y los extras del estilo). La cita se achica hasta caber en su caja; si
//  ni con el cuerpo mínimo legible (34 px en un lado menor de 1080) cabe, baja hasta
//  la mitad y deja la marca `overflow` (_fit.typ).
//  Escala: `k` = la de retrato de v1 (base 1080 × 1350); `km` = u.
//
//  Privado de `quotation`.
// ─────────────────────────────────────────────────────────────

//  Este archivo guarda lo común de la tanda; cada estilo está en su archivo
//  (variants/<estilo>.typ), que importa este con `*`.

#import "/src/presets/quotation/_fit.typ": dimensions, scale-factor, overflow
#import "/src/plain/scaffold.typ": fit-down
#import "/src/resources/motifs/_leaf-pieces.typ": flower
#import "/src/resources/motifs/_arcs.typ": arcs

// Texto plano de un contenido (para medir sus palabras).
#let _plain-text(c) = {
  if c == none { "" }
  else if type(c) == str { c }
  else if c.has("text") { c.text }
  else if c.has("children") { c.children.map(_plain-text).join("", default: "") }
  else if c.has("body") { _plain-text(c.body) }
  else if c.has("child") { _plain-text(c.child) }
  else { " " }
}

// La cita en un bloque de ancho `w` a cuerpo `s`.
//   estilo   argumentos de `text` (font, weight, style, tracking, fill)
//   inter    interlínea en em
//   al       alineación de las líneas
#let _text-block(quotation, style, leading-em, w, s, al: left) = block(width: w, {
  set text(size: s, hyphenate: false, lang: "es", ..style)
  set par(leading: leading-em * 1em, justify: false, spacing: leading-em * 1em)
  align(al, quotation)
})

// El mayor cuerpo, de `desde` a `minimo`, con el que la cita cabe en w × h y
// ninguna palabra pasa de `w`. `none` si no cabe ni con el mínimo; con `floor: true`
// sigue bajando hasta la mitad del mínimo y da siempre un cuerpo. Dentro de `context`.
#let _fit-size(quotation, style, leading-em, w, h, from, min-size, al: left, floor: false) = {
  let render(s) = _text-block(quotation, style, leading-em, w, s, al: al)
  let words = _plain-text(quotation).split(regex("\s+")).filter(x => x != "")
  let widest = calc.max(1pt, ..words.map(p => measure(text(size: 100pt, hyphenate: false, ..style, p)).width))
  let cap = calc.min(from, 100pt * (w / widest) * 0.98)
  if floor { return fit-down(render, calc.min(cap, min-size), h, min: min-size / 2, step: 1pt) }
  if cap < min-size { return none }
  let s = fit-down(render, cap, h, min: min-size, step: 1pt)
  let s = calc.max(s, min-size)
  if measure(render(s)).height > h { none } else { s }
}

// Guía de depuración: el contorno de una caja.
#let _guide-box(x, y, w, h, color: red) = place(top + left, dx: x, dy: y,
  rect(width: w, height: h, stroke: 1.5pt + color, fill: color.transparentize(88%)))

// Medidas comunes de un formato: (ancho, alto, k = escala sobre el retrato,
// km = factor del cuerpo mínimo, minimo = el cuerpo mínimo de la cita).
#let _metrics(artboard) = {
  let (width, height) = dimensions(artboard)
  let k = scale-factor(artboard, base: (1080, 1350))
  let km = calc.min(width, height) / 1080pt
  (width: width, height: height, k: k, km: km, min-size: 34pt * km)
}
