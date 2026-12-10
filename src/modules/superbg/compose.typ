// ─────────────────────────────────────────────────────────────
//  superbg / compose.typ — NIVEL 2/3: frame lateral + vidrio + apilar
// ─────────────────────────────────────────────────────────────

#import "_util.typ": sizes, _tcolor, _check-size
#import "spots.typ": _svg-aura

// Franjas de aura en los bordes + tarjeta sólida en medio.
// Es el `frame:` de cita-canvas (Instatypst) como capa independiente:
// ocupa exactamente el margen `margin` a cada lado, el contenido no se
// mueve. `left`/`right` son los dos colores de borde.
#let bg-frame(left, right, center: white, margin: 80pt, size: sizes.instagram, theme: none) = {
  let size = _check-size(size)
  let left = if left == auto { _tcolor(theme, "primary", rgb("#4f46e5")) } else { left }
  let right = if right == auto { _tcolor(theme, "secondary", rgb("#db2777")) } else { right }
  let w = size.at(0)
  let h = size.at(1)
  let r = calc.max(w, h) * 0.37
  let circles = ((0, 0, r, left.to-hex()), (0, h, r, left.to-hex()), (w, 0, r, right.to-hex()), (w, h, r, right.to-hex()))
  let svg = _svg-aura(w, h, r * 0.55, circles)
  (
    place(image(bytes(svg.replace("−", "-")), format: "svg", width: 100%, height: 100%)),
    place(dx: margin, rect(width: 100% - 2 * margin, height: 100%, fill: center)),
  ).join()
}

// Vidrio esmerilado APROXIMADO (tinte + borde, sin blur real).
// El blur REAL solo es posible fusionando fondo+panel en un mismo SVG
// (ver bg-aura(..., panel:) o el motor con aura+vidrio juntos) — esta
// capa sola es para componer sobre CUALQUIER fondo ya existente.
#let bg-glass(x, y, w, h, r: 24pt, tint: white, edge: auto, size: sizes.instagram) = {
  let edge = if edge == auto { tint } else { edge }
  place(dx: x, dy: y, block(width: w, height: h, radius: r, clip: true)[
    #rect(width: 100%, height: 100%, fill: tint.transparentize(65%))
    #place(rect(width: 100%, height: 100%, radius: r, fill: none, stroke: 1.5pt + edge.transparentize(40%)))
  ])
}

// Apila capas ya construidas (contents con place) en orden.
#let combine(..layers) = layers.pos().join()
