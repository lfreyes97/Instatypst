// ─────────────────────────────────────────────────────────────
//  superbg / memphis.typ — NIVEL 2: confetti estilo Memphis
//  Formas dispersas con PRNG de semilla (misma semilla = mismo layout).
// ─────────────────────────────────────────────────────────────

#import "_util.typ": sizes, _tcolor, _check-size
#import "azar.typ": _secuencia

#let _figura(shape, x, y, s, hex, op, ang, thickness) = {
  let g0 = "<g transform='rotate(" + str(ang) + " " + str(x) + " " + str(y) + ")' opacity='" + op + "'>"
  let g1 = "</g>"
  if shape == "circle" {
    "<circle cx='" + str(x) + "' cy='" + str(y) + "' r='" + str(s / 2) + "' fill='" + hex + "' opacity='" + op + "'/>"
  } else if shape == "ring" {
    "<circle cx='" + str(x) + "' cy='" + str(y) + "' r='" + str(s / 2) + "' fill='none' stroke='" + hex + "' stroke-width='" + str(thickness) + "' opacity='" + op + "'/>"
  } else if shape == "triangle" {
    g0 + "<polygon points='" + str(x) + "," + str(y - s / 2) + " " + str(x + s / 2) + "," + str(y + s / 2) + " " + str(x - s / 2) + "," + str(y + s / 2) + "' fill='" + hex + "'/>" + g1
  } else if shape == "square" {
    g0 + "<rect x='" + str(x - s / 2) + "' y='" + str(y - s / 2) + "' width='" + str(s) + "' height='" + str(s) + "' fill='" + hex + "'/>" + g1
  } else if shape == "line" {
    g0 + "<line x1='" + str(x - s / 2) + "' y1='" + str(y) + "' x2='" + str(x + s / 2) + "' y2='" + str(y) + "' stroke='" + hex + "' stroke-width='" + str(thickness) + "' stroke-linecap='round'/>" + g1
  } else if shape == "cross" {
    let l = s / 2
    g0 + "<path d='M " + str(x - l) + " " + str(y) + " H " + str(x + l) + " M " + str(x) + " " + str(y - l) + " V " + str(y + l) + "' stroke='" + hex + "' stroke-width='" + str(thickness) + "' stroke-linecap='round'/>" + g1
  } else {
    "<circle cx='" + str(x) + "' cy='" + str(y) + "' r='3' fill='" + hex + "' opacity='" + op + "'/>"
  }
}

#let bg-memphis(
  colors: auto,
  background: auto,
  size: sizes.instagram,
  density: 26,
  seed: 3,
  thickness: 5,
  opacity: 85%,
  theme: none,
) = {
  let size = _check-size(size)
  let colors = if colors == auto {
    (_tcolor(theme, "primary", rgb("#4f46e5")), _tcolor(theme, "secondary", rgb("#db2777")), _tcolor(theme, "accent", rgb("#f59e0b")))
  } else { colors }
  let background = if background == auto {
    if theme != none and "colors" in theme { theme.colors.light } else { rgb("#fafaf9") }
  } else { background }
  let w = size.at(0)
  let h = size.at(1)
  let shapes = ("circle", "ring", "triangle", "square", "line", "cross", "dot")
  let px = _secuencia(density, seed)
  let py = _secuencia(density, seed + 101)
  let pc = _secuencia(density, seed + 202)
  let pf = _secuencia(density, seed + 303)
  let ps = _secuencia(density, seed + 404)
  let pa = _secuencia(density, seed + 505)
  let op = str(opacity / 1% / 100)
  let figs = range(density).map(i => {
    let x = px.at(i) * w
    let y = py.at(i) * h
    let c = colors.at(calc.floor(pc.at(i) * colors.len()))
    let f = shapes.at(calc.floor(pf.at(i) * shapes.len()))
    let s = 14 + ps.at(i) * 26
    _figura(f, x, y, s, c.to-hex(), op, pa.at(i) * 360, thickness)
  }).join("")
  let svg = "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 " + str(w) + " " + str(h) + "'>" + figs + "</svg>"
  if background == none {
    place(image(bytes(svg.replace("−", "-")), format: "svg", width: 100%, height: 100%))
  } else {
    place(rect(width: 100%, height: 100%, fill: background)) + place(image(bytes(svg.replace("−", "-")), format: "svg", width: 100%, height: 100%))
  }
}
