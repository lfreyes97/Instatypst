// ─────────────────────────────────────────────────────────────
//  superbg / pattern.typ — NIVEL 2: patrones SVG + ruido + viñeta
//  patron: "dots" | "grid" | "diagonal" | "anillos" | "cruz"
//          | "ruido" | "vignette"
// ─────────────────────────────────────────────────────────────

#import "_util.typ": sizes, _tcolor, _check-size

// Lado (pt) de la tesela del ruido. Medido: 216 pt da un PDF de ~1,5 MB sin
// costura visible ni estadística (diferencia entre columnas en el borde = la
// del resto) y con la misma intensidad de grano que una imagen a página completa.
// 0, paso, 2·paso… mientras sea menor que `fin`: lo mismo que
// range(0, fin, step: paso) con enteros, pero también con tamaños no enteros
// (antes un `size` con decimales hacía fallar el patrón).
#let _series(limit, step) = {
  let out = ()
  let x = 0
  while x < limit { out.push(x); x += step }
  out
}

#let _noise-side = 216

#let _svg-patron(w, h, pattern, hex, step, thickness, radius, opacity-pct, paper-hex) = {
  let op = str(opacity-pct / 100)
  let base = "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 " + str(w) + " " + str(h) + "'>"
  let background = if paper-hex == none { "" } else {
    "<rect x='0' y='0' width='" + str(w) + "' height='" + str(h) + "' fill='" + paper-hex + "'/>"
  }
  if pattern == "dots" {
    let xs = _series(w + step, step)
    let ys = _series(h + step, step)
    let pts = ()
    for y in ys { for x in xs { pts.push("<circle cx='" + str(x) + "' cy='" + str(y) + "' r='" + str(radius) + "' fill='" + hex + "' fill-opacity='" + op + "'/>") } }
    (base, background, pts.join(""), "</svg>").join("")
  } else if pattern == "grid" {
    let xs = _series(w + step, step)
    let ys = _series(h + step, step)
    let lines = ()
    for x in xs { lines.push("<line x1='" + str(x) + "' y1='0' x2='" + str(x) + "' y2='" + str(h) + "' stroke='" + hex + "' stroke-opacity='" + op + "' stroke-width='" + str(thickness) + "'/>") }
    for y in ys { lines.push("<line x1='0' y1='" + str(y) + "' x2='" + str(w) + "' y2='" + str(y) + "' stroke='" + hex + "' stroke-opacity='" + op + "' stroke-width='" + str(thickness) + "'/>") }
    (base, background, lines.join(""), "</svg>").join("")
  } else if pattern == "diagonal" {
    // Líneas a 45°: barremos c = x - y.
    let diags = ()
    let c = -h
    while c < w + h {
      diags.push("<line x1='" + str(c) + "' y1='0' x2='" + str(c + h) + "' y2='" + str(h) + "' stroke='" + hex + "' stroke-opacity='" + op + "' stroke-width='" + str(thickness) + "'/>")
      c += step
    }
    (base, background, diags.join(""), "</svg>").join("")
  } else if pattern == "rings" {
    let xs = _series(w + step, step)
    let ys = _series(h + step, step)
    let rings = ()
    for y in ys { for x in xs { rings.push("<circle cx='" + str(x) + "' cy='" + str(y) + "' r='" + str(radius) + "' fill='none' stroke='" + hex + "' stroke-opacity='" + op + "' stroke-width='" + str(thickness) + "'/>") } }
    (base, background, rings.join(""), "</svg>").join("")
  } else if pattern == "cross" {
    let xs = _series(w + step, step)
    let ys = _series(h + step, step)
    let l = radius
    let marks = ()
    for y in ys { for x in xs {
      marks.push("<path d='M " + str(x - l) + " " + str(y) + " H " + str(x + l) + " M " + str(x) + " " + str(y - l) + " V " + str(y + l) + "' stroke='" + hex + "' stroke-opacity='" + op + "' stroke-width='" + str(thickness) + "' stroke-linecap='round'/>")
    } }
    (base, background, marks.join(""), "</svg>").join("")
  } else if pattern == "noise" {
    (
      base, background,
      "<filter id='n'><feTurbulence type='fractalNoise' baseFrequency='0.9' numOctaves='2' stitchTiles='stitch'/><feColorMatrix type='saturate' values='0'/></filter>",
      "<rect x='0' y='0' width='" + str(w) + "' height='" + str(h) + "' fill='" + hex + "' filter='url(#n)' opacity='" + op + "'/>",
      "</svg>",
    ).join("")
  } else if pattern == "vignette" {
    (
      base, background,
      "<defs><radialGradient id='v' cx='50%' cy='50%' r='75%'>",
      "<stop offset='55%' stop-color='" + hex + "' stop-opacity='0'/>",
      "<stop offset='100%' stop-color='" + hex + "' stop-opacity='" + op + "'/>",
      "</radialGradient></defs>",
      "<rect x='0' y='0' width='" + str(w) + "' height='" + str(h) + "' fill='url(#v)'/>",
      "</svg>",
    ).join("")
  } else {
    panic("bg-pattern: unknown pattern \"" + pattern + "\"; use dots | grid | diagonal | rings | cross | noise | vignette")
  }
}

#let bg-pattern(
  pattern: "dots",
  color: none,
  background: none,
  step: 48,
  thickness: 1.5,
  radius: 3,
  opacity: 18%,
  size: sizes.instagram,
  theme: none,
) = {
  let size = _check-size(size)
  let color = if color == none { _tcolor(theme, "dark", rgb("#111111")) } else { color }
  let paper-hex = if background == none { none } else { background.to-hex() }
  if pattern == "noise" {
    // El ruido es un filtro SVG (feTurbulence) y Typst, al exportar a PDF, lo
    // RASTERIZA: una sola imagen de ~4000×5000 px (más su máscara) por
    // página, unos 26 MB, y su tamaño no depende del viewBox sino de lo que
    // mide la imagen en la página. En vez de una imagen del tamaño de la
    // página, una tesela de `_lado-ruido` pt repetida con `tiling`: el SVG ya
    // trae `stitchTiles='stitch'`, así que no hay costura, y el grano es el
    // mismo (mismas unidades, misma frecuencia). El PDF pesa ~1,5 MB.
    let side = _noise-side
    let svg = _svg-patron(side, side, pattern, color.to-hex(), step, thickness, radius, opacity / 1%, none)
    if paper-hex != none { place(rect(width: 100%, height: 100%, fill: background, stroke: none)) }
    place(rect(
      width: 100%, height: 100%, stroke: none,
      fill: tiling(
        size: (side * 1pt, side * 1pt),
        image(bytes(svg.replace("−", "-")), format: "svg", width: side * 1pt, height: side * 1pt),
      ),
    ))
  } else {
    let svg = _svg-patron(size.at(0), size.at(1), pattern, color.to-hex(), step, thickness, radius, opacity / 1%, paper-hex)
    place(image(bytes(svg.replace("−", "-")), format: "svg", width: 100%, height: 100%))
  }
}

// Atajo legible para viñeta (no pide paso/radio).
#let bg-vignette(color: black, intensity: 35%, size: sizes.instagram) = {
  bg-pattern(pattern: "vignette", color: color, opacity: intensity, size: size)
}
