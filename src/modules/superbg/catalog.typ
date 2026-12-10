// ─────────────────────────────────────────────────────────────
//  superbg / catalog.typ — NIVEL 1: el catálogo de fondos con nombre
//  (en v1, presets.typ y luego catalogo.typ; las funciones eran
//  `preset-layers`, `preset-list` y `superbg-preset`: en Instatypst «preset»
//  es otra cosa).
//  Cada fondo del catálogo es un ARRAY DE CAPAS (para el motor), no contenido:
//  `catalog-layers()` + `catalog-names()` + `bg-catalog()` (dibujo directo).
// ─────────────────────────────────────────────────────────────

#import "_util.typ": sizes, _tcolor
#import "core.typ": _engine

#let _names = ("plain-light", "sunrise", "night", "cream-paper", "neon-aura", "soft-editorial", "subtle-grid", "dots", "dark-photo", "side-frame", "glass-aura", "dusk-mesh", "night-wave", "light-wave", "topo-paper", "halftone-pop", "memphis-party", "dawn-rays", "aurora", "old-paper", "scanned-paper", "coffee-paper")

#let catalog-names() = _names

// El array de capas de un fondo del catálogo, para el motor.
//   path: la imagen de "dark-photo" · colors: los dos colores · center: el papel claro.
#let catalog-layers(name, theme: none, path: none, colors: auto, center: auto) = {
  let p = if theme != none and "colors" in theme { theme.colors } else { none }
  let light = if p != none { p.light } else { rgb("#f5f5f4") }
  let white = if p != none { p.white } else { white }
  let dark = if p != none { p.dark } else { rgb("#1c1917") }
  let c1 = if colors != auto and type(colors) == array and colors.len() >= 1 { colors.at(0) } else if p != none { p.primary } else { rgb("#4f46e5") }
  let c2 = if colors != auto and type(colors) == array and colors.len() >= 2 { colors.at(1) } else if p != none { p.secondary } else { rgb("#db2777") }
  let center = if center == auto { white } else { center }

  if name == "plain-light" {
    ((kind: "solid", color: light),)
  } else if name == "sunrise" {
    ((kind: "gradient", from: c1, to: c2, angle: 135deg),)
  } else if name == "night" {
    ((kind: "solid", color: dark), (kind: "pattern", pattern: "dots", color: white, opacity: 10%), (kind: "vignette", color: black, intensity: 45%))
  } else if name == "cream-paper" {
    ((kind: "solid", color: rgb("#fdfbf7")), (kind: "noise", color: rgb("#78716c"), opacity: 6%))
  } else if name == "neon-aura" {
    ((kind: "solid", color: dark), (kind: "aura", colors: (c1, c2, if p != none { p.accent } else { rgb("#f59e0b") })), (kind: "vignette", color: black, intensity: 30%))
  } else if name == "soft-editorial" {
    ((kind: "solid", color: center), (kind: "pattern", pattern: "diagonal", color: c1, opacity: 7%, step: 56, thickness: 1.2))
  } else if name == "subtle-grid" {
    ((kind: "solid", color: center), (kind: "pattern", pattern: "grid", color: c1, opacity: 10%, step: 56, thickness: 1))
  } else if name == "dots" {
    ((kind: "solid", color: center), (kind: "pattern", pattern: "dots", color: c1, opacity: 14%, step: 44, radius: 2.6))
  } else if name == "dark-photo" {
    if path == none { panic("superbg: the catalog background \"dark-photo\" needs `path:` (the image)") }
    ((kind: "image", path: path, overlay: black, opacity: 45%), (kind: "vignette", color: black, intensity: 35%))
  } else if name == "side-frame" {
    ((kind: "frame", left: c1, right: c2, center: center),)
  } else if name == "glass-aura" {
    // Vidrio REAL: aura + panel en el MISMO svg (fusión).
    ((kind: "solid", color: dark), (kind: "aura", colors: (c1, c2), panel: (x: 140, y: 340, w: 800, h: 400, r: 48)),)
  } else if name == "dusk-mesh" {
    ((kind: "mesh", colors: (rgb("#f97316"), rgb("#ec4899"), rgb("#8b5cf6")), background: rgb("#1c1917")), (kind: "vignette", color: black, intensity: 30%))
  } else if name == "night-wave" {
    ((kind: "waves", colors: (c1, c2), background: dark), (kind: "vignette", color: black, intensity: 25%))
  } else if name == "light-wave" {
    ((kind: "waves", colors: (c1, c2), background: center),)
  } else if name == "topo-paper" {
    ((kind: "topo", color: c1, background: rgb("#fafaf9")),)
  } else if name == "halftone-pop" {
    ((kind: "solid", color: center), (kind: "halftone", color: c1, direction: "radial", background: none),)
  } else if name == "memphis-party" {
    ((kind: "memphis", colors: if colors == auto and p != none { (p.primary, p.secondary, p.accent) } else { colors }, background: center),)
  } else if name == "dawn-rays" {
    ((kind: "rays", color: c1, background: center, opacity: 14%),)
  } else if name == "aurora" {
    ((kind: "mesh", colors: (c1, c2, if p != none { p.accent } else { rgb("#f59e0b") }), background: dark), (kind: "pattern", pattern: "dots", color: white, opacity: 8%), (kind: "vignette", color: black, intensity: 30%))
  } else if name == "old-paper" {
    ((kind: "paper"),)
  } else if name == "scanned-paper" {
    ((kind: "paper", scan: true),)
  } else if name == "coffee-paper" {
    // manchas reales (coffeestains): un aro arriba a la derecha y
    // salpicaduras abajo
    ((kind: "paper"), (kind: "coffee-stain", which: "A", x: 0.8, y: 0.17, width: 0.5, rotation: 20deg), (kind: "coffee-stain", which: "C", x: 0.2, y: 0.9, width: 0.4, rotation: -15deg))
  } else {
    panic("superbg: unknown catalog background \"" + name + "\" (available: " + _names.join(", ") + ")")
  }
}

// NIVEL 1 directo: dibuja el fondo del catálogo (capas apiladas con place).
#let bg-catalog(name, size: sizes.instagram, theme: none, path: none, colors: auto, center: auto) = {
  _engine(catalog-layers(name, theme: theme, path: path, colors: colors, center: center), size, theme)
}
