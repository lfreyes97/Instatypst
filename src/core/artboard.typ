// ─────────────────────────────────────────────────────────────
//  artboard.typ — el lienzo: nombres de formato, tamaño y unidad
//
//  Un artboard es un nombre de `formats`, un (ancho, alto) en px, o `auto`
//  (= "portrait"). La unidad `u` es el lado corto entre 1080: en la API un
//  NÚMERO es una cantidad en u (`margin: 96`) y una LONGITUD es absoluta
//  (`margin: 96pt`). Typst no permite unidades propias, así que `66u` de la
//  spec se escribe `66`.
// ─────────────────────────────────────────────────────────────

#let formats = (
  portrait: (1080, 1350),
  square: (1080, 1080),
  instagram: (1080, 1080),
  story: (1080, 1920),
  twitter: (1600, 900),
  linkedin: (1200, 1200),
  // la pantalla de escritorio (16:9), el destino de WallTypst (fondos de pantalla)
  desktop: (1920, 1080),
)

#let resolve-artboard(artboard) = {
  if artboard == auto { formats.portrait } else if type(artboard) == str {
    if not artboard in formats {
      panic("frame: unknown artboard " + repr(artboard) + " (available: " + formats.keys().join(", ") + "; or pass (width, height))")
    }
    formats.at(artboard)
  } else if type(artboard) == array and artboard.len() == 2 { artboard } else {
    panic("frame: `artboard` is a name, a (width, height) or auto, not " + repr(artboard))
  }
}

// Tamaño del lienzo en pt, desde px.
#let dimensions(size) = (size.at(0) * 1pt, size.at(1) * 1pt)

// La unidad u como longitud: lado corto / 1080.
#let unit(size) = calc.min(size.at(0), size.at(1)) / 1080 * 1pt

// Número = u; longitud = absoluta.
#let len(v, u) = if type(v) == length { v } else { v * u }
