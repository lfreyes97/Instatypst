// ─────────────────────────────────────────────────────────────
//  tabletop/scene.typ — la foto: madera, viñeteo, luz y la hoja sobre la mesa
//
//    params(who, named)            los parámetros con sus valores por defecto (rechaza los desconocidos)
//    geometry(orientation, a, art) toda la geometría de la hoja, en pt del artboard
//    background(a, g, c)           la madera, el viñeteo y la hoja (de página entera)
//    book-style(c, f, size, leading, body)   la composición del cuerpo de la hoja
//
//  El artboard manda: la cámara calcula el encuadre en milímetros (camera.typ) y
//  todo se escala con z = min(ancho / lienzo, alto / lienzo): la hoja entera
//  cabe siempre y la madera cubre el resto.
//
//  Los roles de color `c`: paper, ink, quiet, accent, guide y los propios
//  de la hoja (edge, title, code, code-guide, link). Las fuentes `f`: body,
//  title, smallcaps, mono (listas de familias).
// ─────────────────────────────────────────────────────────────

#import "camera.typ": compute-camera, paper-dims, table-margin
#import "paper.typ": draw-paper

// Las maderas de fábrica: rutas (no `read`), para que importar el recurso no falle
// en el paquete publicado, que no las trae (typst.toml las excluye: viven en el
// repositorio). Sin ellas hay que pasar `wood:` con bytes. Cada una trae su
// versión suave, para cuando la cámara está lejos.
#let _woods = (
  vertical: (sharp: "assets/table1.jpg", soft: "assets/table1-suave.jpg"),
  landscape: (sharp: "assets/table-h.jpg", soft: "assets/table-h-suave.jpg"),
)

#let defaults = (
  wood: none,                      // none = la de fábrica; o bytes
  blur: auto,                      // auto = suave si la cámara está a más de 50 cm; true / false
  paper-size: "a5",                // la hoja interna: a3 · a4 · a5 · a6 · letter · (ancho, alto)
  table-margin: (x: 14mm, y: 14mm),// mesa que sobra alrededor de la hoja base
  inset: (x: 16mm, y: 13mm),       // aire entre el borde de la hoja y el texto
  angle: 0.55deg,                  // inclinación de la hoja
  paper: auto,                     // color del papel; auto = el del tema
  paper-edge: auto,                // borde del papel; auto = el del tema
  text-size: 11pt,
  leading: 0.68em,
  scale-text: true,                // el texto se achica con la hoja cuando la cámara se aleja
  vignette: true,
  light: 45deg,                    // hacia dónde viaja la luz (0deg →, 90deg ↓)
  curvature: 0.5,                  // 0–1: la banda de sombra del alabeo
  grain: 0.6,                      // 0–1: grano y manchas del papel
  edge: 0.3,                       // 0–1: irregularidad del corte
  seed: 3,                         // cambia el dibujo del grano y del corte
  focal-length: 50mm,              // 24 mm gran angular · 50 mm normal · 85 mm retrato
  distance: 250mm,                 // Z: 100 mm = 10 cm (hoja grande) … 600 mm = 60 cm (pequeña)
  sensor-size: 36mm,
)

// Lee los parámetros nombrados y avisa de los que no existen.
#let params(who, named) = {
  for k in named.keys() {
    if k not in defaults {
      panic(who + ": parámetro desconocido `" + k + "` — válidos: " + defaults.keys().join(", "))
    }
  }
  defaults + named
}

// La hoja base según la orientación, en (ancho, alto).
#let _dims(orientation, paper-size) = {
  let (w, h) = paper-dims(paper-size)
  let (short, long) = (calc.min(w, h), calc.max(w, h))
  if orientation == "vertical" { (short, long) }
  else if orientation == "landscape" { (long, short) }
  else { (short, short) }
}

// La orientación que pide un artboard (en pt o px): apaisado, casi cuadrado o vertical.
#let orientation-of(width, height) = {
  let r = width / height
  if r > 1.15 { "landscape" } else if r > 0.9 { "square" } else { "vertical" }
}

// Toda la geometría de una hoja, calculada una sola vez, en pt del artboard.
#let geometry(orientation, a, art) = {
  let base = _dims(orientation, a.paper-size)
  let cam = compute-camera(
    focal-length: a.focal-length, distance: a.distance, sensor-size: a.sensor-size,
    paper: base, angle: a.angle, margin: a.table-margin,
  )
  let s = cam.scale
  let k = cam.perspective
  let (vw, vh) = (base.at(0) * s, base.at(1) * s)   // la hoja visible; vw es el ancho medio
  let ins = table-margin(a.inset)
  let (ix, iy) = (ins.x * s, ins.y * s)
  let (hx, hy) = (vw * (1 - k) / 2 - ix, vh / 2 - iy)
  // Con la hoja rotada, el texto recto cabe en un rectángulo (tx, ty) tal que
  // sus esquinas queden a `inset` del borde torcido:
  //   tx·cos + ty·sin = hx ,  tx·sin + ty·cos = hy
  let c = calc.abs(calc.cos(a.angle))
  let sn = calc.abs(calc.sin(a.angle))
  let det = c * c - sn * sn
  let (tx, ty) = ((hx * c - hy * sn) / det, (hy * c - hx * sn) / det)
  // z: del lienzo de la cámara al artboard (la hoja entera cabe)
  let z = calc.min(art.at(0) / cam.crop-width, art.at(1) / cam.crop-height)
  (
    cam: cam, k: k, z: z,
    vw: vw * z, vh: vh * z,
    // el recto de texto en una página que fluye (márgenes de la página)
    margin: (x: art.at(0) / 2 - tx * z, y: art.at(1) / 2 - ty * z),
    // el recto de texto cuando gira con la hoja
    box: (2 * hx * z, 2 * hy * z),
    size: (if a.scale-text { a.text-size * s } else { a.text-size }) * z,
  )
}

// El fondo de la foto: madera, viñeteo y la hoja, a página entera.
#let background(orientation, a, g, c) = {
  let m = _woods.at(if orientation == "landscape" { "landscape" } else { "vertical" })
  let soft = if a.blur == auto { g.cam.blur > 0mm } else { a.blur }
  let photo = if a.wood != none { a.wood } else if soft { m.soft } else { m.sharp }
  {
    place(top + left, image(photo, width: 100%, height: 100%, fit: "cover"))
    if a.vignette {
      place(top + left, rect(width: 100%, height: 100%, fill: gradient.radial(
        center: (50%, 50%), radius: 85%, focal-center: (50%, 50%), focal-radius: 12%,
        rgb("#00000000"), rgb("#00000000"), rgb("#1a120800"), rgb("#0f0a00aa"),
      )))
      // la luz de la ventana, en la dirección `light`
      place(top + left, rect(width: 100%, height: 100%, fill: gradient.linear(
        rgb("#ffffff12"), rgb("#00000000"), rgb("#00000026"), angle: a.light,
      )))
    }
    place(center + horizon, rotate(a.angle, draw-paper(
      g.vw, g.vh,
      paper: if a.paper == auto { c.paper } else { a.paper },
      stroke-color: if a.paper-edge == auto { c.edge } else { a.paper-edge },
      perspective: g.k,
      // la luz se da respecto de la foto: en el marco de la hoja gira con ella
      light: a.light - a.angle,
      curvature: a.curvature, grain: a.grain, edge: a.edge, seed: a.seed,
    )))
  }
}

// Reglas de composición para el cuerpo de la hoja. `size` es el cuerpo ya
// escalado por la cámara.
#let book-style(c, f, size, leading, body) = {
  set text(font: f.body, size: size, fill: c.ink, lang: "es", hyphenate: true)
  set par(leading: leading, justify: true, spacing: 0.9em, first-line-indent: 1.2em)
  set heading(numbering: none)
  show heading.where(level: 1): it => {
    set par(first-line-indent: 0em)
    set text(font: f.title, weight: "bold", size: 1.45em, fill: c.title)
    block(width: 100%, inset: (bottom: 0.25em), stroke: (bottom: (paint: c.guide, thickness: 0.7pt)), spacing: 1.4em, it.body)
    v(0.35em)
  }
  show heading.where(level: 2): it => {
    set par(first-line-indent: 0em)
    set text(font: f.title, weight: "semibold", size: 1.14em, fill: c.title.lighten(15%))
    block(spacing: 1.1em, above: 1.2em, below: 0.6em, it.body)
  }
  show heading.where(level: 3): it => {
    set par(first-line-indent: 0em)
    set text(font: f.title, weight: "semibold", size: 1em, fill: c.quiet, style: "italic")
    block(spacing: 1em, it.body)
  }
  show link: set text(fill: c.link)
  show raw: set text(font: f.mono, size: 0.86em, fill: c.quiet)
  set raw(block: false, align: left)
  show raw.where(block: true): it => block(
    width: 100%, fill: c.code, inset: 0.7em, radius: 0pt,
    stroke: (paint: c.code-guide, thickness: 0.5pt),
    text(font: f.mono, size: 0.84em, it.text),
  )
  show figure: set block(spacing: 1em)
  show figure.caption: it => {
    set par(first-line-indent: 0em, justify: false, leading: 0.55em)
    set text(size: 0.78em, fill: c.quiet, style: "italic")
    align(center, it)
  }
  set list(marker: text(fill: c.quiet.lighten(30%), [--]), indent: 1.2em, body-indent: 0.6em)
  set enum(numbering: "1.", indent: 1.2em, body-indent: 0.6em)
  show footnote.entry: set text(size: 0.75em, fill: c.quiet)
  set footnote.entry(separator: line(length: 22%, stroke: (paint: c.guide, thickness: 0.5pt)), gap: 0.9em, clearance: 1.2em)
  show quote: it => {
    set par(first-line-indent: 0em)
    set text(fill: c.quiet, style: "italic")
    block(inset: (left: 0.9em, top: 0.35em, bottom: 0.35em), stroke: (left: (paint: c.guide, thickness: 2.2pt)), it.body)
  }
  body
}

// ── piezas sueltas, para usar dentro del cuerpo de una hoja ──

// Una notita torcida, sin sombra.
#let note(angle: -0.7deg, inset: 0.9em, radius: 0pt, paper: rgb("#fffdf5"), edge: rgb("#e6dcc0"), body) = rotate(angle, rect(
  width: 100%, inset: inset, radius: radius, fill: paper,
  stroke: (paint: edge, thickness: 0.5pt),
  body,
))

// Una lámina impresa (una imagen, o cualquier contenido) sobre la hoja: un
// borde de papel fotográfico y una leve inclinación.
#let print(content, width: 100%, angle: 0.4deg, border: 1.6mm, paper: rgb("#fcfaf4"), stroke-color: rgb("#d9d2c0")) = {
  align(center, rotate(angle, block(
    width: width, fill: paper, inset: border, stroke: (paint: stroke-color, thickness: 0.5pt),
    { set image(width: 100%); content },
  )))
}
