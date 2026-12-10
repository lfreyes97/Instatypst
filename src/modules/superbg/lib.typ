// ─────────────────────────────────────────────────────────────
//  superbg — sistema componible de fondos para Typst
//
//  TRES NIVELES, una sola puerta:
//
//  NIVEL 1 — el catálogo de fondos con nombre (catalog.typ):
//    #superbg("neon-aura")
//    #superbg("cream-paper", theme: my-theme)
//    #bg-catalog("sunrise", colors: (blue, orange))
//    #catalog-names()                          // los nombres del catálogo
//
//  NIVEL 2 — un constructor por clase de fondo:
//    #bg-solid(rgb("#fdfbf7"))
//    #bg-gradient(from: blue, to: purple, angle: 135deg)
//    #bg-aura((pink, orange, yellow), size: sizes.story)
//    #bg-mesh((orange, pink, purple))          // malla orgánica (jitter + seed)
//    #bg-waves((blue, purple), background: white, anchor: "bottom")
//    #bg-topo(color: navy)                     // curvas de nivel
//    #bg-pattern(pattern: "dots", color: navy, step: 44)
//    #bg-halftone(color: navy, direction: "radial")
//    #bg-rays(color: orange, n: 24)            // sunburst
//    #bg-memphis(seed: 3, density: 26)         // confeti Memphis
//    #bg-vignette(intensity: 35%)
//    #bg-paper(scan: true, spine: "left")      // papel viejo / escaneado
//    #bg-coffee(cups: 2)                       // manchas de café generadas (aros + gotas)
//    #bg-coffee-stain(which: "A", x: .7, y: .2) // manchas de café reales (coffeestains, A–D)
//    #text(fill: worn-ink(black))[…]           // relleno de texto: tinta gastada
//    #bg-image(read("photo.jpg", encoding: none), opacity: 45%)
//    #bg-frame(blue, orange) · #bg-glass(x, y, w, h)
//    #text-on(rgb("#1c1917"))                  // color legible encima: white / black
//
//  NIVEL 3 — el motor de capas:
//    #superbg((layers: (
//      (kind: "solid", color: rgb("#1c1917")),
//      (kind: "aura", colors: (pink, orange)),
//      (kind: "pattern", pattern: "dots", opacity: 12%),
//      (kind: "vignette", intensity: 30%),
//      (kind: "catalog", name: "night"),       // las capas de un fondo del catálogo
//    )), size: sizes.instagram)
//
//  INDEPENDIENTE: no importa Instatypst. `theme:` es opcional y
//  duck-typing: cualquier dict con `.colors` sirve para los valores por
//  defecto; sin theme todo se pasa explícito.
//
//  DENTRO DE INSTATYPST: `lib` lo exporta como módulo (`superbg.bg-solid`…);
//  `superbg-page` da una página autónoma con el fondo y el cuerpo encima.
//
//  Nombres (dic 2026): el catálogo era `superbg-preset`, `preset-layers`,
//  `preset-list` y la capa `(kind: "preset")`; en Instatypst «preset» es otra
//  cosa (un diseño de `frame`), así que ahora es `bg-catalog`, `catalog-layers`,
//  `catalog-names` y `(kind: "catalog")`.
// ─────────────────────────────────────────────────────────────

#import "_util.typ": sizes, _normalize, _check-size
#import "solid.typ": bg-solid
#import "gradient.typ": bg-gradient
#import "spots.typ": bg-blob, bg-aura
#import "pattern.typ": bg-pattern, bg-vignette
#import "image-bg.typ": bg-image
#import "compose.typ": bg-frame, bg-glass, combine
#import "mesh.typ": bg-mesh
#import "waves.typ": bg-waves
#import "topo.typ": bg-topo
#import "halftone.typ": bg-halftone, bg-rays
#import "memphis.typ": bg-memphis
#import "paper.typ": bg-paper, bg-coffee, bg-coffee-stain, coffee-stain, coffee-stains, worn-ink
#import "color.typ": contrast, is-aa, text-on
#import "core.typ": _engine, _layer
#import "catalog.typ": catalog-layers, catalog-names, bg-catalog

// Expande las capas `(kind: "catalog", name:)` de un array de capas.
#let _expand(layers, theme, path, colors, center) = {
  let out = ()
  for c in layers {
    if type(c) == dictionary and c.at("kind", default: "") == "catalog" {
      let n = c.at("name", default: none)
      if n == none { panic("superbg: a catalog layer needs `name`, e.g. (kind: \"catalog\", name: \"night\")") }
      for pc in catalog-layers(n, theme: theme, path: c.at("path", default: path), colors: c.at("colors", default: colors), center: c.at("center", default: center)) {
        out.push(pc)
      }
    } else {
      out.push(c)
    }
  }
  out
}

// EL MOTOR PÚBLICO: acepta string | content (N2 ya armado) | dict de capa | array de capas | dict (layers:, size:).
#let superbg(spec, size: sizes.instagram, theme: none, path: none, colors: auto, center: auto) = {
  if type(spec) == content {
    // N2 ya compuesto con `+` (p. ej. bg-solid(..) + bg-pattern(..)): tal cual.
    spec
  } else if type(spec) == str {
    _engine(catalog-layers(spec, theme: theme, path: path, colors: colors, center: center), size, theme)
  } else {
    let norm = _normalize(spec, size)
    let layers = _expand(norm.layers, theme, path, colors, center)
    // Una capa que sea un nombre suelto (string) es un fondo del catálogo:
    let expanded = layers.map(c => if type(c) == str { catalog-layers(c, theme: theme, path: path, colors: colors, center: center) } else { c })
    // Aplanar: un fondo del catálogo devuelve un array de capas.
    let flat = ()
    for c in expanded { if type(c) == array { for x in c { flat.push(x) } } else { flat.push(c) } }
    _engine(flat, norm.size, theme)
  }
}

// Lienzo autónomo (sin Instatypst): página al tamaño dado con el fondo
// y el cuerpo encima. Para usar DENTRO de Instatypst, en cambio, llama
// a superbg() como primer hijo de canvas() — no uses esto.
#let superbg-page(spec, body, size: sizes.instagram, theme: none, path: none, colors: auto, center: auto) = {
  let size = _check-size(size)
  page(width: size.at(0) * 1pt, height: size.at(1) * 1pt, margin: 0pt, fill: white, [
    #superbg(spec, size: size, theme: theme, path: path, colors: colors, center: center)
    #body
  ])
}
