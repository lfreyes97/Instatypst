// ─────────────────────────────────────────────────────────────
//  resources/motifs/_work-area.typ — el área de trabajo y la lámina encajada
//
//  Copia de dos piezas de v1 (carteles/_base.typ) que el scaffold no tiene:
//  `work-area` (v1 `area-trabajo`: el rectángulo de la página que usa el preset)
//  y `fit-in` (v1 `encajar`: una lámina de referencia escalada y apoyada dentro
//  de un rectángulo). Lo único distinto: la medida del artboard está en línea.
//  Las usan mosaic y social-quote; el resto de `_base.typ` (dimensions,
//  scale-factor, fit-height, size-to-width) lo cubre el scaffold.
// ─────────────────────────────────────────────────────────────

// ── el área de trabajo ──
// Un preset de lámina no tiene por qué usar la página entera: `area` acota el
// rectángulo dentro del que van el arte y el texto, y el resto queda libre
// (solo el color de fondo).
//   area   fracción de la página: 1 (o 100 %) = toda; un número o un ratio
//          (0,7 · 70 %) para los dos lados; un par (ancho, alto) para cada uno
//   ancla  dónde va el área en la página, y la lámina dentro del área: una
//          alineación (center + horizon, top, bottom + left…); el eje que no
//          se da queda centrado
#let _fraction(f, caller) = {
  let v = if type(f) == ratio { f / 100% } else { f }
  if type(v) not in (int, float) or v <= 0 or v > 1 {
    panic(caller + ": `area` is a fraction above 0 and up to 1 (or up to 100%), not " + repr(f))
  }
  v
}
// (fx, fy): 0 = a la izquierda / arriba, 0,5 = centrado, 1 = a la derecha / abajo
#let _anchor(anchor) = {
  let fx = (left: 0, center: 0.5, right: 1)
  let fy = (top: 0, horizon: 0.5, bottom: 1)
  let x = if anchor.x == none { 0.5 } else { fx.at(repr(anchor.x), default: 0.5) }
  let y = if anchor.y == none { 0.5 } else { fy.at(repr(anchor.y), default: 0.5) }
  (x, y)
}

// El rectángulo de trabajo (x, y, ancho, alto), en pt, de un formato en px.
#let work-area(artboard, area: 1, anchor: center + horizon, caller: "area") = {
  if type(anchor) != alignment {
    panic(caller + ": `anchor` is an alignment (center, top, bottom + left…), not " + repr(anchor))
  }
  if type(area) == array and area.len() != 2 {
    panic(caller + ": `area` como par es (ancho, alto), no " + repr(area))
  }
  let (width, height) = (artboard.at(0) * 1pt, artboard.at(1) * 1pt)
  let (fw, fh) = if type(area) == array { area.map(f => _fraction(f, caller)) } else {
    let f = _fraction(area, caller)
    (f, f)
  }
  let (w, h) = (width * fw, height * fh)
  let (ax, ay) = _anchor(anchor)
  ((width - w) * ax, (height - h) * ay, w, h)
}

// Una lámina de `base` (px) encajada en un rectángulo (x, y, ancho, alto) en
// pt: escala con el lado menor y se apoya según `ancla` en el lado que sobra.
// `escala` (≤ 1) la achica dentro del rectángulo. Devuelve (ox, oy, s): la
// esquina de la lámina en la página y su escala (una medida u de la lámina
// mide u · s pt).
#let fit-in(rect, base, anchor: center + horizon, scale-factor: 1) = {
  let (x, y, w, h) = rect
  let s = calc.min(w / 1pt / base.at(0), h / 1pt / base.at(1)) * scale-factor
  let (ax, ay) = _anchor(anchor)
  (x + (w - base.at(0) * s * 1pt) * ax, y + (h - base.at(1) * s * 1pt) * ay, s)
}
