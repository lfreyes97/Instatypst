// ─────────────────────────────────────────────────────────────
//  superbg / topo.typ — NIVEL 2: curvas de nivel topográficas
//  Anillos concéntricos con wobble sinusoidal (semilla fija) —
//  trazo fino sobre fondo claro, típico look editorial/mapa.
// ─────────────────────────────────────────────────────────────

#import "_util.typ": sizes, _tcolor, _check-size

#let bg-topo(
  color: none,
  background: rgb("#fafaf9"),
  size: sizes.instagram,
  center: auto,
  rings: 14,
  gap: 46,
  wobble: 18,
  thickness: 1.6,
  opacity: 30%,
  seed: 5,
  theme: none,
) = {
  let size = _check-size(size)
  let color = if color == none { _tcolor(theme, "primary", rgb("#4f46e5")) } else { color }
  let w = size.at(0)
  let h = size.at(1)
  let cx = if center == auto { w / 2 } else { center.at(0) }
  let cy = if center == auto { h * 0.44 } else { center.at(1) }
  let op = str(opacity / 1% / 100)
  let steps = 96
  let curvas = range(rings).map(k => {
    let r = (k + 1) * gap
    let pts = range(steps + 1).map(i => {
      let a = 2 * calc.pi * i / steps
      let rr = r + wobble * calc.sin(3 * a + k * 1.7 + seed)
      str(cx + rr * calc.cos(a)) + " " + str(cy + rr * calc.sin(a))
    })
    "<path d='M " + pts.join(" L ") + " Z' fill='none' stroke='" + color.to-hex() + "' stroke-opacity='" + op + "' stroke-width='" + str(thickness) + "'/>"
  }).join("")
  let svg = "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 " + str(w) + " " + str(h) + "'>" + curvas + "</svg>"
  if background == none {
    place(image(bytes(svg.replace("−", "-")), format: "svg", width: 100%, height: 100%))
  } else {
    place(rect(width: 100%, height: 100%, fill: background)) + place(image(bytes(svg.replace("−", "-")), format: "svg", width: 100%, height: 100%))
  }
}
