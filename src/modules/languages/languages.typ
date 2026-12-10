// ─────────────────────────────────────────────────────────────
//  modules/languages — texto en otros guiones: latín, griego politónico y hebreo (con
//  niqqud), más transliteración e interlineal (antes `idiomas.typ` de v1).
//
//  Cada función usa la fuente que de verdad se verificó compilando con ese guion (ver
//  `typography/font-tokens.typ`, `by-script`): ninguna fuente nueva.
//
//    latín   → EB Garamond (cursiva, como se cita en teología y filosofía)
//    griego  → GFS Didot (auténtico) o Libertinus Serif (consistente)
//    hebreo  → Libertinus Serif (embebida en Typst; niqqud, sin taamim) o, con `cantillation: true`, Noto Serif Hebrew
//
//    lat(body)                          latín, en cursiva
//    gr(body, authentic: false, fonts: auto, lang: "el")   griego; `authentic: true` usa GFS Didot; `fonts:` = una pareja (nombre o `ctx.fonts`)
//    he(body, cantillation: false, fonts: auto)   hebreo, con `dir: rtl`; `cantillation: true` usa Noto Serif Hebrew (taamim)
//    he-block(body, cantillation:, fonts:)   hebreo en bloque, de derecha a izquierda
//    he-strip(s, cantillation: true, points: false)   quita taamim y/o puntos vocales de un texto (str)
//    gr-plain(s), gr-monotonic(s), gr-upper(s), gr-sigma(s)   normalizar el griego (texto str)
//    translit-gr(s)                     transliteración automática del griego (SBL)
//    translit(body, color: none)        transliteración, en cursiva (convención SBL)
//    interlinear(words, language:, …)   original + transliteración + glosa, palabra por palabra
//
//  No es el módulo i18n (nombres de la API): esto es texto en otras lenguas. Depende solo de
//  `typography`. Los ornamentos que v1 traía aquí (`orn`) pasaron a `fleurones`.
//
//    #import "/src/modules/languages/languages.typ": lat, gr, he
//    #lat[creatio ex nihilo]    #gr(authentic: true)[λόγος]    #he[בְּרֵאשִׁית]
// ─────────────────────────────────────────────────────────────

#import "/src/modules/typography/font-tokens.typ": family
#import "/src/modules/typography/fonts.typ": resolve-fonts
#import "greek-tables.typ": table as _gt

// Latín — cursiva, EB Garamond.
#let lat(body) = text(font: family("eb-garamond"), style: "italic", lang: "la")[#body]

// La fuente de una escritura: `fonts: auto` es la de siempre; `fonts` puede ser el diccionario de una pareja
// ya resuelta (`ctx.fonts` dentro de un preset) o el nombre de una pareja ("scholarly"), y se toma su rol
// `greek` o `hebrew`.
#let _font(fonts, role, otherwise) = {
  if fonts == auto { otherwise }
  else if type(fonts) == str { resolve-fonts(fonts, fonts).at(role) }
  else { fonts.at(role, default: otherwise) }
}

// Griego politónico. `authentic: true` usa GFS Didot (revival de un Didot griego auténtico, más
// expresivo); por defecto usa Libertinus Serif (embebida en Typst), más consistente si el documento
// también mezcla hebreo. Con `fonts:` manda el rol `greek` de la pareja.
// `lang` es "el" por defecto, y no "grc" (griego antiguo): con "el" Typst separa el griego politónico por
// sílabas correctamente (ἐκκλησια-στικός, ὑπερκό-σμιος); con "grc" no separa nada (comprobado).
#let gr(body, authentic: false, fonts: auto, lang: "el") = text(
  font: _font(fonts, "greek", if authentic { "GFS Didot" } else { family("libertinus-serif") }),
  lang: lang,
)[#body]

// Hebreo, con niqqud. Fuerza dir: rtl — Typst no lo infiere solo de `lang:`.
// Libertinus Serif (embebida en Typst, sin instalar nada) tiene niqqud pero NO los acentos de cantilación
// (taamim): salen como cuadros vacíos. Con `cantillation: true` usa Noto Serif Hebrew (de Fonts/, hay que
// tenerla instalada), que sí los dibuja. Con `fonts:` manda el rol `hebrew` de la pareja.
#let he(body, cantillation: false, fonts: auto) = text(
  font: _font(fonts, "hebrew", if cantillation { family("noto-serif-hebrew") } else { family("libertinus-serif") }),
  lang: "he", dir: rtl,
)[#body]

// Hebreo en bloque: el párrafo entero va de derecha a izquierda (`dir: rtl`), así que `start` es la derecha y
// los párrafos, listas y números siguen esa dirección. `he()` es en línea; esto es para un versículo o un
// párrafo. No justifica: el hebreo bíblico se compone alineado al borde.
#let he-block(body, cantillation: false, fonts: auto) = block(width: 100%)[
  #set text(
    font: _font(fonts, "hebrew", if cantillation { family("noto-serif-hebrew") } else { family("libertinus-serif") }),
    lang: "he", dir: rtl,
  )
  #set par(justify: false)
  #body
]

// Quita marcas del hebreo para mostrar un mismo texto con o sin ellas. Recibe texto (`str`), no contenido.
//   cantillation  los acentos de cantilación (taamim, U+0591-05AF); por defecto se quitan
//   points        los puntos vocales y signos (niqqud, dagesh, shin/sin, meteg, rafe: U+05B0-05BD, 05BF, 05C1-05C2,
//                 05C4-05C5, 05C7); por defecto se conservan
// Quedan las letras, el maqaf, el paseq y el sof pasuq.
#let he-strip(s, cantillation: true, points: false) = {
  assert(type(s) == str, message: "he-strip: expects text (str), not " + repr(type(s)))
  let out = s
  if cantillation { out = out.replace(regex("[\u{0591}-\u{05AF}]"), "") }
  if points { out = out.replace(regex("[\u{05B0}-\u{05BD}\u{05BF}\u{05C1}\u{05C2}\u{05C4}\u{05C5}\u{05C7}]"), "") }
  out
}

// ── griego: normalizar, mayúsculas y transliteración ──
// Typst no trae normalización Unicode: se lee la tabla de greek-tables.typ (generada por scripts/generate-greek.py)
// para las letras precompuestas y se tratan aparte las marcas combinantes (U+0300-036F) de un texto descompuesto.
#let _combining = regex("^[\u{0300}-\u{036F}]$")

// Sin acentos ni espíritus: ὑποτάσσω → υποτασσω. La iota suscrita se pierde (ᾳ → α).
#let gr-plain(s) = {
  assert(type(s) == str, message: "gr-plain: expects text (str), not " + repr(type(s)))
  s.codepoints().map(c => if c in _gt { _gt.at(c).plain } else if c.match(_combining) != none { "" } else { c }).join()
}

// Politónico → monotónico: sin espíritus ni iota suscrita; agudo, grave y circunflejo pasan a tono: ὑποτάσσω → υποτάσσω.
#let gr-monotonic(s) = {
  assert(type(s) == str, message: "gr-monotonic: expects text (str), not " + repr(type(s)))
  s.codepoints().map(c => {
    if c in _gt { _gt.at(c).mono }
    else if c in ("\u{0313}", "\u{0314}", "\u{0345}") { "" }
    else if c in ("\u{0300}", "\u{0342}") { "\u{0301}" }
    else { c }
  }).join()
}

// Mayúsculas del griego como se escriben en capitales: sin acentos ni espíritus y con la iota suscrita como letra
// (Χριστῷ → ΧΡΙΣΤΩΙ). `upper()` de Typst deja los acentos y espíritus, que en capitales no se usan.
#let gr-upper(s) = {
  assert(type(s) == str, message: "gr-upper: expects text (str), not " + repr(type(s)))
  upper(s.codepoints().map(c => {
    if c in _gt { _gt.at(c).plain + if _gt.at(c).sub { "ι" } else { "" } }
    else if c == "\u{0345}" { "ι" }
    else if c.match(_combining) != none { "" }
    else { c }
  }).join())
}

// La sigma final: σ al final de palabra pasa a ς (λογοσ → λογος).
#let gr-sigma(s) = {
  assert(type(s) == str, message: "gr-sigma: expects text (str), not " + repr(type(s)))
  s.replace(regex("σ($|[^\\p{L}\\p{M}])"), m => "ς" + m.captures.at(0))
}

#let _lat = (
  "α": "a", "β": "b", "γ": "g", "δ": "d", "ε": "e", "ζ": "z", "η": "ē", "θ": "th", "ι": "i", "κ": "k", "λ": "l",
  "μ": "m", "ν": "n", "ξ": "x", "ο": "o", "π": "p", "ρ": "r", "σ": "s", "ς": "s", "τ": "t", "υ": "y", "φ": "ph",
  "χ": "ch", "ψ": "ps", "ω": "ō",
)
#let _vowels = ("α", "ε", "η", "ο", "ω", "υ", "ι")
#let _letter = regex("^\\p{L}$")

// Transliteración del griego al alfabeto latino, estilo académico (SBL): η ē, ω ō, θ th, φ ph, χ ch, ψ ps, υ y
// (u en los diptongos αυ ευ ηυ ου ωυ y en υι), γ ante γ κ ξ χ es n, espíritu áspero h (ρ con áspero, rh) delante de
// la palabra, y la iota suscrita como i (ᾳ ai). Las mayúsculas dan mayúscula inicial: Ἰησοῦς → Iēsous.
// Reglas de la convención, no probadas contra el SBL Handbook de principio a fin: la iota suscrita y los casos
// raros (ρρ interno, diéresis) quedan como se describe aquí. Recibe texto (`str`), politónico o monotónico, precompuesto
// o con marcas combinantes. Lo que no es letra griega pasa igual.
#let translit-gr(s) = {
  assert(type(s) == str, message: "translit-gr: expects text (str), not " + repr(type(s)))
  // 1. cada letra con sus marcas: (ch, rough, diaer, sub)
  let ents = ()
  for c in s.codepoints() {
    if c in _gt {
      let e = _gt.at(c)
      ents.push((ch: e.plain, rough: e.rough, diaer: e.diaer, sub: e.sub))
    } else if c == "\u{0314}" and ents.len() > 0 { ents.at(ents.len() - 1).rough = true }
    else if c == "\u{0345}" and ents.len() > 0 { ents.at(ents.len() - 1).sub = true }
    else if c == "\u{0308}" and ents.len() > 0 { ents.at(ents.len() - 1).diaer = true }
    else if c.match(_combining) != none { }
    else { ents.push((ch: c, rough: false, diaer: false, sub: false)) }
  }
  let low(i) = if i >= 0 and i < ents.len() { lower(ents.at(i).ch) } else { "" }
  let is-letter(i) = i >= 0 and i < ents.len() and ents.at(i).ch.match(_letter) != none
  // 2. palabra por palabra
  let out = ""
  let h = false
  for i in range(ents.len()) {
    let e = ents.at(i)
    if not is-letter(i) { out += e.ch; continue }
    let is-upper = e.ch != lower(e.ch)
    let l = lower(e.ch)
    if not is-letter(i - 1) {
      // inicio de palabra: ¿espíritu áspero en la primera letra, o en la segunda de un diptongo?
      h = e.rough or (is-letter(i + 1) and ents.at(i + 1).rough and l in _vowels)
    }
    let r = if l == "γ" and low(i + 1) in ("γ", "κ", "ξ", "χ") { "n" }
      else if l == "υ" and not e.diaer and ((is-letter(i - 1) and low(i - 1) in ("α", "ε", "η", "ο", "ω")) or low(i + 1) == "ι") { "u" }
      else { _lat.at(l, default: e.ch) }
    let first-part = not is-letter(i - 1)
    if first-part and h and l != "ρ" {
      // la h va delante de la palabra; la mayúscula, en la h
      out += if is-upper { "H" + r } else { "h" + r }
    } else if is-upper and first-part {
      out += upper(r.first()) + r.slice(r.first().len())
    } else { out += r }
    if first-part and h and l == "ρ" { out += "h" }
    if e.sub { out += "i" }
  }
  out
}

// Transliteración (texto romanizado) — cursiva, convención académica/SBL
// para distinguirla del cuerpo normal. `color:` opcional para que resalte
// dentro de un interlineal o una cita.
#let translit(body, color: none) = if color == none {
  text(style: "italic")[#body]
} else {
  text(style: "italic", fill: color)[#body]
}

// ─────────────────────────────────────────────────────────────
//  INTERLINEAL — texto original + transliteración + glosa, palabra por
//  palabra, en columnas. `language: "hebrew"` pone el bloque en RTL — el
//  orden de `words` se da SIEMPRE en orden de lectura natural (la
//  primera palabra del versículo primero en el array); grid() voltea el
//  layout visual solo con `dir: rtl`, no hace falta invertir nada a mano
//  (verificado).
//
//  words: array de (original: content, translit: str, gloss: str)
// ─────────────────────────────────────────────────────────────
#let interlinear(
  words,
  language: "greek", // "greek" | "hebrew" | "latin"
  color: black,
  gloss-font: auto,
  original-size: 22pt,
  translit-size: 10pt,
  gloss-size: 9pt,
  gutter: 14pt,
) = {
  assert(language in ("greek", "hebrew", "latin"), message: "interlinear: `language` is \"greek\", \"hebrew\" or \"latin\", not " + repr(language))
  let is-rtl = language == "hebrew"
  let lang = if language == "hebrew" { "he" } else if language == "greek" { "el" } else { "la" }
  let original-font = if language == "hebrew" {
    family("libertinus-serif")
  } else if language == "greek" {
    "GFS Didot"
  } else {
    family("eb-garamond")
  }

  block(width: 100%, above: 20pt, below: 20pt)[
    #set text(dir: if is-rtl { rtl } else { ltr })
    #grid(
      columns: (auto,) * words.len(),
      column-gutter: gutter,
      ..words.map(p => align(center)[
        #text(font: original-font, size: original-size, lang: lang, p.original)
        #v(5pt)
        #translit(text(size: translit-size, p.translit), color: color)
        #v(2pt)
        #text(..if gloss-font != auto { (font: gloss-font) }, size: gloss-size, fill: gray.darken(10%), p.gloss)
      ]),
    )
  ]
}
