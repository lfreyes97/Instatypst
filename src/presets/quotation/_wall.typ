// ─────────────────────────────────────────────────────────────
//  presets/quotation/_wall.typ — lo común de las variantes que vienen de WallTypst
//  (nocturne, horizon, marginalia, parchment, ruler, giant-mark, paired-marks, opening-mark)
//
//  Escala: `k` = 1,08 u, la unidad de WallTypst (lado corto / 1000) escrita sobre la de V2:
//  es el mismo valor, así que el dibujo no cambia y no hay una escala propia.
//  Las retículas cambian por aspecto (`pick`: landscape · ultrawide · vertical).
// ─────────────────────────────────────────────────────────────

#import "/src/modules/helpers/helpers.typ": aspect, pick, legible

// la unidad de WallTypst como longitud
#let wall-k(ctx) = ctx.u * 1.08

// la marca, abajo a la izquierda (como en WallTypst)
#let wall-brand(ctx, k) = if ctx.brand != none { place(bottom + left, dx: 70 * k, dy: -70 * k, ctx.brand) }
