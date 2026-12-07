// ─────────────────────────────────────────────────────────────
//  plain/canvas.typ — el lienzo: la base de plain y de todo preset
//
//    canvas(artboard, tm, margin:, foreground:, content)   la página del artboard con el
//        papel del tema; los elementos que nadie consumió se dibujan como su
//        cuerpo (core/parts, `show-parts`). `flow: true` no abre UNA página: fija el
//        `set page` y deja que el cuerpo fluya por las que haga falta (con `background`,
//        el fondo de cada una); lo usa tableboard `fluid`
//    resolve-brand(b, tm, artboard)           `brand:` es contenido o una
//        función (tinta, artboard) -> contenido
// ─────────────────────────────────────────────────────────────

#import "/src/core/parts.typ": show-parts
#import "/src/core/artboard.typ": dimensions
#import "/src/core/pliego.typ": pliego

// El lienzo: la página del artboard con el papel del tema. Es la base de todo
// preset; los elementos que nadie consumió se dibujan como su cuerpo.
// `foreground` va sobre la página entera, fuera del margen (el paginador).
// `hide`: los elementos que otra capa ya dibujó (el `next` del paginador) y no deben salir también en el cuerpo.
#let canvas(artboard, tm, margin: 0pt, foreground: none, hide: (), flow: false, background: none, content) = {
  let (width, height) = dimensions(artboard)
  if flow {
    set page(width: width, height: height, margin: margin, fill: tm.paper, foreground: foreground, background: background)
    show metadata: it => if type(it.value) == dictionary and it.value.at("kind", default: none) in hide { none } else { show-parts(it) }
    content
  } else { pliego(width: width, height: height, margin: margin, fill: tm.paper, foreground: foreground, {
    show metadata: it => if type(it.value) == dictionary and it.value.at("kind", default: none) in hide { none } else { show-parts(it) }
    content
  }) }
}

#let resolve-brand(b, tm, artboard) = if type(b) == function { b(tm.ink, artboard) } else { b }
