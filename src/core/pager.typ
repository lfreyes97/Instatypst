// ─────────────────────────────────────────────────────────────
//  core/pager.typ — el paginador de una lámina (DEUDA.md §2.1)
//
//  Lo que v1 dibujaba en `lamina`: una barra segmentada arriba (un tramo por
//  página, llenos hasta la actual), el «03 / 08» y, abajo a la derecha, el
//  `next` («Desliza →») salvo en la última. Es una capa que el scaffold pone
//  encima del preset; el preset no hace nada.
//
//    pager-layer(width, height, u, paper:, ink:, accent:, props:, next:)
//
//  props   (index:, total:): la cuenta manual. Sin ellos, la cuenta es la de las
//          páginas del documento (`counter(page)`), y total = la última.
//  next    el contenido del elemento `next`, o none
//
//  Las medidas están en `u` (lado corto / 1080). Va dentro de `context`.
// ─────────────────────────────────────────────────────────────

#let pager-layer(width, height, u, paper: white, ink: black, accent: red, props: (:), next: none) = context {
  let index = props.at("index", default: counter(page).get().first())
  let total = props.at("total", default: counter(page).final().first())
  let L(v) = v * u
  let margin = L(88)
  let usable = width - 2 * margin
  let gap = L(10)
  let seg = if total > 0 { (usable - gap * (total - 1)) / total } else { usable }
  for i in range(total) {
    place(top + left, dx: margin + i * (seg + gap), dy: margin,
      rect(width: seg, height: L(10), radius: L(5), fill: if i < index { accent } else { ink.transparentize(85%) }))
  }
  let zeros(n) = if total >= 10 and n < 10 { "0" + str(n) } else { str(n) }
  place(top + left, dx: margin, dy: margin + L(10) + L(0.04 * 1080),
    text(size: L(32), weight: 700, tracking: 0.12em, fill: accent, zeros(index) + " / " + zeros(total)))
  if next != none and index < total {
    place(bottom + right, dx: -margin, dy: -margin, text(size: L(34), weight: 700, fill: accent, next))
  }
}
