#import "/src/modules/theme-v1/theme.typ": theme

#let _partibles = (strong, emph, underline, stroke, overline, highlight, smallcaps)
#let _espacio = [ ].func()

#let _unir(hijos) = if hijos.len() == 0 { [] } else { hijos.join() }

#let _con-etiqueta((primero, segundo), etiqueta) = {
  if etiqueta == none {
    (primero, segundo)
  } else if segundo != none {
    (primero, [#segundo#etiqueta])
  } else if primero != none {
    ([#primero#etiqueta], segundo)
  } else {
    (none, none)
  }
}

#let _a-texto(c) = {
  if c == none {
    ""
  } else if type(c) == str {
    c
  } else if c.has("text") {
    _a-texto(c.text)
  } else if c.has("child") {
    _a-texto(c.child)
  } else if c.has("children") {
    c.children.map(_a-texto).join()
  } else if c.func() in _partibles {
    _a-texto(c.body)
  } else if c.func() == smartquote {
    if c.double { "\"" } else { "'"}
  } else if c.func() == [ ].func() {
    " "
  } else {
    ""
  }
}

#let _puntos(c) = {
  if c == none {
    0
  } else if type(c) == str {
    c.split(" ").len() - 1
  } else if c.has("text") {
    _puntos(c.text)
  } else if c.has("child") {
    _puntos(c.child)
  } else if c.has("children") {
    c.children.map(_puntos).sum(default: 0)
  } else if c.func() in _partibles {
    _puntos(c.body)
  } else if c.func() in (_espacio, linebreak, parbreak) {
    1
  } else {
    0
  }
}

#let _dividir(c, indice) = {
  if c == none {
    return (none, none, none)
  }
  if indice > _puntos(c) {
    return (c, none, none)
  }
  if indice < 0 {
    return _dividir(c, calc.max(0, _puntos(c) + indice + 1))
  }

  if type(c) == str {
    let palabras = c.split(" ")
    return (palabras.slice(0, indice).join(" "), palabras.slice(indice).join(" "), " ")
  }

  if c.has("text") {
    let (text: texto, ..campos) = c.fields()
    let etiqueta = if c.has("label") { c.label } else { none }
    let reconstruye(it) = if it != none { c.func()(..campos, it) }
    let (a, b, sep) = _dividir(texto, indice)
    return (.._con-etiqueta((reconstruye(a), reconstruye(b)), etiqueta), sep)
  }

  if c.func() in _partibles {
    let (body: texto, ..campos) = c.fields()
    let etiqueta = if c.has("label") { c.label } else { none }
    let reconstruye(it) = if it != none { c.func()(..campos, it) }
    let (a, b, sep) = _dividir(texto, indice)
    return (.._con-etiqueta((reconstruye(a), reconstruye(b)), etiqueta), sep)
  }

  if c.has("child") {
    let (child: hijo, styles: estilos, ..campos) = c.fields()
    let etiqueta = if c.has("label") { c.label } else { none }
    let reconstruye(it) = if it != none { c.func()(it, estilos) }
    let (a, b, sep) = _dividir(hijo, indice)
    return (.._con-etiqueta((reconstruye(a), reconstruye(b)), etiqueta), sep)
  }

  if c.has("children") {
    let primero = ()
    let segundo = ()
    let sep = none
    let sub = indice
    for (i, hijo) in c.children.enumerate() {
      let puntos-hijo = _puntos(hijo)
      if sub <= puntos-hijo {
        if hijo.func() not in (_espacio, linebreak, parbreak) {
          let (ha, hb, hsep) = _dividir(hijo, sub)
          primero.push(ha)
          segundo.push(hb)
          sep = hsep
        } else {
          sep = hijo
        }
        segundo += c.children.slice(i + 1)
        break
      }
      sub -= puntos-hijo
      primero.push(hijo)
    }
    return (_unir(primero), _unir(segundo), sep)
  }

  if indice == 0 { (none, c, none) } else { (c, none, none) }
}

#let _antes = regex("[" + "\"'" + "\u{00A0}\u{2000}-\u{200F}\u{2028}-\u{202F}\u{205F}-\u{3000}" + "\u{00AB}\u{00BF}\u{00A1}\u{201C}\u{2018}(\[\{" + "]+")
#let _despues = regex("[" + ".\"'" + ",;:!?\u{00BB}\u{201D}\u{2019})\]\}" + "\u{0300}-\u{036F}" + "]+")

#let _inicial(c) = {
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
    let (text: texto, ..campos) = c.fields()
    let reconstruye(it) = if it != none { c.func()(..campos, it) }
    let (letter, resto) = _inicial(texto)
    return (letter, reconstruye(resto))
  }
  if c.func() in _partibles {
    let (body: texto, ..campos) = c.fields()
    let reconstruye(it) = if it != none { c.func()(..campos, it) }
    let (letter, resto) = _inicial(texto)
    return (letter, reconstruye(resto))
  }
  if c.has("child") {
    let (child: hijo, styles: estilos, ..campos) = c.fields()
    let reconstruye(it) = if it != none { c.func()(it, estilos) }
    let (letter, resto) = _inicial(hijo)
    return (letter, reconstruye(resto))
  }
  if c.has("children") {
    let pos = c.children.position(h => h.func() not in (_espacio, parbreak))
    if pos == none {
      return (none, c)
    }
    let (letter, resto) = _inicial(c.children.at(pos))
    let cola = c.children.slice(pos + 1)
    return (letter, _unir((resto,) + cola))
  }
  return (c, none)
}

#let _extraer(body) = {
  let (letter, resto) = _inicial(body)
  if letter == none {
    return (none, body)
  }
  let cadena = _a-texto(letter)
  if cadena != "" {
    while _antes in cadena.last() {
      let (sig, nuevo-resto) = _inicial(resto)
      if sig == none { break }
      letter += sig
      resto = nuevo-resto
      cadena = _a-texto(sig)
    }
    let (sig, nuevo-resto) = _inicial(resto)
    while _a-texto(sig) != "" and _despues in _a-texto(sig).first() {
      letter += sig
      resto = nuevo-resto
      (sig, nuevo-resto) = _inicial(resto)
    }
  }
  (letter, resto)
}

#let _en-linea(elem) = elem != none and measure(h(0.1pt) + elem).width > measure(elem).width

#let _dimensionado(height, letter, ..args) = context {
  let nombrados = args.named()
  if "size" in nombrados {
    text(..args, letter)
  } else {
    let base = 10pt
    let m = measure(text(..nombrados, size: base, letter)).height
    let factor = if m > 0pt { height / m } else { 1 }
    text(..nombrados, size: base * factor, letter)
  }
}

#let _resolver-alto(height) = if type(height) == int { measure([x\ ] * height).height } else { height.to-absolute() }

#let dropcap(
  body,
  letter: none,
  height: 2,
  justify: auto,
  gap: 0.08em,
  indent: 0pt,
  depth: 0,
  transform: none,
  ..args-texto,
) = layout(reg => {
  let args = args-texto
  if height != auto {
    if "top-edge" not in args.named() {
      args = arguments(..args, top-edge: "bounds")
    }
    if "bottom-edge" not in args.named() {
      args = arguments(..args, bottom-edge: "bounds")
    }
  }

  let (inicial, resto) = if letter != none {
    (letter, body)
  } else {
    let (l, r) = _extraer(body)
    assert(l != none, message: "el body no contiene ninguna letter inicial")
    (l, r)
  }

  if transform != none {
    inicial = context transform(inicial)
  }

  let alto-letra = if height == auto {
    measure(text(..args.named(), inicial)).height
  } else {
    _resolver-alto(height)
  }
  let prof = _resolver-alto(depth)

  let caja-letra = box(height: alto-letra + prof, _dimensionado(alto-letra, inicial, ..args))
  let ancho-letra = measure(caja-letra).width

  let justify = if justify == auto { par.justify } else { justify }

  let acotado = box.with(width: reg.width - ancho-letra - gap)

  let i = 1
  let posicion-top = 0pt
  let altura-previa = 0pt
  let (primera, segunda, sep) = while true {
    let (a, b, _) = _dividir(resto, i)
    let a = {
      set par(hanging-indent: indent, justify: justify)
      a
    }
    let altura = measure(acotado(a)).height
    let (_, nueva, _) = _dividir(a, -1)
    posicion-top = calc.max(
      posicion-top,
      altura - measure(nueva).height - par.leading.to-absolute(),
    )

    if posicion-top >= alto-letra + prof - 1e-6pt and altura > altura-previa {
      _dividir(resto, i - 1)
      break
    }

    if b == none {
      (a, none, none)
      break
    }

    i += 1
    altura-previa = altura
  }

  set par(justify: justify)

  let hay-salto = type(sep) == content and sep.func() in (linebreak, parbreak)
  if not hay-salto {
    let s = _dividir(primera, -1).at(2)
    hay-salto = type(s) == content and s.func() in (linebreak, parbreak)
  }

  let ultimo-de-primera = _dividir(primera, -1).at(1)
  let primero-de-segunda = if segunda == none { none } else { _dividir(segunda, 1).at(0) }

  let envuelve(body-content) = if _en-linea(ultimo-de-primera) {
    box(body-content) + linebreak()
  } else {
    block(body-content)
  }

  envuelve(grid(
    column-gutter: gap,
    columns: (ancho-letra, 1fr),
    caja-letra,
    {
      set par(hanging-indent: indent)
      primera
      if not hay-salto and _en-linea(ultimo-de-primera) and _en-linea(primero-de-segunda) {
        linebreak(justify: justify)
      }
    },
  ))

  if type(sep) == content and sep.func() in (linebreak, parbreak) { sep }

  segunda
})

// ─────────────────────────────────────────────────────────────
//  capitular-ornamentada — capitular iluminada de EB Garamond Initials
//
//  Glifos SVG de georgd/EB-Garamond-Initials (OFL-1.1, ver
//  src/assets/eb-initials/COPYING), basados en las capitulares de
//  *De Peste Commentarius* (1589). Dos capas por letra, mismo viewBox
//  0 0 1000 1000, superpuestas sin traducir nada:
//    F1 -> ornamento de fondo (florituras)  -> color `ornamento:`
//    F2 -> la letra en primer plano         -> color `fill:`
//
//  Mismos parámetros que capitular() (alto, hueco, sangria, justificar,
//  profundidad, letra…), así que se puede cambiar una por otra.
//  El repo de origen NO trae G ni T: esas dos se generaron aparte desde
//  la fuente EB Garamond con el ornamento de C/I (ver
//  scripts/generar-G-T.py). Las acentuadas (Á, É, Ñ…) no
//  existen: caen al capitular() de siempre con los mismos argumentos.
//  La puntuación inicial («, ¿, …) cuelga en el margen a tamaño de
//  texto en vez de agrandarse con la letra. `hueco` por defecto es más
//  ancho que en capitular() porque el cuadro del ornamento llega al borde.
// ─────────────────────────────────────────────────────────────
#let _iniciales = (
  "A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M",
  "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z",
)
#let _iniciales-especiales = ("Ä": "Adieresis", "Ö": "Odieresis", "Ü": "Udieresis")

#let _archivo-inicial(c) = {
  let c = upper(c)
  if c in _iniciales { c } else { _iniciales-especiales.at(c, default: none) }
}

// Estilos de grabado (imitan capitulares de imprenta de los ss. XVI–XVII):
//   "one-ink"  -> ornamento y letra en la misma tinta, sobre el papel
//   "inverted"  -> bloque de tinta con ornamento y letra calados (criblé):
//                   el calado es transparente, deja ver el papel de la página
//   "rubricated"  -> ornamento en tinta, letra en rojo (impresión a dos tintas)
//   "theme"       -> ornamento en theme.colors.accent, letra en .primary
// `marco: true` agrega el doble filete del taco de madera. `desgaste:`
// (0–1) simula la impresión: bordes irregulares y huecos donde no cubrió
// la tinta; cada letra usa su propia semilla, así no se gastan igual.
// Con desgaste > 0 Typst rasteriza el filtro (deja de ser vectorial).
#let _estilos = ("one-ink", "inverted", "rubricated", "theme")
#let _tinta = rgb("#1c1712")
#let _rubrica = rgb("#a3271f")

// Colores (ornamento, letra) ya resueltos según el estilo.
#let _colores-inicial(style, ink, fill, ornament, theme) = {
  assert(style in _estilos, message: "estilo desconocido \"" + style + "\" — disponibles: " + _estilos.join(", "))
  let ink = if ink == none { _tinta } else { ink }
  let (orn, ltr) = if style == "theme" {
    (theme.colors.accent, theme.colors.primary)
  } else if style == "rubricated" {
    (ink, _rubrica)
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
#let _paths(capa, nombre, color) = (
  read("assets/eb-initials/" + capa + "/" + nombre + ".svg")
    .find(regex("(?s)<path.*</svg>"))
    .replace("</svg>", "")
    .replace("<path", "<path fill='" + color + "' color='" + color + "'")
)

#let _filtro-desgaste(k, semilla) = {
  let k = calc.clamp(k, 0, 1)
  ("<filter id='desgaste' x='-5%' y='-5%' width='110%' height='110%'>" +
  "<feTurbulence type='fractalNoise' baseFrequency='0.05' numOctaves='3' seed='" + str(semilla) + "' result='r'/>" +
  "<feDisplacementMap in='SourceGraphic' in2='r' scale='" + str(5 * k) + "' xChannelSelector='R' yChannelSelector='G' result='d'/>" +
  "<feTurbulence type='fractalNoise' baseFrequency='0.022' numOctaves='3' seed='" + str(semilla + 7) + "' result='n'/>" +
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
  theme: theme.base,
) = {
  let nombre = _archivo-inicial(c)
  if nombre == none { return none }
  let (orn, ltr) = _colores-inicial(style, ink, fill, ornament, theme)
  let orn = orn.to-hex()
  let ltr = ltr.to-hex()

  let body = if style == "inverted" {
    // Bloque de tinta con el ornamento y la letra recortados por máscara.
    let borde = if frame { -30 } else { 0 }
    let lado = 1000 - 2 * borde
    // La región de la máscara tiene que coincidir exacto con el bloque: con
    // una región más grande, el renderizador de Typst desplaza el resultado
    // (rsvg lo dibuja bien; es cosa de Typst).
    let caja = "x='" + str(borde) + "' y='" + str(borde) + "' width='" + str(lado) + "' height='" + str(lado) + "'"
    ("<mask id='calado' maskUnits='userSpaceOnUse' " + caja + "><rect " + caja + " fill='white'/>" +
    _paths("F1", nombre, "black") + _paths("F2", nombre, "black") + "</mask>" +
    "<rect " + caja + " fill='" + orn + "' mask='url(#calado)'/>")
  } else {
    _paths("F1", nombre, orn) + _paths("F2", nombre, ltr)
  }
  if frame {
    body += "<rect x='-30' y='-30' width='1060' height='1060' fill='none' stroke='" + orn + "' stroke-width='14'/>"
    body += "<rect x='-55' y='-55' width='1110' height='1110' fill='none' stroke='" + orn + "' stroke-width='5'/>"
  }
  let vb = if frame { "-70 -70 1140 1140" } else { "0 0 1000 1000" }
  let filtro = if wear > 0 { _filtro-desgaste(wear, c.to-unicode()) } else { "" }
  let g = if wear > 0 { "<g filter='url(#desgaste)'>" } else { "<g>" }
  let svg = "<svg xmlns='http://www.w3.org/2000/svg' viewBox='" + vb + "'>" + filtro + g + body + "</g></svg>"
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
  theme: theme.base,
  ..args,
) = context {
  // Color de la letra resuelto: lo usan también la puntuación colgada y
  // el fallback a capitular() (acentuadas), para que no desentonen.
  let (_, color-letra) = _colores-inicial(style, ink, fill, ornament, theme)
  let (l, resto) = _extraer(body)
  let cs = _a-texto(l).clusters()
  let i = cs.position(c => c.match(regex("\\p{L}")) != none)
  // Solo se separa el caso "puntuación + una letra" («T, ¿A, "E…);
  // cualquier otra forma rara cae a capitular() tal cual.
  if i == none or i != cs.len() - 1 {
    return dropcap(body, height: height, gap: gap, fill: color-letra, ..args)
  }
  let letter = cs.at(i)
  let ilum = ornate-initial(
    letter, size: _resolver-alto(height), style: style, frame: frame, wear: wear,
    ink: ink, fill: fill, ornament: ornament, theme: theme,
  )
  let inicial = if ilum == none { letter } else { ilum }
  // Puntuación inicial colgada en el margen, a tamaño de texto: no
  // crece con la capitular (un « gigante al lado de la letra se ve mal).
  if i > 0 {
    let pre = text(size: text.size, fill: color-letra, cs.slice(0, i).join())
    inicial = box({
      place(top + left, dx: -measure(pre).width - 0.1em, pre)
      inicial
    })
  }
  dropcap(resto, letter: inicial, height: height, gap: gap, fill: color-letra, ..args)
}
