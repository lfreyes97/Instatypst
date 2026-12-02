// ─────────────────────────────────────────────────────────────
//  superbg / color.typ — contraste WCAG 2.x, con los nombres de superbg
//
//  Antes era una copia propia de la luminancia (con el umbral 0,03928 de la
//  errata de WCAG 2.0). Ahora es un adaptador sobre el módulo `color`, que es la
//  única implementación del contraste: superbg declara esa dependencia.
// ─────────────────────────────────────────────────────────────

#import "/src/modules/color/palettes/contrast.typ": contrast as _contrast

#let contrast(a, b) = _contrast(a, b)

#let is-aa(a, b, level: "normal") = {
  contrast(a, b) >= if level == "large" { 3 } else { 4.5 }
}

#let text-on(background, light: white, dark: rgb("#1c1917")) = {
  if contrast(background, light) >= contrast(background, dark) { light } else { dark }
}
