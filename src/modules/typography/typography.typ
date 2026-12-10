// ─────────────────────────────────────────────────────────────
//  lib/typography.typ — escala, pasos, roles de texto y `typeset`
//
//  Origen: sistema-opus/typography.typ (escala 5:4 desde 16, roles, pitch),
//  reescrito sin `state`: `typeset(estilo, cuerpo, ctx)` recibe el contexto
//  (unidad, colores, fuentes) en vez de leer el cartel en curso, para que un
//  preset lo llame dentro de su propia página.
//
//  Tres capas, como en COMENTARIOS.md § a.3:
//    roles   index, kicker, headline, display (= headline dominante), lede,
//            prose, note, subhead, numeral, colophon
//    pasos   step: n  →  16 × 1,25ⁿ unidades de referencia (admite fracciones)
//    alias   step: "service" …  (nombres de grupos del corpus, no ordinales)
//  Un estilo es un diccionario con: font, step | size, weight, tracking, fill
//  (y, internos del preset, leading y case). `size` va en unidades de referencia:
//  lo usa el preset para cifras exactas (22, 44, 66); un `step` de una capa
//  posterior lo anula, y viceversa. `step: "fit"` = el preset ajusta el cuerpo.
// ─────────────────────────────────────────────────────────────

#import "/src/modules/validate/validate.typ": expect, expect-one-of, check-keys, suggest
#import "/src/modules/color/color.typ": resolve-fill
#import "fonts.typ": resolve-font
#import "glitcher.typ" as glitcher
#import "effects.typ" as effects

#let scale-base = 16
#let scale-ratio = 1.25

/// Alias de pasos: los siete grupos que piden los datos (COMENTARIOS.md § a.3).
#let step-aliases = (
  fine: 0,        // anotación: 13–16
  service: 1,     // dato de servicio: 20
  reading: 3,     // lectura: 25–31
  emphasis: 5,    // énfasis: 39–61
  banner: 8,      // titular con figura: 76–120
  poster: 10,     // titular que es la figura: 149–186
  monumental: 12, // 233+
)

/// Apriete con nombre (para writers: nunca valores libres).
#let tracking-names = (
  tight: -0.03em,
  snug: -0.015em,
  normal: 0em,
  open: 0.03em,
  wide: 0.12em,
)

#let weights = ("thin", "extralight", "light", "regular", "medium", "semibold", "bold", "extrabold", "black")

#let text-roles = ("index", "kicker", "headline", "display", "lede", "prose", "note", "subhead", "numeral", "colophon")

/// Valores por defecto de cada rol (los del corpus de 20 carteles).
/// Un preset los sobrescribe con los suyos.
#let role-defaults = (
  index: (font: "annotation", step: -1, weight: "regular", tracking: 0.03em, fill: "quiet"),
  kicker: (font: "annotation", step: 0, weight: "regular", tracking: 0.03em, fill: "ink", case: "upper"),
  colophon: (font: "annotation", step: 0, weight: "regular", tracking: 0.03em, fill: "quiet"),
  note: (font: "body", step: 1, weight: "regular", tracking: 0em, fill: "ink"),
  prose: (font: "body", step: 2, weight: "regular", tracking: 0em, fill: "ink"),
  lede: (font: "body", step: 3, weight: "regular", tracking: 0em, fill: "ink"),
  subhead: (font: "display", step: 5, weight: "bold", tracking: -0.02em, fill: "ink"),
  headline: (font: "display", step: 8, weight: "bold", tracking: -0.03em, fill: "ink"),
  display: (font: "display", step: 10, weight: "bold", tracking: -0.04em, fill: "ink"),
  numeral: (font: "display", step: 11, weight: "bold", tracking: -0.04em, fill: "ink"),
)

/// Claves de un estilo. Las cinco primeras son las que puede emitir un writer.
#let style-keys = ("step", "weight", "tracking", "font", "fill", "size", "leading", "case",
  "style", "numbers", "figures", "ligatures", "caps", "features")

/// Tamaño (unidades de referencia) del paso `n` o de un alias.
#let step-size(n, fn: "swiss") = {
  let n = if type(n) == str {
    assert(n in step-aliases, message: fn + ": paso desconocido " + repr(n) + " (alias: "
      + step-aliases.keys().join(", ") + "; o un número)." + suggest(n, step-aliases.keys()))
    step-aliases.at(n)
  } else { n }
  expect(n, (int, float), "step", fn: fn)
  scale-base * calc.pow(scale-ratio, n)
}

/// Comprueba un diccionario de estilo del camino Typst: nombres estrictos,
/// valores permisivos (cualquier paso, color, longitud o familia).
#let check-style(s, where, fn: "swiss") = {
  expect(s, dictionary, where, fn: fn)
  check-keys(s, style-keys, where, fn: fn)
  if "step" in s and s.step != "fit" and type(s.step) == str { let _ = step-size(s.step, fn: fn) }
  if "step" in s and s.step != "fit" and type(s.step) != str { expect(s.step, (int, float), where + ".step", fn: fn) }
  if "size" in s { expect(s.size, (int, float), where + ".size", fn: fn) }
  if "weight" in s {
    assert(type(s.weight) == int or s.weight in weights, message: fn + ": `" + where
      + ".weight` debe ser un entero o uno de " + weights.join(", ") + ", no " + repr(s.weight)
      + suggest(s.weight, weights))
  }
  if "tracking" in s {
    assert(type(s.tracking) == length or s.tracking in tracking-names, message: fn + ": `" + where
      + ".tracking` debe ser una longitud (em) o uno de " + tracking-names.keys().join(", ")
      + ", no " + repr(s.tracking) + suggest(s.tracking, tracking-names.keys()))
  }
  if "font" in s { expect(s.font, str, where + ".font", fn: fn) }
  if "case" in s { expect-one-of(s.case, (none, "upper", "lower"), where + ".case", fn: fn) }
  // composición: cursiva y características OpenType (Typst las ignora si la fuente no las trae; `style-support` lo dice)
  if "style" in s { expect-one-of(s.style, ("normal", "italic", "oblique"), where + ".style", fn: fn) }
  if "numbers" in s { expect-one-of(s.numbers, ("lining", "oldstyle"), where + ".numbers", fn: fn) }
  if "figures" in s { expect-one-of(s.figures, ("tabular", "proportional"), where + ".figures", fn: fn) }
  if "ligatures" in s { expect(s.ligatures, bool, where + ".ligatures", fn: fn) }
  if "caps" in s { expect-one-of(s.caps, ("small", "all-small"), where + ".caps", fn: fn) }
  if "features" in s {
    expect(s.features, (array, dictionary), where + ".features", fn: fn)
    for t in (if type(s.features) == dictionary { s.features.keys() } else { s.features }) {
      assert(type(t) == str and t.len() == 4, message: fn + ": `" + where + ".features` lleva etiquetas OpenType de 4 letras (\"onum\", \"ss01\"), no " + repr(t))
    }
  }
  s
}

/// Mezcla dos estilos: `b` gana. Un `step` en `b` anula el `size` de `a` y viceversa.
#let merge-style(a, b) = {
  let out = a
  if "step" in b and "size" in out { let _ = out.remove("size") }
  if "size" in b and "step" in out { let _ = out.remove("step") }
  out + b
}

/// Cuerpo en unidades de referencia de un estilo (none si es "fit").
#let style-size(s, fn: "swiss") = {
  if "size" in s { s.size } else if s.at("step", default: 2) == "fit" { none } else { step-size(s.at("step", default: 2), fn: fn) }
}

/// Compone `body` con un estilo resuelto. `ctx` = (unit, colors, fonts).
/// `size` (unidades de referencia) fuerza el cuerpo (lo usan los ajustes).
#let typeset(s, body, ctx, size: auto, fn: "swiss") = {
  let sz = if size != auto { size } else { style-size(s, fn: fn) }
  assert(sz != none, message: fn + ": el estilo tiene `step: \"fit\"`; este texto no se ajusta solo, da un paso")
  let tr = s.at("tracking", default: 0em)
  let tr = if type(tr) == str { tracking-names.at(tr) } else { tr }
  let b = if s.at("case", default: none) == "upper" { upper(body) } else if s.at("case", default: none) == "lower" { lower(body) } else { body }
  let b = if s.at("caps", default: none) == "small" { smallcaps(b) } else if s.at("caps", default: none) == "all-small" { smallcaps(all: true, b) } else { b }
  let args = (
    font: resolve-font(s.at("font", default: "body"), ctx.fonts, fn: fn),
    size: sz * ctx.unit,
    weight: s.at("weight", default: "regular"),
    tracking: tr,
    fill: resolve-fill(s.at("fill", default: "ink"), ctx.colors, fn: fn),
  )
  // solo se pasa lo que el estilo pide: sin claves, el texto sale como antes
  if "style" in s { args.insert("style", s.style) }
  if "numbers" in s { args.insert("number-type", if s.numbers == "oldstyle" { "old-style" } else { "lining" }) }
  if "figures" in s { args.insert("number-width", s.figures) }
  if "ligatures" in s { args.insert("ligatures", s.ligatures) }
  if "features" in s { args.insert("features", s.features) }
  if "leading" in s {
    set par(leading: s.leading)
    std.text(..args, b)
  } else { std.text(..args, b) }
}

// Cursiva, pesos y características OpenType que una fuente tiene de verdad (font-support.typ, datos de font-faces.typ).
#import "font-support.typ": faces, token-of, weight-value, has-style, has-weight, has-feature, nearest-weight, support

/// Los problemas de un estilo con las fuentes ya resueltas (`ctx.fonts`): pesos o cursivas que la fuente no tiene y
/// características que no trae. Lista vacía = el estilo se dibuja como se pide. Solo juzga familias del registro.
#let style-support(s, fonts, fn: "typography") = {
  let f = resolve-font(s.at("font", default: "body"), fonts, fn: fn)
  let key = token-of(f)
  if key == none { return () }
  let feats = s.at("features", default: ())
  let feats = if type(feats) == dictionary { feats.keys() } else { feats }
  if s.at("numbers", default: none) == "oldstyle" { feats.push("onum") }
  if s.at("numbers", default: none) == "lining" { feats.push("lnum") }
  if s.at("figures", default: none) == "tabular" { feats.push("tnum") }
  if s.at("figures", default: none) == "proportional" { feats.push("pnum") }
  if s.at("caps", default: none) == "small" { feats.push("smcp") }
  if s.at("caps", default: none) == "all-small" { feats += ("smcp", "c2sc") }
  support(key, weight: s.at("weight", default: auto), style: s.at("style", default: "normal"), features: feats)
}

// El motor de pasadas de tinta y ajuste de texto, expuesto con el módulo.
#let glitcher = glitcher
#let effects = effects

// Las parejas tipográficas con la forma de v1 (`pairings.names()`, `.get(n)`, `.resolve(n)`).
// `resolve` da rol → familia, listo para `fonts:`.
#import "font-pairings.typ": library as _pairings
#import "fonts.typ": resolve-fonts, resolve-font
#import "font-tokens.typ": family
#let pairings = (
  library: _pairings,
  names: () => _pairings.keys(),
  get: name => { assert(name in _pairings, message: "pareja desconocida: " + name + " (hay: " + _pairings.keys().join(", ") + ")"); _pairings.at(name) },
  resolve: name => resolve-fonts(name, name),
)
