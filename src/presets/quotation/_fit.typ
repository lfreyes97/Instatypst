// ─────────────────────────────────────────────────────────────
//  presets/quotation/_fit.typ — medir, escalar y avisar de lo que no cabe
//
//  Lo que los 15 estilos de v1 traían de `_legacy/_base.typ` (ya borrado), sin
//  los errores: el contrato no deja fallar porque una cita sea larga (§1.4 de
//  spec/contrato.md).
//
//    dimensions(artboard)        (ancho, alto) en pt, desde px
//    scale-factor(artboard, base:) la escala de un estilo pensado sobre `base` px;
//                                el lado que más aprieta manda. Con base 1080 × 1080
//                                es `u`; con 1080 × 1350 (tandas geométrica y
//                                atmosférica) es la escala «de retrato» de v1
//    min-legible(artboard, px:)  el cuerpo mínimo legible: `px` por cada 1080 del
//                                lado corto (antes, del ancho)
//    overflow(variant, min-size) la marca de «no cabe»: un `metadata` con la etiqueta
//                                <instatypst-issue> que el servidor MCP lee con
//                                `typst query` (spec/mcp.md §7, código `overflow`).
//                                No se ve ni detiene la compilación.
// ─────────────────────────────────────────────────────────────

#import "/src/plain/scaffold.typ": fit-down

#let dimensions(artboard) = (artboard.at(0) * 1pt, artboard.at(1) * 1pt)

#let scale-factor(artboard, base: (1080, 1080)) = calc.min(artboard.at(0) / base.at(0), artboard.at(1) / base.at(1))

#let min-legible(artboard, px: 34) = px * 1pt * (calc.min(artboard.at(0), artboard.at(1)) / 1080)

#let overflow(variant, min-size) = [#metadata((
  instatypst: "overflow",
  preset: "quotation",
  variant: variant,
  min-size: min-size,
)) <instatypst-issue>]

// El mayor cuerpo, de `from` hacia abajo de punto en punto, con el que render(s)
// cabe en `height`. Baja hasta `min-size` y, si aún no cabe, hasta su mitad (el
// suelo duro): nunca falla. Dentro de `context`.
#let fit-or-floor(render, from, height, min-size) = {
  let s = fit-down(render, from, height, min: min-size, step: 1pt)
  if measure(render(s)).height > height { fit-down(render, s, height, min: min-size / 2, step: 1pt) } else { s }
}
