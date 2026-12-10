// ─────────────────────────────────────────────────────────────
//  display-type.typ — el preset `display-type`: la tipografía es la imagen (antes `anaglyph`)
//
//  *Display type* es la letra hecha para mirarse más que para leerse: carteles donde una palabra, una
//  frase o un glifo enorme son el dibujo. Viene de la familia tipográfica de WallTypst. Se llamaba
//  `anaglyph`, pero las tintas desplazadas (el anaglifo) son solo una de sus técnicas.
//
//  display-type = plain (scaffold) + estas reglas, sobre `typography/glitcher.typ` (maqueta: ajusta,
//  elige palabras, ancla) y `typography/effects.typ` (pinta las pasadas de tinta).
//
//    variant              antes (anaglyph)  WallTypst               qué es
//    palabras y frase en tinta
//    "three-words"        "triple"         cartel-tres-tintas      las tres palabras más largas, una por tinta, apiladas
//    "stacked"            "stacked"        cartel-capas-apilado    la frase en líneas a todo el ancho, con una tinta de sombra
//    "stacked-outline"    "outline"        cartel-capas-contorno   lo mismo, con una tinta de relleno y otra en contorno
//    "keyword"            "stacked-key"    cartel-capas-clave      la frase como párrafo, con su palabra más larga resaltada
//    "color-bands"        "swiss-bands"    bandas-suizas           la frase en bandas de color con sangría, una por línea
//    "word"               "word"           cartel-capas-palabra    la palabra más larga en tres tintas desplazadas
//    "giant-word"         "scale"          cartel-capas-escala     una palabra enorme que sangra (girada en vertical) y la frase encima
//    "spine"              "edge"           cartel-capas-canto      una palabra girada a lo largo del canto, como un lomo, y el verso
//    "fade"               "fade"           cartel-degrade          una palabra en cursiva sobre un degradado, y el verso arriba
//    glifo protagonista
//    "glyph"              "glyph"          cartel-capas            un carácter gigante en dos tintas desplazadas y la cita abajo
//    "initial"            "initial"        cartel-inicial          la inicial del texto, gigante y recortada arriba
//    "disc"               "circle"         cartel-circulo          un disco enorme al borde, la inicial encima
//    "overprint"          "monogram"       cartel-monograma        una palabra impresa dos veces, en dos tipografías (relleno y contorno)
//    "roman-numeral"      "roman"          epigrafe                un numeral romano pálido de fondo (`#numeral[…]` o `#glyph[…]`)
//    "twin-initial"       "twin"           cartel-inicial-gemela   la inicial en dos tipografías y el texto con capitular doble
//    "twin-initial-sans"  "grotesque"      cartel-inicial-grotesca lo mismo en sans condensada (sin cursiva, sin justificar, en versales)
//    "glyph-title"        "poster"         cartel                  un signo gigante y el bloque de título (tag, main, subhead)
//  Las tres de comilla gigante («quote», «quote-echo», «quote-mark») están en `quotation` (giant-mark,
//  paired-marks, opening-mark). Un nombre viejo da un error que dice el nuevo.
//
//  Elementos: main (la frase), epigraph, verse, author, work, glyph, numeral, tag, subhead, brand. La frase
//  de la que salen las palabras es `main`, o el epígrafe, o el verso, o el contenido suelto.
//  Opciones:
//    seed     (def. 1) el azar de los desplazamientos (`random-between`), como la semilla de WallTypst
//    effect   auto (las pasadas de tinta de cada variante) | none (plano) | un efecto de
//             `typography.effects` para lo protagonista: `effect: typography.effects.long-shadow.with(…)`
//  Tema: los cinco roles; las tintas son `accent`, `accent-2`, `accent-3`, `accent-4` (antes `tint-a`…).
//  Fuentes por rol: `display` (la palabra o el glifo), `body` (el texto), `annotation` (la firma, la
//  referencia) y `echo` (la segunda cara de overprint y twin-initial*): `fonts:` las cambia todas.
//  Formato por defecto: `desktop` (1920 × 1080).
//  Escala: k = 1,08 u (la unidad de WallTypst, lado corto / 1000, escrita sobre la de V2).
//
//    #display-type(variant: "three-words")[
//      #verse[Es por la misericordia de Jehová que no somos consumidos…]
//      #work[Lamentaciones 3:22–23  ·  RV1909]
//    ]
// ─────────────────────────────────────────────────────────────

#import "/src/plain/scaffold.typ": scaffold
#import "/src/frame.typ": frame
#import "/src/modules/superbg/lib.typ": superbg
#import "/src/modules/typography/typography.typ": glitcher
#import "/src/modules/grid/grid.typ": layout-grid
#import "/src/core/blocks.typ": verse-block, in-cell, block-at, title-block, signature, glyph-at, wall-layout
#import "/src/modules/helpers/helpers.typ": aspect, pick, legible
#import "/src/resources/dropcaps/dropcaps.typ": dropcap

// Cada variante: su tema (los roles de las tintas son `accent`, `accent-2`…; antes `tint-a`…) y sus fuentes
// por rol (`display` la palabra o el glifo protagonista, `body` el texto, `annotation` la firma y la
// referencia; `echo` la segunda cara de `overprint` y `twin-initial*`). La familia de palabras en tinta
// usa Bebas Neue y Hanken Grotesk, las de la pareja `swiss`.
#let _A = (display: "Bebas Neue", body: "Hanken Grotesk", annotation: "Hanken Grotesk")
#let _descriptors = (
  three-words: (theme: (paper: rgb("#f3ede2"), ink: rgb("#16120f"), accent: rgb("#e8432a"), accent-2: rgb("#1d4fd8"), accent-3: rgb("#f2b705")), fonts: _A),
  stacked: (theme: (paper: rgb("#f1ebe0"), ink: rgb("#16120f"), accent: rgb("#ff4f8b"), accent-2: rgb("#1d3fd8")), fonts: _A),
  stacked-outline: (theme: (paper: rgb("#121212"), ink: rgb("#f4eee3"), accent: rgb("#ff5d8f")), fonts: _A),
  keyword: (theme: (paper: rgb("#f2ece1"), ink: rgb("#16120f"), accent: rgb("#e2412b")), fonts: _A),
  color-bands: (theme: (paper: rgb("#efe9de"), ink: rgb("#16120f"), accent: rgb("#2f5bd8"), accent-2: rgb("#16120f"), accent-3: rgb("#f07c5d"), accent-4: rgb("#9fc1b3")), fonts: _A),
  glyph: (theme: (paper: rgb("#f4eee3"), ink: rgb("#14110f"), accent: rgb("#00a39a"), accent-2: rgb("#ff8a3d")),
    fonts: (display: "Bodoni Moda", body: "Bebas Neue", annotation: "Hanken Grotesk")),
  word: (theme: (paper: rgb("#f3ede2"), ink: rgb("#16120f"), accent: rgb("#e8432a"), accent-2: rgb("#1d4fd8"), accent-3: rgb("#f2b705")), fonts: _A),
  giant-word: (theme: (paper: rgb("#10213a"), ink: rgb("#f1e9d8"), accent: rgb("#1c3a60"), accent-2: rgb("#ff7a59")), fonts: _A),
  spine: (theme: (paper: rgb("#f1ebe0"), ink: rgb("#16120f"), accent: rgb("#ff5d5d"), accent-2: rgb("#1d3fd8")),
    fonts: (display: "Bebas Neue", body: "DM Serif Display", annotation: "Hanken Grotesk")),
  fade: (theme: (paper: rgb("#0f1a24"), ink: rgb("#f0ece2"), accent: rgb("#9fd0d9"), accent-2: rgb("#2f5f6e")),
    fonts: (display: "Fraunces", body: "Literata", annotation: "DM Mono")),
  initial: (theme: (paper: rgb("#f2ede3"), ink: rgb("#1f1b17"), quiet: rgb("#6f665b"), accent: rgb("#d6452b")),
    fonts: (display: "Bodoni Moda", body: "Bodoni Moda", annotation: "Hanken Grotesk")),
  disc: (theme: (paper: rgb("#efe0dc"), ink: rgb("#5a2f36"), accent: rgb("#ddc1bc")),
    fonts: (display: "Bodoni Moda", body: "Bodoni Moda", annotation: "Hanken Grotesk")),
  overprint: (theme: (paper: rgb("#f4efe4"), ink: rgb("#1a1611"), accent: rgb("#3d3470"), accent-2: rgb("#c2563f")),
    fonts: (display: "Prata", echo: "Cormorant Garamond", body: "Cormorant Garamond", annotation: "Hanken Grotesk")),
  roman-numeral: (theme: (paper: rgb("#f5f1e8"), ink: rgb("#2a2622"), quiet: rgb("#7d7468"), accent: rgb("#e6dfd1")),
    fonts: (display: "Cormorant Garamond", body: "EB Garamond 12", annotation: "EB Garamond 12")),
  twin-initial: (theme: (paper: rgb("#f3eee5"), ink: rgb("#1f1b17"), accent: rgb("#c8452c")),
    fonts: (display: "Bodoni Moda", body: "EB Garamond 12", echo: "Cormorant Garamond", annotation: "EB Garamond 12")),
  twin-initial-sans: (theme: (paper: rgb("#14161b"), ink: rgb("#ece6d8"), accent: rgb("#ff6a3d")),
    fonts: (display: "Bebas Neue", body: "Hanken Grotesk", echo: "Outfit", annotation: "Hanken Grotesk")),
  glyph-title: (theme: (paper: rgb("#e2492f"), ink: rgb("#17120f"), accent: rgb("#c63b23")),
    fonts: (display: "Bodoni Moda", body: "Bebas Neue", annotation: "Hanken Grotesk")),
)

// la frase: `main`, o el epígrafe, o el verso, o el contenido suelto
#let _phrase(ctx) = {
  let p = ctx.parts
  glitcher.plain(if "main" in p { p.main.body } else if "epigraph" in p { p.epigraph.body } else if "verse" in p { p.verse.body } else { ctx.loose })
}

// el texto de la cita o epígrafe: `main`, o el epígrafe, o el verso
#let _body(ctx) = {
  let p = ctx.parts
  if "main" in p { p.main.body } else if "epigraph" in p { p.epigraph.body } else if "verse" in p { p.verse.body } else { none }
}

// la capitular doble de WallTypst: la inicial en `lines` líneas, con pasadas (cada una puede traer otra fuente),
// y la puntuación inicial colgada; `capitular` (V2, resources/dropcaps) la integra en el párrafo.
#let _dropcap-double(ctx, txt, s, k, lines: 3, font: "", style: "normal", passes: (), gap: 0.12) = context {
  let cs = txt.clusters()
  let i = cs.position(c => c.match(regex("[\p{L}\p{N}]")) != none)
  if i == none { return txt }
  let (pre, letter, rest) = (cs.slice(0, i).join(), cs.at(i), cs.slice(i + 1).join())
  let height = measure([x\ ] * lines).height
  let base = (font: font, weight: "regular", style: style, top-edge: "bounds", bottom-edge: "bounds", size: 100pt)
  let sz = 100pt * (height / measure(text(..base, letter)).height)
  let letter-box = glitcher.glyph(letter, passes, k, font: font, base: ctx.tm.accent, style: style, size-abs: sz, align-to: bottom + center)
  let letter-box = if pre == none or pre == "" { letter-box } else {
    box({
      place(top + left, dx: -measure(text(size: s, pre)).width - s * 0.08, text(size: s, fill: ctx.tm.accent, pre))
      letter-box
    })
  }
  dropcap([#rest], letter: letter-box, height: auto, gap: s * gap)
}

// la palabra: una línea ajustada a su celda y anclada en ella
#let _word(c, word, passes, k, x, y, anchor, font, base, seed, key, weight: "regular", style: "normal", turn: 0, scale: 1, dy: 0pt) = {
  let (cw, ch) = (c.w * 1pt, c.h * 1pt)
  place(top + left, dx: c.x * 1pt, dy: c.y * 1pt, box(width: cw, height: ch,
    glitcher.at(cw, ch, x, y, anchor, dy: dy, glitcher.line(word, cw, ch, passes, k, font: font, base: base,
      weight: weight, style: style, turn: turn, scale: scale, seed: seed, key: key))))
}

#let _rules(ctx, variant, seed) = {
  let part(k) = ctx.parts.at(k, default: none)
  let (width, height) = (ctx.width, ctx.height)
  let k = ctx.u * 1.08 // la unidad de WallTypst (lado corto / 1000) sobre la de V2: el mismo valor
  let ku = k / 1pt
  let asp = aspect(width, height)
  let size = (width / 1pt, height / 1pt)

  if variant == "three-words" {
    let cell = layout-grid(width / 1pt, height / 1pt, ku, (
      columns: pick((landscape: 12, ultrawide: 16, vertical: 6), asp), rows: pick((landscape: 12, vertical: 18), asp),
      gutter: 24, row-gutter: 0, margin: pick((landscape: 70, vertical: 56), asp), safe: "desktop"))
    let phrase = _phrase(ctx)
    let family = (ctx.font)("display")

    // tres palabras, una por tinta y fila; las filas se solapan y las tintas van al 82 %
    let rows = (
      (i: 1, tint: ctx.tm.accent, x: 0, y: 1, anchor: "bottom-left",
        cell: (landscape: (col: 2, span: 11, row: 1, rows: 5), ultrawide: (col: 3, span: 14, row: 1, rows: 5), vertical: (col: 1, span: 6, row: 3, rows: 4))),
      (i: 2, tint: ctx.tm.accent-2, x: 1, y: 0.5, anchor: "right",
        cell: (landscape: (col: 2, span: 11, row: 4, rows: 5), ultrawide: (col: 3, span: 14, row: 4, rows: 5), vertical: (col: 1, span: 6, row: 6, rows: 4))),
      (i: 3, tint: ctx.tm.accent-3, x: 0, y: 0, anchor: "top-left",
        cell: (landscape: (col: 2, span: 11, row: 7, rows: 4), ultrawide: (col: 3, span: 14, row: 7, rows: 4), vertical: (col: 1, span: 6, row: 9, rows: 4))),
    )
    for r in rows {
      let c = cell(pick(r.cell, asp))
      let (cw, ch) = (c.w * 1pt, c.h * 1pt)
      let word = upper(glitcher.key-words(phrase, r.i, 3))
      place(top + left, dx: c.x * 1pt, dy: c.y * 1pt, box(width: cw, height: ch,
        glitcher.at(cw, ch, r.x, r.y, r.anchor,
          glitcher.line(word, cw, ch, ((color: r.tint, opacity: 82%),), k, font: family, base: ctx.tm.ink))))
    }
    place(top + left, superbg(((kind: "noise", color: rgb("#3a2f20"), opacity: 8%),), size: size))

    let v = part("verse")
    if v != none {
      let work = part("work")
      let c = cell(pick((landscape: (col: 7, span: 6, row: 11, rows: 2), ultrawide: (col: 10, span: 7, row: 11, rows: 2),
        vertical: (col: 1, span: 6, row: 14, rows: 5)), asp))
      let left-side = asp == "vertical"
      in-cell(c, if left-side { "bottom-left" } else { "bottom-right" }, verse-block(ctx, v.body, if work == none { none } else { work.body }, k,
        width: c.w / ku, height: c.h / ku, margin-x: 0, margin-y: 0, size: 24, min-size: 16, leading: 0.3, font: "body",
        weight: 600, ref-font: "annotation", ref-weight: 700, ref-tracking: 0.16, ref-step: 1, ref-min: 15,
        ref-color: ctx.tm.ink, gap: 12, align-to: if left-side { left } else { right }))
    }
  } else if variant in ("stacked", "stacked-outline", "keyword") {
    let cell = layout-grid(width / 1pt, height / 1pt, ku, (
      columns: pick((landscape: 12, ultrawide: 16, vertical: 6), asp), rows: pick((landscape: 8, vertical: 12), asp),
      gutter: 24, margin: pick((landscape: 80, vertical: 56), asp), safe: "desktop"))
    let phrase = upper(_phrase(ctx))
    // lo que cambia entre las dos: las pasadas, el tope de tamaño y el umbral de «frase larga»
    let cfg = if variant == "keyword" {
      (size-max: 0, threshold: 99999, passes: (
        (color: ctx.tm.accent, opacity: 32%, dx: 6, dy: 5),
        (color: ctx.tm.ink, mark: ctx.tm.accent),
      ))
    } else if variant == "stacked" {
      (size-max: 330, threshold: 160, passes: (
        (color: ctx.tm.accent-2, opacity: 65%, long: false, dx: (range: (5, 9)), dy: (range: (4, 7))),
        (color: ctx.tm.accent, opacity: 95%),
      ))
    } else {
      (size-max: 300, threshold: 150, passes: (
        (color: ctx.tm.accent, opacity: 85%, dx: (range: (6, 12)), dy: (range: (5, 9))),
        (color: ctx.tm.ink, stroke: ctx.tm.ink, width: 1.6, fill: false, long: false),
      ))
    }
    let c = cell(pick((landscape: (col: 4, span: 9, row: 1, rows: 7), ultrawide: (col: 7, span: 10, row: 1, rows: 7),
      vertical: (col: 1, span: 6, row: 2, rows: 9)), asp))
    let (cw, ch) = (c.w * 1pt, c.h * 1pt)
    if variant == "keyword" {
      place(top + left, superbg(((kind: "noise", color: rgb("#3a2f20"), opacity: 7%),), size: size))
      let text-source = glitcher.plain(if "main" in ctx.parts { ctx.parts.main.body } else { ctx.loose })
      place(top + left, dx: c.x * 1pt, dy: c.y * 1pt, box(width: cw, height: ch,
        glitcher.at(cw, ch, 0, 0.5, "left", glitcher.paragraph(phrase, cw, ch, cfg.passes, k,
          font: (ctx.font)("display"), base: ctx.tm.ink, size: 150, lead: 0.2,
          highlight: upper(glitcher.longest-word(text-source)), seed: seed, key: "p.layers.2.pasadas"))))
    } else {
      place(top + left, dx: c.x * 1pt, dy: c.y * 1pt, box(width: cw, height: ch,
        glitcher.at(cw, ch, 0, 0, "top-left", glitcher.stacked(phrase, cw, ch, cfg.passes, k,
          font: (ctx.font)("display"), base: ctx.tm.ink, lines-max: 7, lead: 0.2, size-max: cfg.size-max,
          is-long: phrase.clusters().len() > cfg.threshold, seed: seed, key: "p.layers.1.pasadas"))))
    }
    // el grano: solo en `stacked` (contorno no tiene capa `ruido`)
    if variant == "stacked" { place(top + left, superbg(((kind: "noise", color: rgb("#3a2f20"), opacity: 8%),), size: size)) }

    // la firma: autor y fuente, abajo a la izquierda de su celda
    let (au, wk) = (part("author"), part("work"))
    if au != none or wk != none {
      let c = cell(pick((landscape: (col: 4, span: 9, row: 8, rows: 1), ultrawide: (col: 7, span: 10, row: 8, rows: 1),
        vertical: (col: 1, span: 6, row: 12, rows: 1)), asp))
      in-cell(c, "bottom-left", block(width: c.w * 1pt, signature(ctx, au, wk, k)))
    }
  } else if variant == "color-bands" {
    let cell = layout-grid(width / 1pt, height / 1pt, ku, (
      columns: pick((landscape: 12, ultrawide: 16, vertical: 6), asp), rows: pick((landscape: 8, vertical: 12), asp),
      gutter: 24, margin: pick((landscape: 80, vertical: 56), asp), safe: "desktop"))
    let c = cell(pick((landscape: (col: 3, span: 10, row: 1, rows: 7), ultrawide: (col: 5, span: 12, row: 1, rows: 7),
      vertical: (col: 1, span: 6, row: 2, rows: 9)), asp))
    let (cw, ch) = (c.w * 1pt, c.h * 1pt)
    let tm = ctx.tm
    place(top + left, dx: c.x * 1pt, dy: c.y * 1pt, box(width: cw, height: ch,
      glitcher.at(cw, ch, 0, 0.5, "left", glitcher.bands(upper(_phrase(ctx)), cw, ch,
        (tm.accent, tm.accent-2, tm.accent-3, tm.accent-4), (tm.paper, tm.paper, tm.paper, tm.ink),
        pick((landscape: (0, 90, 30, 140, 60, 0), vertical: (0, 40, 10, 60, 20, 0)), asp), k,
        font: (ctx.font)("display"), fallback: tm.ink, pad: 0.3, sep: 0.14, size-max: 150, lines-max: 6))))
    let (au, wk) = (part("author"), part("work"))
    if au != none or wk != none {
      let c = cell(pick((landscape: (col: 3, span: 10, row: 8, rows: 1), ultrawide: (col: 5, span: 12, row: 8, rows: 1),
        vertical: (col: 1, span: 6, row: 12, rows: 1)), asp))
      in-cell(c, "bottom-left", block(width: c.w * 1pt, signature(ctx, au, wk, k)))
    }
  } else if variant == "glyph" {
    // un carácter gigante en dos tintas desplazadas, y la cita abajo a la derecha
    let with-text = "main" in ctx.parts
    let sign = if "glyph" in ctx.parts { glitcher.plain(ctx.parts.glyph.body) } else { glitcher.choose(("&", "§", "?", "*"), "p.vars.signo", seed) }
    let gx = if with-text { pick((landscape: 0.36, vertical: 0.5), asp) } else { 0.55 }
    let gy = if with-text { pick((landscape: 0.5, vertical: 0.32), asp) } else { 0.5 }
    glitcher.at(width, height, gx, gy, "center", glitcher.glyph(sign, (
      (color: ctx.tm.accent, opacity: 80%),
      (color: ctx.tm.accent-2, opacity: 70%, dx: 46, dy: 28),
    ), k, font: (ctx.font)("display"), style: "italic", size: pick((landscape: 1350, vertical: 1100), asp), seed: seed, key: "p.layers"))
    place(top + left, superbg(((kind: "noise", color: rgb("#3a2f20"), opacity: 9%),), size: size))

    if with-text {
      let (au, wk) = (part("author"), part("work"))
      let sig = if au != none or wk != none {
        signature(ctx, au, wk, k, size: 104, min-size: 19, step: 3.6, tracking: 0.14, source-style: "italic", align-to: right)
      }
      place(bottom + right, dx: -80 * k, dy: -80 * k, verse-block(ctx, ctx.parts.main.body, none, k,
        width: pick((landscape: 820, vertical: 900), asp), height: pick((landscape: 520, vertical: 760), asp),
        size: 104, min-size: 52, leading: 0.2, font: "body", text-case: "upper", gap: 20, align-to: right, signature: sig))
    }
  } else if variant == "word" {
    let ku = k / 1pt
    let cell = wall-layout(width, height, ku, asp)
    let phrase = _phrase(ctx)
    let with-text = phrase != ""
    let tm = ctx.tm
    let c = cell(if with-text { pick((landscape: (col: 3, span: 10, row: 1, rows: 5), ultrawide: (col: 5, span: 12, row: 1, rows: 5),
      vertical: (col: 1, span: 6, row: 2, rows: 5)), asp) } else { (col: 1, row: 2, rows: 6) })
    _word(c, if with-text { upper(glitcher.longest-word(phrase)) } else { "GRACIA" }, (
      (color: tm.accent-3, opacity: 70%, dx: (range: (-30, -18)), dy: 12),
      (color: tm.accent-2, opacity: 75%, dx: (range: (-16, -8)), dy: -8),
      (color: tm.accent, opacity: 85%),
    ), k, 1, 1, "bottom-right", (ctx.font)("display"), tm.ink, seed, "p.layers.1.pasadas")
    place(top + left, superbg(((kind: "noise", color: rgb("#3a2f20"), opacity: 8%),), size: size))
    if "main" in ctx.parts {
      let (au, wk) = (part("author"), part("work"))
      let c = cell(pick((landscape: (col: 3, span: 10, row: 6, rows: 3), ultrawide: (col: 5, span: 12, row: 6, rows: 3),
        vertical: (col: 1, span: 6, row: 8, rows: 5)), asp))
      in-cell(c, "bottom-right", verse-block(ctx, ctx.parts.main.body, none, k, width: c.w / ku, height: calc.min(300, c.h / ku),
        margin-x: 0, margin-y: 0, size: 40, min-size: 26, leading: 0.3, weight: 600, font: "body", gap: 16, align-to: right,
        signature: if au != none or wk != none { signature(ctx, au, wk, k, size: 40, min-size: 18, step: 2, tracking: 0.16, source-style: "italic", align-to: right) }))
    }
  } else if variant == "giant-word" {
    let ku = k / 1pt
    let cell = wall-layout(width, height, ku, asp)
    let phrase = _phrase(ctx)
    let with-text = phrase != ""
    let tm = ctx.tm
    let c = cell(pick((landscape: (col: 3, span: 10, row: 1, rows: 8, bleed: "right"), ultrawide: (col: 5, span: 12, row: 1, rows: 8, bleed: "right"),
      vertical: (col: 1, span: 6, row: 1, rows: 12, bleed: true)), asp))
    _word(c, if with-text { upper(glitcher.longest-word(phrase)) } else { "GLORIA" }, ((color: tm.accent),), k,
      pick((landscape: 0.62, vertical: 0.5), asp), 0.5, "center", (ctx.font)("display"), tm.ink, seed, "p.layers.1.pasadas",
      turn: pick((landscape: 0, vertical: -90), asp), scale: if with-text { pick((landscape: 1.25, vertical: 1.1), asp) } else { 0.9 })
    if with-text {
      let c = cell(pick((landscape: (col: 6, span: 6, row: 2, rows: 5), ultrawide: (col: 9, span: 7, row: 2, rows: 5),
        vertical: (col: 1, span: 6, row: 3, rows: 7)), asp))
      let (cw, ch) = (c.w * 1pt, c.h * 1pt)
      place(top + left, dx: c.x * 1pt, dy: c.y * 1pt, box(width: cw, height: ch,
        glitcher.at(cw, ch, 0, 0.5, "left", glitcher.paragraph(upper(phrase), cw, ch, (
          (color: tm.accent-2, opacity: 80%, dx: 5, dy: 4), (color: tm.ink),
        ), k, font: (ctx.font)("display"), base: tm.ink, size: 110, lead: 0.16, is-long: phrase.clusters().len() > 220))))
      let (au, wk) = (part("author"), part("work"))
      if au != none or wk != none {
        let c = cell(pick((landscape: (col: 6, span: 6, row: 7, rows: 2), ultrawide: (col: 9, span: 7, row: 7, rows: 2),
          vertical: (col: 1, span: 6, row: 11, rows: 2)), asp))
        in-cell(c, "bottom-left", block(width: c.w * 1pt, signature(ctx, au, wk, k, author-color: tm.accent-2, source-color: tm.ink)))
      }
    }
  } else if variant == "spine" {
    let ku = k / 1pt
    let cell = wall-layout(width, height, ku, asp)
    let phrase = _phrase(ctx)
    let with-text = phrase != ""
    let tm = ctx.tm
    let which = glitcher.choose(("first", "longest", "last"), "p.vars.palabra", seed)
    let c = cell(if with-text { pick((landscape: (col: 11, span: 2, row: 1, rows: 8, bleed: "y"), ultrawide: (col: 15, span: 2, row: 1, rows: 8, bleed: "y"),
      vertical: (col: 5, span: 2, row: 1, rows: 12, bleed: "y")), asp) } else { pick((landscape: (col: 9, span: 4, row: 1, rows: 8, bleed: "y"),
      ultrawide: (col: 12, span: 5, row: 1, rows: 8, bleed: "y"), vertical: (col: 3, span: 4, row: 1, rows: 12, bleed: "y")), asp) })
    _word(c, if with-text { upper(glitcher.pick-word(phrase, which)) } else { "GRACIA" }, (
      (color: tm.accent, opacity: 85%, dx: -10, dy: 8),
      (color: tm.accent-2, stroke: tm.accent-2, width: 2, fill: false),
    ), k, 1, 0.5, "right", (ctx.font)("display"), tm.ink, seed, "p.layers.1.pasadas", turn: -90)
    let cb = cell(pick((landscape: (col: 4, span: 6, row: 2, rows: 6), ultrawide: (col: 7, span: 7, row: 2, rows: 6),
      vertical: (col: 1, span: 4, row: 3, rows: 9)), asp))
    let (au, wk) = (part("author"), part("work"))
    if part("verse") != none {
      in-cell(cb, "bottom-left", verse-block(ctx, part("verse").body, if wk == none { none } else { wk.body }, k, width: cb.w / ku, height: cb.h / ku,
        margin-x: 0, margin-y: 0, size: 60, min-size: 30, leading: 0.28, font: "body", ref-font: "annotation", ref-weight: 700,
        ref-tracking: 0.18, ref-step: 3.2, ref-min: 18, ref-color: tm.ink, gap: 20, align-to: left))
    } else if part("epigraph") != none {
      in-cell(cb, "bottom-left", verse-block(ctx, part("epigraph").body, none, k, width: cb.w / ku, height: cb.h / ku,
        margin-x: 0, margin-y: 0, size: 60, min-size: 30, leading: 0.28, font: "body", gap: 20, align-to: left,
        signature: if au != none or wk != none { signature(ctx, au, wk, k, size: 60, min-size: 18, step: 3.2, tracking: 0.18, source-style: "italic") }))
    }
  } else if variant == "fade" {
    let ku = k / 1pt
    let cell = wall-layout(width, height, ku, asp, rows: (landscape: 10, vertical: 14), margin: (landscape: 72, vertical: 56))
    let phrase = _phrase(ctx)
    let tm = ctx.tm
    place(top + left, superbg(((kind: "gradient", from: tm.paper, to: tm.accent-2, angle: 90deg),
      (kind: "noise", color: white, opacity: 9%)), size: size))
    let c = cell(pick((landscape: (row: 6, rows: 4, bleed: true), vertical: (row: 9, rows: 6, bleed: true)), asp))
    _word(c, lower(if phrase != "" { glitcher.longest-word(phrase) } else { "gracia" }), ((color: tm.accent, opacity: 92%),), k,
      0.5, 1, "bottom", (ctx.font)("display"), tm.ink, seed, "p.layers.2.pasadas", weight: 600, style: "italic",
      dy: pick((landscape: 40, vertical: -40), asp) * k)
    let v = part("verse")
    if v != none {
      let work = part("work")
      let cb = cell(pick((landscape: (col: 6, span: 7, row: 1, rows: 5), ultrawide: (col: 9, span: 8, row: 1, rows: 5),
        vertical: (col: 1, span: 6, row: 2, rows: 7)), asp))
      let right-side = asp != "vertical"
      in-cell(cb, if right-side { "top-right" } else { "top-left" }, verse-block(ctx, v.body, if work == none { none } else { work.body }, k,
        width: cb.w / ku, height: cb.h / ku, margin-x: 0, margin-y: 0, size: 56, min-size: 30, leading: 0.34, font: "body",
        ref-font: "annotation", ref-tracking: 0.14, ref-step: 3, ref-min: 19, ref-color: tm.accent, rule: true, rule-length: 56, rule-width: 1.6,
        gap: 30, align-to: if right-side { right } else { left }))
    }
  } else if variant in ("initial", "disc", "overprint", "roman-numeral") {
    let tm = ctx.tm
    let body = _body(ctx)
    let text-plain = if body == none { "" } else { glitcher.plain(body) }
    let with-text = text-plain != ""
    // el signo dado: `#glyph[…]`; en roman-numeral, antes `#numeral[…]` (el número protagonista)
    let given = if variant == "roman-numeral" and "numeral" in ctx.parts { glitcher.plain(ctx.parts.numeral.body) } else if "glyph" in ctx.parts { glitcher.plain(ctx.parts.glyph.body) } else { none }
    let bodoni = (ctx.font)("display")
    // el bloque de texto (epígrafe) y su firma, por variante
    let (au, wk) = (part("author"), part("work"))
    if variant == "initial" {
      let sign = if given != none { given } else if with-text { glitcher.initial(text-plain) } else { glitcher.choose(("R", "G", "S", "A"), "p.layers.1.contenido", seed) }
      glyph-at(ctx, sign, ((color: tm.accent),), k, bodoni, if with-text { pick((landscape: 1150, vertical: 1050), asp) } else { 1400 },
        if with-text { pick((landscape: 0.74, vertical: 0.6), asp) } else { pick((landscape: 0.66, vertical: 0.55), asp) },
        if with-text { 0 } else { 0.5 }, if with-text { "top" } else { "center" }, seed, "p.layers.1.pasadas",
        dy: if with-text { -400 } else { 0 }, style: "italic")
      if body != none {
        block-at("bottom-right", 100, 90, k, verse-block(ctx, body, none, k, width: pick((landscape: 900, vertical: 900), asp),
          height: pick((landscape: 340, vertical: 700), asp), margin-x: 100, margin-y: 90, size: 58, min-size: 30, style: "italic",
          leading: 0.26, font: "body", gap: 22, align-to: right,
          signature: signature(ctx, au, wk, k, size: 58, min-size: 19, step: 3.4, tracking: 0.16, weight: 600, source-style: "italic",
            align-to: right, source-color: tm.quiet)))
      }
    } else if variant == "disc" {
      let r = pick((landscape: 760, ultrawide: 700, vertical: 620), asp) * k
      let cx = pick((landscape: 1.0, ultrawide: 0.9, vertical: 0.84), asp)
      let cy = pick((landscape: 0.48, vertical: 0.32), asp)
      place(top + left, dx: cx * width - r, dy: cy * height - r, circle(radius: r, fill: tm.accent))
      let sign = if given != none { given } else if with-text { glitcher.initial(text-plain) } else { glitcher.choose(("R", "G", "S", "A"), "p.layers.2.contenido", seed) }
      glyph-at(ctx, sign, ((color: tm.ink, opacity: 82%),), k, bodoni, pick((landscape: 560, ultrawide: 540, vertical: 480), asp),
        pick((landscape: 0.82, ultrawide: 0.8, vertical: 0.76), asp), cy, "center", seed, "p.layers.2.pasadas", style: "italic")
      place(top + left, superbg(((kind: "noise", color: black, opacity: 5%),), size: size))
      if body != none {
        let (mx, my) = (pick((landscape: 200, vertical: 150), asp), pick((landscape: 96, vertical: 70), asp))
        block-at("bottom-left", mx, my, k, verse-block(ctx, body, none, k, width: pick((landscape: 640, vertical: 760), asp),
          height: pick((landscape: 420, vertical: 520), asp), margin-x: mx, margin-y: my, size: 62, min-size: 34, style: "italic",
          leading: 0.28, font: "body", gap: 24, align-to: left,
          signature: signature(ctx, au, wk, k, size: 62, min-size: 18, step: 3.2, tracking: 0.14, weight: 600, source-style: "italic")))
      }
    } else if variant == "overprint" {
      let word = if given != none { given } else { glitcher.choose(("REDEMPTIO", "MISERICORDIA", "SALUS", "GRATIA"), "p.vars.palabra", seed) }
      let target = pick((landscape: 0.76, vertical: 0.88), asp) * width
      let gy = pick((landscape: 0.36, vertical: 0.26), asp)
      glyph-at(ctx, word, ((color: tm.accent, dx: -28, dy: 22),), k, (ctx.font)("display"), 1150, 0.5, gy, "center", seed, "p.layers.1.pasadas",
        target-width: target, size-max: 1500)
      glyph-at(ctx, word, ((color: tm.accent-2, opacity: 85%, stroke: tm.accent-2, width: 5, fill: false, dx: 34, dy: -18),), k,
        (ctx.font)("echo"), 1150, 0.5, gy, "center", seed, "p.layers.2.pasadas", style: "italic", target-width: target, size-max: 1500)
      place(top + left, superbg(((kind: "noise", color: black, opacity: 6%),), size: size))
      if body != none {
        block-at("bottom-right", 100, 90, k, verse-block(ctx, body, none, k, width: pick((landscape: 880, vertical: 900), asp),
          height: pick((landscape: 340, vertical: 680), asp), margin-x: 100, margin-y: 90, size: 56, min-size: 28, style: "italic",
          leading: 0.24, font: "body", gap: 20, align-to: right,
          signature: signature(ctx, au, wk, k, size: 56, min-size: 18, step: 3.4, tracking: 0.16, weight: 600, source-style: "italic", align-to: right)))
      }
    } else {
      // roman: grano, un numeral romano pálido y el epígrafe arriba a la derecha
      place(top + left, superbg(((kind: "noise", color: rgb("#5a4a30"), opacity: 5%),), size: size))
      let sign = if given != none { given } else { glitcher.choose(("I", "II", "III", "IV", "V", "VII", "IX", "XII"), "p.layers.2.contenido", seed) }
      glyph-at(ctx, sign, ((color: tm.accent),), k, (ctx.font)("display"), 620, pick((landscape: 0.66, vertical: 0.5), asp),
        pick((landscape: 0.66, vertical: 0.6), asp), "center", seed, "p.layers.2.pasadas", weight: 300)
      if body != none {
        block-at("top-right", 120, 150, k, verse-block(ctx, body, none, k, width: 720, height: 480, margin-x: 120, margin-y: 150, size: 50,
          min-size: 30, style: "italic", leading: 0.38, font: "body", gap: 22, align-to: right, rule: true, rule-length: 40,
          rule-width: 1.2, ref-color: tm.quiet,
          signature: signature(ctx, au, wk, k, size: 50, min-size: 20, step: 1.6, ratio: 1.333, tracking: 0.04, weight: 400, font: "annotation",
            case: "smallcaps", dash: "— ", source-style: "italic", align-to: right, source-color: tm.quiet)))
      }
    }
  } else if variant in ("twin-initial", "twin-initial-sans") {
    let ku = k / 1pt
    let tm = ctx.tm
    let cfg = if variant == "twin-initial" {
      (style: "italic", justify: true, case: "smallcaps", display: "display", body: "body", echo: "echo")
    } else {
      (style: "normal", justify: false, case: "upper", display: "display", body: "body", echo: "echo")
    }
    let cell = layout-grid(width / 1pt, height / 1pt, ku, (
      columns: pick((landscape: 12, ultrawide: 16, vertical: 6), asp), rows: pick((landscape: 12, vertical: 16), asp),
      gutter: 24, margin: pick((landscape: 64, vertical: 56), asp), safe: "desktop"))
    let body = _body(ctx)
    let text-plain = if body == none { "" } else { glitcher.plain(body) }
    let with-text = text-plain != ""
    let sign = if "glyph" in ctx.parts { glitcher.plain(ctx.parts.glyph.body) } else if with-text { glitcher.initial(text-plain) } else { "G" }
    let gc = if with-text {
      cell(pick((landscape: (col: 4, span: 6, row: 1, rows: 5, bleed: "top"), ultrawide: (col: 6, span: 6, row: 1, rows: 5, bleed: "top"),
        vertical: (col: 1, span: 6, row: 1, rows: 6, bleed: "top")), asp))
    } else { cell((safe: false)) }
    glyph-at(ctx, sign, (
      (color: tm.accent, opacity: 85%, dx: 14, dy: 10),
      (font: (ctx.font)(cfg.echo), stroke: tm.ink, width: 2.2, fill: false),
    ), k, (ctx.font)(cfg.display), if with-text { 520 } else { 900 }, 0.5, if with-text { 1 } else { 0.5 },
      if with-text { "bottom" } else { "center" }, seed, "p.layers.1.pasadas", cell: gc, style: cfg.style, align-to: bottom + center)
    if with-text {
      let (au, wk) = (part("author"), part("work"))
      let cb = cell(pick((landscape: (col: 4, span: 6, row: 7, rows: 6), ultrawide: (col: 6, span: 6, row: 7, rows: 6),
        vertical: (col: 1, span: 6, row: 8, rows: 8)), asp))
      let capital(s) = _dropcap-double(ctx, text-plain, s, k, lines: 3, font: (ctx.font)(cfg.display), style: cfg.style, passes: (
        (color: tm.accent, opacity: 85%, dx: 3, dy: 2),
        (font: (ctx.font)(cfg.echo), stroke: tm.ink, width: 0.8, fill: false),
      ))
      let is-verse = part("verse") != none
      in-cell(cb, "top", verse-block(ctx, capital, if is-verse and wk != none { wk.body } else { none }, k, width: cb.w / ku, height: cb.h / ku,
        margin-x: 0, margin-y: 0, size: 46, min-size: 24, leading: 0.4, font: cfg.body, justify: cfg.justify, hyphenate: cfg.justify,
        ref-font: "annotation", ref-case: cfg.case, ref-tracking: 0.08, ref-step: 2, ref-min: 20, ref-color: tm.accent, ref-align: center,
        gap: 26, align-to: left,
        signature: if not is-verse and (au != none or wk != none) {
          signature(ctx, au, wk, k, size: 46, min-size: 20, step: 2, tracking: 0.04, weight: 400, font: "annotation", case: cfg.case,
            source-style: "italic", author-color: tm.accent, source-color: tm.ink)
        }))
    }
  } else if variant == "glyph-title" {
    // un signo gigante (cursiva) y el título abajo a la derecha; el signo cede el centro si hay título
    let tm = ctx.tm
    let with-text = "main" in ctx.parts
    let sign = if "glyph" in ctx.parts { glitcher.plain(ctx.parts.glyph.body) } else { glitcher.choose(("&", "?", "§", "&"), "p.layers.1.contenido", seed) }
    glyph-at(ctx, sign, ((color: tm.accent),), k, (ctx.font)("display"), pick((landscape: 1350, vertical: 1150), asp),
      if with-text { pick((landscape: 0, vertical: 0.5), asp) } else { pick((landscape: 0.66, vertical: 0.55), asp) },
      if with-text { pick((landscape: 0.52, vertical: 0.3), asp) } else { pick((landscape: 0.5, vertical: 0.4), asp) },
      if with-text { pick((landscape: "left", vertical: "center"), asp) } else { "center" }, seed, "p.layers.1.pasadas",
      dx: if with-text and asp != "vertical" { -110 } else { 0 }, style: "italic")
    place(top + left, superbg(((kind: "noise", color: black, opacity: 7%),), size: size))
    if with-text {
      block-at("bottom-right", 76, 76, k, title-block(ctx, part("tag"), ctx.parts.main, part("subhead"), k, size: 150, ratio: 1.618, width: 900, margin: 76,
        leading: 0.14, gap: 14, sub-step: 4, kicker-step: 3, align-to: right, font: "body", sub-font: "annotation", sub-weight: 600,
        sub-case: "upper", sub-tracking: 0.14em))
    }
  }
  if ctx.brand != none { place(bottom + left, dx: 70 * k, dy: -70 * k, ctx.brand) }
}

#let variants = _descriptors.keys()

// Los nombres de `anaglyph`: el error dice el nuevo (las tres de comilla están ahora en quotation).
#let renamed = (
  triple: "three-words", outline: "stacked-outline", stacked-key: "keyword", swiss-bands: "color-bands",
  scale: "giant-word", edge: "spine", circle: "disc", monogram: "overprint", roman: "roman-numeral",
  twin: "twin-initial", grotesque: "twin-initial-sans", poster: "glyph-title",
  quote: "quotation (variant: giant-mark)", quote-echo: "quotation (variant: paired-marks)", quote-mark: "quotation (variant: opening-mark)",
)
#let default-variant = "three-words"
#let _roles = ("paper", "ink", "quiet", "accent", "guide")

#let make(
  body,
  artboard: "desktop",
  theme: auto,
  accent: auto,
  brand: none,
  fonts: auto,
  variant: auto,
  seed: 1,
  effect: auto,
  ..elements,
) = {
  assert(effect == auto or effect == none or type(effect) == function,
    message: "display-type: `effect` is auto, none or an effect of typography.effects (content → content), not " + repr(effect))
  let name = if variant == auto { default-variant } else { variant }
  if name not in _descriptors {
    panic("display-type: unknown variant " + repr(name) + (if name in renamed { " (renamed to " + renamed.at(name) + ")" }
      else { " (available: " + variants.join(", ") + ")" }))
  }
  let v = _descriptors.at(name)
  scaffold(
    body,
    artboard: artboard,
    theme: theme,
    accent: accent,
    brand: brand,
    fonts: fonts,
    default-theme: v.theme,
    default-fonts: v.fonts,
    extra-roles: v.theme.keys().filter(r => r not in _roles),
    known: ("main", "epigraph", "verse", "author", "work", "glyph", "numeral", "tag", "subhead", "brand"),
    fn: "display-type",
    elements: elements,
    rules: ctx => {
      glitcher.effect.update(_ => effect) // con una función, `update` la aplicaría al valor viejo
      _rules(ctx, name, seed)
      glitcher.effect.update(auto)
    },
  )
}

// El preset y su frame: una línea, sin firma propia.
#let preset = (name: "display-type", make: make, variants: variants, artboard: "desktop", renamed: renamed)
#let display-type = frame.with(preset: preset)
