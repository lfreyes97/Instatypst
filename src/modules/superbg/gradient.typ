// ─────────────────────────────────────────────────────────────
//  superbg / gradient.typ — NIVEL 2: gradientes
//  tipo: "linear" | "radial" | "conic"
// ─────────────────────────────────────────────────────────────

#import "_util.typ": _tcolor

#let bg-gradient(from: none, to: none, angle: 135deg, kind: "linear", stops: none, theme: none) = {
  if kind not in ("linear", "radial", "conic") {
    panic("bg-gradiente: tipo desconocido \"" + kind + "\" — usa \"linear\" | \"radial\" | \"conic\"")
  }
  let from = if from == none { _tcolor(theme, "primary", rgb("#4f46e5")) } else { from }
  let to = if to == none { _tcolor(theme, "secondary", rgb("#db2777")) } else { to }
  let grad = if kind == "linear" {
    if stops == none { gradient.linear(angle: angle, from, to) } else { gradient.linear(angle: angle, ..stops) }
  } else if kind == "radial" {
    if stops == none { gradient.radial(from, to) } else { gradient.radial(..stops) }
  } else {
    if stops == none { gradient.conic(angle: angle, from, to) } else { gradient.conic(angle: angle, ..stops) }
  }
  place(rect(width: 100%, height: 100%, fill: grad))
}
