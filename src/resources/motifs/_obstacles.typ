// ─────────────────────────────────────────────────────────────
//  motifs/_obstacles.typ — dónde NO puede ir el texto (v1 carteles/_huecos.typ)
//
//  Geometría plana en números (las unidades de la lámina de un preset), para
//  que el texto busque su sitio a partir del arte en vez de a ojo. Un
//  obstáculo es un polígono convexo, un círculo o una caja, cada uno con su
//  `air`: la distancia mínima que hay que dejarle. Una caja es
//  (x0, y0, x1, y1), con y hacia abajo.
//
//  Privado de `resources/motifs/`: lo usan mosaic y tiles. Viene de v1
//  (carteles/_huecos.typ); solo cambiaron los nombres (dic 2026).
// ─────────────────────────────────────────────────────────────

#let _xs(pts) = pts.map(p => p.at(0))
#let _ys(pts) = pts.map(p => p.at(1))

// ── constructores ──
#let ob-polygon(pts, air: 0) = (
  kind: "polygon", pts: pts, air: air,
  bb: (calc.min(.._xs(pts)), calc.min(.._ys(pts)), calc.max(.._xs(pts)), calc.max(.._ys(pts))),
)
#let ob-circle(c, r, air: 0) = (kind: "circle", c: c, r: r, air: air,
  bb: (c.at(0) - r, c.at(1) - r, c.at(0) + r, c.at(1) + r))
#let ob-box(container, air: 0) = (kind: "box", container: container, air: air, bb: container)
// rombo: un cuadrado girado 45° de diagonal `diag`
#let ob-rhombus(c, diag, air: 0) = {
  let h = diag / 2
  ob-polygon(((c.at(0) - h, c.at(1)), (c.at(0), c.at(1) - h), (c.at(0) + h, c.at(1)), (c.at(0), c.at(1) + h)), air: air)
}

#let _overlaps(a0, a1, b0, b1) = a0 < b1 and b0 < a1

// ¿la caja `r` se acerca a `ob` a menos de su aire?
#let collides(r, ob) = {
  let m = ob.air
  let (x0, y0, x1, y1) = (r.at(0) - m, r.at(1) - m, r.at(2) + m, r.at(3) + m)
  let bb = ob.bb
  if not (_overlaps(x0, x1, bb.at(0), bb.at(2)) and _overlaps(y0, y1, bb.at(1), bb.at(3))) { return false }
  if ob.kind == "box" { return true }
  if ob.kind == "circle" {
    // distancia exacta del centro a la caja sin agrandar
    let (cx, cy) = ob.c
    let dx = calc.max(r.at(0) - cx, 0, cx - r.at(2))
    let dy = calc.max(r.at(1) - cy, 0, cy - r.at(3))
    return dx * dx + dy * dy < calc.pow(ob.r + m, 2)
  }
  // polígono convexo: ejes separadores (los de la caja ya se vieron arriba)
  let pts = ob.pts
  let corner = ((x0, y0), (x1, y0), (x1, y1), (x0, y1))
  let n = pts.len()
  for i in range(n) {
    let (p, q) = (pts.at(i), pts.at(calc.rem(i + 1, n)))
    let (nx, ny) = (p.at(1) - q.at(1), q.at(0) - p.at(0))
    let a = pts.map(v => v.at(0) * nx + v.at(1) * ny)
    let b = corner.map(v => v.at(0) * nx + v.at(1) * ny)
    if not _overlaps(calc.min(..a), calc.max(..a), calc.min(..b), calc.max(..b)) { return false }
  }
  true
}

// ¿la caja está dentro de `limites` (otra caja) y lejos de todos los obstáculos?
#let free(r, obstacles, bounds) = (
  r.at(0) >= bounds.at(0) and r.at(1) >= bounds.at(1)
    and r.at(2) <= bounds.at(2) and r.at(3) <= bounds.at(3)
    and obstacles.all(o => not collides(r, o))
)

// Dibuja los obstáculos (contorno) con `pt(x, y)` -> (pt, pt) y `L`, para depurar.
#let draw-obstacles(obstacles, X, Y, L, color: red) = {
  for o in obstacles {
    if o.kind == "polygon" {
      place(top + left, polygon(stroke: 0.6pt + color, ..o.pts.map(p => (X(p.at(0)), Y(p.at(1))))))
    } else if o.kind == "circle" {
      place(top + left, dx: X(o.c.at(0) - o.r), dy: Y(o.c.at(1) - o.r),
        circle(radius: L(o.r), stroke: 0.6pt + color))
    } else {
      let c = o.container
      place(top + left, dx: X(c.at(0)), dy: Y(c.at(1)),
        rect(width: L(c.at(2) - c.at(0)), height: L(c.at(3) - c.at(1)), stroke: 0.6pt + color))
    }
  }
}
