// ─────────────────────────────────────────────────────────────
//  plain/scaffold.typ — plain + la configuración resuelta: la base de todo preset
//
//  Un preset (o una variante) es plain + un conjunto de reglas. El scaffold hace
//  lo que todos repetían: medir el artboard, resolver el tema (modules/color) y
//  las fuentes (modules/typography), leer los elementos que el preset reconoce y
//  la marca. Las reglas reciben ese contexto y devuelven el contenido, que el
//  scaffold pone sobre el lienzo de plain.
//
//    scaffold(body, artboard:, theme:, accent:, brand:, fonts:,
//             default-theme:, default-fonts:, extra-roles:, known:,
//             elements:, page-margin:, flow:, page-background:, default-pager:, fn:, rules: ctx => contenido)
//
//  default-pager  (style: …) lo que el preset o la variante fija para el paginador cuando
//                 `frame(pager:)` lo enciende; lo que el usuario da en `pager:` gana. No lo
//                 enciende (el paginador es opt-in): solo elige cómo se ve (core/pager.typ).
//
//  Elementos como argumentos: `#frame(preset: "swiss", author: [X])[…]` es azúcar
//  de `#author[X]` en el cuerpo. El preset recibe sus argumentos sueltos con
//  `..elements` y los pasa en `elements:`; el scaffold rechaza un nombre que el
//  preset no reconoce (así un `autor:` mal escrito da error) y, si un elemento
//  está en los dos lados, gana el del cuerpo (como `brand`).
//
//  ctx:
//    body            el cuerpo tal cual (para quien no lo desarma)
//    parts, loose, has-loose   lo que reconoce (`known`) y el resto (core/parts)
//    width, height, u          el artboard medido; u = lado corto / 1080
//    len(v)          número = u, longitud = absoluta
//    tm              el tema: los cinco roles (paper, ink, quiet, accent, guide)
//                    y los roles extra que declare el preset (`extra-roles`)
//    fonts           rol → familia (display, body, mono, annotation, main…);
//                    vacío si el preset no tiene fuentes y nadie las pide
//    font(f)         un rol o una familia suelta → familia (`tag(font: …)`)
//    brand           la marca: `#brand[…]` gana a `brand:`; ya resuelta
//    fit-down(hacer, desde, alto, min:, paso:)   el tamaño mayor, de `paso` en
//                    `paso` desde `desde`, con el que hacer(tamaño) cabe en `alto`
//                    (sin bajar de `min`); va dentro de `context`
//    fit-width(hacer, ancho)   el tamaño con el que hacer(tamaño) mide `ancho`
//
//  El scaffold pone sobre el lienzo `set text(fill: tm.ink)` y la familia `body`
//  si la hay; el resto de los estilos es de las reglas.
// ─────────────────────────────────────────────────────────────

#import "/src/modules/helpers/helpers.typ": fit-width
#import "/src/core/parts.typ": read-parts
#import "/src/core/artboard.typ": dimensions, unit, len as _len
#import "/src/modules/color/color.typ": resolve-theme
#import "/src/modules/typography/fonts.typ": resolve-fonts, resolve-font, pairings, font-roles
#import "/src/modules/validate/validate.typ": check-keys
#import "/src/core/pager.typ": pager-layer
#import "canvas.typ": canvas, resolve-brand

// El autoajuste común (antes estaba en plain "post", en swiss y en _legacy/_base).
#let fit-down(render, from, height, min: 24pt, step: 2pt) = {
  let s = from
  while s > min and measure(render(s)).height > height { s -= step }
  s
}


// `fonts` del usuario contra las del preset. `default-fonts`: una pareja de
// typography o none (el preset no fija fuente: la de Typst).
//   auto            la pareja del preset (o nada)
//   "swiss"         una pareja
//   "Inter"         una familia suelta (o una clave del registro): el rol body
//   (body: …, …)    roles sueltos sobre la pareja del preset
//
// `default-fonts` también puede ser un diccionario rol → familia o clave del registro (las
// variantes de quotation y display-type). Sus claves que no son roles de typography son
// roles extra de la variante (como los roles extra de color): una pareja no los toca y el
// usuario los cambia por nombre (`fonts: (credit: …)`).
#let _fonts-dict(fonts, default-fonts, fn) = {
  let base = default-fonts.pairs().map(((r, v)) => (r, resolve-font(v, (:), fn: fn))).to-dict()
  let extra = default-fonts.keys().filter(r => r not in font-roles)
  let out = if fonts == auto { base } else if type(fonts) == str and fonts in pairings {
    resolve-fonts(fonts, fonts, fn: fn) + base.pairs().filter(((r, _)) => r in extra).to-dict()
  } else if type(fonts) == str {
    base + (body: resolve-font(fonts, base, fn: fn))
  } else if type(fonts) == dictionary {
    check-keys(fonts, font-roles + extra, "fonts", fn: fn)
    base + fonts.pairs().map(((r, v)) => (if r == "main" { "body" } else { r }, resolve-font(v, base, fn: fn))).to-dict()
  } else {
    panic(fn + ": `fonts` is auto, a pairing, a family or a dictionary of roles, not " + repr(type(fonts)))
  }
  if "body" in out { out.insert("main", out.body) }
  out
}

#let _fonts(fonts, default-fonts, fn) = {
  if type(default-fonts) == dictionary { return _fonts-dict(fonts, default-fonts, fn) }
  if fonts == auto {
    if default-fonts == none { (:) } else { resolve-fonts(auto, default-fonts, fn: fn) }
  } else if type(fonts) == str and fonts in pairings {
    resolve-fonts(fonts, fonts, fn: fn)
  } else if type(fonts) == str {
    let base = if default-fonts == none { (:) } else { resolve-fonts(auto, default-fonts, fn: fn) }
    let f = resolve-font(fonts, base, fn: fn)
    base + (body: f, main: f)
  } else if type(fonts) == dictionary {
    if default-fonts == none {
      let out = fonts.pairs().map(((r, v)) => (r, resolve-font(v, (:), fn: fn))).to-dict()
      if "body" in out { out.insert("main", out.body) }
      out
    } else { resolve-fonts(fonts, default-fonts, fn: fn) }
  } else {
    panic(fn + ": `fonts` is auto, a pairing, a family or a dictionary of roles, not " + repr(type(fonts)))
  }
}

// La fuente del texto: `body` y, tras ella, las de griego y hebreo si la pareja las distingue; Typst toma de
// la lista, glifo a glifo, la primera que lo tiene. Con una sola familia, el texto es la familia (no una lista).
#let _text-font(fs) = {
  let items = (fs.body,)
  for r in ("greek", "hebrew") {
    if r in fs and fs.at(r) not in items { items.push(fs.at(r)) }
  }
  if items.len() == 1 { items.first() } else { items }
}

#let scaffold(
  body,
  artboard: (1080, 1350),
  theme: auto,
  accent: auto,
  brand: none,
  fonts: auto,
  default-theme: (paper: white, ink: black, accent: none),
  default-fonts: none,
  extra-roles: (),
  known: (),
  default-pager: (:),
  elements: (:),
  page-margin: 0pt,
  flow: false,
  page-background: none,
  fn: "preset",
  rules: ctx => ctx.body,
) = {
  let (width, height) = dimensions(artboard)
  let u = unit(artboard)
  let tm = resolve-theme(theme, default-theme, accent: accent, extra: extra-roles, fn: fn)
  let fs = _fonts(fonts, default-fonts, fn)
  // el paginador (`frame(pager:)`) llega como el elemento `pager`; con él, `next` también es del scaffold
  let pg = read-parts(body, known: ("pager",)).parts.at("pager", default: none)
  let scanned = if known == auto { auto } else if pg != none and "next" not in known { known + ("pager", "next") } else { known + ("pager",) }
  let r = read-parts(body, known: scanned)
  let parts = r.parts
  let next = if pg != none and known != auto and "next" not in known { parts.at("next", default: (body: none)).body } else { none }
  if pg != none and known != auto and "next" not in known { let _ = parts.remove("next", default: none) }
  let _ = parts.remove("pager", default: none)
  // `elements` es el `..elements` del preset (o un diccionario)
  if type(elements) == arguments {
    assert(elements.pos().len() == 0, message: fn + ": unexpected positional arguments "
      + repr(elements.pos()) + " (the content goes in the body)")
    elements = elements.named()
  }
  for (k, v) in elements {
    assert(k in known, message: fn + ": `" + k + "` is neither an element nor an option of this preset"
      + (if known.len() > 0 { " (elements: " + known.join(", ") + ")" } else { " (it takes no elements)" }))
    if k not in parts { parts.insert(k, (body: v, props: (:))) }
  }
  let brand = if "brand" in parts { parts.brand.body } else { brand }
  let ctx = (
    body: body,
    parts: parts,
    loose: r.loose,
    has-loose: r.has-loose,
    width: width,
    height: height,
    u: u,
    len: v => _len(v, u),
    tm: tm,
    fonts: fs,
    font: f => if type(f) == str and f in fs { fs.at(f) } else { resolve-font(f, fs, fn: fn) },
    brand: resolve-brand(brand, tm, artboard),
    fit-down: fit-down,
    fit-width: fit-width,
  )
  // si el paginador tomó `next`, no se dibuja otra vez en el cuerpo
  let taken = if pg != none and known != auto and "next" not in known { ("pager", "next") } else { ("pager",) }
  canvas(artboard, tm, margin: page-margin, hide: taken, flow: flow, background: if page-background != none { page-background(tm) }, {
    set text(fill: tm.ink)
    set text(font: _text-font(fs)) if "body" in fs
    rules(ctx)
  }, foreground: if pg != none {
    pager-layer(width, height, u, paper: tm.paper, ink: tm.ink, accent: if tm.accent == none { tm.ink } else { tm.accent },
      props: default-pager + pg.props, next: if known != auto and "next" in known { parts.at("next", default: (body: none)).body } else { next })
  })
}
