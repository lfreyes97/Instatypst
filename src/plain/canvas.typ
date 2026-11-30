// ─────────────────────────────────────────────────────────────
//  plain/canvas.typ — el lienzo: la base de plain y de todo preset
//
//    canvas(artboard, tm, margin:, foreground:, content)   la página del artboard con el
//        papel del tema; los elementos que nadie consumió se dibujan como su
//        cuerpo (core/parts, `show-parts`)
//    resolve-brand(b, tm, artboard)           `brand:` es contenido o una
//        función (tinta, artboard) -> contenido
// ─────────────────────────────────────────────────────────────

#import "/src/core/parts.typ": show-parts
#import "/src/core/artboard.typ": dimensions

// El lienzo: la página del artboard con el papel del tema. Es la base de todo
// preset; los elementos que nadie consumió se dibujan como su cuerpo.
// `foreground` va sobre la página entera, fuera del margen (el paginador).
#let canvas(artboard, tm, margin: 0pt, foreground: none, content) = {
  let (width, height) = dimensions(artboard)
  page(width: width, height: height, margin: margin, fill: tm.paper, foreground: foreground, {
    show metadata: show-parts
    content
  })
}

#let resolve-brand(b, tm, artboard) = if type(b) == function { b(tm.ink, artboard) } else { b }
