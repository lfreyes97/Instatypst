// `pager: (style:)`: los siete estilos, y el valor por defecto fijado por un preset (`default-pager:`).
#import "/src/lib.typ": frame, main, next
#import "/src/plain/scaffold.typ": scaffold
#let ab = (1080, 1350)
#for s in ("fraction", "padded", "of", "quiet", "dot", "line", "bar") {
  frame(preset: "plain", artboard: ab, pager: (style: s, index: 3, total: 8))[#main[#s]]
}
// un preset que fija `quiet` como su estilo por defecto: el usuario no pide nada y sale `quiet`
#let mi-preset(body, artboard: ab, ..resto) = scaffold(body, artboard: artboard, default-pager: (style: "quiet"), fn: "mi-preset", ..resto)
#frame(preset: mi-preset, artboard: ab, pager: (index: 3, total: 8))[#main[el preset pone quiet]]
// y el usuario gana: pide `of` aunque el preset diga `quiet`
#frame(preset: mi-preset, artboard: ab, pager: (style: "of", index: 3, total: 8))[#main[el usuario pide of]]
