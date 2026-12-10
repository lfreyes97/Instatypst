// ─────────────────────────────────────────────────────────────
//  definicion.typ — la lámina de «definición» del carrusel de v1
//  (`carrusel-slide-definicion`): término, pronunciación, origen y cuerpo.
//
//  No es un preset ni una variante: es contenido libre sobre `plain`. El resto de
//  lo que hacía `carrusel` ya es `frame` (el contador es `pager:`, «Desliza →» es
//  `next`, el numeral de fondo es el elemento `numeral`). Si la lámina se repite
//  mucho, se promueve a variante de `plain` o a preset (DEUDA.md).
//
//    #import "definicion.typ": definicion
//    #definicion(termino: [Logos], pronunciacion: [ló-gos], origen: [Griego], pager: true)[…]
// ─────────────────────────────────────────────────────────────
#import "../src/lib.typ": *

#let _next(c) = if c == none { none } else { import "../src/elements.typ": next; next(c) }

#let _theme = (
  paper: rgb("#f4efe6"),
  ink: rgb("#1f1b16"),
  quiet: rgb("#6b6256"),
  accent: rgb("#a1362b"),
)

#let definicion(
  termino: none,
  pronunciacion: none,
  origen: none,
  pager: true,
  next: [Desliza →],
  theme: _theme,
  body,
) = {
  let t = theme
  frame(preset: "plain", theme: t, pager: pager, artboard: "portrait")[
    #_next(next)
    #align(horizon)[
      #grid(
        columns: (auto, auto), column-gutter: 24pt, align: bottom,
        text(weight: 900, size: 110pt, fill: t.accent, termino),
        if pronunciacion != none { text(size: 34pt, fill: t.quiet)[/#pronunciacion/] },
      )
      #if origen != none {
        v(20pt)
        box(
          fill: t.accent.transparentize(85%), radius: 30pt, inset: (x: 20pt, y: 10pt),
          text(weight: 700, size: 26pt, fill: t.accent, origen),
        )
      }
      #v(44pt)
      #text(size: 54pt, body)
    ]
  ]
}
