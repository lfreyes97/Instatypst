// ─────────────────────────────────────────────────────────────
//  font-support.typ — qué cortes y qué características OpenType tiene cada fuente del registro
//
//  Lee font-faces.typ (generado por scripts/medir-fuentes.py desde lo que Typst ve en Fonts/ y desde fontTools):
//
//    faces(key)                       los datos de un token: (styles: …, features: …)
//    token-of(familia)                la clave del token de una familia (o none)
//    weight-value(w)                  "bold" → 700, 400 → 400
//    has-style(key, "italic")         ¿hay ese estilo (normal, italic, oblique)?
//    has-weight(key, w, style:)       ¿hay ese peso? En una estática, exacto; en una variable, dentro de su rango
//    has-feature(key, "onum")         ¿trae la fuente esa característica? (none = no medida: la embebida en Typst)
//    nearest-weight(key, w, style:)   el peso que Typst usará de verdad (el más cercano disponible)
//    support(key, weight:, style:, features:)   los problemas de un pedido, como lista de textos (vacía = todo existe)
//
//  Typst no avisa cuando pides un peso o un estilo que la fuente no tiene: usa el más cercano o la romana, sin decir
//  nada. Esto lo hace visible; lo usan `typography.style-support`, los tests y scripts/auditar-fuentes.py.
// ─────────────────────────────────────────────────────────────

#import "font-tokens.typ": tokens
#import "font-faces.typ": faces as _faces

#let _names = (
  thin: 100, extralight: 200, light: 300, regular: 400, medium: 500, semibold: 600, bold: 700, extrabold: 800, black: 900,
)

#let weight-value(w) = if type(w) == int { w } else {
  assert(w in _names, message: "weight-value: peso desconocido " + repr(w) + " (usa un entero o: " + _names.keys().join(", ") + ")")
  _names.at(w)
}

#let faces(key) = {
  assert(key in _faces, message: "faces: `" + key + "` no es un token medido (¿falta correr scripts/medir-fuentes.py?)")
  _faces.at(key)
}

#let token-of(family) = {
  let found = tokens.pairs().filter(((k, t)) => t.family == family)
  if found.len() == 0 { none } else { found.first().at(0) }
}

#let has-style(key, style) = style in faces(key).styles

#let _weights-of(key, style) = {
  let s = faces(key).styles
  if style not in s { return none }
  s.at(style)
}

#let has-weight(key, w, style: "normal") = {
  let e = _weights-of(key, style)
  if e == none { return false }
  let w = weight-value(w)
  w in e.weights or (e.range != none and e.range.at(0) <= w and w <= e.range.at(1))
}

#let has-feature(key, tag) = {
  let f = faces(key).features
  if f == none { none } else { tag in f }
}

#let nearest-weight(key, w, style: "normal") = {
  let e = _weights-of(key, style)
  assert(e != none, message: "nearest-weight: `" + key + "` no tiene el estilo " + repr(style))
  let w = weight-value(w)
  if has-weight(key, w, style: style) { return w }
  let all = e.weights
  if e.range != none { all += (e.range.at(0), e.range.at(1)) }
  all.sorted(key: x => calc.abs(x - w)).first()
}

/// Los problemas de pedir `weight`, `style` y `features` a la fuente `key`. Lista vacía = todo existe.
#let support(key, weight: auto, style: "normal", features: ()) = {
  let out = ()
  if not has-style(key, style) {
    out.push("no tiene estilo " + style + " (Typst usará el normal)")
  }
  let st = if has-style(key, style) { style } else { "normal" }
  if weight != auto and not has-weight(key, weight, style: st) {
    out.push("no tiene el peso " + str(weight-value(weight)) + " en " + st + " (Typst usará " + str(nearest-weight(key, weight, style: st)) + ")")
  }
  for tag in features {
    let h = has-feature(key, tag)
    if h == false { out.push("no trae la característica `" + tag + "`") }
  }
  out
}
