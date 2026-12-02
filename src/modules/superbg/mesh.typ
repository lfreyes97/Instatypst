// ─────────────────────────────────────────────────────────────
//  superbg / mesh.typ — NIVEL 2: malla de color orgánica
//  Distinto de bg-aura(): ahí N círculos iguales en diagonal; acá cada
//  punto tiene posición Y radio propios (jitter con semilla) — manchas
//  de pesos distintos que se funden, no una fila ordenada.
// ─────────────────────────────────────────────────────────────

#import "_util.typ": sizes, _tcolor, _check-size
#import "spots.typ": _svg-aura
#import "azar.typ": _secuencia

#let bg-mesh(
  colors,
  size: sizes.instagram,
  points: auto,
  radii: auto,
  blur: auto,
  background: none,
  seed: 7,
  theme: none,
) = {
  let size = _check-size(size)
  let colors = if colors == auto {
    (_tcolor(theme, "primary", rgb("#4f46e5")), _tcolor(theme, "secondary", rgb("#db2777")), _tcolor(theme, "accent", rgb("#f59e0b")))
  } else { colors }
  let w = size.at(0)
  let h = size.at(1)
  let n = colors.len()
  if n == 0 { panic("bg-malla: `colores` vacío") }
  let centros = if points == auto {
    let js = _secuencia(2 * n, seed)
    range(n).map(i => {
      let t = if n == 1 { 0.5 } else { i / (n - 1) }
      (
        w * (0.22 + 0.56 * t) + (js.at(2 * i) - 0.5) * w * 0.24,
        h * (0.68 - 0.36 * t) + (js.at(2 * i + 1) - 0.5) * h * 0.24,
      )
    })
  } else { points }
  let base = calc.min(w, h) * 0.34
  let rs = if radii == auto {
    let js = _secuencia(n, seed + 1)
    range(n).map(i => base * (0.75 + 0.7 * js.at(i)))
  } else if type(radii) == array {
    if radii.len() != n { panic("bg-malla: `radios` debe tener tantos valores como `colores`") }
    radii
  } else {
    range(n).map(_ => radii)
  }
  let blur = if blur == auto { base * 0.55 } else { blur }
  let circulos = range(n).map(i => (centros.at(i).at(0), centros.at(i).at(1), rs.at(i), colors.at(i).to-hex()))
  let aura = place(image(
    bytes(_svg-aura(w, h, blur, circulos)),
    format: "svg", width: 100%, height: 100%,
  ))
  if background == none { aura } else {
    place(rect(width: 100%, height: 100%, fill: background)) + aura
  }
}
