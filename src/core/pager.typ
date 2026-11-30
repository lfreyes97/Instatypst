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
//  props   (index:, total:, reset:)
//          index, total  la cuenta manual; cada uno gana a la automática. Con los dos, la lámina
//                        no cuenta en la serie
//          reset         true: esta lámina abre una serie nueva y vuelve a contar desde 1
//  La cuenta automática es la de las láminas con paginador, no la de las páginas del
//  documento: una portada, o una página sin `pager`, no cuenta. Una serie va desde
//  la lámina con `reset` (o la primera) hasta la anterior al siguiente `reset`; el total
//  es el de esa serie.
//  next    el contenido del elemento `next`, o none
//
//  Las medidas están en `u` (lado corto / 1080). Cada lámina deja una marca
//  (`<instatypst-pager>`) y la cuenta sale de leer todas.
// ─────────────────────────────────────────────────────────────

#let pager-layer(width, height, u, paper: white, ink: black, accent: red, props: (:), next: none) = {
  // con índice y total a mano la lámina no cuenta en la serie (no deja marca)
  let manual = "index" in props and "total" in props
  if not manual { [#metadata((reset: props.at("reset", default: false))) <instatypst-pager>] }
  context {
    let (index, total) = if manual { (props.index, props.total) } else {
      let marks = query(<instatypst-pager>).map(m => m.value)
      // yo soy la última marca hasta aquí (la mía va justo antes de este contexto)
      let me = query(selector(<instatypst-pager>).before(here())).len() - 1
      let start = range(0, me + 1).rev().find(i => marks.at(i).reset or i == 0)
      let end = range(me + 1, marks.len()).find(i => marks.at(i).reset)
      let end = if end == none { marks.len() } else { end }
      (props.at("index", default: me - start + 1), props.at("total", default: end - start))
    }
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
}
