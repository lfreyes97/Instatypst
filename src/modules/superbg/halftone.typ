// ─────────────────────────────────────────────────────────────
//  superbg / halftone.typ — NIVEL 2: halftone + rayos sunburst (v1 tramas.typ)
// ─────────────────────────────────────────────────────────────

#import "_util.typ": sizes, _tcolor, _check-size

// Halftone real: el RADIO varía (no la opacidad) siguiendo un degradado.
// direction: "horizontal" | "diagonal" | "radial".
#let bg-halftone(
  color: none,
  background: white,
  size: sizes.instagram,
  step: 36,
  r-max: 11,
  r-min: 1.2,
  direction: "diagonal",
  opacity: 100%,
  center: auto,
  theme: none,
) = {
  let size = _check-size(size)
  if direction not in ("horizontal", "diagonal", "radial") {
    panic("bg-halftone: unknown direction \"" + direction + "\"; use horizontal | diagonal | radial")
  }
  let color = if color == none { _tcolor(theme, "primary", rgb("#4f46e5")) } else { color }
  let w = size.at(0)
  let h = size.at(1)
  let cx = if center == auto { w / 2 } else { center.at(0) }
  let cy = if center == auto { h * 0.42 } else { center.at(1) }
  let maxd = calc.sqrt(w * w + h * h) / 2
  let op = str(opacity / 1% / 100)
  let xs = range(0, w + step, step: step)
  let ys = range(0, h + step, step: step)
  let pts = ()
  for y in ys { for x in xs {
    let t = if direction == "horizontal" { x / w } else if direction == "diagonal" { (x + y) / (w + h) } else {
      calc.sqrt((x - cx) * (x - cx) + (y - cy) * (y - cy)) / maxd
    }
    let r = r-min + (r-max - r-min) * t
    pts.push("<circle cx='" + str(x) + "' cy='" + str(y) + "' r='" + str(r) + "' fill='" + color.to-hex() + "' fill-opacity='" + op + "'/>")
  } }
  let svg = "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 " + str(w) + " " + str(h) + "'>" + pts.join("") + "</svg>"
  // `.replace("−", "-")` en cada bytes(svg) de superbg: str() escribe los
  // negativos con U+2212 («−»), que el SVG no entiende y descarta la forma.
  if background == none {
    place(image(bytes(svg.replace("−", "-")), format: "svg", width: 100%, height: 100%))
  } else {
    place(rect(width: 100%, height: 100%, fill: background)) + place(image(bytes(svg.replace("−", "-")), format: "svg", width: 100%, height: 100%))
  }
}

// Rayos sunburst: cuñas alternas desde `centro`, look afiche/feria.
#let bg-rays(
  color: none,
  background: white,
  size: sizes.instagram,
  n: 24,
  center: auto,
  opacity: 12%,
  theme: none,
) = {
  let size = _check-size(size)
  let color = if color == none { _tcolor(theme, "primary", rgb("#4f46e5")) } else { color }
  let w = size.at(0)
  let h = size.at(1)
  let cx = if center == auto { w / 2 } else { center.at(0) }
  let cy = if center == auto { h * 0.38 } else { center.at(1) }
  let op = str(opacity / 1% / 100)
  let radius = calc.max(w, h) * 1.6
  let step-a = 2 * calc.pi / n
  let wedges = range(n).map(i => {
    if calc.rem(i, 2) == 1 { "" } else {
      let a0 = i * step-a
      let a1 = (i + 1) * step-a
      let x0 = cx + radius * calc.cos(a0)
      let y0 = cy + radius * calc.sin(a0)
      let x1 = cx + radius * calc.cos(a1)
      let y1 = cy + radius * calc.sin(a1)
      "<path d='M " + str(cx) + " " + str(cy) + " L " + str(x0) + " " + str(y0) + " A " + str(radius) + " " + str(radius) + " 0 0 1 " + str(x1) + " " + str(y1) + " Z' fill='" + color.to-hex() + "' fill-opacity='" + op + "'/>"
    }
  }).join("")
  let svg = "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 " + str(w) + " " + str(h) + "'>" + wedges + "</svg>"
  if background == none {
    place(image(bytes(svg.replace("−", "-")), format: "svg", width: 100%, height: 100%))
  } else {
    place(rect(width: 100%, height: 100%, fill: background)) + place(image(bytes(svg.replace("−", "-")), format: "svg", width: 100%, height: 100%))
  }
}
