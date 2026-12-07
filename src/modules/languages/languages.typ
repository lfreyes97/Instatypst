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
//    gr(body, authentic: false, fonts: auto)   griego; `authentic: true` usa GFS Didot; `fonts:` = una pareja (nombre o `ctx.fonts`)
//    he(body, cantillation: false, fonts: auto)   hebreo, con `dir: rtl`; `cantillation: true` usa Noto Serif Hebrew (taamim)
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
#let gr(body, authentic: false, fonts: auto) = text(
  font: _font(fonts, "greek", if authentic { "GFS Didot" } else { family("libertinus-serif") }),
  lang: "el",
)[#body]

// Hebreo, con niqqud. Fuerza dir: rtl — Typst no lo infiere solo de `lang:`.
// Libertinus Serif (embebida en Typst, sin instalar nada) tiene niqqud pero NO los acentos de cantilación
// (taamim): salen como cuadros vacíos. Con `cantillation: true` usa Noto Serif Hebrew (de Fonts/, hay que
// tenerla instalada), que sí los dibuja. Con `fonts:` manda el rol `hebrew` de la pareja.
#let he(body, cantillation: false, fonts: auto) = text(
  font: _font(fonts, "hebrew", if cantillation { family("noto-serif-hebrew") } else { family("libertinus-serif") }),
  lang: "he", dir: rtl,
)[#body]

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
  assert(language in ("greek", "hebrew", "latin"), message: "interlinear: `language` es \"greek\", \"hebrew\" o \"latin\", no " + repr(language))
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
