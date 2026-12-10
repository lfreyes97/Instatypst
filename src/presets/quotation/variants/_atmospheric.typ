// ─────────────────────────────────────────────────────────────
//  quotation/variants/_atmospheric.typ (v1 carteles/_epigrafes-c.typ) — los estilos
//  atmosféricos (cada uno trae su fondo o su ambiente)
//
//    aura           niebla de luz oscura (halos violeta, azul y ámbar), la
//              cita en Cormorant cursiva clara, el autor discreto
//    chalkboard     pizarra verde con tiza: Caveat, marco de filetes trazado
//              a mano, polvo de tiza encima de todo
//    stained-glass  fondo de celosía de fleurones, orla de damasco en oro y
//              filete rojo; la cita en el óvalo central (IM FELL)
//    mourning       negro total, una cruz fina dorada y la cita en blanco
//              (Bodoni Moda): la máxima solemnidad
//    sunrise        banda horizontal de luz cálida sobre azul noche; la cita
//              en el horizonte (Fraunces), contrapunto de `luto`
//
//  Todos con la misma firma (los llama `quotation.typ` con `ctx.page`):
//    (quotation, author:, work:, artboard:, theme:, font:, brand:, guides:) => contenido
//  `quotation` es contenido (admite `\`) o none; `theme` es el tema ya resuelto. La
//  cita se achica hasta caber; si no cabe ni al cuerpo mínimo (34 px por cada 1080 del
//  lado corto; 44 en la manuscrita de `chalkboard`), baja hasta la mitad y deja la marca
//  `overflow` (_fit.typ). Escala `k`: la de retrato de v1 (base 1080 × 1350).
//
//  Privado de `quotation`.
// ─────────────────────────────────────────────────────────────

//  Este archivo guarda lo común de la tanda; cada estilo está en su archivo
//  (variants/<estilo>.typ), que importa este con `*`.

#import "/src/presets/quotation/_fit.typ": dimensions, scale-factor, min-legible, overflow
#import "/src/plain/scaffold.typ": fit-down
#import "/src/modules/fleurones/fleurones.typ" as fl
#import "/src/modules/superbg/lib.typ" as superbg
#import "/src/modules/superbg/prng.typ": _sequence

// Cuerpo mínimo legible: `px` por cada 1080 del lado corto (antes, del ancho: en
// apaisado pedía un mínimo enorme). Los estilos lo llaman con el ancho, como en v1;
// el alto lo da `_H`, que fija cada estilo.
#let _min-size(W, px: 34, H: auto) = px * 1pt * ((if H == auto { W } else { calc.min(W, H) }) / 1080pt)

// La cita compuesta en una caja de `ancho`: `t(s)` es el texto a cuerpo `s`
// (sin caja). Devuelve (s:, q:) con el mayor cuerpo ≤ desde con el que cabe
// en `alto`; si no cabe ni a `minimo`, baja hasta su mitad y deja la marca `overflow`. Las líneas que el autor cortó a
// mano con `\` se respetan si caben enteras achicando poco (hasta un 25 %);
// si no, los cortes se vuelven espacios y la cita corre seguida, para no
// dejar una palabra sola en la línea de abajo. Usar dentro de `context`.
#let _fit-in(t, width, from, height, min-size, caller, align-to: center) = {
  let container(s, run-on) = block(width: width, align(align-to, {
    show linebreak: it => if run-on [ ] else { it }
    t(s)
  }))
  let fit(run-on) = {
    let render(s) = container(s, run-on)
    let s = calc.max(min-size, fit-down(render, from, height, min: min-size, step: 1pt))
    if measure(render(s)).height > height + 0.5pt { fit-down(render, s, height, min: min-size / 2, step: 1pt) } else { s }
  }
  let note(r) = if measure(r.q).height > height + 0.5pt { (s: r.s, q: r.q + overflow(caller, min-size)) } else { r }
  let s = fit(false)
  let w = measure(t(s)).width
  if w <= width { return note((s: s, q: container(s, false))) }
  let s2 = s * (width / w) * 0.995
  if s2 >= 0.75 * s and s2 >= min-size { return note((s: s2, q: container(s2, false))) }
  let s3 = fit(true)
  note((s: s3, q: container(s3, true)))
}

// Tamaño ≤ s con el que `hacer(t)` no pasa de `ancho` (autor, obra).
#let _fit-width(render, s, width) = {
  let w = measure(render(s)).width
  if w > width { s * (width / w) } else { s }
}

// Caja de guía (depurar).
#let _guide-box(w, h) = rect(width: w, height: h, stroke: (paint: rgb("#ff2bd6"), thickness: 1pt, dash: "dashed"))

// Halo: elipse con degradado radial de `col` (a `op`) a transparente.
#let _halo(x, y, rx, ry, col, op) = place(top + left, dx: x - rx, dy: y - ry, ellipse(
  width: 2 * rx, height: 2 * ry, stroke: none,
  fill: gradient.radial(
    (col.transparentize(100% - op), 0%),
    (col.transparentize(100% - op * 0.55), 35%),
    (col.transparentize(100%), 100%),
  ),
))
