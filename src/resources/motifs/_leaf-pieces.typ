// ─────────────────────────────────────────────────────────────
//  motifs/_leaf-pieces.typ — la hoja y sus agrupaciones (v1 carteles/_hojas-piezas.typ)
//
//  La hoja es un cuadrado con tres esquinas redondeadas (radio = medio lado:
//  tres cuartos de círculo) y una esquina aguda, con un anillo de otro color
//  y un hueco concéntricos al círculo. Girándola y alternando colores salen
//  las composiciones de `leaves`: la flor (cuatro hojas con la punta
//  hacia el centro), el par en diagonal (dos hojas que se tocan por la punta)
//  y la cinta de pares a 45°. Vive aparte para que otros presets la usen.
//
//    leaf(side, sharp:, fill:, ring:, gap:, …)   una hoja en una caja de
//                                                `side` × `side`
//    flower(side, a, b, gap, …)       cuatro hojas en 2 × 2 (caja de 2 lados)
//    pair(side, above, below, gap, diagonal:, …)   dos hojas que se tocan
//                                     por la punta (caja de 2 lados)
//    CORNERS                          los nombres válidos de `sharp`: "nw", "ne", "se", "sw"
//
//  Proporciones (medidas sobre la captura de la referencia, no sobre su
//  HTML, que las dibuja algo menores): anillo de radio 0,30 del lado y hueco
//  de 0,185. Con lado 120, r = 36 y 22 (el HTML dice 32 y 19).
//
//  No importa ningún preset: los presets lo importan a él.
// ─────────────────────────────────────────────────────────────

// Esquina aguda: noroeste, noreste, sureste, suroeste. (dx, dy) del cuarto
// cuadrado que queda sin redondear, en medios lados.
#let CORNERS = (nw: (0, 0), ne: (1, 0), se: (1, 1), sw: (0, 1))

#let _corner(sharp, caller) = {
  if not sharp in CORNERS {
    panic(caller + ": `sharp` must be " + CORNERS.keys().map(repr).join(", ") + " (north-west, north-east, south-east, south-west), not " + repr(sharp))
  }
  CORNERS.at(sharp)
}

// La esquina opuesta (la punta que mira a la de `aguda`).
#let opposite(sharp) = (nw: "se", se: "nw", ne: "sw", sw: "ne").at(sharp)

// ── hoja ────────────────────────────────────────────────────
//   lado      lado de la caja
//   aguda     la esquina sin redondear: "no", "ne", "se" o "so"
//   relleno   color de la hoja
//   anillo    color del anillo (none = sin anillo)
//   hueco     color del hueco del anillo, normalmente el del papel (none =
//             sin hueco: el anillo queda como un disco)
//   r-anillo, r-hueco   radios, en fracciones del lado
// Se dibuja como un círculo más el cuarto de cuadrado de la punta, del mismo
// color: el borde interior del cuadrado cae dentro del círculo y no deja
// costura al rasterizar.
#let leaf(side, sharp: "se", fill: black, ring: none, gap: none, r-ring: 0.30, r-gap: 0.185) = {
  let (ex, ey) = _corner(sharp, "leaf")
  let m = side / 2
  let disc(r, c) = place(top + left, dx: m - r, dy: m - r, circle(radius: r, fill: c))
  box(width: side, height: side, {
    disc(m, fill)
    place(top + left, dx: ex * m, dy: ey * m, rect(width: m, height: m, fill: fill))
    if ring != none { disc(r-ring * side, ring) }
    if ring != none and gap != none { disc(r-gap * side, gap) }
  })
}

// ── flor ────────────────────────────────────────────────────
// Cuatro hojas en 2 × 2 con la punta hacia el centro. Los colores se cruzan:
// `a` en la de arriba a la izquierda y en la de abajo a la derecha (con
// anillo `b`), `b` en las otras dos (con anillo `a`). Caja de 2 × lado.
#let flower(side, a, b, gap, r-ring: 0.30, r-gap: 0.185) = {
  let h(sharp, c, r) = leaf(side, sharp: sharp, fill: c, ring: r, gap: gap, r-ring: r-ring, r-gap: r-gap)
  box(width: 2 * side, height: 2 * side, {
    place(top + left, h("se", a, b))
    place(top + left, dx: side, h("sw", b, a))
    place(top + left, dy: side, h("ne", b, a))
    place(top + left, dx: side, dy: side, h("nw", a, b))
  })
}

// ── pareja ──────────────────────────────────────────────────
// Dos hojas que se tocan por la punta, en una caja de 2 × lado.
//   diagonal  "bajada" (arriba a la izquierda y abajo a la derecha, como la
//             portada 2) o "subida" (arriba a la derecha y abajo a la
//             izquierda, como los pares de la cinta)
//   arriba, abajo   color de la hoja de arriba y de la de abajo; el anillo de
//             cada una es el color de la otra
#let pair(side, above, below, gap, diagonal: "falling", r-ring: 0.30, r-gap: 0.185) = {
  let h(sharp, c, r) = leaf(side, sharp: sharp, fill: c, ring: r, gap: gap, r-ring: r-ring, r-gap: r-gap)
  box(width: 2 * side, height: 2 * side, if diagonal == "falling" {
    place(top + left, h("se", above, below))
    place(top + left, dx: side, dy: side, h("nw", below, above))
  } else if diagonal == "rising" {
    place(top + left, dx: side, h("sw", above, below))
    place(top + left, dy: side, h("ne", below, above))
  } else {
    panic("pair: `diagonal` must be \"falling\" or \"rising\", not " + repr(diagonal))
  })
}
