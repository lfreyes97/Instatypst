// ─────────────────────────────────────────────────────────────
//  frame.typ — el frame genérico: no conoce ningún preset
//
//    frame(preset:, variant:, artboard:, theme:, accent:, brand:, ..options, body)
//
//  preset    un descriptor (make:, variants:) o una FUNCIÓN propia
//            make(body, artboard:, theme:, brand:, ..opciones) -> page
//            Los nombres ("plain", "swiss"…) los resuelve lib, que tiene la tabla.
//  variant   auto = no pasarla. Con un descriptor, se valida contra sus
//            `variants`; con una función, la valida la función.
//  artboard  un nombre de `formats`, un (ancho, alto) en px o auto (= el que
//            declara el preset en su descriptor, `artboard:`; si no, "retrato")
//  theme, accent, brand   solo se entregan al preset si se dan: un preset que no
//            tiene acento no ve nunca `accent:` salvo que alguien lo pase
//  pager     false (por defecto) | true | (style:, index:, total:, reset:, lang:): el paginador de
//            v1 `lamina` (contador «3 / 8» y `next`; `style:` elige cómo se ve, y un preset o una
//            variante puede fijar el suyo, ver core/pager.typ). `true` cuenta las láminas con paginador
//            del documento; `reset: true` abre una serie nueva; `index`/`total` son la
//            cuenta manual. Global: `frame.with(pager: true)`.
//  ..options se pasan tal cual al preset
//
//  Cada preset del paquete exporta su frame, y es una sola línea:
//    #let swiss = frame.with(preset: preset)
//  Así el azúcar es la forma explícita por construcción (`DEUDA.md` §1.5, caso 2). Que
//  ningún preset del paquete se desvíe lo vigilan las reglas de capas (`DEUDA.md` §2.5); lo que haga quien
//  usa el paquete en su propio espacio es cosa suya.
//  `repeat` no está (`DEUDA.md` §2.1: espera a `topography`).
// ─────────────────────────────────────────────────────────────

#import "/src/core/artboard.typ": resolve-artboard
#import "/src/core/parts.typ" as _parts

#let frame(
  preset: auto,
  variant: auto,
  artboard: auto,
  theme: auto,
  accent: auto,
  brand: none,
  pager: false,
  ..options,
  body,
) = {
  let entry = if type(preset) == function { (make: preset, variants: auto) } else if type(preset) == dictionary and "make" in preset {
    (make: preset.make, variants: preset.at("variants", default: ()))
  } else {
    panic("frame: `preset` es un descriptor (make:, variants:) o una función, no " + repr(preset))
  }
  let name = if type(preset) == dictionary { preset.at("name", default: "?") } else { "?" }
  if variant != auto and entry.variants != auto {
    assert(variant in entry.variants, message: "frame: el preset `" + name + "` " + (
      if entry.variants.len() == 0 { "no tiene variantes" } else { "no tiene la variante " + repr(variant) + " (hay: " + entry.variants.join(", ") + ")" }
    ))
  }
  // `artboard: auto` es el formato que declara el preset (su descriptor), o retrato
  let artboard = if artboard == auto and type(preset) == dictionary { preset.at("artboard", default: auto) } else { artboard }
  let common = (artboard: resolve-artboard(artboard))
  if theme != auto { common.insert("theme", theme) }
  if accent != auto { common.insert("accent", accent) }
  if brand != none { common.insert("brand", brand) }
  if variant != auto { common.insert("variant", variant) }
  // `pager` viaja como un elemento más del cuerpo; lo lee el scaffold (los presets no cambian)
  let body = if pager == false or pager == none { body } else {
    _parts.part("pager", none, ..if type(pager) == dictionary { pager } else { (:) }) + body
  }
  (entry.make)(body, ..common, ..options.named())
}
