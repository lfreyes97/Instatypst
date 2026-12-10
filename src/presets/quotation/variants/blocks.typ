// ─────────────────────────────────────────────────────────────
//  presets/quotation/variants/blocks.typ — las variantes que salen de `modules/blockquotes`
//
//  Los bloques de cita de `blockquotes` son de ancho completo, para cualquier documento; aquí
//  cada uno se vuelve una lámina: el bloque, escalado a `u` (está medido en pt para ~1080 px),
//  centrado entre márgenes de 96 u y con el mayor cuerpo que cabe (`size` del bloque). El
//  código del bloque sigue en el módulo: es la única implementación.
//
//    variant             bloque                 qué es
//    "editorial"         blockquotes.editorial  doble borde, comilla grande, cursiva (la variante por defecto)
//    "accent-bar"        blockquotes.bar        barra de acento a la izquierda
//    "tinted-bar"        blockquotes.bar        la barra sobre un fondo teñido del acento
//    "card"              blockquotes.card       tarjeta con la comilla
//    "opening"           blockquotes.hero       dramática y centrada, para abrir una serie o una sección
//    "pull-quote"        blockquotes.pull       comilla gigante detrás y filete corto
//    "side-attribution"  blockquotes.lateral    la atribución girada al costado
//    "handwritten"       blockquotes.hand       manuscrita y centrada (rol de fuente `hand`)
//    "poem"              blockquotes.poetry     respeta los saltos de línea, con sangría colgante
//
//  Tema: «sheet» por defecto (el del módulo); fuentes: la pareja «versatile-sans». `theme:`
//  y `fonts:` llegan al bloque (los cinco roles; los roles `display`, `body` y `hand`).
// ─────────────────────────────────────────────────────────────

#import "/src/modules/blockquotes/blockquotes.typ" as bq
#import "/src/plain/scaffold.typ": fit-down
#import "../_fit.typ": overflow

#let _roles = ("paper", "ink", "quiet", "accent", "guide")

// Una variante de lámina a partir de un bloque `style(body, author:, work:, size:, theme:, fonts:, ..)`.
//   base, min   el cuerpo de partida y el mínimo legible (pt de diseño, sobre 1080)
//   work        si el bloque admite `work` (hand y poetry no)
#let _from(name, style, base: 56pt, min: 26pt, work: true, extra: (:)) = (
  theme: "sheet",
  fonts: "versatile-sans",
  rules: ctx => {
    let u = ctx.u / 1pt
    let m = 96 * ctx.u
    let (w, h) = ((ctx.width - 2 * m) / u, (ctx.height - 2 * m) / u)
    let theme = _roles.map(r => (r, ctx.tm.at(r))).to-dict()
    let fonts = ("display", "body", "hand").filter(r => r in ctx.fonts).map(r => (r, ctx.fonts.at(r))).to-dict()
    let src = if ctx.source.body == none { [] } else { ctx.source.body }
    let credit = (author: ctx.credit) + if work { (work: ctx.work) } else { (:) }
    let render(s) = block(width: w, style(src, ..credit, size: s, theme: theme, fonts: fonts, ..extra))
    place(center + horizon, scale(u * 100%, reflow: true, context {
      let s = fit-down(render, base, h, min: min / 2, step: 1pt)
      render(s)
      if s < min or measure(render(s)).height > h { overflow(name, min * u) }
    }))
    if ctx.brand != none { place(bottom + center, dy: -48 * ctx.u, ctx.brand) }
  },
)

#let variants = (
  editorial: _from("editorial", bq.editorial, base: 48pt),
  accent-bar: _from("accent-bar", bq.bar),
  tinted-bar: _from("tinted-bar", bq.bar, extra: (variant: "tinted")),
  card: _from("card", bq.card),
  opening: _from("opening", bq.hero, base: 72pt),
  pull-quote: _from("pull-quote", bq.pull),
  side-attribution: _from("side-attribution", bq.lateral, base: 48pt),
  handwritten: _from("handwritten", bq.hand, base: 72pt, work: false),
  poem: _from("poem", bq.poetry, base: 44pt, work: false),
)
