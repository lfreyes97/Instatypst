// ─────────────────────────────────────────────────────────────
//  presets/quotation/variants/illuminated.typ — variant: "illuminated" (en v1 de inscription, "vellum")
//
//    pergamino  hoja manuscrita: pergamino tostado, filetes rojos del
//               copista, capitular iluminada y la cita en cursiva
//
//  Lo común de la familia (ajuste, guías) está en
//  _classic.typ. Procedencia: v1, carteles/_epigrafes-a.typ.
// ─────────────────────────────────────────────────────────────

#import "_classic.typ": *

// ═════════════════════════════════════════════════════════════
//  pergamino — hoja manuscrita con capitular iluminada
// ═════════════════════════════════════════════════════════════
#let illuminated(quotation, author: none, work: none, artboard: (1080, 1350), theme: none, font: f => f, brand: none, guides: false) = {
  let caller = "illuminated"
  let c = theme
  let (W, H) = dimensions(artboard)
  let k = scale-factor(artboard)
  let ruling = c.accent.transparentize(50%)
  let signature = author != none or work != none
  let brand-height = if brand != none { 56pt * k } else { 0pt }

  // la columna del copista
  let x0 = 136pt * k
  let x1 = W - 136pt * k
  let width = x1 - x0
  let y-head = 92pt * k
  let y0 = y-head + 110pt * k
  let y-foot = H - 104pt * k - brand-height // borde de abajo de la firma
  let y1 = y-foot - (if signature { 150pt * k } else { 0pt })
  let height = y1 - y0

  {
    set text(font: font("body"), fill: c.ink, lang: "es", hyphenate: false)
    set par(spacing: 0pt)

    // ── Pergamino: centro claro, bordes tostados, manchas y grano ──
    place(rect(width: 100%, height: 100%, fill: gradient.radial(
      (c.paper.lighten(42%), 0%), (c.paper, 60%), (c.deep, 100%),
      center: (48%, 42%), radius: 85%,
    )))
    let (fw, fh) = (artboard.at(0), artboard.at(1))
    superbg.bg-mesh(
      (c.deep, c.paper.lighten(30%), c.deep),
      points: ((fw * 0.07, fh * 0.92), (fw * 0.9, fh * 0.08), (fw * 0.98, fh * 0.7)),
      radii: (200, 240, 160), seed: 11, size: artboard,
    )
    place(rect(width: 100%, height: 100%, fill: c.paper.transparentize(52%)))
    superbg.bg-pattern(pattern: "noise", color: c.ink, opacity: 15%, size: artboard)

    // ── Filetes del copista: dos rojos a cada lado de la columna ──
    for x in (x0 - 24pt * k, x0 - 13pt * k, x1 + 13pt * k, x1 + 24pt * k) {
      place(dx: x, line(start: (0pt, 54pt * k), end: (0pt, H - 54pt * k), stroke: 1.1pt * k + ruling))
    }

    // ── Cabecera: una rama de acantos en rojo ──
    place(top + center, dy: y-head, fl.band("acanthus", calc.min(460pt * k, width), c.accent, height: 44pt * k))

    // ── La cita, en cursiva justificada, con capitular a dos tintas ──
    // la capitular baja tantas líneas como tiene la cita (2 o 3)
    let compose(s, cap-height) = block(width: width, {
      set text(size: s, style: "italic", hyphenate: true)
      set par(justify: true, leading: 0.62em)
      ornate-dropcap(quotation, height: cap-height, gap: 0.3em, style: "rubricated",
        wear: 0.3, ink: c.ink, fill: c.accent)
    })
    if quotation != none { place(top + left, dx: x0, dy: y0, box(width: width, height: height, align(horizon, context {
      let s = _fit-size(caller, s => compose(s, 3), 84pt * k, height, 36pt * k)
      let plain-height = measure(block(width: width, text(size: s, style: "italic", par(leading: 0.62em, quotation)))).height
      compose(s, calc.clamp(int(calc.round(plain-height / (s * 1.25))), 2, 3))
      if measure(compose(s, 3)).height > height { overflow(caller, 36pt * k) }
    }))) }
    _guide-box(guides, x0, y0, width, height)

    // ── Rúbrica final: calderón y autor en rojo, la obra debajo ──
    if signature {
      place(bottom + left, dx: x0, dy: -(H - y-foot), block(width: width, align(right, {
        if author != none {
          block(text(font: font("annotation"), size: 44pt * k, fill: c.accent, tracking: 0.04em, [¶ #author]))
        }
        if work != none {
          block(above: 16pt * k, text(size: 38pt * k, fill: c.quiet, _work(work)))
        }
      })))
      _guide-box(guides, x0, y1, width, y-foot - y1)
    }
    if brand != none { place(bottom + center, dy: -60pt * k, brand) }
  }
}

// La variante: su tema y sus fuentes por defecto, y las reglas (quotation.typ arma `ctx.page`).
#let variant = (
  theme: (paper: rgb("#ead9b0"), ink: rgb("#2a1c12"), quiet: rgb("#5e4630"), accent: rgb("#9a2118"), deep: rgb("#b8955c")),
  fonts: (body: "IM FELL English", annotation: "IM FELL English SC"),
  rules: ctx => illuminated(..ctx.page),
)
