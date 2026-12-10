// ─────────────────────────────────────────────────────────────
//  presets/quotation/variants/swiss-grid.typ — variant: "swiss-grid" (en v1 de inscription, "mesh")
//
//    malla    retícula suiza de módulos casi cuadrados con una sola celda de
//             color que lleva el autor; la cita grande en bandera izquierda
//             (Hanken Grotesk) sobre las filas de arriba.
//
//  Lo común de la familia (ajuste, guías) está en
//  _geometric.typ. Procedencia: v1, carteles/_epigrafes-b.typ.
// ─────────────────────────────────────────────────────────────

#import "_geometric.typ": *

// ════════════════════════════════════════════════════════════
//  4 · malla
// ════════════════════════════════════════════════════════════
// Retícula de 4 columnas (6 en apaisado) y filas casi cuadradas que llenan
// el alto, en filetes finos. La cita va en bandera izquierda desde la
// esquina de la primera celda y ocupa las filas de arriba (Hanken Grotesk
// 600); la última fila queda libre salvo una celda, la de la derecha, llena
// de rojo, con el autor y la obra.
#let swiss-grid(quotation, author: none, work: none, artboard: (1080, 1350), theme: none, font: f => f, brand: none, guides: false) = {
  let caller = "swiss-grid"
  let (width, height, k, km, min-size) = _metrics(artboard)
  let c = theme
  let m = 56pt * k
  let cols = if width > height { 6 } else { 4 }
  let cw = (width - 2 * m) / cols
  let rows = calc.max(2, calc.floor((height - 2 * m) / cw))
  let rh = (height - 2 * m) / rows
  let pad = 22pt * k
  let rule = 1.5pt * k
  let style = (font: font("body"), weight: 600, tracking: -0.025em, fill: c.ink)
  // Hanken junta tanto el punto y el cierre de comillas que se montan
  let quotation = { show regex("[.,;:!?…][»”’]"): t => t.text.clusters().join(h(0.1em)); quotation }

  context {
    // ── la retícula ──
    for i in range(cols + 1) {
      place(top + left, dx: m + i * cw - rule / 2, dy: m, rect(width: rule, height: height - 2 * m, fill: c.guide))
    }
    for j in range(rows + 1) {
      place(top + left, dx: m, dy: m + j * rh - rule / 2, rect(width: width - 2 * m, height: rule, fill: c.guide))
    }

    // ── la celda ──
    let (cx, cy) = (m + (cols - 1) * cw, m + (rows - 1) * rh)
    place(top + left, dx: cx - rule / 2, dy: cy - rule / 2, rect(width: cw + rule, height: rh + rule, fill: c.accent))
    if author != none or work != none {
      let iw = cw - 2 * pad
      let et = (font: font("body"), weight: 700, tracking: -0.01em, fill: c.light)
      // el autor se achica (por palabras) hasta caber en el ancho de la celda
      let sa = if author == none { 0pt } else {
        let pal = _plain-text(author).split(regex("\s+")).filter(x => x != "")
        let widest = calc.max(1pt, ..pal.map(p => measure(text(size: 100pt, ..et, p)).width))
        calc.min(38pt * km, 100pt * (iw / widest))
      }
      if author != none and sa < 20pt * km { overflow(caller, 20pt * km) }
      let inside = block(width: iw, {
        set text(lang: "es", hyphenate: false)
        set par(leading: 0.3em, justify: false)
        if author != none { text(size: sa, ..et, author) }
        if author != none and work != none { v(12pt * k) }
        if work != none { text(font: font("body"), size: 26pt * km, weight: 400, fill: c.light, work) }
      })
      if measure(inside).height > rh - 2 * pad { overflow(caller, 20pt * km) }
      place(top + left, dx: cx + pad, dy: cy + pad, inside)
    }
    if brand != none { place(top + left, dx: m + pad, dy: cy + rh - pad - measure(brand).height, brand) }

    // ── la cita ──
    let (x, y, w) = (m + pad, m + pad * 0.6, width - 2 * m - 2 * pad)
    let h = (rows - 1) * rh - 2 * pad
    let s = _fit-size(quotation, style, 0.26, w, h, 112pt * km, min-size)
    if s == none { s = _fit-size(quotation, style, 0.26, w, h, 112pt * km, min-size, floor: true); overflow(caller, min-size) }
    place(top + left, dx: x, dy: y, _text-block(quotation, style, 0.26, w, s))
    if guides { _guide-box(x, y, w, h) }
  }
}

// La variante: su tema y sus fuentes por defecto, y las reglas (quotation.typ arma `ctx.page`).
#let variant = (
  theme: (paper: rgb("#e9e9e5"), ink: rgb("#111111"), quiet: rgb("#4f4f4b"), accent: rgb("#d62a1e"), guide: rgb("#bdbdb5"), light: rgb("#ffffff")),
  fonts: (body: "Hanken Grotesk"),
  rules: ctx => swiss-grid(..ctx.page),
)
