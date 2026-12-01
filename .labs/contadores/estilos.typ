// Catálogo de estilos de contador para `pager` (propuesta, no está en src/).
// Cada estilo es una función (index, total, ink, accent, s) -> contenido, con `s` el tamaño base.
// Todos son independientes del diseño de la pieza: se pueden colocar donde la pieza lo pida.

// siempre a dos cifras como mínimo (o las del total, si tiene más): 03 / 08, 003 / 120
#let _pad(n, total) = {
  let s = str(n)
  let w = calc.max(2, str(total).len())
  "0" * calc.max(0, w - s.len()) + s
}

// polilínea de un arco (grados desde las 12 en punto, sentido horario)
#let _arc(r, frac, stroke) = {
  let n = 48
  let pts = range(int(n * frac) + 1).map(i => {
    let a = -90deg + 360deg * frac * i / int(n * frac)
    (r + r * calc.cos(a), r + r * calc.sin(a))
  })
  if pts.len() < 2 { none } else {
    curve(stroke: stroke, curve.move(pts.first().map(v => v * 1pt)), ..pts.slice(1).map(p => curve.line(p.map(v => v * 1pt))))
  }
}

#let estilos = (
  // — solo texto —
  fraction: (nombre: "fracción", nota: "3 / 8 — el de Post, el más neutro",
    f: (i, t, ink, acc, s) => text(size: s, weight: 500, fill: acc, str(i) + " / " + str(t))),
  padded: (nombre: "con ceros", nota: "03 / 08 — el de v1 (`lamina`), siempre a dos cifras",
    f: (i, t, ink, acc, s) => text(size: s, weight: 700, tracking: 0.12em, fill: acc, _pad(i, t) + " / " + _pad(t, t))),
  of: (nombre: "«de»", nota: "3 de 8 — lectura en español",
    f: (i, t, ink, acc, s) => text(size: s, weight: 500, fill: acc, str(i) + " de " + str(t))),
  quiet: (nombre: "total tenue", nota: "3 en tinta, /8 apagado: el total no compite",
    f: (i, t, ink, acc, s) => text(size: s, weight: 600, fill: acc, str(i)) + text(size: s * 0.8, fill: ink.transparentize(55%), "/" + str(t))),
  number: (nombre: "N.º", nota: "N.º 3 — como numeración de láminas o pliegos",
    f: (i, t, ink, acc, s) => text(size: s, weight: 500, tracking: 0.06em, fill: acc, "N.º " + str(i))),
  dashes: (nombre: "entre guiones", nota: "— 3 — sin total; se centra al pie",
    f: (i, t, ink, acc, s) => text(size: s, weight: 500, fill: acc, "— " + str(i) + " —")),
  stacked: (nombre: "apilado", nota: "3 sobre un filete sobre 8: fracción de imprenta",
    f: (i, t, ink, acc, s) => block(width: s * 1.4, stack(dir: ttb, spacing: s * 0.15, align(center, text(size: s, weight: 600, fill: acc, str(i))),
      align(center, line(length: s * 1.4, stroke: s * 0.06 + acc)), align(center, text(size: s * 0.8, fill: ink.transparentize(40%), str(t)))))),
  // — gráficos —
  dots: (nombre: "puntos", nota: "● ● ○ ○ ○ — hasta ~10 láminas; si no, se desborda",
    f: (i, t, ink, acc, s) => stack(dir: ltr, spacing: s * 0.45, ..range(1, t + 1).map(k => circle(radius: s * 0.2,
      fill: if k == i { acc } else { none }, stroke: if k == i { none } else { s * 0.06 + ink.transparentize(55%) })))),
  dot: (nombre: "punto activo", nota: "· · ● · · — solo marca la actual",
    f: (i, t, ink, acc, s) => stack(dir: ltr, spacing: s * 0.45, ..range(1, t + 1).map(k => circle(radius: if k == i { s * 0.26 } else { s * 0.12 },
      fill: if k == i { acc } else { ink.transparentize(65%) })))),
  bar: (nombre: "barra segmentada", nota: "la de v1 — decide demasiado el diseño; opcional",
    f: (i, t, ink, acc, s) => stack(dir: ltr, spacing: s * 0.2, ..range(1, t + 1).map(k =>
      rect(width: s * 1.6, height: s * 0.28, radius: s * 0.14, fill: if k <= i { acc } else { ink.transparentize(85%) })))),
  line: (nombre: "línea con marca", nota: "una línea continua y un punto: no depende del total",
    f: (i, t, ink, acc, s) => {
      let w = s * 12
      box(width: w, height: s * 0.6, {
        place(horizon + left, line(length: w, stroke: s * 0.05 + ink.transparentize(65%)))
        place(horizon + left, line(length: w * (i - 1) / calc.max(t - 1, 1), stroke: s * 0.1 + acc))
        place(horizon + left, dx: w * (i - 1) / calc.max(t - 1, 1) - s * 0.15, circle(radius: s * 0.15, fill: acc))
      })
    }),
  ticks: (nombre: "marcas de regla", nota: "| | | ┃ | | — como una escala graduada (cf. `ruler`)",
    f: (i, t, ink, acc, s) => stack(dir: ltr, spacing: s * 0.28, ..range(1, t + 1).map(k =>
      line(angle: 90deg, length: if k == i { s * 0.9 } else { s * 0.5 }, stroke: (if k == i { s * 0.12 } else { s * 0.06 }) + (if k == i { acc } else { ink.transparentize(55%) })))) ),
  ring: (nombre: "anillo", nota: "arco de progreso con el número dentro",
    f: (i, t, ink, acc, s) => {
      let r = s * 1.1
      box(width: 2 * r, height: 2 * r, {
        place(center + horizon, circle(radius: r, stroke: s * 0.1 + ink.transparentize(80%)))
        place(top + left, _arc(r / 1pt, i / t, s * 0.12 + acc))
        place(center + horizon, text(size: s * 0.9, weight: 600, fill: acc, str(i)))
      })
    }),
  ghost: (nombre: "numeral fantasma", nota: "un 3 enorme, casi del color del papel (como el numeral de fondo de `carrusel`)",
    f: (i, t, ink, acc, s) => text(size: s * 5, weight: 800, fill: acc.transparentize(80%), str(i))),
)
