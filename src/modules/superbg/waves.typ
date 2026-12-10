// ─────────────────────────────────────────────────────────────
//  superbg / waves.typ — NIVEL 2: olas en capas (bandas sinusoidales)
// ─────────────────────────────────────────────────────────────

#import "_util.typ": sizes, _tcolor, _check-size

#let _wave(w, base-y, amp, turns, phase, steps: 72) = {
  let pts = range(steps + 1).map(i => {
    let x = w * i / steps
    let y = base-y + amp * calc.sin(2 * calc.pi * turns * i / steps + phase)
    str(x) + " " + str(y)
  })
  "M 0 " + str(base-y + 4000) + " L 0 " + pts.at(0).split(" ").at(1) + " L " + pts.join(" L ") + " L " + str(w) + " " + str(base-y + 4000) + " Z"
}

#let bg-waves(
  colors,
  background: white,
  size: sizes.instagram,
  amplitude: 90,
  turns: 2,
  phase: 0,
  base: 0.62,
  gap: 0.13,
  offset: 0.9,
  anchor: "bottom",
  layers: auto,
  theme: none,
) = {
  let size = _check-size(size)
  if anchor not in ("bottom", "top") { panic("bg-waves: unknown anchor \"" + anchor + "\"; use \"bottom\" | \"top\"") }
  let colors = if colors == auto {
    (_tcolor(theme, "primary", rgb("#4f46e5")), _tcolor(theme, "secondary", rgb("#8b5cf6")))
  } else { colors }
  let w = size.at(0)
  let h = size.at(1)
  let n = colors.len()
  if n == 0 { panic("bg-waves: `colors` is empty") }
  // (color, base-y, amp, fase) por capa, de atrás hacia adelante.
  let defs = if layers == auto {
    range(n).map(i => (
      color: colors.at(i),
      b: base - (n - 1 - i) * gap,
      amp: amplitude * (1 + 0.3 * i / n),
      f: phase + i * offset,
    ))
  } else { layers }
  let bands = defs.map(d => {
    let by = d.at("b", default: base) * h
    let path = _wave(w, by, d.at("amp", default: amplitude), turns, d.at("f", default: phase))
    "<path d='" + path + "' fill='" + d.at("color", default: colors.at(0)).to-hex() + "'/>"
  }).join("")
  let svg = "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 " + str(w) + " " + str(h) + "'>" + bands + "</svg>"
  let svg = if anchor == "top" {
    // Reflexión vertical real del conjunto (el path ya se dibujó hacia
    // abajo; con ancla arriba queremos lo espejado).
    "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 " + str(w) + " " + str(h) + "'><g transform='translate(0 " + str(h) + ") scale(1 -1)'>" + bands + "</g></svg>"
  } else { svg }
  let background-svg = if background == none { "" } else {
    "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 " + str(w) + " " + str(h) + "'><rect x='0' y='0' width='" + str(w) + "' height='" + str(h) + "' fill='" + background.to-hex() + "'/></svg>"
  }
  if background == none {
    place(image(bytes(svg.replace("−", "-")), format: "svg", width: 100%, height: 100%))
  } else {
    place(image(bytes(background-svg.replace("−", "-")), format: "svg", width: 100%, height: 100%)) + place(image(bytes(svg.replace("−", "-")), format: "svg", width: 100%, height: 100%))
  }
}
