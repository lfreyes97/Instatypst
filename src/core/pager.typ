// ─────────────────────────────────────────────────────────────
//  core/pager.typ — el paginador de una lámina (DEUDA.md §2.1)
//
//  Lo que v1 dibujaba en `lamina`: un contador y, abajo a la derecha, el `next` («Desliza →»)
//  salvo en la última. Es una capa que el scaffold pone encima del preset; el preset no hace nada.
//
//    pager-layer(width, height, u, paper:, ink:, accent:, props:, next:)
//
//  props   (style:, index:, total:, reset:, lang:)
//          style    cómo se dibuja la cuenta (el valor por defecto lo puede fijar el preset o la
//                   variante con `default-pager:` del scaffold; el de `frame(pager:)` gana):
//                     "fraction" (por defecto)  3 / 8, arriba a la derecha
//                     "padded"                  03 / 08, a dos cifras como mínimo
//                     "of"                      3 de 8 (la palabra es de `i18n`, según `lang`)
//                     "quiet"                   3/8 con el total apagado
//                     "dot"                     ··●·· solo marca la actual, arriba al centro
//                     "line"                    una línea continua con una marca, arriba
//                     "bar"                     la barra segmentada de v1 (`lamina`), arriba
//          index, total  la cuenta manual; cada uno gana a la automática. Con los dos, la lámina
//                        no cuenta en la serie
//          reset    true: esta lámina abre una serie nueva y vuelve a contar desde 1
//          lang     "es" (por defecto), para la palabra de `of`
//  La cuenta automática es la de las láminas con paginador, no la de las páginas del
//  documento: una portada, o una página sin `pager`, no cuenta. Una serie va desde
//  la lámina con `reset` (o la primera) hasta la anterior al siguiente `reset`; el total
//  es el de esa serie.
//  next    el contenido del elemento `next`, o none
//
//  Las medidas están en `u` (lado corto / 1080). Cada lámina deja una marca
//  (`<instatypst-pager>`) y la cuenta sale de leer todas. El catálogo visual de estilos, con
//  los descartados, está en `.labs/contadores/`.
// ─────────────────────────────────────────────────────────────

#import "/src/modules/i18n/i18n.typ"

#let _pad(n, total) = {
  let s = str(n)
  "0" * calc.max(0, calc.max(2, str(total).len()) - s.len()) + s
}

// Cada estilo: where (dónde va) y f(i, t, ink, accent, s, w, lang) -> contenido.
// `s` es el tamaño base y `w` el ancho útil (para los que se extienden).
#let styles = (
  fraction: (where: "top-right", f: (i, t, ink, acc, s, w, lang) =>
    text(size: s, weight: 500, fill: acc, str(i) + " / " + str(t))),
  padded: (where: "top-right", f: (i, t, ink, acc, s, w, lang) =>
    text(size: s, weight: 700, tracking: 0.12em, fill: acc, _pad(i, t) + " / " + _pad(t, t))),
  of: (where: "top-right", f: (i, t, ink, acc, s, w, lang) =>
    text(size: s, weight: 500, fill: acc, str(i) + " " + i18n.of-word(lang) + " " + str(t))),
  quiet: (where: "top-right", f: (i, t, ink, acc, s, w, lang) =>
    text(size: s, weight: 600, fill: acc, str(i)) + text(size: s * 0.8, fill: ink.transparentize(55%), "/" + str(t))),
  dot: (where: "top-center", f: (i, t, ink, acc, s, w, lang) =>
    stack(dir: ltr, spacing: s * 0.45, ..range(1, t + 1).map(k => circle(radius: if k == i { s * 0.26 } else { s * 0.12 },
      fill: if k == i { acc } else { ink.transparentize(65%) })))),
  line: (where: "top-span", f: (i, t, ink, acc, s, w, lang) => {
    let x = w * (i - 1) / calc.max(t - 1, 1)
    box(width: w, height: s * 0.6, {
      place(horizon + left, line(length: w, stroke: s * 0.05 + ink.transparentize(65%)))
      place(horizon + left, line(length: x, stroke: s * 0.1 + acc))
      place(horizon + left, dx: x - s * 0.15, circle(radius: s * 0.15, fill: acc))
    })
  }),
  bar: (where: "top-span", f: (i, t, ink, acc, s, w, lang) => {
    let gap = s * 0.4
    let seg = (w - gap * (t - 1)) / t
    stack(dir: ltr, spacing: gap, ..range(1, t + 1).map(k =>
      rect(width: seg, height: s * 0.4, radius: s * 0.2, fill: if k <= i { acc } else { ink.transparentize(85%) })))
  }),
)

#let pager-layer(width, height, u, paper: white, ink: black, accent: red, props: (:), next: none) = {
  let style = props.at("style", default: "fraction")
  assert(style in styles, message: "pager: estilo desconocido " + repr(style) + " (hay: " + styles.keys().join(", ") + ")")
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
    let margin = L(70)
    let st = styles.at(style)
    let counter = (st.f)(index, total, ink, accent, L(26), width - 2 * margin, props.at("lang", default: "es"))
    if st.where == "top-right" { place(top + right, dx: -margin, dy: margin, counter) }
    else if st.where == "top-center" { place(top + center, dy: margin, counter) }
    else { place(top + left, dx: margin, dy: margin, counter) }
    if next != none and index < total {
      place(bottom + right, dx: -margin, dy: -margin, text(size: L(34), weight: 700, fill: accent, next))
    }
  }
}
