// ─────────────────────────────────────────────────────────────
//  motifs/_arcs.typ — líneas concéntricas: arcos y rieles (v1 carteles/_arcos.typ)
//
//  El motivo de `mosaic`: N líneas paralelas, separadas un
//  `step`, que recorren un arco. Con un arco de menos de 360° y sin colas
//  sale una «C»; con medio círculo y dos colas rectas, una «U» (un riel).
//  Cada línea es un trazo nativo (`curve`) de extremos planos, no un
//  contorno: el grosor es un parámetro y se escala sin deformarse.
//
//  Ángulos en pantalla: se miden desde la derecha, en sentido horario
//  (0° = derecha, 90° = abajo, 180° = izquierda, 270° = arriba).
//
//  Privado de `resources/motifs/`: lo usan los presets, no es API pública. Si otro
//  módulo lo necesita, se promueve entonces.
// ─────────────────────────────────────────────────────────────

// Punto del círculo de centro `c` y radio `r` en el ángulo `a`.
#let _point(c, r, a) = (c.at(0) + r * calc.cos(a), c.at(1) + r * calc.sin(a))

// Tramos de Bézier cúbica (de a lo sumo 90° cada uno) para el arco de
// `a0` a `a1` (horario si a1 > a0). Devuelve una lista de `curve.cubic`.
#let _arc(c, r, a0, a1) = {
  let total = a1 - a0
  let n = calc.max(1, calc.ceil(calc.abs(total / 90deg)))
  let d = total / n
  let k = 4 / 3 * calc.tan(d / 4) * r
  let spans = ()
  for i in range(n) {
    let t0 = a0 + i * d
    let t1 = t0 + d
    let p0 = _point(c, r, t0)
    let p3 = _point(c, r, t1)
    // tangente en sentido horario: (-sin, cos)
    let p1 = (p0.at(0) - k * calc.sin(t0), p0.at(1) + k * calc.cos(t0))
    let p2 = (p3.at(0) + k * calc.sin(t1), p3.at(1) - k * calc.cos(t1))
    spans.push(curve.cubic(p1, p2, p3))
  }
  spans
}

// ── arcos ───────────────────────────────────────────────────
//   centro   (x, y) del centro de los arcos, en pt desde la esquina de
//            arriba a la izquierda del contenedor
//   radio    radio de la línea INTERIOR (eje del trazo)
//   lineas   cuántas líneas; la i-ésima tiene radio `radio + i * paso`
//   paso     separación entre líneas (de eje a eje)
//   grosor   grosor del trazo
//   desde, hasta   ángulos del arco (horario, de `desde` a `hasta`)
//   eje      atajo para una «U»: ángulo hacia el que apuntan los dos
//            brazos. Fija `desde = eje + 90°` y `hasta = eje + 270°`
//            (medio círculo del lado contrario al eje) y gana sobre
//            `desde`/`hasta`.
//   cola     largo de la parte recta al final de cada brazo, medido desde
//            el diámetro donde termina el arco: un largo para los dos, o
//            (al inicio, al final). Todas las líneas terminan en el mismo
//            corte, perpendicular al brazo. Un largo enorme sale por el
//            borde de la página, que lo recorta.
//   color    color del trazo
//
// Dibuja con `place(top + left, …)`: úsalo dentro de una página o de un
// contenedor cuya esquina de arriba a la izquierda sea el origen de `centro`.
#let arcs(
  center-pt,
  radius,
  lines: 10,
  step: 20pt,
  thickness: 7pt,
  from: 0deg,
  to: 360deg,
  axis: none,
  tail: (0pt, 0pt),
  color: black,
) = {
  let (a0, a1) = if axis == none { (from, to) } else { (axis + 90deg, axis + 270deg) }
  let (c0, c1) = if type(tail) == array { tail } else { (tail, tail) }
  let pen = (paint: color, thickness: thickness, cap: "butt")
  for i in range(lines) {
    let r = radius + i * step
    let p0 = _point(center-pt, r, a0)
    let p1 = _point(center-pt, r, a1)
    // el brazo del inicio sigue la tangente al revés; el del final, al derecho
    let ini = (p0.at(0) + c0 * calc.sin(a0), p0.at(1) - c0 * calc.cos(a0))
    let end-pt = (p1.at(0) - c1 * calc.sin(a1), p1.at(1) + c1 * calc.cos(a1))
    let spans = ()
    if c0 > 0pt { spans += (curve.move(ini), curve.line(p0)) } else { spans += (curve.move(p0),) }
    spans += _arc(center-pt, r, a0, a1)
    if c1 > 0pt { spans.push(curve.line(end-pt)) }
    place(top + left, curve(stroke: pen, ..spans))
  }
}

// ── contorno-arcos ──────────────────────────────────────────
// La zona que ocupan unos `arcos` (con los mismos parámetros, pero en
// números, no en pt), como una lista de cuadriláteros convexos que la
// cubren entera: el anillo de las líneas en tramos de a lo sumo `tramo`
// grados (con el lado de fuera tangente al arco exterior, así que no queda
// nada fuera) y un rectángulo por cada cola. Sirve para saber dónde NO
// puede ir el texto; no dibuja nada.
#let arcs-outline(
  center-pt, radius,
  lines: 10, step: 20, thickness: 7,
  from: 0deg, to: 360deg, axis: none, tail: (0, 0),
  span: 10deg,
) = {
  let (a0, a1) = if axis == none { (from, to) } else { (axis + 90deg, axis + 270deg) }
  let (c0, c1) = if type(tail) == array { tail } else { (tail, tail) }
  let r0 = radius - thickness / 2
  let r1 = radius + (lines - 1) * step + thickness / 2
  let n = calc.max(1, calc.ceil(calc.abs((a1 - a0) / span)))
  let d = (a1 - a0) / n
  let outer-r = r1 / calc.cos(d / 2)
  let pieces = ()
  for i in range(n) {
    let t0 = a0 + i * d
    let t1 = t0 + d
    pieces.push((_point(center-pt, r0, t0), _point(center-pt, outer-r, t0), _point(center-pt, outer-r, t1), _point(center-pt, r0, t1)))
  }
  // las colas: del diámetro donde acaba el arco, a lo largo del brazo
  let arm(a, extent, sign) = {
    let t = (sign * calc.sin(a), -sign * calc.cos(a))
    let (p, q) = (_point(center-pt, r0, a), _point(center-pt, r1, a))
    let plus(v) = (v.at(0) + extent * t.at(0), v.at(1) + extent * t.at(1))
    (p, q, plus(q), plus(p))
  }
  if c0 > 0 { pieces.push(arm(a0, c0, 1)) }
  if c1 > 0 { pieces.push(arm(a1, c1, -1)) }
  pieces
}
