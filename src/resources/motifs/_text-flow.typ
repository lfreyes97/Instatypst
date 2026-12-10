// ─────────────────────────────────────────────────────────────
//  motifs/_text-flow.typ — la capa de texto de tiles y mosaic (v1 carteles/_texto.typ)
//
//  Título en negrita, párrafo en gris, una palabra pesada apilada (dos letras
//  por línea) y una línea de autor. Cada preset decide DÓNDE van, con una
//  `zone`, y a qué escala, con `k`; aquí está lo que no cambia: las alturas de
//  letra se ajustan midiendo la tipografía (la misma altura de mayúscula sea
//  cual sea la fuente) y cada pieza se achica si no cabe en su caja.
//  `text-layer` usa cajas fijas (tiles); `resolve-block` busca el sitio a
//  partir de los obstáculos del arte (mosaic).
//
//  Privado de `resources/motifs/`: lo usan mosaic y tiles. Viene de v1
//  (carteles/_texto.typ). Cambios: el autoajuste de altura ya no es el
//  `ajustar-alto` de v1 sino el `ctx.fit-down` del scaffold, que `text-layer`
//  recibe en `fit-down:` (idéntico: mismo bucle, `min:` en vez de `minimo:`), y
//  los nombres, en inglés desde dic 2026.
// ─────────────────────────────────────────────────────────────
#import "_obstacles.typ": free, ob-box, draw-obstacles

// Un texto cuya altura de mayúscula mide `cap` unidades (con `L`, la medida
// del preset), sea cual sea la tipografía; `f` (por defecto 1) lo achica
// proporcionalmente. Usar dentro de `context`.
#let _cap-h(L, cap, f: 1, ..args, body-text) = {
  let ref = measure(text(size: 100pt, top-edge: "cap-height", bottom-edge: "baseline", ..args, [H])).height
  text(size: f * L(cap) / (ref / 100pt), top-edge: "cap-height", bottom-edge: "baseline", ..args, body-text)
}

// La palabra de la pila, en líneas de dos letras.
#let _pile-lines(closer) = {
  let flat = if type(closer) == str { closer } else if closer.has("text") { closer.text } else {
    panic("`conclusion` is a word (str or plain text), not " + repr(closer))
  }
  let letters = upper(flat).clusters()
  range(0, letters.len(), step: 2).map(i => letters.slice(i, calc.min(i + 2, letters.len())).join())
}

// ── capa-texto ──────────────────────────────────────────────
//   L, X, Y   las funciones del preset: una medida de su lámina de
//             referencia a pt, y una posición (x o y) a pt de la página
//   tinta, suave   colores del título y la pila / del párrafo
//   zona      dónde va cada pieza, en unidades de la lámina del preset:
//               titulo   (x, y, ancho)   y = arriba de las mayúsculas; el
//                        título se achica si pasa de `ancho`
//               parrafo  (x, y, ancho, alto, alto-autor)   la caja del
//                        párrafo; con `autor` se usa `alto-autor`
//               pila     (derecha, y, alto)   borde derecho y arriba de la
//                        pila; si no cabe en `alto`, se escala entera
//               autor    (x, y)
//   k         escala de los tamaños: 1 = los de la lámina de `teselas`
//             (300 de ancho); una lámina de 802 de ancho usa k = 2,675
//   cuerpo    tamaño máximo del párrafo, en unidades de la lámina del preset
//   fuente    tipografía de la capa (auto = la del contenedor)
//   fit-down  el `ctx.fit-down` del scaffold (hacer, desde, alto, min:, paso:)
#let text-layer(
  L, X, Y,
  ink, quiet,
  zone,
  k: 1,
  tag: none,
  phrase: none,
  closer: none,
  author: none,
  body-size: 7.4,
  font: auto,
  fit-down: none,
) = context {
  // La capa fija su propio espaciado y tipografía: no hereda los del preset
  // (mosaico pone `tracking: 0.65em` a sus rótulos, y aquí no debe llegar).
  set text(tracking: 0em, weight: 400)
  set text(font: font) if font != auto
  let cap-h(cap, f: 1, ..args, body-text) = _cap-h(L, cap, f: f, ..args, body-text)

  // título (se achica si no cabe en su ancho: no llega a la pila)
  if tag != none {
    let z = zone.title-text
    let ta = (weight: 800, tracking: 0em, fill: ink)
    let cap = 13.7 * k
    let w = measure(cap-h(cap, ..ta, upper(tag))).width
    let f = if w > L(z.width) { L(z.width) / w } else { 1 }
    place(top + left, dx: X(z.x), dy: Y(z.y + cap * (1 - f)), cap-h(cap, f: f, ..ta, upper(tag)))
  }

  // palabra pesada, apilada a la derecha: dos letras por línea. (La
  // referencia parte «DE / SI / G / N» según el ancho de sus letras, que
  // cambia con la tipografía; dos por línea no depende de ella.) Con la
  // caja de línea = altura de mayúscula, `leading` es el hueco exacto.
  if closer != none {
    let z = zone.pile
    let lines = _pile-lines(closer)
    let (cap, step) = (18.4 * k, 23.5 * k)
    // si la pila no cabe en `alto`, todo se escala junto
    let f = calc.min(1, z.height / ((lines.len() - 1) * step + cap))
    place(top + left, dx: X(z.right-x) - L(60 * k), dy: Y(z.y),
      block(width: L(60 * k), align(right, par(leading: L((step - cap) * f), justify: false,
        cap-h(cap, f: f, weight: 800, fill: ink, lines.join(linebreak()))))))
  }

  // párrafo: se achica para caber; con `autor`, deja sitio a su línea
  if phrase != none {
    let z = zone.paragraph
    let room = L(if author == none { z.height } else { z.author-height })
    let paragraph(c) = block(width: L(z.width), text(size: c, weight: 400, fill: quiet, par(leading: 0.5em, justify: false, phrase)))
    let c = fit-down(paragraph, L(body-size), room, min: L(5 * k), step: L(0.2 * k))
    place(top + left, dx: X(z.x), dy: Y(z.y), paragraph(c))
  }

  if author != none {
    let z = zone.author
    place(top + left, dx: X(z.x), dy: Y(z.y),
      text(size: L(7 * k), weight: 700, tracking: 0.12em, fill: ink, upper(author)))
  }
}

// ── bloque-texto ────────────────────────────────────────────
// La misma capa (título, párrafo, pila), pero para un preset cuyo arte no
// deja una franja fija: en vez de cajas a ojo recibe el arte como
// `obstaculos` (ver _obstacles.typ) y una lista de `planes`, y cada pieza toma
// la mayor caja libre a partir de su ancla. Gana el primer plan en el que
// todo cabe con el párrafo a `minimo` o más; si ninguno, error (no se pisa
// el arte ni se baja del mínimo legible).
//   planes      lista de (pila: …, columna: …), en unidades de la lámina:
//                 pila     (x, y, ancla)  x = borde derecho; ancla "arriba"
//                          (y = arriba) o "centro" (y = el centro); none =
//                          este plan no lleva pila
//                 columna  (x, y, alinear, ancla, hasta)  título encima del
//                          párrafo. x = el borde fijo ("izquierda": el de la
//                          izquierda), y = arriba ("arriba") o abajo ("abajo")
//                          del bloque; el ancho crece desde x hasta `hasta`
//                          mientras haya sitio
//   obstaculos  lo que el texto no puede tocar (cada uno con su aire)
//   limites     (x0, y0, x1, y1): la caja dentro de la que va todo
//   cuerpo, minimo   tamaño máximo y mínimo del párrafo (unidades)
//   junta       aire entre la pila y la columna
//   guias       true: dibuja los obstáculos y las cajas (para depurar)
//   quien       nombre del preset, para el mensaje de error
//   pila-min    lo más que puede achicarse la pila (fracción de su tamaño)
//   probar      true: no dibuja ni da error; devuelve si el texto cabe (para
//               que el preset pruebe varias escalas del arte). Así, sin el
//               `context` de `bloque-texto`: se llama dentro de uno.
#let resolve-block(
  L, X, Y,
  ink, quiet,
  plans, obstacles, bounds,
  k: 1,
  tag: none,
  phrase: none,
  closer: none,
  body-size: 7.4,
  min-size: 5,
  seam: 24,
  font: auto,
  guides: false,
  caller: "text-block",
  pile-min: 0.45,
  try-fit: false,
) = {
  // (`measure` no ve los `set` de este mismo bloque: cada texto lleva su
  // tipografía y su espaciado explícitos, para medir lo mismo que se dibuja)
  let fu = if font != auto { (font: font) } else { (:) }
  let u = L(1)
  let cap-h(cap, f: 1, ..args, body-text) = _cap-h(L, cap, f: f, tracking: 0em, ..fu, ..args, body-text)

  // medidas naturales (f = 1), en unidades de la lámina. Si el mínimo legible
  // sube el párrafo por encima de `cuerpo` (un formato en el que la lámina
  // queda chica), el título sube con él para no perder la jerarquía (la
  // pila no: ya es mucho más grande que el párrafo, y quitaría el ancho).
  let cmax = calc.max(body-size, min-size)
  let g = calc.sqrt(cmax / body-size)
  let ta = (weight: 800, fill: ink)
  let tcap = 13.7 * k * g
  let tw = if tag == none { 0 } else { measure(cap-h(tcap, ..ta, upper(tag))).width / u }
  // la palabra más ancha del título: hasta ahí puede partirse en líneas
  let tplain = if tag == none { none } else if type(tag) == str { tag } else if tag.has("text") { tag.text } else { none }
  let tpal = if tplain == none { tw } else {
    calc.max(..tplain.split(" ").filter(x => x != "").map(x => measure(cap-h(tcap, ..ta, upper(x))).width / u))
  }
  let tlead = 0.3 // interlínea del título partido, en alturas de mayúscula
  let title-c(w, ft, al) = block(width: L(w), align(al,
    par(leading: L(tlead * tcap * ft), justify: false, cap-h(tcap, f: ft, ..ta, upper(tag)))))
  let lines = if closer == none { () } else { _pile-lines(closer) }
  let (pcap, pstep) = (18.4 * k, 23.5 * k)
  let pile-c(f) = cap-h(pcap, f: f, weight: 800, fill: ink, lines.join(linebreak()))
  let pw = if closer == none { 0 } else { measure(pile-c(1)).width / u }
  let ph = if closer == none { 0 } else { (lines.len() - 1) * pstep + pcap }
  let paragraph(c, w, al) = block(width: L(w), text(size: L(c), weight: 400, tracking: 0em, ..fu, fill: quiet,
    align(al, par(leading: 0.5em, justify: false, phrase))))
  let pair-height(c, w) = measure(paragraph(c, w, left)).height / u
  let sep = 0.6 // hueco título-párrafo, en alturas de mayúscula del título

  // ── la pila: la mayor escala (≤ fmax) con la que su caja está libre ──
  let put-pile(p, obs, fmax) = {
    let container(f) = {
      let (w, h) = (f * pw, f * ph)
      let y0 = if p.at("anchor", default: "top") == "center" { p.y - h / 2 } else { p.y }
      (p.x - w, y0, p.x, y0 + h)
    }
    let fmin = pile-min
    if free(container(fmax), obs, bounds) { return (f: fmax, container: container(fmax)) }
    if not free(container(fmin), obs, bounds) { return none }
    let (a, b) = (fmin, fmax)
    for _ in range(10) {
      let m = (a + b) / 2
      if free(container(m), obs, bounds) { a = m } else { b = m }
    }
    (f: a, container: container(a))
  }

  // ── el título en un ancho w: en una línea si cabe; si no, en dos (sin
  // partir palabras); si ni así, se achica (hasta un 40 %) ──
  let title-text(w, ft0) = {
    if tw * ft0 <= w { return (ft: ft0, h: tcap * ft0, w: tw * ft0, broken: false) }
    let ft = ft0
    while ft >= 0.4 {
      if tpal * ft <= w {
        let h = measure(title-c(w, ft, left)).height / u
        if h <= (2 + tlead) * tcap * ft + 0.5 { return (ft: ft, h: h, w: w, broken: true) }
      }
      ft = ft * 0.92
    }
    none
  }

  // ── la columna: título y párrafo con el párrafo a cuerpo `c` ──
  let put-column(col, obs, c, ft0) = {
    let flush-left = col.at("align", default: "left") == "left"
    let above = col.at("anchor", default: "top") == "top"
    let wlim = calc.abs(col.to - col.x)
    let xr(w) = if flush-left { (col.x, col.x + w) } else { (col.x - w, col.x) }
    // las alturas para un ancho w
    let gauge(w) = {
      let t = if tag == none { none } else { title-text(w, ft0) }
      if tag != none and t == none { return none }
      let ht = if t == none { 0 } else { t.h }
      let hp = if phrase == none { 0 } else { pair-height(c, w) }
      let gap = if t != none and phrase != none { sep * tcap * t.ft } else { 0 }
      (t: t, ht: ht, hp: hp, gap: gap)
    }
    // cajas para un ancho w y unas alturas dadas
    let boxes(w, m) = {
      let h = m.ht + m.gap + m.hp
      let y0 = if above { col.y } else { col.y - h }
      let t = if m.t == none { none } else { let (a, b) = xr(calc.min(w, m.t.w)); (a, y0, b, y0 + m.ht) }
      let q = if phrase == none { none } else { let (a, b) = xr(w); (a, y0 + m.ht + m.gap, b, y0 + h) }
      (t, q)
    }
    let vale(cs) = cs.all(x => x == none or free(x, obs, bounds))
    let wmin = if phrase == none { 0 } else { 10 * c }
    let w = wlim
    for _ in range(10) {
      let m = gauge(w)
      if m == none { return none }
      let cs = boxes(w, m)
      if vale(cs) {
        return (c: c, w: w, t: m.t, title-text: cs.at(0), paragraph: cs.at(1), flush-left: flush-left)
      }
      // el mayor ancho libre con estas alturas
      if not vale(boxes(wmin, m)) { return none }
      let (a, b) = (wmin, w)
      for _ in range(11) {
        let x = (a + b) / 2
        if vale(boxes(x, m)) { a = x } else { b = x }
      }
      if a >= w - 0.01 { return none }
      w = a
    }
    none
  }

  // tamaños del párrafo a probar: de `cmax` a `minimo`; luego, ya en el
  // mínimo, el título cede (hasta un 60 %) antes de rendirse
  let trials = ()
  let n = calc.max(1, calc.ceil((cmax - min-size) / (0.5 * k)))
  for i in range(n + 1) { trials.push((cmax - (cmax - min-size) * i / n, 1)) }
  if tag != none and phrase != none { for ft in (0.85, 0.7, 0.6) { trials.push((min-size, ft)) } }

  // en cada plan, la pila primero (toma su sitio) y luego la columna; si la
  // columna no cabe, la pila cede (se achica) y se vuelve a probar
  let resolve(plan) = {
    for fmax in (1, 0.8, 0.65, 0.5).filter(f => f >= pile-min) {
      let obs = obstacles
      let pile = none
      if closer != none {
        if plan.at("pile", default: none) == none { return none }
        pile = put-pile(plan.pile, obs, fmax)
        if pile == none { return none }
        obs = obs + (ob-box(pile.container, air: seam),)
      }
      if tag == none and phrase == none { return (pile: pile, col: none) }
      for (c, ft0) in trials {
        let r = put-column(plan.column, obs, c, ft0)
        if r != none { return (pile: pile, col: r) }
      }
      if closer == none or pile.f < fmax { return none }
    }
    none
  }

  let done = none
  for plan in plans {
    done = resolve(plan)
    if done != none { break }
  }
  if try-fit { return done != none }
  if done == none {
    panic(caller + ": the text does not fit without overlapping the art with the paragraph at " + str(calc.round(min-size * u / 1pt, digits: 1))
      + " px or more. Shorten `main` or `tag`, drop `conclusion`, use another artboard or variant, or lower `main.min-size`.")
  }

  // ── dibujo ──
  if done.pile != none {
    let (f, container) = (done.pile.f, done.pile.container)
    place(top + left, dx: X(container.at(0) - 2), dy: Y(container.at(1)),
      block(width: L(container.at(2) - container.at(0) + 2), align(right,
        par(leading: L((pstep - pcap) * f), justify: false, pile-c(f)))))
  }
  let col = done.col
  if col != none {
    if col.title-text != none {
      let t = col.title-text
      place(top + left, dx: X(if col.flush-left { t.at(0) } else { t.at(0) - 2 }), dy: Y(t.at(1)),
        title-c(t.at(2) - t.at(0) + 2, col.t.ft, if col.flush-left { left } else { right }))
    }
    if col.paragraph != none {
      let q = col.paragraph
      place(top + left, dx: X(q.at(0)), dy: Y(q.at(1)), paragraph(col.c, col.w, if col.flush-left { left } else { right }))
    }
  }
  if guides {
    draw-obstacles(obstacles, X, Y, L)
    let boxes = (if done.pile != none { done.pile.container },) + if col != none { (col.title-text, col.paragraph) } else { () }
    draw-obstacles(boxes.filter(x => x != none).map(x => ob-box(x)), X, Y, L, color: blue)
  }
}

// La capa, dibujada (con su propio `context`): ver `resolver-bloque`.
#let text-block-fn(..args) = context resolve-block(..args)
