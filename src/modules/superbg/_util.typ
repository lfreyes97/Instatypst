// ─────────────────────────────────────────────────────────────
//  superbg / _util.typ — utilidades internas (no se exporta solo)
//  sizes independientes + resolución theme-agnóstica + validación
// ─────────────────────────────────────────────────────────────

// Medidas propias (duplicadas a propósito: superbg NO importa
// social.typ de Instatypst — independencia total).
#let sizes = (
  instagram: (1080, 1080),
  square: (1080, 1080),
  story: (1080, 1920),
  twitter: (1600, 900),
  linkedin: (1200, 1200),
)

// Resuelve un color por defecto desde un theme opcional.
// `theme` es duck-typing: cualquier dict con `.colors` (p. ej. el
// theme de Instatypst) — NUNCA se importa Instatypst aquí.
// Uso: #_tcolor(theme, "primary", rgb("#4f46e5"))
#let _tcolor(theme, key, fallback) = {
  if theme == none { fallback } else if "colors" in theme and key in theme.colors {
    theme.colors.at(key)
  } else { fallback }
}

// Valida que size sea (w, h) numérico.
#let _check-size(size) = {
  if type(size) != array or size.len() != 2 {
    panic("superbg: `size` is (width, height), e.g. sizes.instagram, got " + repr(size))
  }
  size
}

// Normaliza spec: string | dict de capa | array de capas | (layers:, size:) ->
// (size:, layers: (...)) canónico.
#let _normalize(spec, size) = {
  if type(spec) == str {
    (size: size, layers: ((kind: "catalog", name: spec),))
  } else if type(spec) == array {
    (size: size, layers: spec)
  } else if type(spec) == dictionary {
    if "layers" in spec {
      let s = if "size" in spec { spec.size } else { size }
      (size: s, layers: spec.layers)
    } else if "kind" in spec {
      (size: size, layers: (spec,))
    } else {
      panic("superbg: unrecognized dictionary; use (kind: ..., ...) or (layers: (...), size: ...), got keys " + repr(spec.keys()))
    }
  } else {
    panic("superbg: spec is a string, a dictionary or an array, not " + repr(type(spec)))
  }
}
