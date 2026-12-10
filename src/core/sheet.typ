// ─────────────────────────────────────────────────────────────
//  sheet.typ — `page(...)` que también cabe dentro de un documento (v1 `pliego`)
//
//  Los presets arman UNA página por pieza. Typst no permite anidar una página
//  en un contenedor, así que para mostrar una pieza dentro de otro documento
//  (un manual, una hoja de pruebas) hay que renderizarla aparte... o usar esto:
//
//    sheet(width:, height:, margin:, fill:, body)
//      · fuera de `embed`: es exactamente `page(...)`
//      · dentro de `embed(k, ...)`: un bloque de width × height, con el
//        mismo fondo, escalado por `k` (0,2 = 20 %) y recortado
//
//    #embed(0.25, swiss[#main[Todo es gracia.]])   // cabe en una A4
//
//  El modo viaja por la cadena de estilos (no por un `state`): un `state`
//  se resuelve en la iteración siguiente, y en la primera `page(...)`
//  dentro de un contenedor ya es un error. Un valor de estilo se lee al
//  instante. El canal es el costo de guionado (`text.costs.hyphenation`,
//  100 % por defecto): `embed` lo fija en 200 % + k·100 %, algo que
//  ningún preset usa (todos tienen el guionado apagado).
// ─────────────────────────────────────────────────────────────

#let sheet(..args) = context {
  let c = text.costs.hyphenation
  let n = args.named()
  let body = args.pos().first()
  if c < 200% {
    page(..n, body)
  } else {
    // dentro de `embed`: el mismo `page`, como bloque. El margen es el `inset` y el
    // `foreground` (el paginador) se coloca sobre la página entera, fuera del margen.
    let k = (c - 200%) / 100%
    let margin = n.at("margin", default: 0pt)
    if margin == auto { margin = 0pt }
    let overlay = n.at("foreground", default: none)
    scale(
      x: k * 100%, y: k * 100%, reflow: true,
      block(width: n.width, height: n.height, fill: n.at("fill", default: none), clip: true, {
        block(width: 100%, height: 100%, inset: margin, body)
        if overlay != none { place(top + left, block(width: 100%, height: 100%, overlay)) }
      }),
    )
  }
}

#let embed(k, body) = {
  set text(costs: (hyphenation: 200% + k * 100%))
  body
}
