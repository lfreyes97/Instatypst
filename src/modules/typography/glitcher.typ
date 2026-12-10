// ─────────────────────────────────────────────────────────────
//  typography/glitcher.typ — el motor de pasadas y de ajuste de texto
//
//  Un cuerpo, N pasadas de tinta, ajustado a una caja. Es la pieza común de `display-type`
//  (antes `anaglyph`; la capa `texto` y las pasadas de WallTypst). Glitcher maqueta; las pasadas las
//  pinta `effects.layers` (desde dic 2026: antes las pintaba glitcher, arriba a la izquierda). Hereda el vocabulario del
//  prototipo del laboratorio (`.labs/glitcher.typ`, ya retirado del repositorio) (hash, azar, rango) y la semántica de WallTypst
//  (`pasada`, `apilar`, la capa `texto` forma «linea», `en`, `fuente-texto`).
//  Parte del módulo `typography` (lo consume y lo exporta como `glitcher`); no importa nada de Instatypst.
//
//  Una pasada es un diccionario (números = k, la unidad de WallTypst, lado corto / 1000):
//    color      el color de la tinta            opacity  ratio (def. 100 %)
//    stroke     color del contorno | none       width    grosor del contorno, en k (def. 2)
//    fill       relleno sí/no (def. sí, salvo que haya stroke)
//    dx, dy     desplazamiento, en k            long     false: se omite si el texto es largo (`is-long`)
//  Las que no lleven `color` usan el de `base`.
//
//  API:
//    random(key, seed), random-between(key, a, b, seed:)   azar determinista (el de WallTypst)
//    key-words(text, i, n)                      la i-ésima de las n palabras más largas
//    plain(content)                             el texto plano de un contenido
//    line(text, w, h, passes, …)                una línea ajustada al ancho w (y al alto h); `turn` (±90°) y `scale`
//    stacked(text, w, h, passes, …)             la frase repartida en líneas (hasta `lines-max`), cada una a todo el ancho
//    paragraph(text, w, h, passes, …)           la frase como párrafo; baja el tamaño hasta que cabe. `highlight`: una palabra con `mark`
//    longest-word(text), pick-word(text, which) la palabra más larga, o la primera/última
//    glyph(text, passes, …)                     un carácter protagonista con N pasadas; `target-width` lo ajusta a un ancho
//    initial(text)                              la primera letra, en mayúscula
//    bands(text, w, h, fills, inks, indents, …) la frase en bandas de color, una por línea
//    choose(list, key, seed)                    uno de la lista, por clave y semilla
//  Una pasada puede llevar `dx`/`dy` como `(range: (a, b))`: se resuelve con `seed` y `key` (azar determinista).
//    at(cw, ch, x, y, anchor, body, …)          el cuerpo anclado en una caja cw × ch
//    effect                                     estado: auto (las pasadas) | none (plano) | un efecto de `effects`
// ─────────────────────────────────────────────────────────────


#import "/src/modules/helpers/helpers.typ": fit-width, legible, hash, random, random-between, choose
#import "effects.typ" as effects

// el texto plano de un contenido (cuerpo de un elemento)
#let plain(c) = {
  if type(c) == str { c }
  else if c == none { "" }
  else if c.has("text") { c.text }
  else if c.has("children") { c.children.map(plain).join() }
  else if c.has("body") { plain(c.body) }
  else if repr(c.func()) == "space" { " " }
  else { "" }
}

#let _words(t) = t.split(" ").filter(w => w.trim() != "")
#let _clean(w) = w.replace(regex("^[^\p{L}\p{N}]+|[^\p{L}\p{N}]+$"), "")

// las `total` palabras más largas del texto (sin prefijos repetidos), en orden de aparición; la i-ésima (1…total)
#let key-words(t, i, total) = {
  let ws = _words(t).map(_clean).filter(w => w != "")
  let chosen = ()
  for (j, w) in ws.enumerate().sorted(key: ((j, w)) => (-w.clusters().len(), j)) {
    let lw = lower(w)
    if chosen.len() < total and not chosen.any(((_, e)) => lower(e).starts-with(lw) or lw.starts-with(lower(e))) {
      chosen.push((j, w))
    }
  }
  let top = chosen.sorted(key: p => p.first()).map(p => p.last())
  top.at(calc.min(i, top.len()) - 1)
}

// una pasada pintada sobre una línea de texto: WallTypst `pinta-linea`.
// Si la pasada lleva `mark` (un color) y se da `highlight` (una palabra), solo esa palabra usa `mark`.
#let _paint(p, base, k, style, size, txt, highlight: none) = {
  let c = p.at("color", default: base)
  let op = p.at("opacity", default: 100%)
  let st = p.at("stroke", default: none)
  let stroke = if st != none { p.at("width", default: 2) * k + st.transparentize(100% - op) }
  let fill = if p.at("fill", default: st == none) { c.transparentize(100% - op) } else { c.transparentize(100%) }
  let et(f) = (font: p.at("font", default: style.font), size: size, weight: style.weight, style: style.style, tracking: style.tracking,
    fill: f, stroke: stroke, top-edge: style.top-edge, bottom-edge: style.at("bottom-edge", default: "baseline"))
  if highlight != none and "mark" in p {
    let rc = p.mark.transparentize(100% - op)
    txt.split(" ").map(w => text(..et(if _clean(w) == _clean(highlight) { rc } else { fill }), w)).join(text(..et(fill), " "))
  } else { text(..et(fill), txt) }
}

// una línea que ocupa el ancho `w` de su caja (y se achica si no cabe en `h`), con N pasadas.
// `k`: la unidad de WallTypst como longitud. Devuelve un contenido del tamaño de la última pasada.
// los `dx`/`dy` de una pasada pueden ser `(range: (a, b))`: azar determinista por clave y semilla
#let _resolve(passes, key, seed) = passes.enumerate().map(((i, p)) => {
  let out = p
  for name in ("dx", "dy") {
    let v = p.at(name, default: none)
    if type(v) == dictionary and "range" in v {
      out.insert(name, random-between(key + "." + str(i) + "." + name, v.range.at(0), v.range.at(1), seed: seed))
    }
  }
  out
})

// Las pasadas se pintan con `effects.layers` (typography/effects.typ): glitcher maqueta (ajusta el texto a su
// caja, elige palabras, ancla) y `effects` pinta. Una pasada de glitcher (números en k) pasa a una de `layers`
// (longitudes); sin `color`, la de `base`.
#let _layer-pass(p, k, base) = {
  let q = (color: p.at("color", default: base), dx: p.at("dx", default: 0) * k, dy: p.at("dy", default: 0) * k)
  for key in ("opacity", "stroke", "fill", "font") { if key in p { q.insert(key, p.at(key)) } }
  if "stroke" in p { q.insert("thickness", p.at("width", default: 2) * k) }
  q
}

// el cuerpo bajo sus pasadas; la última que lleve `mark` (con `highlight`) es la de encima, con esa palabra
// en su color (`effects.recolor`)
// `effect`: lo que fija quien usa el motor (display-type, opción `effect:`) para todas las pasadas de dentro.
//   auto: las pasadas de cada llamada · none: plano, en el color de la última pasada · una función de
//   `typography.effects` (contenido → contenido): el cuerpo en el color de la última pasada, con ese efecto.
//   Se lee dentro de `context` (todas las formas de glitcher lo son).
#let effect = state("instatypst-glitcher-effect", auto)

#let _inked(ps, k, base, body, highlight: none) = {
  let last = ps.last()
  let fx = effect.get()
  if fx != auto {
    let c = last.at("color", default: base).transparentize(100% - last.at("opacity", default: 100%))
    return if fx == none { text(fill: c, body) } else { text(fill: c, fx(body)) }
  }
  let (under, head) = if highlight != none and "mark" in last {
    let op = last.at("opacity", default: 100%)
    let c = last.at("color", default: base).transparentize(100% - op)
    let m = last.mark.transparentize(100% - op)
    (ps.slice(0, -1), b => text(fill: c, effects.recolor(words: (highlight,), color: m, b)))
  } else { (ps, none) }
  text(fill: base, effects.layers(under.map(p => _layer-pass(p, k, base)), head: head, body))
}

// el texto sin relleno ni trazo (los pone cada pasada); `face: false` deja la familia al contexto, para que
// una pasada pueda traer otra (`font`)
#let _shape(st, size, txt, face: true) = {
  let args = (size: size, weight: st.weight, style: st.style, tracking: st.tracking, top-edge: st.top-edge,
    bottom-edge: st.at("bottom-edge", default: "baseline"))
  if face { text(font: st.font, ..args, txt) } else { text(..args, txt) }
}

#let line(txt, w, h, passes, k, font: "", base: black, weight: "regular", style: "normal", tracking: 0em,
    size-max: 99999, top-edge: "cap-height", align-to: left, is-long: false, turn: 0, scale: 1,
    seed: 1, key: "passes") = context {
  let st = (font: font, weight: weight, style: style, tracking: tracking, top-edge: top-edge)
  // girada 90°, la caja se intercambia; `scale` agranda la caja (WallTypst: `escala` de la capa)
  let (w, h) = if calc.abs(turn) == 90 { (h, w) } else { (w, h) }
  let (w, h) = (w * scale, h * scale)
  // el ancho de la caja
  let sz = calc.min(fit-width(s => _paint((:), black, k, st, s, txt), w), size-max * k)
  let f = calc.min(1, h / sz)
  let ps = _resolve(passes, key, seed)
  let ps = if is-long { ps.filter(p => p.at("long", default: true)) } else { ps }
  let piece = block(above: 0pt, below: 0pt, inset: (top: 0pt),
    align(align-to, box(width: w * f, align(align-to, _shape(st, sz * f, txt)))))
  rotate(turn * 1deg, reflow: true, _inked(ps, k, base, piece))
}

// la frase en `n` líneas de longitud parecida (WallTypst `partir-lineas`)
#let _split-lines(t, n) = {
  let ws = _words(t)
  if n <= 1 or ws.len() <= 1 { return (ws.join(" "),) }
  let total = ws.map(w => w.clusters().len() + 1).sum()
  let target = total / n
  let lines = ()
  let current = ()
  let len = 0
  for w in ws {
    let l = w.clusters().len() + 1
    if current.len() > 0 and len + l / 2 > target and lines.len() < n - 1 { lines.push(current.join(" ")); current = (); len = 0 }
    current.push(w); len += l
  }
  if current.len() > 0 { lines.push(current.join(" ")) }
  lines
}

// la frase apilada: de las opciones de 1 a `lines-max` líneas elige la de mayor área útil; cada línea a todo el ancho
#let stacked(txt, w, h, passes, k, font: "", base: black, weight: "regular", style: "normal", tracking: 0em,
    size-max: 99999, lines-max: 7, lead: 0.12, top-edge: "cap-height", align-to: left, is-long: false,
    seed: 1, key: "passes") = context {
  let st = (font: font, weight: weight, style: style, tracking: tracking, top-edge: top-edge)
  let ps = _resolve(passes, key, seed)
  let ps = if is-long { ps.filter(p => p.at("long", default: true)) } else { ps }
  let s0 = 100pt
  let plan(n) = {
    let ls = _split-lines(txt, n)
    let tm = ls.map(l => calc.min(s0 * (w / measure(_paint((:), black, k, st, s0, l)).width), size-max * k))
    (ls, tm, tm.sum() + tm.slice(1).map(x => x * lead).sum(default: 0pt))
  }
  let area(o) = { let f = calc.min(1, h / o.at(2)); o.at(2) / 1pt * f * f }
  let (lines, sizes, total) = range(1, lines-max + 1).map(plan).sorted(key: area).last()
  let f = calc.min(1, h / total)
  let piece = stack(dir: ttb, spacing: 0pt, ..lines.zip(sizes).enumerate().map(((j, (l, sz))) => {
    let sz = sz * f
    block(above: 0pt, below: 0pt, inset: (top: if j == 0 { 0pt } else { sz * lead }),
      align(align-to, box(width: w * f, align(align-to, _shape(st, sz, l)))))
  }))
  _inked(ps, k, base, piece)
}

// una palabra del texto: "primera", "larga" o "ultima" (WallTypst `desde`)
#let pick-word(t, which) = {
  let ws = _words(t).map(_clean).filter(w => w != "")
  if which == "first" { ws.first() } else if which == "last" { ws.last() } else { ws.sorted(key: w => -w.clusters().len()).first() }
}

// la palabra más larga del texto (la primera si hay empate): WallTypst `desde = larga`
#let longest-word(t) = {
  let ws = _words(t).map(_clean).filter(w => w != "")
  ws.sorted(key: w => -w.clusters().len()).first()
}

// la frase como párrafo: el tamaño baja (×0,95) hasta que cabe en `h`; cada pasada ajusta el suyo (como WallTypst)
#let paragraph(txt, w, h, passes, k, font: "", base: black, weight: "regular", style: "normal", tracking: 0em,
    size: 120, lead: 0.12, top-edge: "cap-height", align-to: left, is-long: false, highlight: none,
    seed: 1, key: "passes") = context {
  let st = (font: font, weight: weight, style: style, tracking: tracking, top-edge: top-edge)
  let ps = _resolve(passes, key, seed)
  let ps = if is-long { ps.filter(p => p.at("long", default: true)) } else { ps }
  let piece(sz) = block(width: w, {
    set par(leading: lead * sz, justify: false)
    align(align-to, _shape(st, sz, txt))
  })
  let sz = size * k
  while sz > 10pt and measure(piece(sz)).height > h { sz = sz * 0.95 }
  _inked(ps, k, base, piece(sz), highlight: highlight)
}

// uno de la lista, por clave y semilla: WallTypst `{ elegir = [...] }`

// un carácter protagonista con N pasadas, sin ajuste: WallTypst capa `glifo`. `size` en k.
#let glyph(txt, passes, k, font: "", base: black, weight: "regular", style: "normal", tracking: 0em, size: 100,
    target-width: none, size-max: 99999, align-to: top + left, size-abs: none, seed: 1, key: "passes") = context {
  let st = (font: font, weight: weight, style: style, tracking: tracking, top-edge: "bounds", bottom-edge: "bounds")
  let ps = _resolve(passes, key, seed)
  // `target-width`: el ancho que debe medir (WallTypst `ancho-w`); el tamaño no pasa de `size-max`; `size-abs`: un tamaño en pt
  let sz = if size-abs == none { size * k } else { size-abs }
  let sz = if target-width == none { sz } else {
    calc.min(sz * (target-width / measure(_paint((:), black, k, st, sz, txt)).width), size-max * k)
  }
  // la caja mide el cuerpo en su familia (como antes la última pasada) y las pasadas se apoyan arriba a la izquierda
  let m = measure(_shape(st, sz, txt))
  box(width: m.width, height: m.height, place(top + left, {
    set text(font: st.font)
    _inked(ps, k, base, _shape(st, sz, txt, face: false))
  }))
}

// la primera letra del texto, en mayúscula (WallTypst `desde = initial`)
#let initial(t) = {
  let c = t.clusters().find(c => c.match(regex("\p{L}")) != none)
  if c == none { none } else { upper(c) }
}

// la frase en bandas de color, una por línea, con sangría; el texto de cada banda se lee sobre su fondo.
// `fills`/`inks`/`indents` se repiten cíclicamente (`indents` en k). WallTypst forma `bandas`.
#let bands(txt, w, h, fills, inks, indents, k, font: "", fallback: black, pad: 0.28, sep: 0.12, size-max: 99999,
    lines-max: 6, weight: "regular", style: "normal", tracking: 0em) = context {
  let est(sz, f) = (font: font, size: sz, weight: weight, style: style, tracking: tracking, fill: f,
    top-edge: "cap-height", bottom-edge: "baseline")
  let indent(i) = indents.at(calc.rem(i, indents.len())) * k
  let plan(n) = {
    let ls = _split-lines(txt, n)
    let s0 = 100pt
    let widths = ls.map(l => measure(text(..est(s0, black), l)).width + 2 * pad * s0)
    let sz-w = calc.min(..ls.enumerate().map(((i, l)) => s0 * ((w - indent(i)) / widths.at(i))))
    let sz-h = h / (ls.len() * (1 + 2 * pad * 0.8 + sep))
    (ls, calc.min(sz-w, sz-h, size-max * k))
  }
  let (ls, sz) = range(1, lines-max + 1).map(plan).sorted(key: p => p.at(1)).last()
  stack(dir: ttb, spacing: sz * sep, ..ls.enumerate().map(((i, l)) => {
    let fill = fills.at(calc.rem(i, fills.len()))
    std.pad(left: indent(i), box(fill: fill, inset: (x: sz * pad, y: sz * pad * 0.8),
      text(..est(sz, legible(inks.at(calc.rem(i, inks.len())), fill, fallback, sz)), l)))
  }))
}

#let _factor(a) = (
  if a == "left" or a.ends-with("left") { 0 } else if a == "right" or a.ends-with("right") { 1 } else { 0.5 },
  if a.starts-with("top") { 0 } else if a.starts-with("bottom") { 1 } else { 0.5 },
)

// el cuerpo anclado en una caja cw × ch (WallTypst `en`): (x, y) en fracciones de la caja
#let at(cw, ch, x, y, anchor, body, dx: 0pt, dy: 0pt) = context {
  let (fx, fy) = _factor(anchor)
  let s = measure(body)
  place(top + left, dx: x * cw - s.width * fx + dx, dy: y * ch - s.height * fy + dy, body)
}
