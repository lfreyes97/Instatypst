// ─────────────────────────────────────────────────────────────
//  quotation/variants/_classic.typ (v1 carteles/_epigrafes-a.typ) — los estilos clásicos
//
//  Cinco estilos clásicos, de imprenta y de archivo, de
//  `quotation(variant:)` (v1 `carteles.epigrafe(estilo:)`). Cada uno es una
//  composición distinta, no un cambio de color:
//
//    illuminated   hoja manuscrita: pergamino tostado, filetes rojos del
//               copista, dropcap iluminada y la cita en cursiva
//    title-page    portada de libro del XVII: orla de filete doble, cabecera
//               de florones, primera palabra en versalitas rojas, pie de
//               imprenta con autor y obra
//    stone         inscripción en piedra: mayúsculas romanas espaciadas,
//               letra incisa (sombra y luz), el autor como «fecit»
//    epistle       carta en papel verjurado: margen ancho con la obra como
//               nota de archivo, cuerpo con sangría y firma con rúbrica
//    museum-label  cartela de museo: pared blanca, bloque pequeño de sans
//               fina abajo a la izquierda, mucho aire
//
//  Cada estilo es una función
//    (quotation, author:, work:, artboard:, theme:, font:, brand:, guides:) => contenido
//  que `quotation.typ` llama con `ctx.page` (ver allí): `theme` ya es el tema resuelto
//  (los cinco roles y los suyos), `font(rol)` la familia de un rol. Escala `k` = u
//  (base 1080 × 1080). La cita se achica hasta caber en su caja; si no cabe ni a su
//  mínimo legible, baja hasta la mitad y deja la marca `overflow` (_fit.typ). Sin
//  cita, se dibuja el resto de la composición.
//
//  Privado de `quotation`.
// ─────────────────────────────────────────────────────────────

//  Este archivo guarda lo común de la familia; cada estilo está en su archivo
//  (variants/<estilo>.typ), que importa este con `*`.

#import "/src/presets/quotation/_fit.typ": dimensions, scale-factor, fit-or-floor, overflow
#import "/src/modules/superbg/lib.typ" as superbg
#import "/src/modules/fleurones/fleurones.typ" as fl
#import "/src/resources/dropcaps/dropcaps.typ": ornate-dropcap, _split

// Cuerpo con el que render(s) cabe en `height`, de `from` a `min-size` (y, si no
// basta, hasta la mitad). Dentro de `context`.
#let _fit-size(caller, render, from, height, min-size) = fit-or-floor(render, from, height, min-size)

// El texto ya ajustado, con la marca `overflow` si ni el suelo basta. Dentro de `context`.
#let _fitted(caller, render, from, height, min-size) = {
  let s = fit-or-floor(render, from, height, min-size)
  render(s)
  if measure(render(s)).height > height { overflow(caller, min-size) }
}

// Guía de depuración: el contorno de una caja.
#let _guide-box(guides, dx, dy, w, h) = if guides {
  place(top + left, dx: dx, dy: dy, rect(width: w, height: h, stroke: (paint: rgb("#e0218a"), thickness: 1.5pt, dash: "dashed")))
}

// La obra va en cursiva: si ya viene con `_…_` (emph) se deja; si no, se
// le pone. (Dentro de un texto en cursiva, el emph la vuelve redonda.)
#let _work(o) = if type(o) == content and o.func() == emph { o } else { emph(o) }
