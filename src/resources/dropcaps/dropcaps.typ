// Sin imports: el estilo "theme" lee los roles de un tema de V2 (`accent`, `ink`) que
// pasa quien llama; hasta dic 2026 leía el `theme` de v1 (modules/theme-v1, retirado).

#let _splittable = (strong, emph, underline, stroke, overline, highlight, smallcaps)
#let _space = [ ].func()

#let _join(children) = if children.len() == 0 { [] } else { children.join() }

#let _with-label((first, second), tag) = {
  if tag == none {
    (first, second)
  } else if second != none {
    (first, [#second#tag])
  } else if first != none {
    ([#first#tag], second)
  } else {
    (none, none)
  }
}

#let _to-text(c) = {
  if c == none {
    ""
  } else if type(c) == str {
    c
  } else if c.has("text") {
    _to-text(c.text)
  } else if c.has("child") {
    _to-text(c.child)
  } else if c.has("children") {
    c.children.map(_to-text).join()
  } else if c.func() in _splittable {
    _to-text(c.body)
  } else if c.func() == smartquote {
    if c.double { "\"" } else { "'"}
  } else if c.func() == [ ].func() {
    " "
  } else {
    ""
  }
}

#let _points(c) = {
  if c == none {
    0
  } else if type(c) == str {
    c.split(" ").len() - 1
  } else if c.has("text") {
    _points(c.text)
  } else if c.has("child") {
    _points(c.child)
  } else if c.has("children") {
    c.children.map(_points).sum(default: 0)
  } else if c.func() in _splittable {
    _points(c.body)
  } else if c.func() in (_space, linebreak, parbreak) {
    1
  } else {
    0
  }
}

#let _split(c, index) = {
  if c == none {
    return (none, none, none)
  }
  if index > _points(c) {
    return (c, none, none)
  }
  if index < 0 {
    return _split(c, calc.max(0, _points(c) + index + 1))
  }

  if type(c) == str {
    let words = c.split(" ")
    return (words.slice(0, index).join(" "), words.slice(index).join(" "), " ")
  }

  if c.has("text") {
    let (text: body-text, ..fields) = c.fields()
    let tag = if c.has("label") { c.label } else { none }
    let rebuild(it) = if it != none { c.func()(..fields, it) }
    let (a, b, sep) = _split(body-text, index)
    return (.._with-label((rebuild(a), rebuild(b)), tag), sep)
  }

  if c.func() in _splittable {
    let (body: body-text, ..fields) = c.fields()
    let tag = if c.has("label") { c.label } else { none }
    let rebuild(it) = if it != none { c.func()(..fields, it) }
    let (a, b, sep) = _split(body-text, index)
    return (.._with-label((rebuild(a), rebuild(b)), tag), sep)
  }

  if c.has("child") {
    let (child: child, styles: styles, ..fields) = c.fields()
    let tag = if c.has("label") { c.label } else { none }
    let rebuild(it) = if it != none { c.func()(it, styles) }
    let (a, b, sep) = _split(child, index)
    return (.._with-label((rebuild(a), rebuild(b)), tag), sep)
  }

  if c.has("children") {
    let first = ()
    let second = ()
    let sep = none
    let sub = index
    for (i, child) in c.children.enumerate() {
      let child-points = _points(child)
      if sub <= child-points {
        if child.func() not in (_space, linebreak, parbreak) {
          let (ha, hb, hsep) = _split(child, sub)
          first.push(ha)
          second.push(hb)
          sep = hsep
        } else {
          sep = child
        }
        second += c.children.slice(i + 1)
        break
      }
      sub -= child-points
      first.push(child)
    }
    return (_join(first), _join(second), sep)
  }

  if index == 0 { (none, c, none) } else { (c, none, none) }
}

#let _before = regex("[" + "\"'" + "\u{00A0}\u{2000}-\u{200F}\u{2028}-\u{202F}\u{205F}-\u{3000}" + "\u{00AB}\u{00BF}\u{00A1}\u{201C}\u{2018}(\[\{" + "]+")
#let _after = regex("[" + ".\"'" + ",;:!?\u{00BB}\u{201D}\u{2019})\]\}" + "\u{0300}-\u{036F}" + "]+")

#let _initial(c) = {
  if c == none {
    return (none, none)
  }
  if type(c) == str {
    if c == "" {
      return (none, c)
    }
    return (c.clusters().at(0), c.clusters().slice(1).join())
  }
  if c.has("text") {
    let (text: body-text, ..fields) = c.fields()
    let rebuild(it) = if it != none { c.func()(..fields, it) }
    let (letter, rest) = _initial(body-text)
    return (letter, rebuild(rest))
  }
  if c.func() in _splittable {
    let (body: body-text, ..fields) = c.fields()
    let rebuild(it) = if it != none { c.func()(..fields, it) }
    let (letter, rest) = _initial(body-text)
    return (letter, rebuild(rest))
  }
  if c.has("child") {
    let (child: child, styles: styles, ..fields) = c.fields()
    let rebuild(it) = if it != none { c.func()(it, styles) }
    let (letter, rest) = _initial(child)
    return (letter, rebuild(rest))
  }
  if c.has("children") {
    let pos = c.children.position(h => h.func() not in (_space, parbreak))
    if pos == none {
      return (none, c)
    }
    let (letter, rest) = _initial(c.children.at(pos))
    let tail = c.children.slice(pos + 1)
    return (letter, _join((rest,) + tail))
  }
  return (c, none)
}

#let _extract(body) = {
  let (letter, rest) = _initial(body)
  if letter == none {
    return (none, body)
  }
  let chain = _to-text(letter)
  if chain != "" {
    while _before in chain.last() {
      let (sig, new-rest) = _initial(rest)
      if sig == none { break }
      letter += sig
      rest = new-rest
      chain = _to-text(sig)
    }
    let (sig, new-rest) = _initial(rest)
    while _to-text(sig) != "" and _after in _to-text(sig).first() {
      letter += sig
      rest = new-rest
      (sig, new-rest) = _initial(rest)
    }
  }
  (letter, rest)
}

#let _inline(elem) = elem != none and measure(h(0.1pt) + elem).width > measure(elem).width

#let _sized(height, letter, ..args) = context {
  let named = args.named()
  if "size" in named {
    text(..args, letter)
  } else {
    let base = 10pt
    let m = measure(text(..named, size: base, letter)).height
    let factor = if m > 0pt { height / m } else { 1 }
    text(..named, size: base * factor, letter)
  }
}

#let _resolve-height(height) = if type(height) == int { measure([x\ ] * height).height } else { height.to-absolute() }

#let dropcap(
  body,
  letter: none,
  height: 2,
  justify: auto,
  gap: 0.08em,
  indent: 0pt,
  depth: 0,
  transform: none,
  ..text-args,
) = layout(reg => {
  let args = text-args
  if height != auto {
    if "top-edge" not in args.named() {
      args = arguments(..args, top-edge: "bounds")
    }
    if "bottom-edge" not in args.named() {
      args = arguments(..args, bottom-edge: "bounds")
    }
  }

  let (initial, rest) = if letter != none {
    (letter, body)
  } else {
    let (l, r) = _extract(body)
    assert(l != none, message: "dropcap: the body has no initial letter")
    (l, r)
  }

  if transform != none {
    initial = context transform(initial)
  }

  let letter-height = if height == auto {
    measure(text(..args.named(), initial)).height
  } else {
    _resolve-height(height)
  }
  let prof = _resolve-height(depth)

  let letter-frame = box(height: letter-height + prof, _sized(letter-height, initial, ..args))
  let letter-width = measure(letter-frame).width

  let justify = if justify == auto { par.justify } else { justify }

  let bounded = box.with(width: reg.width - letter-width - gap)

  let i = 1
  let top-position = 0pt
  let prev-height = 0pt
  let (first-part, second-part, sep) = while true {
    let (a, b, _) = _split(rest, i)
    let a = {
      set par(hanging-indent: indent, justify: justify)
      a
    }
    let block-h = measure(bounded(a)).height
    let (_, new, _) = _split(a, -1)
    top-position = calc.max(
      top-position,
      block-h - measure(new).height - par.leading.to-absolute(),
    )

    if top-position >= letter-height + prof - 1e-6pt and block-h > prev-height {
      _split(rest, i - 1)
      break
    }

    if b == none {
      (a, none, none)
      break
    }

    i += 1
    prev-height = block-h
  }

  set par(justify: justify)

  let has-break = type(sep) == content and sep.func() in (linebreak, parbreak)
  if not has-break {
    let s = _split(first-part, -1).at(2)
    has-break = type(s) == content and s.func() in (linebreak, parbreak)
  }

  let last-of-first = _split(first-part, -1).at(1)
  let first-of-second = if second-part == none { none } else { _split(second-part, 1).at(0) }

  let wrap(body-content) = if _inline(last-of-first) {
    box(body-content) + linebreak()
  } else {
    block(body-content)
  }

  wrap(grid(
    column-gutter: gap,
    columns: (letter-width, 1fr),
    letter-frame,
    {
      set par(hanging-indent: indent)
      first-part
      if not has-break and _inline(last-of-first) and _inline(first-of-second) {
        linebreak(justify: justify)
      }
    },
  ))

  if type(sep) == content and sep.func() in (linebreak, parbreak) { sep }

  second-part
})

// ─────────────────────────────────────────────────────────────
//  ornate-dropcap — capitular iluminada de EB Garamond Initials (v1 `capitular-ornamentada`)
//
//  Glifos SVG de georgd/EB-Garamond-Initials (OFL-1.1, ver
//  src/assets/eb-initials/COPYING), basados en las capitulares de
//  *De Peste Commentarius* (1589). Dos capas por letra, mismo viewBox
//  0 0 1000 1000, superpuestas sin traducir nada:
//    F1 -> ornamento de fondo (florituras)  -> color `ornament:`
//    F2 -> la letra en primer plano         -> color `fill:`
//
//  Mismos parámetros que dropcap() (height, gap, indent, justify, depth,
//  letter…), así que se puede cambiar una por otra.
//  El repo de origen NO trae G ni T: esas dos se generaron aparte desde
//  la fuente EB Garamond con el ornamento de C/I (ver
//  scripts/generate-G-T.py). Las acentuadas (Á, É, Ñ…) no
//  existen: caen al dropcap() de siempre con los mismos argumentos.
//  La puntuación inicial («, ¿, …) cuelga en el margen a tamaño de
//  texto en vez de agrandarse con la letra. `gap` por defecto es más
//  ancho que en dropcap() porque el cuadro del ornamento llega al borde.
// ─────────────────────────────────────────────────────────────
#let _initials = (
  "A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M",
  "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z",
)
#let _special-initials = ("Ä": "Adieresis", "Ö": "Odieresis", "Ü": "Udieresis")

#let _initial-file(c) = {
  let c = upper(c)
  if c in _initials { c } else { _special-initials.at(c, default: none) }
}

// Estilos de grabado (imitan capitulares de imprenta de los ss. XVI–XVII):
//   "one-ink"  -> ornamento y letra en la misma tinta, sobre el papel
//   "inverted"  -> bloque de tinta con ornamento y letra calados (criblé):
//                   el calado es transparente, deja ver el papel de la página
//   "rubricated"  -> ornamento en tinta, letra en rojo (impresión a dos tintas)
//   "theme"       -> ornamento en el `accent` del tema y letra en su `ink`; con
//                    `theme: auto`, los de v1 (ámbar y añil)
// `frame: true` agrega el doble filete del taco de madera. `wear:`
// (0–1) simula la impresión: bordes irregulares y huecos donde no cubrió
// la tinta; cada letra usa su propia semilla, así no se gastan igual.
// Con wear > 0 Typst rasteriza el filtro (deja de ser vectorial).
#let _styles = ("one-ink", "inverted", "rubricated", "theme")
#let _ink = rgb("#1c1712")
#let _rubric = rgb("#a3271f")

// Colores (ornamento, letra) ya resueltos según el estilo.
// Los colores de `style: "theme"` sin tema: los del tema base de v1 (`ámbar`, `índigo`).
#let _theme-accent = rgb("#f59e0b")
#let _theme-letter = rgb("#4f46e5")
#let _initial-colors(style, ink, fill, ornament, theme) = {
  assert(style in _styles, message: "ornate-dropcap: unknown style \"" + style + "\" (available: " + _styles.join(", ") + ")")
  let ink = if ink == none { _ink } else { ink }
  let (orn, ltr) = if style == "theme" {
    if theme == auto { (_theme-accent, _theme-letter) } else { (theme.accent, theme.ink) }
  } else if style == "rubricated" {
    (ink, _rubric)
  } else {
    (ink, ink)
  }
  (
    if ornament == none { orn } else { ornament },
    if fill == none { ltr } else { fill },
  )
}

// Los <path> de una capa, recoloreados. `color=` además de `fill=`: G y T
// engruesan el trazo con stroke="currentColor", que toma ese valor.
#let _paths(layer, name, color) = (
  read("assets/eb-initials/" + layer + "/" + name + ".svg")
    .find(regex("(?s)<path.*</svg>"))
    .replace("</svg>", "")
    .replace("<path", "<path fill='" + color + "' color='" + color + "'")
)

// Los ids SVG (`desgaste` aquí, `calado` en la máscara) siguen en español a propósito: van
// incrustados en la salida, y renombrarlos cambia los SVG de folio y de quotation (illuminated).
#let _wear-filter(k, seed) = {
  let k = calc.clamp(k, 0, 1)
  ("<filter id='desgaste' x='-5%' y='-5%' width='110%' height='110%'>" +
  "<feTurbulence type='fractalNoise' baseFrequency='0.05' numOctaves='3' seed='" + str(seed) + "' result='r'/>" +
  "<feDisplacementMap in='SourceGraphic' in2='r' scale='" + str(5 * k) + "' xChannelSelector='R' yChannelSelector='G' result='d'/>" +
  "<feTurbulence type='fractalNoise' baseFrequency='0.022' numOctaves='3' seed='" + str(seed + 7) + "' result='n'/>" +
  "<feColorMatrix in='n' type='matrix' values='0 0 0 0 0  0 0 0 0 0  0 0 0 0 0  -14 0 0 0 " + str(9.6 + (1 - k) * 4) + "' result='mask'/>" +
  "<feComposite in='d' in2='mask' operator='in'/></filter>")
}

// Solo la letra iluminada, sin párrafo: útil para portadas o composiciones
// a mano. Devuelve none si la letra no existe en el set.
#let ornate-initial(
  c,
  size: 3em,
  style: "one-ink",
  frame: true,
  wear: 0,
  ink: none,
  fill: none,
  ornament: none,
  theme: auto,
) = {
  let name = _initial-file(c)
  if name == none { return none }
  let (orn, ltr) = _initial-colors(style, ink, fill, ornament, theme)
  let orn = orn.to-hex()
  let ltr = ltr.to-hex()

  let body = if style == "inverted" {
    // Bloque de tinta con el ornamento y la letra recortados por máscara.
    let edge = if frame { -30 } else { 0 }
    let side = 1000 - 2 * edge
    // La región de la máscara tiene que coincidir exacto con el bloque: con
    // una región más grande, el renderizador de Typst desplaza el resultado
    // (rsvg lo dibuja bien; es cosa de Typst).
    let container = "x='" + str(edge) + "' y='" + str(edge) + "' width='" + str(side) + "' height='" + str(side) + "'"
    ("<mask id='calado' maskUnits='userSpaceOnUse' " + container + "><rect " + container + " fill='white'/>" +
    _paths("F1", name, "black") + _paths("F2", name, "black") + "</mask>" +
    "<rect " + container + " fill='" + orn + "' mask='url(#calado)'/>")
  } else {
    _paths("F1", name, orn) + _paths("F2", name, ltr)
  }
  if frame {
    body += "<rect x='-30' y='-30' width='1060' height='1060' fill='none' stroke='" + orn + "' stroke-width='14'/>"
    body += "<rect x='-55' y='-55' width='1110' height='1110' fill='none' stroke='" + orn + "' stroke-width='5'/>"
  }
  let vb = if frame { "-70 -70 1140 1140" } else { "0 0 1000 1000" }
  let filter = if wear > 0 { _wear-filter(wear, c.to-unicode()) } else { "" }
  let g = if wear > 0 { "<g filter='url(#desgaste)'>" } else { "<g>" }
  let svg = "<svg xmlns='http://www.w3.org/2000/svg' viewBox='" + vb + "'>" + filter + g + body + "</g></svg>"
  image(bytes(svg), format: "svg", width: size, height: size)
}

#let ornate-dropcap(
  body,
  height: 3,
  gap: 0.3em,
  style: "one-ink",
  frame: true,
  wear: 0,
  ink: none,
  fill: none,
  ornament: none,
  theme: auto,
  ..args,
) = context {
  // Color de la letra resuelto: lo usan también la puntuación colgada y
  // el fallback a dropcap() (acentuadas), para que no desentonen.
  let (_, letter-color) = _initial-colors(style, ink, fill, ornament, theme)
  let (l, rest) = _extract(body)
  let cs = _to-text(l).clusters()
  let i = cs.position(c => c.match(regex("\\p{L}")) != none)
  // Solo se separa el caso "puntuación + una letra" («T, ¿A, "E…);
  // cualquier otra forma rara cae a dropcap() tal cual.
  if i == none or i != cs.len() - 1 {
    return dropcap(body, height: height, gap: gap, fill: letter-color, ..args)
  }
  let letter = cs.at(i)
  let illum = ornate-initial(
    letter, size: _resolve-height(height), style: style, frame: frame, wear: wear,
    ink: ink, fill: fill, ornament: ornament, theme: theme,
  )
  let initial = if illum == none { letter } else { illum }
  // Puntuación inicial colgada en el margen, a tamaño de texto: no
  // crece con la capitular (un « gigante al lado de la letra se ve mal).
  if i > 0 {
    let pre = text(size: text.size, fill: letter-color, cs.slice(0, i).join())
    initial = box({
      place(top + left, dx: -measure(pre).width - 0.1em, pre)
      initial
    })
  }
  dropcap(rest, letter: initial, height: height, gap: gap, fill: letter-color, ..args)
}
