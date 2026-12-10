// ─────────────────────────────────────────────────────────────
//  build.typ — la API pública para crear presets fuera del repo
//
//    #import "@local/instatypst:0.2.0": frame, build
//    #let mio(body, artboard: (1080, 1350), theme: auto, ..options) = build.scaffold(
//      body, artboard: artboard, theme: theme, default-theme: (…), known: ("main",), fn: "mio",
//      rules: ctx => …,
//    )
//    #let preset = (name: "mio", make: mio, variants: ())
//    #frame(preset: preset)[#main[…]]
//
//  Es lo mismo con lo que están escritos los presets del paquete: su firma es pública
//  y cambiarla es un cambio de versión (ver scaffold.typ para el contexto que reciben las reglas).
//
//    scaffold, fit-down, fit-width   la base de todo preset y sus medidores
//    canvas, resolve-brand           el lienzo de plain
//    part, read-parts, show-parts,
//    flatten, is-part                los elementos del cuerpo (core/parts)
//    formats, resolve-artboard,
//    dimensions, unit, len           el artboard
//    pager-layer, pager-styles       el paginador
//    resolve-theme, resolve-fonts,
//    resolve-font                    tema y fuentes
//    sheet, embed                    `page` que cabe dentro de un documento (v1 `pliego`, `en-caja`)
//    blocks                          verse-block, in-cell, block-at, title-block
//    dropcap                         la capitular
//    extend                          añade variantes a un preset (propio o del paquete: `presets.swiss`)
// ─────────────────────────────────────────────────────────────

#import "/src/plain/scaffold.typ": scaffold, fit-down
#import "/src/plain/canvas.typ": canvas, resolve-brand
#import "/src/modules/helpers/helpers.typ": fit-width
#import "/src/core/parts.typ": part, read-parts, show-parts, _flatten, _is-part
#import "/src/core/artboard.typ": formats, resolve-artboard, dimensions, unit, len
#import "/src/core/pager.typ": pager-layer, styles as pager-styles
#import "/src/core/sheet.typ": sheet, embed
#import "/src/core/blocks.typ" as blocks
#import "/src/modules/color/color.typ": resolve-theme
#import "/src/modules/typography/fonts.typ": resolve-fonts, resolve-font
#import "/src/resources/dropcaps/dropcaps.typ": dropcap

#let flatten = _flatten
#let is-part = _is-part

// ─────────────────────────────────────────────────────────────
//  extend(base, name:, variants:) — un preset más con variantes nuevas
//
//    #import "@local/instatypst:0.2.0": frame, build, presets, main
//    #let swiss-marco = frame.with(preset: build.extend(presets.swiss, name: "swiss-marco", variants: (
//      marco: (known: ("main",), rules: ctx => rect(stroke: 4pt + ctx.tm.accent, ctx.parts.main.body)),
//    )))
//    #swiss-marco(variant: "marco")[#main[Hola]]
//
//  base      un descriptor (`presets.swiss`, o el tuyo): `(make:, variants:, name:)`
//  variants  nombre → (rules:, known:, …); `rules: ctx => contenido` y `known` como en `scaffold`. Además, de forma
//            opcional: `default-theme`, `default-fonts`, `extra-roles`, `default-pager`, `page-margin`, `flow`,
//            `page-background` (se pasan al scaffold) y `options: (margin: 96, …)`, las opciones propias de la
//            variante con su valor por defecto: llegan en `ctx.options`.
//
//  Una variante del paquete (o ninguna) sigue en el `make` de la base, intacta; las tuyas pasan por `scaffold`. Un nombre
//  que ya existe en la base se rechaza (no se pisa una variante del paquete). `frame` valida contra
//  `base.variants + tus variantes`.
// ─────────────────────────────────────────────────────────────
#let extend(base, name: none, variants: (:)) = {
  assert(type(base) == dictionary and "make" in base, message: "build.extend: `base` is a descriptor (make:, variants:), not " + repr(base))
  let base-variants = base.at("variants", default: ())
  for k in variants.keys() {
    assert(k not in base-variants, message: "build.extend: the variant `" + k + "` already exists in `" + base.at("name", default: "?") + "`")
    assert("rules" in variants.at(k), message: "build.extend: the variant `" + k + "` needs `rules:`")
  }
  let fn = if name == none { base.at("name", default: "preset") } else { name }
  let make(body, variant: auto, ..options) = {
    if variant == auto or variant not in variants { return (base.make)(body, ..if variant == auto { (:) } else { (variant: variant) }, ..options) }
    let v = variants.at(variant)
    let named = options.named()
    let own = v.at("options", default: (:))
    let ctx-options = own
    for (k, d) in own { if k in named { ctx-options.insert(k, named.remove(k)) } }
    let passthrough = ("artboard", "theme", "accent", "brand", "fonts")
    let given = (:)
    for k in passthrough { if k in named { given.insert(k, named.remove(k)) } }
    let extras = ("default-theme", "default-fonts", "extra-roles", "default-pager", "page-margin", "flow", "page-background")
    let fixed = (:)
    for k in extras { if k in v { fixed.insert(k, v.at(k)) } }
    let rules = v.rules
    scaffold(body, ..given, ..fixed, known: v.at("known", default: ()), elements: named, fn: fn,
      rules: ctx => rules(ctx + (options: ctx-options)))
  }
  (name: fn, make: make, variants: base-variants + variants.keys(),
    ..if "artboard" in base { (artboard: base.artboard) } else { (:) })
}
