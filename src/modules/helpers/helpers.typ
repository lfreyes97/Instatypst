// ─────────────────────────────────────────────────────────────
//  modules/helpers — la capa de ayudantes puros
//
//  Piezas pequeñas que varios módulos y presets necesitaban y que estaban repetidas.
//  No importan nada de Instatypst; solo `color` (`legible`).
//
//    fit-width(hacer, ancho)      el tamaño con el que hacer(tamaño) mide `ancho` (medido a 100 pt)
//    legible(c, on, ink, size)    c, o el de mayor contraste sobre `on` si no se lee (3 desde 24 pt, 4,5 debajo)
//    hash(k), azar(k, seed)       azar determinista (el de WallTypst): el mismo k y semilla dan lo mismo
//    rango(key, a, b, seed:)      un número entre a y b (entero si a y b lo son)
//    choose(list, key, seed)      un elemento de la lista, por clave y semilla
//    aspect(width, height)        "apaisado" | "ultra" | "vertical"
//    pick(v, asp)                 el valor de `{ apaisado:, ultra:, vertical: }` para ese aspecto
//    days-in-month(year, month)   los días del mes (month: 1–12)
//    anchors                      "top-left" … "bottom-right" → alignment
// ─────────────────────────────────────────────────────────────

#import "/src/modules/color/palettes/contrast.typ": contrast, readable-on

#let fit-width(render, width) = 100pt * (width / measure(render(100pt)).width)

#let legible(c, on, ink, size) = if contrast(c, on) >= (if size >= 24pt { 3 } else { 4.5 }) { c } else {
  readable-on(on, c, ink, white, black)
}

#let hash(k) = k.clusters().enumerate().fold(0, (a, (i, c)) =>
  calc.rem(a * 31 + c.codepoints().map(str.to-unicode).sum() + i, 1000003))

#let random(k, seed) = calc.fract(calc.abs(
  calc.sin(seed * 12.9898 + hash(k) * 0.0078233 + 1.37) * 43758.5453))

#let random-between(key, a, b, seed: 1) = {
  let x = a + (b - a) * random(key, seed)
  if type(a) == int and type(b) == int { int(calc.round(x)) } else { x }
}

#let choose(list, key, seed) = list.at(calc.min(list.len() - 1, int(random(key, seed) * list.len())))

#let aspect(width, height) = if width < height { "vertical" } else if width / height > 2 { "ultrawide" } else { "landscape" }
#let pick(v, asp) = if type(v) == dictionary and ("landscape" in v or "vertical" in v or "ultrawide" in v) {
  if asp in v { v.at(asp) } else if asp == "ultrawide" and "landscape" in v { v.landscape } else { v.at("landscape", default: v.at("vertical", default: none)) }
} else { v }

#let anchors = ("top-left": top + left, "top": top + center, "top-right": top + right, "left": horizon + left,
  "center": horizon + center, "right": horizon + right, "bottom-left": bottom + left, "bottom": bottom + center,
  "bottom-right": bottom + right)

#let days-in-month(y, mo) = int((
  if mo == 12 { datetime(year: y + 1, month: 1, day: 1) } else { datetime(year: y, month: mo + 1, day: 1) }
  - datetime(year: y, month: mo, day: 1)
).days())
